extends CharacterBody2D


const SPEED = 450.0
const DASH_SPEED = 900.0
const DASH_TIME = 0.2
const DASH_COOLDOWN = 1.5

var playerSpeed = SPEED
var hurtTime = 0
var dashTime = 0.0
var dashCooldown = 0.0

func _physics_process(delta: float) -> void:
	if Global.keyboardPlayerActive == true:

		var directionx := Input.get_axis("move_left", "move_right")
		var directiony := Input.get_axis("move_up", "move_down")
		
		if Global.keyboardPlayerHurt == false:
			if Input.is_action_pressed("shift"):
				playerSpeed = SPEED * 0.35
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
		
		if Global.keyboardPlayerHurt:
			if hurtTime < 0.1:
				velocity.y = (7000 * (.1-hurtTime) )
				
			if hurtTime > 0.15:
				Global.keyboardPlayerHurt = false
				hurtTime= 0
			else:
				hurtTime += delta
		
		velocity.y += Global.windPushSpeed
		
		dashTime -= delta
		dashCooldown -= delta
		var direction = Vector2(directionx, directiony).normalized()
		if Input.is_action_just_pressed("dash") and dashCooldown <= 0 and direction and Global.keyboardPlayerHurt == false:
			dashTime = DASH_TIME
			dashCooldown = DASH_COOLDOWN
		
		$"../dashBar".scale.x = 1 - max(dashCooldown, 0) / DASH_COOLDOWN
		
		if dashTime > 0:
			velocity = direction * DASH_SPEED
			collision_layer = 16
			modulate.a = 0.4
		else:
			collision_layer = 2
			modulate.a = 1
		
		move_and_slide()
	else:
		pass
		
