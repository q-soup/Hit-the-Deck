extends CanvasLayer
#everything player sees in a fight: cards, hp bars, portraits, betting popup and animations
signal deal_pressed(bet: int)

const CARD_SCENE: PackedScene = preload("res://Battle layer/cards.tscn")
const BET_STEPS := [5, 10, 25]

var bet := 0
var max_bet := 0
var bet_popup: PanelContainer
var bet_slider: HSlider
var bet_amount_label: Label
var deal_button: Button
var bet_pulse: Tween #to draw focus to the bet button

@onready var wager: Control = $Root/Wager
@onready var bet_button: Button = $Root/Wager/BetButton
@onready var dealer_hand: HBoxContainer = $Root/DealerArea/DealerHand
@onready var player_hand: HBoxContainer = $Root/PlayerArea/PlayerHand
@onready var hit_button: Button = $Root/Buttons/HitButton
@onready var stand_button: Button = $Root/Buttons/StandButton
@onready var next_round_button: Button = $Root/NextRoundButton
@onready var portrait: AnimatedSprite2D = $Root/BossPanel/Portrait
@onready var boss_name: Label = $Root/BossPanel/Name
@onready var boss_bar: TextureProgressBar = $Root/BossPanel/HPBar
@onready var boss_hp_text: Label = $Root/BossPanel/HPText
@onready var boss_dmg: Label = $Root/BossPanel/Dmg
@onready var player_bar: TextureProgressBar = $Root/PlayerPanel/HPBar
@onready var player_hp_text: Label = $Root/PlayerPanel/HPText
@onready var money_label: Label = $Root/PlayerPanel/Money
@onready var dealer_total: Label = $Root/DealerTotal/Label
@onready var player_total: Label = $Root/PlayerTotal/Label
@onready var banner_label: Label = $Root/Banner/Label
@onready var deck_count: Label = $Root/Deck/Count
@onready var player_portrait: AnimatedSprite2D = $Root/PlayerPanel/Portrait
@onready var dealer_items_box: VBoxContainer = $Root/DealerItems

const PLAYER_SHEET = preload("res://art/portraits/player.png")

const ANIMS = {
	"idle": {"frames": [0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 0, 2, 3], "fps": 6, "loop": true},
	"talk": {"frames": [4, 5, 6, 7, 8, 9], "fps": 8, "loop": true}, #for taunts/dialogue later (in battle and out of it)
	"nod": {"frames": [10, 11, 12, 12, 13, 14, 15, 15, 16, 17, 18, 19], "fps": 7, "loop": false},
	"shake": {"frames": [20, 21, 22, 23, 23, 22, 21, 20, 21, 22, 23, 23, 22, 21, 20], "fps": 9, "loop": false},
}

const CARD_W := 96
const GAP := 4 #space between cards when theres room
@onready var e_hint: NinePatchRect = $Root/EHint
@onready var deck: TextureRect = $Root/Deck

const MARGIN := 6 #little buffer so cards dont touch stuff

signal hit_pressed
signal stand_pressed
signal next_round_pressed

func _ready() -> void:
	bet_button.pressed.connect(_open_bet_popup)
	
	hit_button.pressed.connect(func(): hit_pressed.emit())
	stand_button.pressed.connect(func(): stand_pressed.emit())
	next_round_button.pressed.connect(func(): next_round_pressed.emit())
	RunState.money_changed.connect(_on_money_changed)
	_build_bet_popup() #has to exist before show_betting runs
	banner_label.text = "YOUR TURN"
	money_label.text = "%d chips" % RunState.money
	next_round_button.hide()
	portrait.animation_finished.connect(func(): portrait.play("idle")) #back to idle after a reaction
	player_portrait.sprite_frames = build_frames(PLAYER_SHEET)
	player_portrait.play("idle")
	player_portrait.animation_finished.connect(func(): player_portrait.play("idle"))

func _input(event: InputEvent) -> void:
	if get_tree().paused or not visible:
		return
	if event.is_action_pressed("hit") and not hit_button.disabled:
		get_viewport().set_input_as_handled() #do this first, the scene can change after the emit
		hit_pressed.emit()
	elif event.is_action_pressed("stand") and not stand_button.disabled:
		get_viewport().set_input_as_handled()
		stand_pressed.emit()
	elif event.is_action_pressed("continue") and next_round_button.visible:
		get_viewport().set_input_as_handled()
		next_round_pressed.emit()
	elif event.is_action_pressed("continue") and wager.visible and not bet_popup.visible:
		get_viewport().set_input_as_handled()
		_open_bet_popup()


func add_card(to_dealer: bool, text: String, face_down := false, anim := "", delay := 0.0) -> void:
	var card = CARD_SCENE.instantiate()
	(dealer_hand if to_dealer else player_hand).add_child(card)
	card.set_card(text, face_down)
	card.pivot_offset = card.custom_minimum_size / 2 #scale from the middle
	if anim == "pop":
		card.scale = Vector2(0.6, 0.6)
		card.modulate.a = 0.0
		var t := create_tween().set_parallel()
		t.tween_property(card, "scale", Vector2.ONE, 0.18).set_delay(delay).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		t.tween_property(card, "modulate:a", 1.0, 0.12).set_delay(delay)
	elif anim == "flip":
		card.set_card(text, true) #start on the back
		var t := create_tween()
		t.tween_property(card, "scale:x", 0.0, 0.1)
		t.tween_callback(card.set_card.bind(text, false)) #swap to the face halfway thru
		t.tween_property(card, "scale:x", 1.0, 0.1)
	fit_hand(dealer_hand, deck.get_global_rect().end.x, boss_bar.get_global_rect().position.x)
	fit_hand(player_hand, player_bar.get_global_rect().end.x, e_hint.get_global_rect().position.x)

func clear_hands() -> void:
	for c in dealer_hand.get_children():
		dealer_hand.remove_child(c) #queue_free waits a frame so old cards were still counting
		c.queue_free()
	for c in player_hand.get_children():
		player_hand.remove_child(c)
		c.queue_free()

func show_result(text: String, can_exit: bool = false) -> void:
	banner_label.text = text
	$Root/ExitHint.visible = can_exit
	next_round_button.show()
	pop_banner()

func set_buttons_enabled(enabled: bool) -> void:
	hit_button.disabled = not enabled
	stand_button.disabled = not enabled

func set_boss_info(n: String, max_hp: int, dmg: int) -> void:
	boss_name.text = n
	boss_bar.max_value = max_hp
	boss_bar.value = max_hp
	boss_dmg.text = str(dmg)

func reset_for_new_round() -> void:
	banner_label.text = "YOUR TURN"
	next_round_button.hide()
	set_buttons_enabled(true)
	
func set_hp(player_hp: int, boss_hp: int) -> void:
	player_bar.max_value = RunState.max_hp
	player_hp_text.text = str(player_hp)
	boss_hp_text.text = "%d/%d" % [boss_hp, int(boss_bar.max_value)]
	#slides instead of snapping
	create_tween().tween_property(player_bar, "value", player_hp, 0.3)
	create_tween().tween_property(boss_bar, "value", boss_hp, 0.3)

func build_frames(sheet: Texture2D) -> SpriteFrames:
	var sf := SpriteFrames.new()
	sf.remove_animation("default")
	for anim in ANIMS:
		sf.add_animation(anim)
		sf.set_animation_speed(anim, ANIMS[anim].fps)
		sf.set_animation_loop(anim, ANIMS[anim].loop)
		for i in ANIMS[anim].frames:
			var atlas := AtlasTexture.new()
			atlas.atlas = sheet
			atlas.region = Rect2((i % 10) * 64, floori(i / 10.0) * 64, 64, 64) #column, row on the sheet
			sf.add_frame(anim, atlas)
	return sf

func set_portrait(sheet: Texture2D) -> void:
	portrait.sprite_frames = build_frames(sheet)
	portrait.flip_h = true #boss faces the table
	portrait.play("idle")

func set_totals(dealer: int, player: int) -> void:
	dealer_total.text = str(dealer)
	player_total.text = str(player)

func set_deck_count(n: int) -> void:
	deck_count.text = "%d left" % n

func react(result: String) -> void:
	if result == "win":
		shake($Root/BossPanel)
		portrait.play("shake")
		player_portrait.play("nod") #happy bc i won
	elif result == "lose":
		shake($Root/PlayerPanel, 6.0) 
		portrait.play("nod")
		player_portrait.play("shake")

func fit_hand(hand: HBoxContainer, left_limit: float, right_limit: float) -> void:
	var n := hand.get_child_count()
	var center : float = hand.get_parent().get_global_rect().get_center().x #hands grow out from the middle
	var max_w := 2.0 * minf(center - left_limit, right_limit - center) - 2 * MARGIN #closer side decides
	var sep := GAP
	if n > 1 and n * CARD_W + (n - 1) * GAP > max_w:
		sep = floori((max_w - n * CARD_W) / (n - 1)) #only overlaps once theyd actually hit something
	hand.add_theme_constant_override("separation", sep)

func set_dealer_items(ids: Array) -> void:
	for c in dealer_items_box.get_children():
		c.queue_free()
	var title := Label.new()
	title.text = "Dealer's items"
	title.add_theme_font_size_override("font_size", 26)
	dealer_items_box.add_child(title)
	if ids.is_empty():
		var none := Label.new()
		none.text = "None"
		dealer_items_box.add_child(none)
		return
	for id in ids:
		var item: Dictionary = UpgradeDB.ITEMS[id]
		var row := Label.new()
		row.text = "[%s] %s:\n%s" % [UpgradeDB.QUALITY_NAME[item.quality], item.name, item.desc]
		dealer_items_box.add_child(row)

var home := {} 
func shake(node: Control, strength := 4.0) -> void:
	var start: Vector2 = home.get_or_add(node, node.position)
	var t := create_tween()
	for i in 4:
		t.tween_property(node, "position", start + Vector2(randf_range(-strength, strength), randf_range(-strength, strength)), 0.04)
	t.tween_property(node, "position", start, 0.04)

func float_text(target: Control, text: String, color: Color) -> void:
	var l := Label.new()
	l.text = text
	l.modulate = color
	l.add_theme_font_size_override("font_size", 32)
	$Root.add_child(l)
	l.global_position = target.global_position + Vector2(target.size.x / 2 - 16, -24)
	var t := create_tween().set_parallel()
	t.tween_property(l, "position:y", l.position.y - 24, 0.6).set_ease(Tween.EASE_OUT)
	t.tween_property(l, "modulate:a", 0.0, 0.4).set_delay(0.3)
	t.chain().tween_callback(l.queue_free) #clean up after
	
func _on_money_changed(m: int) -> void:
	money_label.text = "%d chips" % m

func _exit_tree() -> void:
	if RunState.money_changed.is_connected(_on_money_changed):
		RunState.money_changed.disconnect(_on_money_changed)

func _build_bet_popup() -> void:
	bet_popup = PanelContainer.new()
	var box := VBoxContainer.new()
	bet_popup.add_child(box)

	bet_amount_label = Label.new()
	bet_amount_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(bet_amount_label)

	bet_slider = HSlider.new()
	bet_slider.min_value = 0
	bet_slider.step = 1
	bet_slider.custom_minimum_size = Vector2(320, 24)
	bet_slider.value_changed.connect(_on_slider_changed)
	box.add_child(bet_slider)

	var steps_row := HBoxContainer.new()
	steps_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var reversed_steps := BET_STEPS.duplicate()
	reversed_steps.reverse()
	for s in reversed_steps:
		steps_row.add_child(_step_button(-s))
	for s in BET_STEPS:
		steps_row.add_child(_step_button(s))
	box.add_child(steps_row)

	var bottom_row := HBoxContainer.new()
	bottom_row.alignment = BoxContainer.ALIGNMENT_CENTER
	var cancel := Button.new()
	cancel.text = "Cancel"
	cancel.pressed.connect(func(): bet_popup.hide())
	bottom_row.add_child(cancel)
	deal_button = Button.new()
	deal_button.text = "Deal"
	deal_button.pressed.connect(func():
		bet_popup.hide()
		deal_pressed.emit(bet))
	bottom_row.add_child(deal_button)
	box.add_child(bottom_row)

	$Root.add_child(bet_popup)
	bet_popup.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	bet_popup.grow_horizontal = Control.GROW_DIRECTION_BOTH
	bet_popup.grow_vertical = Control.GROW_DIRECTION_BOTH
	bet_popup.hide()

func _step_button(amount: int) -> Button:
	var b := Button.new()
	b.text = "%+d" % amount
	b.pressed.connect(func(): bet_slider.value += amount)
	return b

func _open_bet_popup() -> void:
	bet_slider.max_value = max_bet
	bet_slider.set_value_no_signal(bet)
	_refresh_bet_ui()
	bet_popup.show()

func _on_slider_changed(v: float) -> void:
	bet = int(v)
	_refresh_bet_ui()

func _refresh_bet_ui() -> void:
	bet_amount_label.text = "Bet: %d / %d chips" % [bet, max_bet]
	bet_button.text = "Bet %d" % bet
	deal_button.disabled = bet < 1 and max_bet >= 1

func show_betting(money: int, can_exit := true) -> void:
	max_bet = money
	bet = mini(bet, money)
	_refresh_bet_ui()
	wager.show()
	banner_label.text = "PLACE YOUR BET"
	$Root/ExitHint.visible = can_exit
	pop_banner()
	bet_button.pivot_offset = bet_button.size / 2
	if bet_pulse:
		bet_pulse.kill()
	bet_pulse = create_tween().set_loops() #pulse till they bet so its obvious what to click
	bet_pulse.tween_property(bet_button, "scale", Vector2(1.1, 1.1), 0.4).set_trans(Tween.TRANS_SINE)
	bet_pulse.tween_property(bet_button, "scale", Vector2.ONE, 0.4).set_trans(Tween.TRANS_SINE)
	bet_button.grab_focus() #so space/controller works right away

func hide_betting() -> void:
	wager.hide()
	$Root/ExitHint.hide()
	bet_popup.hide()
	if bet_pulse:
		bet_pulse.kill()
	bet_button.scale = Vector2.ONE
	banner_label.text = "YOUR TURN"
	pop_banner()

func pop_banner() -> void:
	var banner: Control = $Root/Banner
	banner.pivot_offset = banner.size / 2
	banner.scale = Vector2(1.3, 1.3)
	create_tween().tween_property(banner, "scale", Vector2.ONE, 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
