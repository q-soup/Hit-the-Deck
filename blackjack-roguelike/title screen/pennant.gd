@tool
extends TextureRect
#i didnt want to set these manually idk
@export var suit: Texture2D: #pick spade/club/etc per pennant in the inspector
	set(value):
		suit = value
		if is_node_ready():
			$Suit.texture = value

func _ready() -> void:
	$Suit.texture = suit
