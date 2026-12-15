extends CharacterBody2D


const SPEED = 4000.0

var playerSpeed = SPEED
var hurtTime = 0

func _physics_process(delta: float) -> void:
	if Global.mousePlayerActive == true:
		show()
		collision_layer=3
		Input.mouse_mode = Input.MOUSE_MODE_HIDDEN
		var mousePos = get_global_mouse_position()
		
		if mousePos:
			if Global.mousePlayerHurt == false:
				position.x = move_toward(position.x, mousePos.x, SPEED * delta * abs( cos(get_angle_to(mousePos)) ) )
				position.y = move_toward(position.y, mousePos.y, SPEED * delta * abs( sin(get_angle_to(mousePos)) ) )
			
			#stuff so mouse player doesnt go past borders
			#top and bottom walls

			if position.y > $"../Borders/bottomWall/bottomLimit".global_position.y:
				position.y = $"../Borders/bottomWall"/bottomLimit.global_position.y
			elif position.y < $"../Borders/topWall/topLimit".global_position.y:
				position.y = $"../Borders/topWall/topLimit".global_position.y
			
			#left and right walls
			
			if position.x < 79:
				position.x = 80
			elif position.x > 711:
				position.x = 710
			#if position.y > 321.5:
			if position.y > (2.48 * position.x) + 113:
				position.y = (2.48 * position.x) + 113
			elif position.y > (-2.48 * position.x) + 2108:
				position.y = (-2.48 * position.x) + 2108
			#else: # above middle point of map
			if position.y < (-2.48 * position.x) + 500:
				position.y = (-2.48 * position.x) + 500
			elif position.y < (2.48 * position.x) - 1408:
				position.y = (2.48 * position.x) - 1408
				
		if Global.mousePlayerHurt:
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
