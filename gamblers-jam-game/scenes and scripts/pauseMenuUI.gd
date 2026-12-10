extends Control

@onready var pause_menu = self
@onready var vol_text : TextEdit = $"Open Screen/Volume Text"
var paused = false

func _ready() -> void:
	var bus := AudioServer.get_bus_index("Master")
	var slider_val := db_to_linear(AudioServer.get_bus_volume_db(bus))
	$"Open Screen/Volume Bar".value = slider_val
	var vol_slider = (slider_val + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"

func _process(delta):
	if Input.is_action_just_pressed("pause"):
		pauseMenu()
		
func pauseMenu():
	if Global.titleScreenActive == false:
		if paused:
			Global.mousePlayerActive = true
			pause_menu.hide()
			Engine.time_scale = 1
		else:
			Global.mousePlayerActive = false
			pause_menu.show()
			Engine.time_scale = 0
	
		paused = !paused

func _on_volume_bar_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(value))
	var vol_slider = (value + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"
	

func _on_back_to_title_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")
