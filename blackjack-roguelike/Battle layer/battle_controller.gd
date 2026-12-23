extends Node
#runs a fight: betting, dealing, payouts, damage, then tells main.gd who won

signal finished(won: bool)

const BATTLE_UI_SCENE: PackedScene = preload("res://Battle layer/battle_ui.tscn")

var shown_player := 0 #how many cards were already on screen
var shown_dealer := 0
var hole_revealed := false
@onready var game = $Blackjack
var battle_ui
var dealer: DealerData
@export var boss_max_hp = 50
@export var player_damage = 10
@export var boss_damage = 10
@export var boss_portrait: Texture2D
@export var boss_name := "Boss"
var boss_hp: int
var current_bet := 0
var can_exit_fight := false
var first_hand := true #can only leave before the first deal

func _ready() -> void:
	start_battle()

#makes the ui, loads the dealer's stats and items, then starts betting
func start_battle() -> void:
	battle_ui = BATTLE_UI_SCENE.instantiate()
	add_child(battle_ui)
	if dealer != null:
		boss_name = "%s Lv. %d" % [boss_name, dealer.level]
		boss_max_hp = dealer.max_hp
		boss_damage = dealer.damage
		battle_ui.set_dealer_items(dealer.items)
	battle_ui.hit_pressed.connect(_on_hit_pressed)
	battle_ui.stand_pressed.connect(_on_stand_pressed)
	battle_ui.next_round_pressed.connect(_on_next_round_pressed)
	battle_ui.deal_pressed.connect(_on_deal_pressed)
	game.round_ended.connect(_on_round_ended)
	battle_ui.set_portrait(boss_portrait)
	battle_ui.set_boss_info(boss_name, boss_max_hp, boss_damage)
	
	
	boss_hp = boss_max_hp
	
	begin_betting()

#draw a card
func _on_hit_pressed() -> void:
	game.hit()
	refresh_ui()

#end your turn, dealer plays
func _on_stand_pressed() -> void:
	game.stand()
	refresh_ui()
	
#ends the fight if someone's at 0, otherwise next bet
func _on_next_round_pressed() -> void:
	if boss_hp == 0 or RunState.hp == 0:
		finished.emit(boss_hp == 0)
		return
	begin_betting()

#clears the table and shows the bet ui
func begin_betting() -> void:
	can_exit_fight = first_hand
	shown_player = 0
	shown_dealer = 0
	hole_revealed = false
	battle_ui.reset_for_new_round()
	battle_ui.clear_hands()
	battle_ui.set_buttons_enabled(false)
	battle_ui.set_totals(0, 0)
	battle_ui.set_hp(RunState.hp, boss_hp)
	battle_ui.show_betting(RunState.money, can_exit_fight)

#takes the bet and deals the hand
func _on_deal_pressed(bet: int) -> void:
	can_exit_fight = false
	first_hand = false
	current_bet = mini(bet, RunState.money)
	RunState.spend_money(current_bet)   # held until the hand resolves
	battle_ui.hide_betting()
	battle_ui.set_buttons_enabled(true)
	game.start_round()
	refresh_ui()

#pays out chips, deals damage both ways, applies item effects
func _on_round_ended(result: String, message: String) -> void:
	var s: Dictionary = RunState.stats
	match result:
		"win":
			RunState.earn_money(current_bet + roundi(current_bet * s.chips_mult))
		"push":
			RunState.earn_money(current_bet)
	if result == "win":
		var dmg := roundi((player_damage + s.damage_flat) * s.damage_mult)
		if dealer != null:
			dmg = maxi(1, dmg - dealer.stats.armor)
			var reflected := ceili(dmg * dealer.stats.thorns)
			if reflected > 0:
				RunState.take_damage(reflected)
		boss_hp = max(boss_hp - dmg, 0)
		if s.heal_on_win > 0:
			RunState.hp = mini(RunState.total_max_hp(), RunState.hp + s.heal_on_win)
			RunState.hp_changed.emit(RunState.hp, RunState.total_max_hp())
	elif result == "lose":
		var taken := maxi(1, boss_damage - s.armor)
		RunState.take_damage(taken)
		battle_ui.float_text(battle_ui.player_bar, "-%d" % taken, Color("e43b44"))
		if s.thorns > 0.0:
			boss_hp = max(boss_hp - ceili(taken * s.thorns), 0)
		if dealer != null and boss_hp > 0:
			boss_hp = mini(boss_max_hp, boss_hp + dealer.stats.heal_on_win)

	if boss_hp == 0:
		message = "Boss defeated!"
	elif RunState.hp == 0:
		message = "You lost..."
	
	can_exit_fight = false #no leaving once youve played a hand
	battle_ui.react(result)
	battle_ui.show_result(message, can_exit_fight)
	battle_ui.set_buttons_enabled(false)
	refresh_ui()

# Redraws both hands from the blackjack script's data
func refresh_ui() -> void:
	battle_ui.clear_hands()
	for i in game.player_hand.size():
		var anim := "pop" if i >= shown_player else ""
		battle_ui.add_card(false, game.player_hand[i], false, anim, (i - shown_player) * 0.12) #new cards come in one after another
	for i in game.dealer_hand.size():
		var hidden: bool = (i == 1 and not game.round_over)
		var anim := "pop" if i >= shown_dealer else ""
		if i == 1 and game.round_over and not hole_revealed:
			anim = "flip" #dealers hidden card flips over
		battle_ui.add_card(true, game.dealer_hand[i], hidden, anim, (i - shown_dealer) * 0.12)
		shown_player = game.player_hand.size()
	shown_dealer = game.dealer_hand.size()
	if game.round_over:
		hole_revealed = true
	battle_ui.set_hp(RunState.hp, boss_hp)
	var dealer_shown: Array[String] = [game.dealer_hand[0]] #only count the face up card till the round ends
	if game.round_over:
		dealer_shown = game.dealer_hand
	battle_ui.set_totals(game.hand_value(dealer_shown), game.hand_value(game.player_hand))
	battle_ui.set_deck_count(game.deck.size())
