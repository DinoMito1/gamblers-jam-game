extends Control

@onready var vol_text : TextEdit = $"Volume Text"

func _ready() -> void:
	$"Volume Bar".value = Global.globalVolume
	var vol_slider = (Global.globalVolume + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")

func _on_volume_bar_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	Global.globalVolume = value
	AudioServer.set_bus_volume_db(bus, linear_to_db(Global.globalVolume))
	var vol_slider = (Global.globalVolume + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"

func _on_button_pressed() -> void:
	get_tree().quit()
