extends CanvasLayer
#credits screen, opens from the title screen

#close button goes back to the title screen
func _on_close_button_pressed() -> void:
	queue_free()
