extends StaticBody2D
#slot machine shop on the casino floor, main.gd opens the shop when you interact
signal shop_requested

func _ready() -> void:
	add_to_group("shop")
	$Interactable.interact_name = "Open Shop"
	$Interactable.interacted.connect(func(): shop_requested.emit())
	
