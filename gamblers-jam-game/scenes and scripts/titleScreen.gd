extends Control

# toggles title menu
func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/mainGame.tscn")
	Global.mousePlayerActive = true
	Global.keyboardPlayerActive = true
	Global.titleScreenActive = false
	pass # Replace with function body.

func _on_options_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/option_screen.tscn")
	pass # Replace with function body.
