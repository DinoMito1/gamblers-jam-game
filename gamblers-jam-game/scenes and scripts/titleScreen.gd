extends Control

# toggles title menu
func _on_start_pressed() -> void:
	Global.mousePlayerActive = false
	Global.keyboardPlayerActive = true
	Global.titleScreenActive = false
	get_tree().change_scene_to_file("res://scenes and scripts/mainGame.tscn")


func _on_options_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/option_screen.tscn")
