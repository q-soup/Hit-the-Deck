extends Node
#main game scene, opens and closes fights, the shop and the inventory on top of the casino floor
const BATTLE_SCENE: PackedScene = preload("res://Battle layer/battle_controller.tscn")
const SHOP_SCENE: PackedScene = preload("res://Slot Machine/SlotShop.tscn")
#const BARTENDER_SCENE: PackedScene = preload("res://interactables/bartender_scene.tscn") #unused for rn
@onready var world = $Floor1Casino
@onready var battle_layer = $BattleLayer
@onready var inventory_panel: PanelContainer = $BattleLayer/InventoryPanel
@onready var inventory_items: Label = $BattleLayer/InventoryPanel/Items
@onready var money_label: Label = $MoneyCounter/MoneyLabel
@onready var money_counter: CanvasLayer = $MoneyCounter

var battle = null
var current_boss = null
var shop = null
var bartender = null

#connects every enemy, boss and shop on the floor and starts the casino music
func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	world.process_mode = Node.PROCESS_MODE_PAUSABLE
	
	RunState.money_changed.connect(_on_money_changed)
	money_label.text = str(RunState.money)
	
	for boss in get_tree().get_nodes_in_group("boss"):
		boss.battle_requested.connect(start_battle)
		
	for fodder_enemy in get_tree().get_nodes_in_group("fodder_enemy"):
		fodder_enemy.battle_requested.connect(start_battle)
	
	for machine in get_tree().get_nodes_in_group("shop"):
		machine.shop_requested.connect(open_shop)
	Music.play("casino")

#keeps the floor's chip counter updated
func _on_money_changed(amount: int):
	money_label.text = str(amount)
	
#freezes the floor and opens a fight with that enemy's stats
func start_battle(boss) -> void:
	if battle != null:
		return
	current_boss = boss
	Music.push("boss" if boss.is_in_group("boss") else "fodder")
	money_counter.visible = false
	world.process_mode = Node.PROCESS_MODE_DISABLED
	battle = BATTLE_SCENE.instantiate()
	battle.dealer = boss.get("dealer") #fodder doesnt have one so this is just null for them
	battle.boss_max_hp = boss.max_hp #have to pass in enemy stats
	battle.boss_damage = boss.damage
	battle.boss_portrait = boss.portrait
	battle_layer.add_child(battle)
	battle.finished.connect(_on_battle_finished)

#closes the fight and unfreezes the floor
func _close_battle() -> void:
	Music.pop()
	battle.queue_free()
	battle = null
	current_boss = null
	money_counter.visible = true
	world.set_deferred("process_mode", Node.PROCESS_MODE_PAUSABLE)

#final boss goes to win/lose screens, otherwise the enemy reacts and a loss resets the run
func _on_battle_finished(won: bool) -> void:
	var enemy = current_boss
	_close_battle()
	if enemy.get("is_final_boss") == true:
		if won:
			get_tree().change_scene_to_file("res://win screen/win_screen.tscn")
		else:
			get_tree().change_scene_to_file("res://game over screen/game_over_screen.tscn")
		return
	if won:
		RunState.earn_money(enemy.get("reward") if enemy.get("reward") != null else 0) #bosses dont have one yet
		enemy.on_defeated()
	else:
		enemy.on_lost()
		RunState.reset_run()
	

"""func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and event.keycode == KEY_F1:
		RunState.earn_money(100)   # TEMP: testing only
		"""#unusued for right now
		
"""func open_bartender():
	if bartender != null or shop != null or battle != null:
		return
	money_counter.visible = false
	world.process_mode = Node.PROCESS_MODE_DISABLED
	bartender = BARTENDER_SCENE.instantiate()
	battle_layer.add_child(bartender)
	bartender.closed.connect(close_bartender)

func close_bartender() -> void:
	if is_instance_valid(bartender):
		bartender.queue_free()
	money_counter.visible = true
	bartender = null
	world.set_deferred("process_mode", Node.PROCESS_MODE_PAUSABLE)""" #bartender opens itself rn, idk if someone will use this later tho

#freezes the floor and opens the slot shop
func open_shop() -> void:
	if shop != null or battle != null:
		return
	money_counter.visible = false
	world.process_mode = Node.PROCESS_MODE_DISABLED #freeze the floor while shopping
	shop = SHOP_SCENE.instantiate()
	battle_layer.add_child(shop) #battle layer is on screen + always runs
	shop.closed.connect(close_shop)

#closes the shop and unfreezes the floor
func close_shop() -> void:
	shop.queue_free()
	money_counter.visible = true
	shop = null
	world.set_deferred("process_mode", Node.PROCESS_MODE_PAUSABLE) #deferred so leaving doesnt instantly reopen it like that glitch we had with the battle

#R leaves a fight when allowed, E toggles the inventory on the floor
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("cancel_fight"):
		if battle != null and battle.can_exit_fight and not get_tree().paused:
			get_viewport().set_input_as_handled()
			_close_battle()
		return
	if not (event is InputEventKey):
		return
	if event.keycode != KEY_E or not event.pressed or event.echo:
		return
	if battle != null or shop != null or get_tree().paused:
		return

	inventory_panel.visible = not inventory_panel.visible

	if inventory_panel.visible:
		var lines := PackedStringArray(["Inventory"])
		if RunState.inventory.is_empty():
			lines.append("Your inventory is empty.")
		for id in RunState.inventory:
			lines.append(UpgradeDB.ITEMS[id]["name"])
		lines.append("Press E to close.")
		inventory_items.text = "\n".join(lines)
		world.process_mode = Node.PROCESS_MODE_DISABLED
	else:
		world.process_mode = Node.PROCESS_MODE_PAUSABLE

	get_viewport().set_input_as_handled()
