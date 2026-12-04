extends CharacterBody2D
#regular enemy on the floor, weaker than a boss with no dealer items
@onready var animated_sprite = $AnimatedSprite2D
var defeated := false
@export var max_hp := 20 #set per enemy in the inspector
@export var damage := 5
@export var portrait: Texture2D
@export var reward := 25 #chips for beating it, set per enemy in the inspector
signal battle_requested(fodder_enemy)


func _ready():
	add_to_group("fodder_enemy")
	$Interactable.interact_name = "Fight Enemy"
	$Interactable.interacted.connect(interact)
	
		
func interact() -> void:
	if defeated:
		start_dialogue(["Nice game. Go on, you earned it."])
	else:
		battle_requested.emit(self)

func on_defeated() -> void:
	defeated = true
	start_dialogue(["You beat me...", "Take this."])

func on_lost() -> void:
	start_dialogue(["Better luck next time."])

func start_dialogue(lines: Array) -> void:
	print(lines)

	
