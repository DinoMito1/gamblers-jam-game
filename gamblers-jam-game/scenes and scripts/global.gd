extends Node2D

@onready var bossPhase : int = 0
@onready var mousePlayerActive : bool = false
@onready var keyboardPlayerActive : bool = false
@onready var titleScreenActive : bool = true
@onready var pause_menu = $"PauseMenu"
var paused = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:	
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if Input.is_action_just_pressed("pause"):
		pauseMenu()
	if mousePlayerActive:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	

func pauseMenu():
	if titleScreenActive == false:
		if paused:
			pause_menu.hide()
			Engine.time_scale = 1
			mousePlayerActive = false
			keyboardPlayerActive = false
		else:
			pause_menu.show()
			Engine.time_scale = 0
			mousePlayerActive = true
			keyboardPlayerActive = true
		
		paused = !paused
