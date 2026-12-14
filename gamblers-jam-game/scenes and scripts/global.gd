extends Node2D

@onready var bossPhase : int = 0
@onready var phaseTimer : float = 0
@onready var mousePlayerActive : bool = false
@onready var playerHealth : float = 20
@onready var heals : int = 5
@onready var keyboardPlayerActive : bool = false
@onready var titleScreenActive : bool = true
@onready var globalVolume : float = 0.6 # volume is from 0 - 1
@onready var forceAttack : String = ""
@onready var windPushSpeed : int = 0

@onready var keyboardPlayerHurt : bool = false # theres probably a better way to do this but idk
@onready var mousePlayerHurt : bool = false # i use these for knockback after taking damage

#node scene tree once
func _ready() -> void:
	var bus := AudioServer.get_bus_index("Master")
	AudioServer.set_bus_volume_db(bus, linear_to_db(globalVolume))

#every frame
func _process(_delta: float) -> void:
	if mousePlayerActive:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	
		
	
