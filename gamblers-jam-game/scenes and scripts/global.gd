extends Node2D

@onready var bossPhase : int = 0
@onready var mousePlayerActive : bool = false
@onready var keyboardPlayerActive : bool = false
@onready var titleScreenActive : bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if mousePlayerActive:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		
	
