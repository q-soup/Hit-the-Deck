extends CanvasLayer
#win screen, plays the win music and sends you back to the title
@export_file("*.tscn") var main_menu_scene: String = "res://title screen/title_screen.tscn"

#swap to the win music
func _ready() -> void:
	Music.play("win")

#resets the run and goes back to the title screen
func _on_try_again_pressed() -> void:
	RunState.reset_run()
	if main_menu_scene != "":
		get_tree().change_scene_to_file(main_menu_scene)
	else:
		print("Main Menu scene not assigned yet")
