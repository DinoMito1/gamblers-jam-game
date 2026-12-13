extends Node2D

@onready var bossPhase : int = 0
@onready var phaseTimer : float = 0
@onready var mousePlayerActive : bool = false
@onready var playerHealth : float = 10
@onready var keyboardPlayerActive : bool = false
@onready var titleScreenActive : bool = true
@onready var globalVolume : float = 0.3 # volume is from 0 - 1
@onready var forceAttack : String = ""
@onready var windPushSpeed : int = 0

@onready var keyboardPlayerHurt : bool = false # theres probably a better way to do this but idk
@onready var mousePlayerHurt : bool = false # i use these for knockback after taking damage

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(globalVolume))

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if mousePlayerActive:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
	
		
	
