extends CanvasLayer
#game over screen, plays the lose music and sends you back to the title
@export_file("*.tscn") var main_menu_scene: String = "res://title screen/title_screen.tscn"

#swap to the lose music
func _ready() -> void:
	Music.play("lose")

#resets the run and goes back to the title screen
func _on_try_again_pressed() -> void:
	RunState.reset_run()
	if main_menu_scene != "":
		get_tree().change_scene_to_file(main_menu_scene)
	else:
		print("Main Menu scene not assigned yet")
