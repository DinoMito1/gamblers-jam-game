extends Control

@onready var vol_text : TextEdit = $"Volume Text"

func _ready() -> void:
	var bus := AudioServer.get_bus_index("Master")
	var vol_slider := db_to_linear(AudioServer.get_bus_volume_db(bus))
	$"Volume Bar".value = vol_slider 
	vol_text.text = str(roundi(vol_slider)) + "%"
	
func _on_back_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")
	pass # Replace with function body.


func _on_volume_bar_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	vol_text.text = str(roundi(value)) + "%"
	
