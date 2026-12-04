extends Control
#slot machine shop: shows 6 power-ups, pull the lever to reroll
signal closed
const CHIP_ICON = preload("res://art/ui/chip_icon.tres")

@export var shop_kind := "upgrade" #passives + actives, no drinks

var reroll_cost := 2
var current_items: Array[String] = []
var sold: Array[bool] = []

@onready var slots: Array = $Grid.get_children()
@onready var lever: AnimatedSprite2D = $Lever
@onready var reroll_button: Button = $Lever/RerollButton
@onready var money_label: Label = $MoneyLabel
@onready var close_button: Button = $CloseButton
@onready var info_icon: TextureRect = $Info/Icon
@onready var info_name: Label = $Info/Name
@onready var info_rarity: Label = $Info/Rarity
@onready var info_desc: Label = $Info/Desc

func _ready() -> void:
	Music.push("shop")
	reroll_button.text = str(reroll_cost)
	for i in slots.size():
		var buy: Button = slots[i].get_node("Buy")
		buy.pressed.connect(_on_item_pressed.bind(i))
		buy.mouse_entered.connect(show_info.bind(i))
		buy.focus_entered.connect(show_info.bind(i)) #so controller shows info too
	reroll_button.pressed.connect(_on_reroll_pressed)
	close_button.pressed.connect(func(): closed.emit())
	RunState.money_changed.connect(_on_money_changed)
	roll_items()
	_on_money_changed(RunState.money)
	slots[0].get_node("Buy").grab_focus()

func roll_items() -> void:
	current_items = UpgradeDB.roll_items(shop_kind, slots.size())
	sold.clear()
	sold.resize(slots.size())
	sold.fill(false)
	refresh_buttons()
	show_info(0)

func refresh_buttons() -> void:
	for i in slots.size():
		var slot: Control = slots[i]
		slot.visible = i < current_items.size()
		if not slot.visible:
			continue
		var id: String = current_items[i]
		var item: Dictionary = UpgradeDB.ITEMS[id]
		var price := UpgradeDB.price_of(id)
		var name_label: Label = slot.get_node("Name")
		var buy: Button = slot.get_node("Buy")
		slot.get_node("Icon").texture = load("res://art/ui/icons/%s.png" % id) #icon file is named after the item id		name_label.text = item.name
		name_label.modulate = UpgradeDB.QUALITY_COLOR[item.quality] #name color = rarity
		slot.get_node("Jackpot").visible = item.quality == 4 and not sold[i]
		if sold[i]:
			buy.text = "SOLD"
			buy.icon = null #no chip on sold ones
			buy.disabled = true
		else:
			buy.text = str(price)
			buy.icon = CHIP_ICON
			buy.disabled = not RunState.can_afford(price) or not RunState.can_add(id)
	reroll_button.disabled = not RunState.can_afford(reroll_cost)

func show_info(i: int) -> void:
	if i >= current_items.size():
		return
	var item: Dictionary = UpgradeDB.ITEMS[current_items[i]]
	info_icon.texture = load("res://art/ui/icons/%s.png" % current_items[i])
	info_name.text = item.name
	info_rarity.text = UpgradeDB.QUALITY_NAME[item.quality]
	info_rarity.modulate = UpgradeDB.QUALITY_COLOR[item.quality]
	info_desc.text = item.desc

func _on_item_pressed(index: int) -> void:
	var id: String = current_items[index]
	if sold[index] or not RunState.can_add(id):
		return
	if not RunState.spend_money(UpgradeDB.price_of(id)):
		return
	RunState.add_item(id)
	sold[index] = true
	refresh_buttons()

func _on_reroll_pressed() -> void:
	if not RunState.spend_money(reroll_cost):
		return
	lever.play("pull")
	for s in slots: #quick blink so it feels like the reels spun
		var t := create_tween()
		t.tween_property(s.get_node("Icon"), "modulate:a", 0.0, 0.1)
		t.tween_property(s.get_node("Icon"), "modulate:a", 1.0, 0.1)
	await get_tree().create_timer(0.1).timeout #swap items while theyre invisible
	roll_items()

func _on_money_changed(amount: int) -> void:
	money_label.text = str(amount)
	refresh_buttons()
	
func _exit_tree() -> void:
	Music.pop()
