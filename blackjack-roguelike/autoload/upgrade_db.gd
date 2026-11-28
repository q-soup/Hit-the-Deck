<<<<<<< Updated upstream
extends Node

const QUALITY_WEIGHT := {1: 60, 2: 25, 3: 10, 4: 5}
const QUALITY_NAME := {1: "Common", 2: "Uncommon", 3: "Rare", 4: "Legendary"}
const QUALITY_COLOR := {1: Color("c0cbdc"), 2: Color("63c74d"), 3: Color("0099db"), 4: Color("fee761")} #fortnite solved this for us lmao
const PRICE_BY_QUALITY := {1: 5, 2: 10, 3: 20, 4: 40}

const BASE_STATS := {
	"damage_mult": 1.0, "damage_flat": 0, "chips_mult": 1.0,
	"armor": 0, "max_hp": 0, "heal_on_win": 0, "thorns": 0.0,
	"dealer_stand": 17, "target": 21, "drink_slots": 1,
}

const ITEMS := {
	"soft_touch": {"name": "Soft Touch", "kind": "passive", "quality": 2, "icon": "res://art/ui/icons/soft_touch.png",
		"effects": {"dealer_stand": -2}, "desc": "Dealer must stand on 15"},
	"aim_24": {"name": "Aim for 24", "kind": "passive", "quality": 3, "icon": "res://art/ui/icons/aim_24.png",
		"effects": {"target": 3}, "desc": "Aim for 24 instead of 21"},
	"thorns": {"name": "Thorns", "kind": "passive", "quality": 2, "icon": "res://art/ui/icons/thorns.png",
		"effects": {"thorns": 0.03}, "desc": "Reflect 3% of damage taken"},
	"sharp_cards": {"name": "Sharp Cards", "kind": "passive", "quality": 1, "icon": "res://art/ui/icons/sharp_cards.png",
		"effects": {"damage_flat": 1}, "desc": "+1 damage"},
	"brass_knuckles": {"name": "Brass Knuckles", "kind": "dealer", "quality": 1,
		"effects": {"damage_flat": 3}, "desc": "Hits 3 harder"},
	"iron_liver": {"name": "Iron Liver", "kind": "dealer", "quality": 1,
		"effects": {"max_hp": 15}, "desc": "+15 max HP"},
	"padded_vest": {"name": "Padded Vest", "kind": "dealer", "quality": 1,
		"effects": {"armor": 2}, "desc": "Takes 2 less damage"},
	"barbed_chips": {"name": "Barbed Chips", "kind": "dealer", "quality": 2,
		"effects": {"thorns": 0.10}, "desc": "Reflects 10% of damage taken"},
	"bar_tab": {"name": "Bar Tab", "kind": "dealer", "quality": 2,
		"effects": {"heal_on_win": 5}, "desc": "Heals 5 HP when he wins a hand"},
	"captains_coat": {"name": "Captain's Coat", "kind": "dealer", "quality": 3,
		"effects": {"armor": 4, "max_hp": 30}, "desc": "Takes 4 less damage, +30 max HP"},
	"kraken_tooth": {"name": "Kraken Tooth", "kind": "dealer", "quality": 4,
		"effects": {"damage_flat": 10, "thorns": 0.15}, "desc": "Hits 10 harder, reflects 15%"},

	"starboard_ipa": {"name": "Starboard IPA", "kind": "drink", "quality": 1,
		"drunk_points": 2, "effects": {"damage_mult": 0.05}, "desc": "+5% damage"},
	"dockside_cider": {"name": "Dockside Cider", "kind": "drink", "quality": 1,
		"drunk_points": 2, "effects": {"chips_mult": 0.05}, "desc": "+5% chips from wins"},
	"anchor_ale": {"name": "Anchor Ale", "kind": "drink", "quality": 1,
		"drunk_points": 2, "effects": {"heal_on_win": 3}, "desc": "Heal 3 HP on every win"},
	"shipmate_sangria": {"name": "Shipmate Sangria", "kind": "drink", "quality": 3,
		"drunk_points": 3, "effects": {"drink_boost": 0.07}, "desc": "Boosts every other drink by 7%"},
	"virgin_mojito": {"name": "Virgin Voyage Mojito", "kind": "drink", "quality": 4,
		"drunk_points": 0, "effects": {"armor": 1}, "desc": "+1 armor, no drunk points"},
	"captains_reserve": {"name": "Captains Reserve", "kind": "drink", "quality": 4,
		"drunk_points": 5, "effects": {"damage_flat": 2, "max_hp": 10, "armor": 1, "drink_slots": 1},
		"desc": "+2 damage, +10 max HP, +1 armor, +1 drink slot"},
}

func price_of(id: String) -> int:
	return ITEMS[id].get("price", PRICE_BY_QUALITY[ITEMS[id].quality])

func ids_of(kind: String, quality := 0) -> Array:
	var out: Array = []
	for id in ITEMS:
		var item: Dictionary = ITEMS[id]
		var kind_ok: bool = item.kind == kind or (kind == "upgrade" and item.kind in ["passive", "active"]) #no drinks in the slot shop
		if kind_ok and (quality == 0 or item.quality == quality):
			out.append(id)
	return out

func roll_item(kind: String) -> String:
	var available: Array = []
	var total := 0
	for q in QUALITY_WEIGHT:
		if not ids_of(kind, q).is_empty():
			available.append(q)
			total += QUALITY_WEIGHT[q]
	if available.is_empty():
		return ""
	var r := randi() % total
	for q in available:
		r -= QUALITY_WEIGHT[q]
		if r < 0:
			return ids_of(kind, q).pick_random()
	return ids_of(kind, available[0]).pick_random()

func roll_item_of_quality(kind: String, quality: int) -> String:
	for q in range(quality, 0, -1):
		var pool := ids_of(kind, q)
		if not pool.is_empty():
			return pool.pick_random()
	return ""

func roll_items(kind: String, count: int) -> Array[String]:
	var out: Array[String] = []
	var tries := 0
	while out.size() < count and tries < 100:
		tries += 1
		var id := roll_item(kind)
		if id != "" and (id not in out or tries > 50):
			out.append(id)
	return out

func calc_stats(ids: Array) -> Dictionary:
	var stats := BASE_STATS.duplicate()
	var boost := 0.0
	for id in ids:
		boost += ITEMS[id].effects.get("drink_boost", 0.0)
	for id in ids:
		var item: Dictionary = ITEMS[id]
		var scale := (1.0 + boost) if item.kind == "drink" else 1.0
		for key in item.effects:
			if key == "drink_boost":
				continue
			var value = item.effects[key]
			if key in ["damage_mult", "chips_mult", "thorns"]:
				value *= scale
			stats[key] += value
	return stats
=======

extends Node

signal power_ups_changed

# ========================
# IMPORT UPGRADE SYSTEMS
# ========================

const ModifierCatalog = preload(
	"res://autoload/modifiers.gd"
)

const PowerUpCatalog = preload(
	"res://autoload/power_ups.gd"
)

# ========================
# QUALITY COMPATIBILITY
# ========================
# keeps the existing qualites ID's so other parts dont need to be rewrite

const QUALITY_WEIGHT := {
	1: 70,
	2: 0,
	3: 25,
	4: 5,
}

const QUALITY_NAME := {
	1: "Common",
	2: "Uncommon",
	3: "Rare",
	4: "Legendary",
}

const QUALITY_COLOR := {
	1: Color("c0cbdc"),
	2: Color("63c74d"),
	3: Color("0099db"),
	4: Color("fee761"),
}

const PRICE_BY_QUALITY := {
	1: 5,
	2: 10,
	3: 25,
	4: 60,
}

const RARITY_TO_QUALITY := {
	1: 1,
	2: 3,
	3: 4,
}

const BASE_STATS = ModifierCatalog.BASE_STATS

# Legacy IDs used by the original UpgradeDB.
const ITEM_ALIASES := {
	"virgin_mojito": "virgin_voyage_mojito",
}

# ========================
# CENTRAL ITEM REGISTRY
# ========================

var ITEMS: Dictionary = {}

# holds a temp player power up state
var power_ups := PowerUpCatalog.new()


# ========================
# INITIALIZATION
# ========================

func _init() -> void:
	register_items()


func _ready() -> void:
	power_ups.changed.connect(
		_on_power_ups_changed
	)


func _on_power_ups_changed() -> void:
	power_ups_changed.emit()


# ========================
# REGISTER ALL ITEMS
# ========================

func register_items() -> void:
	ITEMS.clear()

	register_modifiers()
	register_power_ups()
	register_aliases()


# ========================
# REGISTER MODIFIERS
# ========================

func register_modifiers() -> void:
	for id in ModifierCatalog.DRINKS:
		var item: Dictionary = (
			ModifierCatalog.DRINKS[id].duplicate(true)
		)

		item["kind"] = "drink"

		item["quality"] = RARITY_TO_QUALITY.get(
			item.rarity,
			1
		)

		item["effects"] = item.effect

		item["price"] = ModifierCatalog.price_of(id)

		item["enabled"] = item.get(
			"enabled",
			true
		)

		ITEMS[id] = item


# ========================
# REGISTER POWER UPS
# ========================

func register_power_ups() -> void:
	for id in PowerUpCatalog.DEFS:
		var item: Dictionary = (
			PowerUpCatalog.DEFS[id].duplicate(true)
		)

		item["quality"] = RARITY_TO_QUALITY.get(
			item.rarity,
			1
		)

		item["kind"] = item.category

		# onvert to the existing UpgradeDB naming convention
		if item.category == "damage_mult":
			item["kind"] = "active"

		item["effects"] = item.effect

		item["price"] = PRICE_BY_QUALITY.get(
			item.quality,
			0
		)

		item["enabled"] = item.get(
			"enabled",
			true
		)

		ITEMS[id] = item


# ========================
# LEGACY ITEM COMPATIBILITY
# ========================

func register_aliases() -> void:
	for alias in ITEM_ALIASES:
		var original: String = ITEM_ALIASES[alias]

		if ITEMS.has(original):
			ITEMS[alias] = ITEMS[original]


func resolve_id(id: String) -> String:
	return ITEM_ALIASES.get(id, id)


# ========================
# ITEM LOOKUP
# ========================

func has_item(id: String) -> bool:
	return ITEMS.has(resolve_id(id))


func get_item(id: String) -> Dictionary:
	id = resolve_id(id)

	if not ITEMS.has(id):
		return {}

	return ITEMS[id].duplicate(true)


func get_kind(id: String) -> String:
	if not has_item(id):
		return ""

	return ITEMS[resolve_id(id)].kind


func get_effects(id: String) -> Dictionary:
	if not has_item(id):
		return {}

	return ITEMS[resolve_id(id)].effects.duplicate(true)


func price_of(id: String) -> int:
	id = resolve_id(id)

	if not ITEMS.has(id):
		return 0

	var item: Dictionary = ITEMS[id]

	return item.get(
		"price",
		PRICE_BY_QUALITY.get(item.quality, 0)
	)


# ========================
# ITEM FILTERING
# ========================

func ids_of(
	kind: String,
	quality: int = 0
) -> Array:

	var result: Array = []

	for id in ITEMS:

		# do not include duplicate legacy ID's
		if ITEM_ALIASES.has(id):
			continue

		var item: Dictionary = ITEMS[id]

		if not item.get("enabled", true):
			continue

		var kind_ok: bool = item.kind == kind

		# preserve existing upgrade filtering
		if kind == "upgrade":
			kind_ok = item.kind in [
				"passive",
				"active",
			]

		if not kind_ok:
			continue

		if quality != 0 and item.quality != quality:
			continue

		result.append(id)

	return result


# ========================
# RANDOM ITEM SELECTION
# ========================

func roll_item(kind: String) -> String:
	var available: Array[int] = []
	var total_weight := 0

	for quality in QUALITY_WEIGHT:
		if QUALITY_WEIGHT[quality] <= 0:
			continue

		if not ids_of(kind, quality).is_empty():
			available.append(quality)

			total_weight += QUALITY_WEIGHT[quality]

	if available.is_empty():
		return ""

	var roll := randi_range(1, total_weight)

	for quality in available:
		roll -= QUALITY_WEIGHT[quality]

		if roll <= 0:
			return ids_of(
				kind,
				quality
			).pick_random()

	return ""


func roll_item_of_quality(
	kind: String,
	quality: int
) -> String:

	# fall back to a lower quality if needed
	for q in range(quality, 0, -1):
		var pool := ids_of(kind, q)

		if not pool.is_empty():
			return pool.pick_random()

	return ""


func roll_items(
	kind: String,
	count: int
) -> Array[String]:

	var result: Array[String] = []
	var tries := 0

	while result.size() < count and tries < 100:
		tries += 1

		var id := roll_item(kind)

		if id == "":
			break

		# prefer unique choices, but allow duplicates
		# when the available pool is too small
		if id not in result or tries > 50:
			result.append(id)

	return result


# ========================
# CENTRAL STAT CALCULATION
# ========================

func calc_stats(ids: Array) -> Dictionary:
	var drinks: Array[String] = []
	var passive_items: Array[String] = []
	var dealer_items: Array[String] = []

	# separate the supplied inventory by type
	for raw_id in ids:
		var id := resolve_id(str(raw_id))

		if not ITEMS.has(id):
			continue

		match ITEMS[id].kind:

			"drink":
				drinks.append(id)

			"passive":
				passive_items.append(id)

			"dealer":
				dealer_items.append(id)

	# calculates the drinks effects without rounding
	var stats := ModifierCatalog.calc_stats(
		drinks,
		false
	)

	# add permanent player power-up effects
	PowerUpCatalog.apply_passive_effects(
		stats,
		passive_items,
		"passive"
	)

	# add dealer effects when dealer effects are supplied
	PowerUpCatalog.apply_passive_effects(
		stats,
		dealer_items,
		"dealer"
	)

	# apply any additional stats
	stats = apply_additional_effects(
		stats,
		ids
	)

	# round integer stats only after stacking
	ModifierCatalog.finalize_stats(stats)

	return stats


# ========================
# FUTURE SYSTEM INTEGRATION
# ========================
# this doesnt change anything rn, drunk effects can be added later

func apply_additional_effects(
	stats: Dictionary,
	_ids: Array
) -> Dictionary:

	return stats


# ========================
# DRUNK POINT DATA
# ========================
# this preserves data without implementing
# intoxication bonuses or penalties

func get_drunk_points(ids: Array) -> int:
	var drinks: Array[String] = []

	for raw_id in ids:
		var id := resolve_id(str(raw_id))

		if get_kind(id) == "drink":
			drinks.append(id)

	return ModifierCatalog.get_drunk_points(drinks)


# ========================
# ACTIVE POWER UP MANAGEMENT
# ========================

func add_power_up(id: String) -> bool:
	id = resolve_id(id)

	if get_kind(id) != "active":
		return false

	return power_ups.add(id)


func can_activate_power_up(id: String) -> bool:
	return power_ups.can_use(resolve_id(id))


func activate_power_up(id: String) -> bool:
	return power_ups.use(resolve_id(id))


func get_held_power_ups() -> Array[String]:
	return power_ups.get_held()


func get_active_power_ups() -> Array[Dictionary]:
	return power_ups.get_active()


func count_held_power_ups(id: String) -> int:
	return power_ups.count_held(resolve_id(id))


# ========================
# POWER UP DAMAGE
# ========================

# preview the multiplier without consuming charges
func get_win_multiplier() -> float:
	return power_ups.get_win_multiplier()


# onsume charges after a winning hand
func consume_win_multiplier() -> float:
	return power_ups.consume_win_multiplier()


# ========================
# BATTLE LIFECYCLE
# ========================

func on_table_start() -> void:
	power_ups.on_table_start()


func on_table_end() -> void:
	power_ups.on_table_end()


# ========================
# RUN LIFECYCLE
# ========================

func reset_power_ups() -> void:
	power_ups.reset()
>>>>>>> Stashed changes
