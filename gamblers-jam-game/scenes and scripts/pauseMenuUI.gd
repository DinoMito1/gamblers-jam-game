extends Control

@onready var pause_menu = self
@onready var vol_text : TextEdit = $"Open Screen/Volume Text"
var paused = false

func _ready() -> void:
	$"Open Screen/Volume Bar".value = Global.globalVolume
	var vol_slider = (Global.globalVolume + 80) / 80 * 100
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
	Global.globalVolume = value
	AudioServer.set_bus_volume_db(bus, linear_to_db(Global.globalVolume))
	var vol_slider = (Global.globalVolume + 80) / 80 * 100
	vol_text.text = str(roundi(vol_slider)) + "%"
	

func _on_back_to_title_pressed() -> void:
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")
