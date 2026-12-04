extends Node
class_name Modifiers
#covers the bartender shop and every drink
#also calculates the stats for each drink so tha other scripts can use it without the shop being open.

signal drink_purchased(drink_id: String, cost: int)
#bartender speech bubble stuff, replace tooltip with bartender desc.
@onready var bubble_text: Label = $SpeechBubble/Text
const GREETING := "hi there! what would you like to drink today?"
var talk: Tween
@onready var money_label: Label = $MoneyLabel
@onready var slots: Array[Button] = [
	$DrinkButton1,
	$DrinkButton2,
	$DrinkButton3,
]

@onready var name_labels: Array[Label] = [
	$DrinkLabel1,
	$DrinkLabel2,
	$DrinkLabel3,
]

@onready var price_labels: Array[Label] = [
	$PriceLabel1,
	$PriceLabel2,
	$PriceLabel3,
]
# ========================
# RARITY
# ========================

const RARITY_WEIGHT := {
	1: 70, 		#COMMON
	2: 25, 		#RARE
	3: 5, 		#LEGENDARY
}
const RARITY_NAME := {
	1: "Common",
	2: "Rare",
	3: "Lengendary",
}
const PRICE_BY_RARITY := {
	1: 5,		#COMMON
	2: 25,		#RARE
	3: 60,		#LEGENDARY
}

# ========================
# BASE STATS
# ========================

const BASE_STATS := {
	"damage_mult": 1.0,
	"damage_flat": 0,
	"chips_mult": 1.0,
	"chips_win_bonus": 0.0,

	"armor": 0,
	"max_hp": 0,

	"heal_on_win": 0,
	"heal_on_loss": 0,
	"heal_win_percent": 0.0,
	"heal_loss_percent": 0.0,
	"push_heal": 0,

	"thorns": 0.0,
	"refund_loss": 0.0,

	"dealer_stand": 17,
	"target": 21,

	"drink_slots": 1,
	"drink_boost": 0.0,
	"stat_bonus": 0.0,
	"drunk_bonus": 0.0,

	"wasted_no_force_hit": false,
	"drunk_immunity": false,
	"curse_immunity_floor": false,
}

# ========================
# DRINKS
# ========================

const DRINKS := {

	# ========================
	# COMMON
	# ========================

		"sunrise_mimosa": {
			"name": "Sunrise Mimosa",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 3,
			"icon": "res://art/drinks/mimosa.png",
			"effect": {
				"heal_win_percent": 0.03,
				"heal_loss_percent": 0.005,
			},
			"desc" : "Heals 3% of your health on wins and 0.5% on losses",
		},
		"dockside_cider": {
			"name": "Dockside Cider",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2,
			"icon": "res://art/drinks/Screenshot_2026-11-29_at_3.42.15_PM-removebg-preview.png",
			"effect": {
				"chips_mult": 0.05,
			}, 
			"desc": "Gain 5% more chips from wins.",
		},
		"sea_water": {
			"name": "Sea Water",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"icon": "res://art/drinks/cocktails1/Single PNG/cocktail_3.png",
			"effect": {
				"stat_bonus": 0.02,
			}, 
			"desc": "Increase all stats by 2%.",
		},
		"starboard_ipa": {
			"name": "Starboard IPA",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"icon": "res://art/drinks/Basic Pack.png",
			"region": Rect2(80.7, 0.0, 15.335, 15.985),
			"effect": {
				"damage_mult": 0.05,
			}, 
			"desc": "Deal 5% more damage.",
		},
		"sea_snake": {
			"name": "Sea Snake",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"icon": "res://art/drinks/cocktails1/Single PNG/cocktail_1.png",
			"effect": {
				"thorns": 0.03,
			}, 
			"desc": "Reflects 3% of damage taken back to the dealer.",
		},
		"lifeboat_lager": {
			"name": "Lifeboat Lager",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"icon": "res://art/drinks/Screenshot_2026-11-29_at_3.40.32_PM-removebg-preview.png",
			"effect": {
				"refund_loss": 0.05,
			}, 
			"desc": "Refunds 5% of your bet after every lost hand.",
		},
		"pier_pressure": {
			"name": "Pier Pressure",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"icon": "res://art/drinks/Cocktail_Bar_Free_Pixel_Icon_Pack_8_EXACT/0005.png",
			"effect": {
				"chips_win_bonus": 0.10,
			}, 
			"desc": "Gain 10% more chips on wins.",
		},
		"anchor_ale": {
			"name": "Anchor Ale",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"region": Rect2(64.417, 0.0, 15.335, 15.985),
			"icon": "res://art/drinks/Basic Pack.png",
			"effect": {
				"heal_on_win": 3,
				"push_heal": 2,
			}, 
			"desc": "Heals 3 HP on every win and 2 on every push. No heal on loss.",
		},
		"golden_doubloon": {
			"name": "Golden Doubloon",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 2, 
			"icon": "res://art/drinks/cocktails1/Single PNG/cocktail_2.png",
			"effect": {
				"chips_win_bonus": 0.10,
			}, 
			"desc": "Gain 10% more chips on win.",
		},

	# ========================
	# RARE
	# ========================

		"shipmate_sangria": {
			"name": "Shipmate Sangria",
			"kind": "drink",
			"rarity": 2,
			"drunk_points": 3, 
			"icon": "res://art/drinks/Screenshot_2026-11-29_at_3.30.59_PM-removebg-preview.png",
			"effect": {
				"drink_boost": 0.07,
			}, 
			"desc": "Boost the effects of every other drink by 7%",
		},
		
	# ========================
	# LEGENDARY
	# ========================

		"virgin_voyage_mojito": {
			"name": "Virgin Voyage Mojito",
			"kind": "drink",
			"rarity": 3,
			"drunk_points": 0, 
			"icon": "res://art/drinks/Cocktail_Bar_Free_Pixel_Icon_Pack_8_EXACT/0004.png",
			"effect": {
				"armor": 1,
				"drunk_immunity": true,
				"curse_immunity_floor": true,
			}, 
			"desc": "Ignore drunk effects, become immune to drink curses for this floor, and gain +1 armor.",
		},
		"boardwalk_bubbly": {
			"name": "Boardwalk Bubbly",
			"kind": "drink",
			"rarity": 3,
			"drunk_points": 1, 
			"icon": "res://art/drinks/Cocktail_Bar_Free_Pixel_Icon_Pack_8_EXACT/0004.png",
			"effect": {
				"drunk_bonus": 0.50,
				"wasted_no_force_hit": true,
			}, 
			"desc": "Make drunk level bonuses 50% stronger and being wasted no longer forces you to hit. ",
		},
		"captains_reserve": {
			"name": "Captain's Reserve",
			"kind": "drink",
			"rarity": 3,
			"drunk_points": 5, 
			"icon": "res://art/drinks/Cocktail_Bar_Free_Pixel_Icon_Pack_8_EXACT/0008.png",
			"effect": {
				"damage_flat": 2,
				"max_hp": 10,
				"armor": 1,
				"drink_slots": 1,
			}, 
			"desc": "Gain +2 damage, +10 maximum HP, and +1 drink slot",
		},
}
# ========================
# DRINK LOOKUP 
# ========================

#price is based on rarity
static func price_of(id: String) -> int:
	if not DRINKS.has(id):
		return 0
	
	var rarity: int = DRINKS[id].get("rarity", 1)
	return PRICE_BY_RARITY.get(rarity, 0)

#every drink of a rarity
static func ids_of(rarity: int = 0) -> Array[String]:
	var result: Array[String] = []

	for id in DRINKS:
		if rarity == 0 or DRINKS[id].get("rarity", 1) == rarity:
			result.append(id)

	return result

#pickes a rarity by weight, then a random drink from that rarity
static func roll_item() -> String:
	var total_weight := 0

	for rarity in RARITY_WEIGHT:
		total_weight += RARITY_WEIGHT[rarity]

	var roll := randi_range(1, total_weight)
	var selected_rarity := 1

	for rarity in RARITY_WEIGHT:
		roll -= RARITY_WEIGHT[rarity]

		if roll <= 0:
			selected_rarity = rarity
			break

	return roll_item_of_quality(selected_rarity)

#returns a random drink of a specified rarity
static func roll_item_of_quality(rarity: int) -> String:
	var available := ids_of(rarity)

	if available.is_empty():
		return ""

	return available.pick_random()

#rolls drink options, rerolls allowed
static func roll_items(count: int) -> Array[String]:
	var result: Array[String] = []

	for i in range(count):
		var id := roll_item()

		if id != "":
			result.append(id)

	return result

#rolls drinks with no repeats
static func roll_unique_items(count: int) -> Array[String]:
	var chosen: Array[String] = []
	var max_attempts := 50
	var attempts := 0

	while chosen.size() < count and attempts < max_attempts:
		attempts += 1
		var id := roll_item()
		if id != "" and not chosen.has(id):
			chosen.append(id)

	if chosen.size() < count:
		for id in DRINKS:
			if chosen.size() >= count:
				break
			if not chosen.has(id):
				chosen.append(id)

	return chosen

# ========================
# UI LOGIC
# ========================

static var offered_ids: Array[String] = []
static var purchased_drinks: Array[String] = []
static var max_drinks: int = 1
static var has_rolled: bool = false
static var sold_slots: Array[bool] = [false, false, false]

#sets up drinks slots, speech bubble, and bar music
func _ready() -> void:
	Music.push("bar")
	var mc := get_tree().current_scene.get_node_or_null("MoneyCounter")
	if mc:
		mc.visible = false
	for i in range(slots.size()):
		slots[i].expand_icon = true
		slots[i].icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		slots[i].pressed.connect(_on_slot_pressed.bind(i))
		slots[i].mouse_entered.connect(_on_slot_hovered.bind(i))
		slots[i].focus_entered.connect(_on_slot_hovered.bind(i))
		slots[i].mouse_exited.connect(say.bind(GREETING))
	say(GREETING)
	RunState.money_changed.connect(_on_money_changed)
	money_label.text = str(RunState.money)
	if not has_rolled:
		roll_new_drinks()
	else:
		refresh_ui()

#back to casino, swap music, and unhide persistent chip counter
func _exit_tree() -> void:
	Music.pop()
	var mc := get_tree().current_scene.get_node_or_null("MoneyCounter")
	if mc:
		mc.visible = true
		
#keep the chip count and buttons up to date
func _on_money_changed(amount: int):
	money_label.text = str(amount)
	refresh_ui()
	
#clears bar for a new run
static func reset_shop():
	has_rolled = false
	offered_ids.clear()
	purchased_drinks.clear()
	sold_slots = [false, false, false]
	max_drinks = 1

#fills bar with w3 new drinks
func roll_new_drinks() -> void:
	offered_ids = roll_unique_items(3)
	purchased_drinks.clear()
	sold_slots = [false, false, false]
	max_drinks = 1
	has_rolled = true
	refresh_ui()

#updates names, prices, and icons
func refresh_ui():
	var limit_reached := purchased_drinks.size() >= max_drinks

	for i in range(slots.size()):
		var slot := slots[i]
		var drink_id := offered_ids[i]
		var data: Dictionary = DRINKS[drink_id]
		var cost := price_of(drink_id)

		name_labels[i].text = data["name"]

		if sold_slots[i]:
			price_labels[i].text = "Sold"
			slot.disabled = true
		else:
			price_labels[i].text = "%d Chips" % cost
			slot.disabled = limit_reached or not RunState.can_afford(cost)

		var icon_path: String = data.get("icon", "")
		if icon_path != "" and ResourceLoader.exists(icon_path):
			var base_tex: Texture2D = load(icon_path)
			if data.has("region"):
				var atlas := AtlasTexture.new()
				atlas.atlas = base_tex
				atlas.region = data["region"]
				slot.icon = atlas
			else:
				slot.icon = base_tex

#buys drink if able
func _on_slot_pressed(slot_index: int) -> void:
	if purchased_drinks.size() >= max_drinks:
		say("enjoy!" if purchased_drinks.size() < max_drinks else "enjoy! that's your limit for now")
		return
	
	var chosen_drink_id := offered_ids[slot_index]
	print("Player picked: ", chosen_drink_id)
	var cost := price_of(chosen_drink_id)

	if not RunState.spend_money(cost):
		return
		
	RunState.add_item(chosen_drink_id)
	# Disable the button and update label so it can't be bought twice
	purchased_drinks.append(chosen_drink_id)
	sold_slots[slot_index] = true

	var extra_slots: int = DRINKS[chosen_drink_id].get("effect", {}).get("drink_slots", 0)
	max_drinks += extra_slots
	
	refresh_ui()
	drink_purchased.emit(chosen_drink_id, cost)

#closes bar lmao
func _on_back_pressed() -> void:
	queue_free()
# ========================
# STAT CALCULATION
# ========================

#adds the drinks player owns on top of base stats
static func calc_stats(inventory: Array[String]) -> Dictionary:
	var result := BASE_STATS.duplicate(true)

	# First determine whether any drink boosts the others.
	for id in inventory:
		if not DRINKS.has(id):
			continue

		var effect: Dictionary = DRINKS[id].get("effect", {})
		result["drink_boost"] += effect.get("drink_boost", 0.0)

	# Apply each drink's effects.
	for id in inventory:
		if not DRINKS.has(id):
			continue

		var effect: Dictionary = DRINKS[id].get("effect", {})
		var is_sangria := effect.has("drink_boost")

		var multiplier := 1.0
		if not is_sangria:
			multiplier += result["drink_boost"]

		for stat in effect:
			if stat == "drink_boost":
				continue

			var value = effect[stat]

			if typeof(value) == TYPE_BOOL:
				result[stat] = result.get(stat, false) or value
			elif typeof(value) == TYPE_INT or typeof(value) == TYPE_FLOAT:
				result[stat] = result.get(stat, 0) + value * multiplier

	# Convert stats that must be whole numbers.
	result["damage_flat"] = roundi(result["damage_flat"])
	result["armor"] = roundi(result["armor"])
	result["max_hp"] = roundi(result["max_hp"])
	result["heal_on_win"] = roundi(result["heal_on_win"])
	result["heal_on_loss"] = roundi(result["heal_on_loss"])
	result["push_heal"] = roundi(result["push_heal"])
	result["drink_slots"] = roundi(result["drink_slots"])

	return result
	
#creates typewriter effect for bartender dialogue
func say(line: String) -> void:
	bubble_text.text = line
	bubble_text.visible_ratio = 0.0
	if talk:
		talk.kill()
	talk = create_tween() #typewriter effect
	talk.tween_property(bubble_text, "visible_ratio", 1.0, line.length() * 0.02)

#bartender explains whatever drink player hovers
func _on_slot_hovered(i: int) -> void:
	if sold_slots[i]:
		say("that one's all gone, sorry!")
		return
	var data: Dictionary = DRINKS[offered_ids[i]]
	var rarity: String = RARITY_NAME.get(data.get("rarity", 1), "Common")
	say("ah, the %s! %s\n(%s, +%d drunk)" % [data["name"], data["desc"], rarity.to_lower(), data.get("drunk_points", 0)])
