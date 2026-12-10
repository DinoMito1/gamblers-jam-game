extends Control

@onready var vol_text : TextEdit = $"Volume Text"

func _ready() -> void:
	var bus := AudioServer.get_bus_index("Master")
	var slider_val := db_to_linear(AudioServer.get_bus_volume_db(bus))
	$"Volume Bar".value = slider_val
	var vol_slider = (slider_val + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")


func _on_volume_bar_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	var vol_slider = (value + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"
