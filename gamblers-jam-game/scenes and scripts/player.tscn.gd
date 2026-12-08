extends CharacterBody2D


const SPEED = 500.0

var playerSpeed = SPEED

func _physics_process(delta: float) -> void:
	if Global.keyboardPlayerActive == true:

		var directionx := Input.get_axis("move_left", "move_right")
		var directiony := Input.get_axis("move_up", "move_down")
	
		if Input.is_action_pressed("shift"):
			playerSpeed = SPEED * 0.4
		else:
			playerSpeed = SPEED
		
		
		if directionx and directiony:
			velocity.x = directionx * playerSpeed * .707
			velocity.y = directiony * playerSpeed * .707
		
		elif directionx:
			velocity.x = directionx * playerSpeed
			#velocity.x = move_toward(velocity.x, 0, playerSpeed)
			velocity.y = 0
		
		elif directiony:
			velocity.y = directiony * playerSpeed
			#velocity.y = move_toward(velocity.y, 0, playerSpeed)
			velocity.x = 0
		else:
			velocity.x = 0
			velocity.y = 0
		
		move_and_slide()
	else:
		pass
		
