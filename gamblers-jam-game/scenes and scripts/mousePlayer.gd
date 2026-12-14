extends CharacterBody2D


const SPEED = 4000.0

var playerSpeed = SPEED
var hurtTime = 0

func _physics_process(delta: float) -> void:
	if Global.mousePlayerActive == true:
		show()
		collision_layer=4
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		var mousePos = get_global_mouse_position()
		
		if mousePos:
			if Global.mousePlayerHurt == false:
				velocity = ((mousePos - position) / delta).limit_length(SPEED)
				
		if Global.mousePlayerHurt:
			if hurtTime == 0:
				velocity = Vector2(0,0)
			if hurtTime < 0.1:
				velocity.y += 700 * (.1 - hurtTime)
			if hurtTime > 0.1:
				Global.mousePlayerHurt = false
				hurtTime= 0
				
			else:
				hurtTime += delta
			#print(hurtTime)
				
		move_and_slide()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		hide()
		collision_layer=16
