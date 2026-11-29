extends StaticBody2D

signal shop_requested

func _ready() -> void:
	add_to_group("shop")
	$Interactable.interact_name = "Open Shop"
	$Interactable.interacted.connect(func(): shop_requested.emit())
	
