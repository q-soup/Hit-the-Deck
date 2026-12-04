extends Node
#every power-up, dealer item and drink, plus rarity, prices and the stat math
const QUALITY_WEIGHT := {1: 60, 2: 25, 3: 10, 4: 5}
const QUALITY_NAME := {1: "Common", 2: "Uncommon", 3: "Rare", 4: "Legendary"}
const QUALITY_COLOR := {1: Color("c0cbdc"), 2: Color("63c74d"), 3: Color("0099db"), 4: Color("fee761")} #fortnite solved this for us lmao
const PRICE_BY_QUALITY := {1: 5, 2: 10, 3: 20, 4: 40}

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
		"sunrise_mimosa": {
			"name": "Sunrise Mimosa",
			"kind": "drink",
			"rarity": 1,
			"drunk_points": 3,
			"icon": "res://art/drinks/mimosa.png",
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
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
			"effects": {
				"damage_flat": 2,
				"max_hp": 10,
				"armor": 1,
				"drink_slots": 1,
			}, 
			"desc": "Gain +2 damage, +10 maximum HP, and +1 drink slot",
		},
}
#price from rarity unless the item sets its own
func price_of(id: String) -> int:
	return ITEMS[id].get("price", PRICE_BY_QUALITY[ITEMS[id].quality])

#every item of a kind/rarity, "upgrade" means passives + actives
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
	var stats := BASE_STATS.duplicate(true)
	var boost := 0.0
	for id in ids:
		if not ITEMS.has(id):
			continue
		boost += ITEMS[id].get("effects", {}).get("drink_boost", 0.0)
	for id in ids:
		if not ITEMS.has(id):
			continue
		var item: Dictionary = ITEMS[id]
		var scale := (1.0 + boost) if item.kind == "drink" else 1.0
		for key in item.effects:
			if key == "drink_boost":
				continue
			var value = item.effects[key]
			if typeof(value) == TYPE_BOOL:
				stats[key] = stats.get(key, false) or value
			else:
				var mult := 1.0 if key == "drink_slots" else scale
				stats[key] = stats.get(key, 0) + value * mult
	return stats
