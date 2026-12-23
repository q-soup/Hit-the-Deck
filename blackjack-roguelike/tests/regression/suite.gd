extends Node

const TITLE := "res://title screen/title_screen.tscn"
const WIN := "res://win screen/win_screen.tscn"
const LOSS := "res://game over screen/game_over_screen.tscn"
var failures := 0
var checks := 0
var start_money: int = RunState.START_MONEY

func _ready() -> void:
	call_deferred("run_case")

func run_case() -> void:
	Music.playback_enabled = false
	seed(4021)
	RunState.reset_run()
	var name_arg := OS.get_cmdline_user_args()[0]
	await call("test_" + name_arg)
	print("RESULT ", name_arg, " checks=", checks, " failures=", failures)
	get_tree().quit(1 if failures else 0)

func check(condition: bool, description: String) -> void:
	checks += 1
	if not condition:
		failures += 1
		print("FAIL ", description)

# Keep the test runner alive while production buttons change the current scene.
func mount(path: String):
	var scene = load(path).instantiate()
	get_tree().root.add_child(scene)
	get_tree().current_scene = scene
	return scene

func test_rules() -> void:
	var game = preload("res://BlackJack/BlackJack.gd").new()
	add_child(game)
	game.build_deck()
	var unique := {}
	for card in game.deck:
		unique[card] = true
	check(game.deck.size() == 52 and unique.size() == 52, "52 distinct cards")
	game.player_hand.assign(["AS", "AH", "9D"])
	check(game.hand_value(game.player_hand) == 21 and game.is_soft(game.player_hand), "two aces, soft 21")
	game.player_hand.append("KC")
	check(game.hand_value(game.player_hand) == 21 and not game.is_soft(game.player_hand), "both aces reduced")
	game.dealer_hand.assign(["2C"])
	game.deck.clear()
	var draw = game.draw_card()
	check(draw not in game.player_hand + game.dealer_hand and game.deck.size() == 46, "refill excludes held cards")
	game.deck.assign(["4D", "6D", "9H", "AC", "10S"])
	game.start_round()
	game.stand()
	check(game.dealer_hand.size() == 3 and game.outcome == "lose", "dealer hits soft 17")
	var dealt = game.dealer_hand.duplicate()
	game.hit()
	game.stand()
	check(game.dealer_hand == dealt and game.player_hand.size() == 2, "closed hand ignores further moves")

func test_state() -> void:
	check(not RunState.spend_money(-1) and not RunState.spend_money(start_money + 1) and RunState.money == start_money, "reject invalid spending")
	check(RunState.spend_money(start_money) and RunState.money == 0, "spend exact balance")
	RunState.take_damage(999)
	check(RunState.hp == 0, "HP floors at zero")
	RunState.add_item("sunrise_mimosa")
	check(RunState.drink_count() == 1 and not RunState.can_add("sunrise_mimosa"), "drink capacity")
	check(RunState.drunk_level() == "Tipsy", "drink points affect intoxication")
	RunState.flags.append("visited")
	RunState.current_floor = 3
	RunState.reset_run()
	check(RunState.hp == 100 and RunState.money == start_money and RunState.current_floor == 1, "fresh run resources")
	check(RunState.inventory.is_empty() and RunState.flags.is_empty() and RunState.drunk_level() == "Sober", "clear prior run effects")
	for floor_number in [1, 2, 3]:
		var limits := DealerData.level_range_for_floor(floor_number)
		var level := DealerData.roll_level_for_floor(floor_number)
		var dealer := DealerData.create(level)
		var cost := 0
		for item in dealer.items:
			cost += UpgradeDB.ITEMS[item].quality
		check(level >= limits.x and level <= limits.y and cost == level and dealer.hp == dealer.max_hp, "dealer loadout floor %d" % floor_number)

func test_navigation() -> void:
	var menu = mount(TITLE)
	menu.controls_button.pressed.emit()
	var overlay = menu.get_child(-1)
	check(overlay.scene_file_path == "res://controls/controls.tscn", "controls opens")
	overlay.get_node("Button").pressed.emit()
	await get_tree().process_frame
	check(not is_instance_valid(overlay), "controls closes")
	menu.credits_button.pressed.emit()
	overlay = menu.get_child(-1)
	check(overlay.scene_file_path == "res://credits/credits.tscn", "credits opens")
	overlay.get_node("CloseButton").pressed.emit()
	await get_tree().process_frame
	check(not is_instance_valid(overlay), "credits closes")
	RunState.spend_money(100)
	menu.start_button.pressed.emit()
	await get_tree().scene_changed
	check(get_tree().current_scene.scene_file_path == "res://main.tscn" and RunState.money == start_money, "Start opens fresh casino")
	RunState.set_paused(true)
	check(get_tree().paused, "pause in casino")
	get_tree().current_scene.get_node("paused/Control/VBoxContainer/resume").pressed.emit()
	check(not get_tree().paused, "resume casino")

func test_floor() -> void:
	var main = mount("res://main.tscn")
	var player = get_tree().get_first_node_in_group("player")
	var area = get_tree().get_first_node_in_group("fodder_enemy").get_node("Interactable")
	area.body_entered.emit(player)
	check(area.prompt.visible and area.player_in_range, "player approach shows prompt")
	area.body_exited.emit(player)
	check(not area.prompt.visible and not area.player_in_range, "leaving hides prompt")
	RunState.add_item("padded_vest")
	var key := InputEventKey.new()
	key.keycode = KEY_E
	key.pressed = true
	get_viewport().push_input(key)
	check(main.inventory_panel.visible and "Padded Vest" in main.inventory_items.text, "inventory lists owned items")
	get_viewport().push_input(key)
	check(not main.inventory_panel.visible and main.world.can_process(), "inventory closes and floor resumes")
	await get_tree().create_timer(0.2).timeout
	var before: Vector2 = player.position
	Input.action_press("move_right")
	await get_tree().create_timer(0.15).timeout
	Input.action_release("move_right")
	check(player.position.x > before.x, "player moves right")

func test_shop() -> void:
	var main = mount("res://main.tscn")
	get_tree().get_first_node_in_group("shop").get_node("Interactable").trigger_interaction()
	var shop = main.shop
	check(shop != null and not main.world.can_process(), "shop freezes floor")
	var item: String = shop.current_items[0]
	var price := UpgradeDB.price_of(item)
	var buy = shop.slots[0].get_node("Buy")
	buy.pressed.emit()
	check(RunState.money == start_money - price and RunState.inventory == [item], "purchase grants item and charges listed price")
	buy.pressed.emit()
	check(buy.disabled and RunState.inventory.size() == 1 and RunState.money == start_money - price, "sold slot cannot charge twice")
	shop.reroll_button.pressed.emit()
	await get_tree().create_timer(0.2).timeout
	check(not shop.sold[0] and RunState.money == start_money - price - 2, "reroll refreshes stock and costs two")
	RunState.spend_money(RunState.money)
	check(shop.reroll_button.disabled and buy.disabled, "empty wallet disables purchases")
	shop.close_button.pressed.emit()
	await get_tree().process_frame
	check(main.shop == null and main.world.can_process() and main.money_counter.visible, "shop close restores floor")

func test_bar() -> void:
	var main = mount("res://main.tscn")
	var bartender = get_tree().get_first_node_in_group("bartender")
	Modifiers.offered_ids.assign(["sunrise_mimosa", "captains_reserve", "dockside_cider"])
	Modifiers.has_rolled = true
	bartender.get_node("Interactable").trigger_interaction()
	var bar = bartender.get_child(-1)
	check(bar.name_labels[0].text == "Sunrise Mimosa" and bar.price_labels[0].text == "5 Chips",
		"bartender displays the stocked drink and its price")
	var id: String = Modifiers.offered_ids[0]
	var price := Modifiers.price_of(id)
	bar.slots[0].pressed.emit()
	check(id in RunState.inventory and RunState.money == start_money - price and bar.slots[0].disabled, "bartender sells displayed drink once")
	bar.slots[1].pressed.emit()
	check(RunState.inventory == [id] and RunState.money == start_money - price, "drink limit blocks another sale")
	bar._on_back_pressed()
	await get_tree().process_frame
	check(not is_instance_valid(bar) and main.money_counter.visible, "leaving bartender restores HUD")
	bartender.get_node("Interactable").trigger_interaction()
	bar = bartender.get_child(-1)
	check(bar.slots[0].disabled and Modifiers.offered_ids[0] == id, "reopening bar preserves sold stock")

func start_enemy(group: String):
	var main = mount("res://main.tscn")
	var enemy = get_tree().get_first_node_in_group(group)
	enemy.get_node("Interactable").trigger_interaction()
	check(main.current_boss == enemy and main.battle != null, "interaction opens battle for " + group)
	return main

# Draws pop from the back: player, dealer, player, dealer, then hits.
func deal(battle, cards: Array, amount: int) -> void:
	set_draw_order(battle.game, cards)
	var ui = battle.battle_ui
	ui.bet_button.pressed.emit()
	check(ui.bet_popup.visible, "Bet opens popup")
	ui.bet_slider.value = amount
	ui.deal_button.pressed.emit()

func test_combat() -> void:
	var main = start_enemy("fodder_enemy")
	var battle = main.battle
	var enemy = main.current_boss
	var health: int = battle.boss_hp
	deal(battle, ["KH","9S","QD","8C"], 10)
	check(RunState.money == start_money - 10, "wager charged at deal")
	battle.battle_ui.stand_button.pressed.emit()
	check(RunState.money == start_money + 10 and battle.boss_hp == health - 10, "win settles payout and enemy damage")
	battle.battle_ui.next_round_button.pressed.emit()
	deal(battle, ["10H","9S","7D","8C"], 10)
	battle.battle_ui.stand_button.pressed.emit()
	check(RunState.money == start_money + 10 and RunState.hp == 100, "push returns stake without player damage")
	RunState.add_item("padded_vest")
	battle.battle_ui.next_round_button.pressed.emit()
	deal(battle, ["10H","9S","6D","8C","KS"], 10)
	battle.battle_ui.hit_button.pressed.emit()
	check(RunState.money == start_money and RunState.hp == 100 - maxi(1, enemy.damage - 2), "bust loses stake and armor reduces damage")
	battle.battle_ui.next_round_button.pressed.emit()
	battle.boss_hp = 1
	deal(battle, ["KH","9S","QD","8C"], 10)
	battle.battle_ui.stand_button.pressed.emit()
	battle.battle_ui.next_round_button.pressed.emit()
	await get_tree().process_frame
	check(main.battle == null and enemy.defeated and main.world.can_process(), "defeated fodder releases floor")
	enemy.interact()
	check(main.battle == null, "defeated enemy cannot restart combat")
	check(RunState.money == start_money + 10 + enemy.reward, "defeated fodder pays its reward")

func test_win() -> void:
	await ending(true)

func test_loss() -> void:
	await ending(false)

func ending(won: bool) -> void:
	var main = start_enemy("boss")
	var battle = main.battle
	if won:
		battle.boss_hp = 1
	else:
		RunState.hp = 1
	deal(battle, ["KH","9S","QD","8C","KS"], 10)
	if won:
		battle.battle_ui.stand_button.pressed.emit()
	else:
		battle.battle_ui.hit_button.pressed.emit()
	battle.battle_ui.next_round_button.pressed.emit()
	await get_tree().scene_changed
	var screen = get_tree().current_scene
	check(screen.scene_file_path == (WIN if won else LOSS), "correct final outcome screen")
	screen.get_node("Button").pressed.emit()
	await get_tree().scene_changed
	check(get_tree().current_scene.scene_file_path == TITLE and RunState.money == start_money and RunState.hp == 100, "retry restores title and fresh resources")

func press_r() -> void:
	var key := InputEventKey.new()
	key.physical_keycode = KEY_R
	key.keycode = KEY_R
	key.pressed = true
	get_viewport().push_input(key)
	key.pressed = false
	get_viewport().push_input(key)

func test_exit_match() -> void:
	check(InputMap.has_action("cancel_fight"), "feature branch defines cancel_fight")
	if not InputMap.has_action("cancel_fight"):
		return
	var main = start_enemy("boss")
	var enemy = main.current_boss
	main.battle.battle_ui.bet_button.pressed.emit()
	press_r()
	await get_tree().process_frame
	check(main.battle == null and not enemy.defeated and RunState.money == start_money and main.world.can_process(), "R cancels boss before wager")
	enemy.interact()
	check(main.current_boss == enemy and main.battle != null, "boss can be challenged again")
	press_r()
	await get_tree().process_frame
	var fodder = get_tree().get_first_node_in_group("fodder_enemy")
	fodder.interact()
	var battle = main.battle
	deal(battle, ["KH","9S","QD","8C"], 10)
	press_r()
	check(main.battle == battle and RunState.money == start_money - 10, "R blocked during active hand")
	battle.battle_ui.stand_button.pressed.emit()
	check(not battle.battle_ui.get_node("Root/ExitHint").visible, "settled hand hides exit hint")
	press_r()
	await get_tree().process_frame
	check(main.battle == battle, "R blocked after the first hand settles")

	battle.battle_ui.next_round_button.pressed.emit()
	check(not battle.battle_ui.get_node("Root/ExitHint").visible, "later bets hide exit hint")
	press_r()
	await get_tree().process_frame
	check(main.battle == battle and RunState.money == start_money + 10, "R blocked before later bets")
	battle.boss_hp = 1
	deal(battle, ["KH","9S","QD","8C"], 10)
	press_r()
	check(main.battle == battle, "next hand locks exit again")
	battle.battle_ui.stand_button.pressed.emit()
	press_r()
	check(main.battle == battle and not battle.battle_ui.get_node("Root/ExitHint").visible, "terminal win must complete normally")

func test_round_edges() -> void:
	var game = preload("res://BlackJack/BlackJack.gd").new()
	add_child(game)
	var outcomes: Array[String] = []
	game.round_ended.connect(func(result, _message): outcomes.append(result))

	# Player opens with 21. Dealer has a hard 17 and must leave the spare card.
	set_draw_order(game, ["AS", "9C", "KD", "8H", "2D"])
	game.start_round()
	check(game.round_over and outcomes == ["win"], "opening 21 resolves exactly once")
	check(game.dealer_hand.size() == 2 and game.deck == ["2D"], "dealer stands on hard 17")
	game.stand()
	game.hit()
	check(outcomes.size() == 1, "settled hand cannot emit another result")

	set_draw_order(game, ["9H", "8C", "8D", "8H", "KD"])
	game.start_round()
	check(not game.round_over and game.outcome.is_empty(), "next deal clears completed round state")
	game.stand()
	check(game.outcome == "win" and game.hand_value(game.dealer_hand) == 26, "dealer bust awards win")

	set_draw_order(game, ["AH", "9C", "5D", "8H", "KS", "4C"])
	game.start_round()
	game.hit()
	check(not game.round_over and game.hand_value(game.player_hand) == 16, "hit reduces ace and hand stays open")
	game.hit()
	check(not game.round_over and game.hand_value(game.player_hand) == 20, "legal hit below target keeps the turn")
	game.stand()
	check(outcomes == ["win", "win", "win"], "standing settles the third hand once")

	set_draw_order(game, ["10H", "AC", "6D", "KH", "5C"])
	game.start_round()
	game.hit()
	check(game.round_over and game.outcome == "push", "hitting exactly 21 auto-stands and ties dealer 21")


func test_inventory_stats() -> void:
	var offers := Modifiers.roll_unique_items(3)
	var distinct := {}
	for id in offers:
		distinct[id] = true
	check(offers.size() == 3 and distinct.size() == 3, "bartender stock generator returns three distinct drinks")
	var stats := UpgradeDB.calc_stats(["padded_vest", "padded_vest", "captains_reserve"])
	check(stats.armor == 5, "stacked vests and reserve add armor")
	check(stats.max_hp == 10 and stats.drink_slots == 2, "reserve increases max HP and drink capacity")
	RunState.add_item("captains_reserve")
	check(RunState.total_max_hp() == 110 and RunState.drunk_level() == "Buzzed", "reserve applies stats to run")
	check(RunState.can_add("sunrise_mimosa"), "reserve opens another drink slot")
	RunState.add_item("sunrise_mimosa")
	check(RunState.drunk_level() == "Drunk" and not RunState.can_add("sunrise_mimosa"), "two drinks fill expanded capacity")
	check(RunState.can_add("padded_vest"), "drink capacity does not block gear")

	var balances: Array[int] = []
	RunState.money_changed.connect(func(amount): balances.append(amount))
	RunState.earn_money(-5)
	RunState.earn_money(5)
	RunState.spend_money(6)
	check(balances == [start_money + 5, start_money - 1], "economy signals emit updated balance for valid transactions")
	RunState.reset_run()
	check(balances == [start_money + 5, start_money - 1, start_money] and RunState.total_max_hp() == 100, "reset publishes starting balance and clears bonus max HP")


func test_wager_limits() -> void:
	var main = start_enemy("fodder_enemy")
	var battle = main.battle
	var ui = battle.battle_ui
	ui.bet_button.pressed.emit()
	check(ui.deal_button.disabled, "zero bet is disabled when chips are available")
	ui.bet_slider.value = 1000
	check(ui.bet_slider.value == start_money and not ui.deal_button.disabled, "slider caps bet at wallet balance")
	set_draw_order(battle.game, ["10H", "9S", "6D", "8C", "KS"])
	ui.deal_button.pressed.emit()
	check(RunState.money == 0 and battle.current_bet == start_money, "all-in deal spends exact balance")
	ui.hit_button.pressed.emit()
	check(RunState.money == 0, "bust earns no ordinary payout")
	ui.next_round_button.pressed.emit()
	ui.bet_button.pressed.emit()
	check(ui.bet_slider.max_value == 0 and not ui.deal_button.disabled, "empty wallet can still deal a zero-chip hand")
	set_draw_order(battle.game, ["KH", "9S", "QD", "8C"])
	ui.deal_button.pressed.emit()
	var hp: int = battle.boss_hp
	ui.stand_button.pressed.emit()
	check(battle.boss_hp < hp and RunState.money == 0, "zero-chip win damages enemy without creating chips")


func test_combat_upgrades() -> void:
	var main = start_enemy("fodder_enemy")
	var battle = main.battle
	RunState.add_item("aim_24")
	RunState.add_item("soft_touch")
	RunState.add_item("sharp_cards")
	var hp: int = battle.boss_hp
	deal(battle, ["KH", "8S", "QD", "7C", "4H"], 10)
	check(battle.game.target == 24 and battle.game.dealer_stand == 15, "deal picks up equipped rule modifiers")
	battle.battle_ui.hit_button.pressed.emit()
	check(battle.game.outcome == "win" and battle.game.dealer_hand.size() == 2, "24 auto-stands and modified dealer holds 15")
	check(battle.boss_hp == maxi(0, hp - 11), "damage upgrade applies to the real battle")
	check(main.money_label.text == str(start_money + 10), "battle payout updates casino HUD")


func set_draw_order(game, cards: Array) -> void:
	game.deck.assign(cards)
	game.deck.reverse()


func test_run_victory() -> void:
	await play_boss_run(true)


func test_run_defeat() -> void:
	await play_boss_run(false)


# Use the real scene transitions and Input Map. Warping avoids a map-specific walk,
# but physics must still detect the player before the interact action can open a fight.
func play_boss_run(won: bool) -> void:
	var menu = mount(TITLE)
	menu.start_button.pressed.emit()
	await get_tree().scene_changed
	var main = get_tree().current_scene
	var enemy = get_tree().get_first_node_in_group("boss")
	var area = enemy.get_node("Interactable")
	var player = get_tree().get_first_node_in_group("player")
	player.global_position = area.global_position
	for frame in range(8):
		if area.player_in_range:
			break
		await get_tree().physics_frame
	check(area.player_in_range and area.prompt.visible, "physics shows prompt at the final boss")
	Input.action_press("interact")
	await get_tree().create_timer(0.05).timeout
	Input.action_release("interact")
	check(main.current_boss == enemy and main.battle != null, "interaction action opens real boss battle")
	if main.battle == null:
		return

	var battle = main.battle
	var ui = battle.battle_ui
	check(battle.boss_hp == enemy.dealer.max_hp and RunState.hp == 100, "both combatants begin at full HP")
	var cards := ["KH", "9S", "QD", "8C"] if won else ["10H", "9S", "6D", "8C", "KS"]
	var rounds := 0
	while RunState.hp > 0 and battle.boss_hp > 0 and rounds < 1000:
		set_draw_order(battle.game, cards)
		ui.bet_button.pressed.emit()
		ui.bet_slider.value = 10
		ui.deal_button.pressed.emit()
		if won:
			ui.stand_button.pressed.emit()
		else:
			ui.hit_button.pressed.emit()
		rounds += 1
		if RunState.hp > 0 and battle.boss_hp > 0:
			ui.next_round_button.pressed.emit()
	var reached_ending: bool = battle.boss_hp == 0 if won else RunState.hp == 0
	check(reached_ending and rounds > 1, "consecutive settled hands reach the expected ending")
	if not reached_ending:
		return
	ui.next_round_button.pressed.emit()
	await get_tree().scene_changed
	var screen = get_tree().current_scene
	check(screen.scene_file_path == (WIN if won else LOSS), "production route opens the correct ending")
	screen.get_node("Button").pressed.emit()
	await get_tree().scene_changed
	check(get_tree().current_scene.scene_file_path == TITLE, "retry returns to title")
	check(RunState.hp == 100 and RunState.money == start_money and RunState.inventory.is_empty(), "retry resets run resources")
