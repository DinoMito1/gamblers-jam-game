extends Control

@onready var pause_menu = self
@onready var vol_text : TextEdit = $"Open Screen/Volume Text"
var paused = false

func _ready() -> void:
	$"Open Screen/Volume Bar".value = Global.globalVolume
	vol_text.text = str(roundi(Global.globalVolume*100)) + "%"

func _process(_delta):
	if Input.is_action_just_pressed("pause"):
		pauseMenu()
		
func pauseMenu():
	if Global.titleScreenActive == false and $"../gameOverScreen".visible == false and $"../winScreen".visible == false:
		if paused:
			Global.mousePlayerActive = Global.bossPhase >= 7
			pause_menu.hide()
			Engine.time_scale = 1
			$"../musicPlayer".stream_paused = false
			$"../attackSoundPlayer".stream_paused = false
		else:
			Global.mousePlayerActive = false
			pause_menu.show()
			Engine.time_scale = 0
			$"../musicPlayer".stream_paused = true
			$"../attackSoundPlayer".stream_paused = true
	
		paused = !paused

func _on_volume_bar_value_changed(value: float) -> void:
	var bus := AudioServer.get_bus_index("Master")
	Global.globalVolume = value
	AudioServer.set_bus_volume_db(bus, linear_to_db(Global.globalVolume))
	vol_text.text = str(roundi(Global.globalVolume*100)) + "%"
	

func _on_back_to_title_pressed() -> void:
	Engine.time_scale = 1
	Global.forceAttack = ""
	Global.titleScreenActive = true
	Global.phaseTimer = 0
	Global.bossPhase = 0
	Global.windPushSpeed = 0
	Global.playerHealth = 20
	Global.mousePlayerHurt = false
	Global.keyboardPlayerHurt = false
	Global.mousePlayerActive = false
	Global.keyboardPlayerActive = false
	get_tree().change_scene_to_file("res://scenes and scripts/titleScreen.tscn")
