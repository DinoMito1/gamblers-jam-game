extends Control

# toggles title menu
func _on_start_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/mainGame.tscn")
	Global.mousePlayerActive = true
	Global.keyboardPlayerActive = true
	pass # Replace with function body.

func _on_options_pressed() -> void:
	pass # Replace with function body.
