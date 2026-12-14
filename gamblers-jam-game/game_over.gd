extends Control


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(_delta: float) -> void:
	if visible == true:
		Engine.time_scale = 0
		Global.mousePlayerActive = false
		$"../musicPlayer".stop()
		$"../attackSoundPlayer".stop()


func _on_back_to_title_pressed() -> void:
	Global.forceAttack = ""
	Engine.time_scale = 1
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
