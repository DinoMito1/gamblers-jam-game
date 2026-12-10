extends CharacterBody2D


const SPEED = 5000.0

var playerSpeed = SPEED

func _physics_process(delta: float) -> void:
	if Global.mousePlayerActive == true:
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		var mousePos = get_global_mouse_position()
		
		if mousePos:
			position.x = move_toward(position.x, mousePos.x, SPEED * delta * abs( cos(get_angle_to(mousePos)) ) )
			position.y = move_toward(position.y, mousePos.y, SPEED * delta * abs( sin(get_angle_to(mousePos)) ) )
			
			if position.y > $"../Borders/bottomWall/bottomLimit".global_position.y:
				position.y = $"../Borders/bottomWall"/bottomLimit.global_position.y
			elif position.y < $"../Borders/topWall/topLimit".global_position.y:
				position.y = $"../Borders/topWall/topLimit".global_position.y
			if position.x > $"../Borders/rightWall/rightLimit".global_position.x:
				position.x = $"../Borders/rightWall/rightLimit".global_position.x
			elif position.x < $"../Borders/leftWall/leftLimit".global_position.x:
				position.x = $"../Borders/leftWall/leftLimit".global_position.x
				
		move_and_slide()
	else:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		pass
