extends Control

@onready var vol_text : TextEdit = $"Volume Text"

func _ready() -> void:
	print(Global.globalVolume)
	$"Volume Bar".value = Global.globalVolume
	vol_text.text = str(roundi(Global.globalVolume*100)) + "%"
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")

func _on_volume_bar_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	Global.globalVolume = value
	AudioServer.set_bus_volume_db(bus, linear_to_db(Global.globalVolume))
	vol_text.text = str(roundi(Global.globalVolume*100)) + "%"

func _on_button_pressed() -> void:
	get_tree().quit()
