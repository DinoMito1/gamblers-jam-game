extends Sprite2D

var attackTimer : float = 3 # seconds until first attack
var airborn = false
var lastAttack = ""
var flapTimer : float = 0
var flapSide = 1
var tailTimer : float = 0
var tailSide = 1
var tailTween

#node scene tree once
func _ready() -> void:
	Global.phaseTimer = 0
	Global.bossPhase = 0
	
	$"../musicPlayer".play()
	
	#Global.forceAttack = "attack6_3" #REMOVE THIS IS FOR DEBUG AND TESTING
	Global.bossPhase = 0
	Global.heals = 5
	
	position.y = - 500
	$AnimationPlayer.play("return")


#every frame
func _process(delta: float) -> void:
	Global.phaseTimer -= delta
	attackTimer -= delta
	$"../put crank here/put crank here".text = str(Global.bossPhase)
	
	if Global.playerHealth <= 0:
		$"../gameOverScreen".show()

	if Input.is_action_just_pressed("heal") and Engine.time_scale > 0 and Global.heals > 0 and Global.playerHealth > 0 and Global.playerHealth < 20:
		Global.playerHealth = min(Global.playerHealth + 5, 20)
		Global.heals -= 1
	$"../healBox/healCount".text = str(Global.heals)

	if Global.keyboardPlayerHurt==false and Global.mousePlayerHurt==false:
		if $Area2D.overlaps_body($"../Player"): 
			Global.playerHealth -= 0.5
			Global.keyboardPlayerHurt = true
			$"../damageSoundPlayer".play()
		elif $Area2D.overlaps_body($"../MousePlayer"):
			Global.playerHealth -= 0.5
			Global.mousePlayerHurt = true
			$"../damageSoundPlayer".play()
		
	if not $AnimationPlayer.is_playing():
		var target = $"../Player"
		if Global.mousePlayerActive and int(Time.get_ticks_msec() / 4000.0) % 2 == 1:
			target = $"../MousePlayer"
		if target:
			var angle_diff = wrapf((target.global_position - $head.global_position).angle() - PI / 2.0, -PI, PI)
			var goal = clamp(angle_diff, -deg_to_rad(15), deg_to_rad(15))
			var old_head = $head.rotation
			$head.rotation = lerp_angle($head.rotation, goal, delta * 2.0)
			var moved = $head.rotation - old_head
			$wingL.rotation += moved
			$wingL2.rotation += moved
			
	if $"../healthBar/healthBarHealth".scale.x != Global.playerHealth / 10.0: #replace 10 with max player health pls
		get_tree().create_tween().tween_property($"../healthBar/healthBarHealth", "scale:x", Global.playerHealth/20.0,.2)
	if Global.phaseTimer <= 0:
		Global.bossPhase += 1
		if Global.bossPhase == 1:  # i feel like these times might still be too long for each phase but idk we'll see
			Global.phaseTimer = 120 
		elif Global.bossPhase == 11:
			Global.phaseTimer = 60
		else:
			Global.phaseTimer = 40
	
	if Global.bossPhase == 12 and Global.playerHealth > 0:
		$"../winScreen".show()

	if Global.bossPhase == 2:
		Global.forceAttack = "" # should let boss start doing random attacks once phase 2 starts
	if Global.bossPhase == 4 and airborn == false:
		takeoff()
		airborn = true
		
	if Global.bossPhase == 6 and airborn == true:
		$AnimationPlayer.play("return")
		airborn = false
	if Global.bossPhase == 7 and Global.mousePlayerActive == false and Engine.time_scale > 0:	
		Global.mousePlayerActive = true
		 
	
	#BOSS ATTACK STUFF
	if attackTimer <= 0:
		attackTimer = 3.15 - (Global.bossPhase * .15) #attack cooldown shrinks with each phase
		
		if Global.forceAttack != "":
			call(Global.forceAttack)
		
		elif Global.bossPhase == 1:
			Global.forceAttack = "attack1_1" # covers first 10 seconds
			#call("attack1_" + str(randi_range(1,1)) ) # set second number to how many attacks are in a phase
		elif Global.bossPhase == 2:
			randomAttack(["attack2_1", "attack2_2", "attack2_3", "attack2_4"])
		elif Global.bossPhase == 3:
			randomAttack(["attack3_1", "attack3_2", "attack3_3", "attack2_1"])
		elif Global.bossPhase == 4:
			randomAttack(["attack4_1", "attack4_2"])
		elif Global.bossPhase == 5:
			randomAttack(["attack5_1", "attack5_2", "attack5_3"])
		elif Global.bossPhase == 6:
			randomAttack(["attack6_1", "attack6_2", "attack6_3", "attack2_3"])
		elif Global.bossPhase == 7:
			randomAttack(["attack7_1", "attack7_2", "attack7_3", "attack3_3"])
		elif Global.bossPhase == 8:
			randomAttack(["attack8_1", "attack8_2", "attack8_3", "attack2_4", "attack2_3"])
		elif Global.bossPhase == 9:
			randomAttack(["attack9_1", "attack9_2", "attack9_3", "attack3_2", "attack3_3"])
		elif Global.bossPhase == 10:
			randomAttack(["attack10_1", "attack10_2", "attack10_3", "attack2_3", "attack3_3"])
		elif Global.bossPhase == 11:
			randomAttack(["attack11_1", "attack11_2", "attack11_3", "attack3_3"])

	if (Global.bossPhase == 2 or Global.bossPhase == 3 or Global.bossPhase >= 6) and $AnimationPlayer.is_playing() == false and position.distance_to(Vector2(394,135)) > 50:
		$AnimationPlayer.play("return")
	
	flapTimer -= delta
	if flapTimer <= 0:
		var flapTime = .6
		var flapAngle = .08
		if $AnimationPlayer.is_playing() or Global.windPushSpeed > 0:
			flapTime = .15
			flapAngle = .3
		flapTimer = flapTime
		flapSide *= -1
		get_tree().create_tween().tween_property($wingL,"rotation",flapAngle * flapSide, flapTime)
		get_tree().create_tween().tween_property($wingL2,"rotation",-flapAngle * flapSide, flapTime)
	
	tailTimer -= delta
	if $AnimationPlayer.current_animation == "tailStab":
		if tailTween:
			tailTween.kill()
			tailTween = null
		tailTimer = 0.05
	else:
		tailTimer -= delta
		$tail1.rotation = move_toward($tail1.rotation, 0.27 + tailSide * 0.04, delta * 0.12)
		$tail1/tail2.rotation = move_toward($tail1/tail2.rotation, tailSide * 0.04, delta * 0.12)
		$tail1/tail2/tail3.rotation = move_toward($tail1/tail2/tail3.rotation, tailSide * 0.03, delta * 0.12)
		if is_equal_approx($tail1.rotation, 0.27 + tailSide * 0.04) or tailTimer <= 0:
			tailSide *= -1
			tailTimer = 2.0

func randomAttack(choices):
	choices.erase(lastAttack)
	lastAttack = choices.pick_random()
	call(lastAttack)

func warn( pos = Vector2(0,0) ):
	$"../warning".position = pos
	$"../warning".show()
	get_tree().create_tween().tween_property($"../warning","modulate", Color(2, 2, 2, 1), .15)
	await get_tree().create_timer(.3).timeout
	get_tree().create_tween().tween_property($"../warning","modulate", Color(1, 1, 1, 1), .25)
	await get_tree().create_timer(.3).timeout
	$"../warning".hide()
	
	
func spawn_fireball(startPos = $mouthAttackLocation.global_position, moveSpeedx = 0, moveSpeedy = 4, _damage=1):
	var tempAttack = $"../fireball".duplicate()
	tempAttack.position = startPos
	moveSpeedx *= 1 + Global.bossPhase * .03
	moveSpeedy *= 1 + Global.bossPhase * .03
	$"..".add_child(tempAttack)
	while tempAttack.position.y < 700:
		await get_tree().create_timer(.01).timeout
		#print(tempAttack.position)
		tempAttack.position.y += moveSpeedy
		tempAttack.position.x += moveSpeedx
		if Global.keyboardPlayerHurt==false and Global.mousePlayerHurt==false:
			if tempAttack.overlaps_body($"../Player"): 
				Global.playerHealth -= 1
				Global.keyboardPlayerHurt = true
				$"../damageSoundPlayer".play()
				tempAttack.queue_free()
				return
			elif tempAttack.overlaps_body($"../MousePlayer"):
				Global.playerHealth -= 1
				Global.mousePlayerHurt = true
				$"../damageSoundPlayer".play()
				tempAttack.queue_free()
				return
	tempAttack.queue_free()
	return
	
func spawn_steam(startPos = $steamVentLocation1.global_position, moveSpeedx = 5, moveSpeedy = 0, _damage=1, size=1.0):
	var tempAttack = $"../steam".duplicate()
	tempAttack.position = startPos
	tempAttack.scale = Vector2(size,size)
	moveSpeedx *= 1 + Global.bossPhase * .03
	moveSpeedy *= 1 + Global.bossPhase * .03
	$"..".add_child(tempAttack)
	while tempAttack.position.y < 700 and tempAttack.position.x < 1000 and tempAttack.position.x > -100 and tempAttack.position.y > -100:
		await get_tree().create_timer(.01).timeout
		#print(tempAttack.position)
		tempAttack.position.y += moveSpeedy
		tempAttack.position.x += moveSpeedx
		if Global.keyboardPlayerHurt==false and Global.mousePlayerHurt==false:
			if tempAttack.overlaps_body($"../Player"): 
				Global.playerHealth -= 1
				Global.keyboardPlayerHurt = true
				$"../damageSoundPlayer".play()
				tempAttack.queue_free()
				return
			elif tempAttack.overlaps_body($"../MousePlayer"):
				Global.playerHealth -= 1
				Global.mousePlayerHurt = true
				$"../damageSoundPlayer".play()
				tempAttack.queue_free()
				return
	tempAttack.queue_free()
	return

func spawn_acid(startPos = $tail1/tail2/tail3/tailTipLocation.global_position, _damage=1, size=2, _time=2):
	var tempAttack = $"../acid".duplicate()
	tempAttack.position = startPos
	tempAttack.scale = Vector2(.1,.1)
	$"..".add_child(tempAttack)
	while tempAttack.scale.x < size:
		await get_tree().create_timer(.01).timeout
		tempAttack.scale += Vector2(size*.005, size*.0025)
		if Global.keyboardPlayerHurt==false and Global.mousePlayerHurt==false:
			if tempAttack.overlaps_body($"../Player"): 
				Global.playerHealth -= 1
				Global.keyboardPlayerHurt = true
				$"../damageSoundPlayer".play()
				tempAttack.queue_free()
				return
				
			elif tempAttack.overlaps_body($"../MousePlayer"):
				Global.playerHealth -= 1
				Global.mousePlayerHurt = true
				$"../damageSoundPlayer".play()
				tempAttack.queue_free()
				return
	tempAttack.queue_free()
	return

func windPush(windSpeed = 400, time=6):
	create_tween().tween_property(Global, "windPushSpeed", windSpeed, time/4.0)
	$"../attackSoundPlayer".volume_db = 11
	$"../attackSoundPlayer".stream = load("res://audio/sound effects/wind.mp3")
	$"../attackSoundPlayer".play()
	await get_tree().create_timer(time).timeout
	get_tree().create_tween().tween_property(Global, "windPushSpeed", 0, time/4.0)
	$"../attackSoundPlayer".stop()
	$"../attackSoundPlayer".volume_db = 0
	#Global.forceAttack = "attack1_2"
	
func takeoff():
	$AnimationPlayer.play("fly_away_left")
	
func attack1_1():
	attackTimer = 12
	for i in range(250):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-4,4), randf_range(2,5), 1)
	Global.forceAttack = "attack1_2"
	
func attack1_2():
	attackTimer = 4
	windPush(400, 3)
	Global.forceAttack = "attack1_3"
	
func attack1_3(): #
	attackTimer = 7
	windPush(400, 5)
	for i in range(125):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-4,4), randf_range(2,5), 1)
	Global.forceAttack = "attack1_4"

func attack1_4(): #
	attackTimer = 7
	var variation = randi_range(1,4)
	if variation < 3:
		$AnimationPlayer.play("fly_away_left")
		await get_tree().create_timer(3).timeout
		
		position.y = -900
		if variation == 1:
			warn(Vector2(257,70))
			$AnimationPlayer.play("swoop_down")
			position.x = 230
		else:
			warn(Vector2(550,70))
			$AnimationPlayer.play("swoop_down")
			position.x = 570
	elif variation > 2:
		$AnimationPlayer.play("fly_away_left")
		await get_tree().create_timer(3).timeout
		position.y = -900
		if variation == 3:
			warn(Vector2(257,70))
			$AnimationPlayer.play("swoop_down")
			position.x = 230
		else:
			warn(Vector2(550,70))
			$AnimationPlayer.play("swoop_down")
			position.x = 570
	Global.forceAttack = "attack1_5"
	
func attack1_5():
	attackTimer = 15
	for i in range(50):
		await get_tree().create_timer(.1).timeout
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.5).timeout
	for i in range(50):
		await get_tree().create_timer(.1).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
	await get_tree().create_timer(1.3).timeout
	
	Global.forceAttack = "attack1_6"
	
func attack1_6():
	attackTimer = 18
	$AnimationPlayer.play("flybyR") #comes from left
	for i in range(100):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(1).timeout
	$AnimationPlayer.play("flybyL") #comes from right
	for i in range(100):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(1).timeout
	$AnimationPlayer.play("flybyR") #comes from right
	for i in range(100):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(1.2).timeout
	$AnimationPlayer.play("return")
	Global.forceAttack = "attack1_7"

func attack1_7():
	attackTimer = 10
	for i in range(30):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-1,1), randf_range(3,6), 1)
	await get_tree().create_timer(.2).timeout
	for i in range(40):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-3,3), randf_range(2,6), 1)
	await get_tree().create_timer(.2).timeout
	for i in range(60):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-5,5), randf_range(2,5), 1)
	await get_tree().create_timer(.2).timeout
	for i in range(40):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(2,3), 1)
	Global.forceAttack = "attack1_2"

func attack2_1():
	#attackTimer = 12
	for i in range(70):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-4,4), randf_range(2,5), 1)
	#Global.forceAttack = "attack1_2"

func attack2_2(): #
	attackTimer = 7
	windPush(500, 5)
	for i in range(125):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-4,4), randf_range(2,5), 1)
	#Global.forceAttack = "attack1_4"
	
func attack2_3():
	attackTimer = 10
	get_tree().create_tween().tween_property($head,"rotation",0.35, .15)
	for i in range(50):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,1), randf_range(2,5), 1)
	await get_tree().create_timer(1).timeout
	get_tree().create_tween().tween_property($head,"rotation",0, .15)
	for i in range(50):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-3,3), randf_range(3,6), 1)
	await get_tree().create_timer(1).timeout
	get_tree().create_tween().tween_property($head,"rotation",-0.35, .15)
	for i in range(50):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-1,6), randf_range(2,5), 1)
	#Global.forceAttack = "attack1_2"
	
func attack2_4():
	attackTimer = 16.8
	#await get_tree().create_timer(2).timeout
	for i in range(25):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-1.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(1.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.1).timeout
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.5).timeout
	for i in range(50):
		await get_tree().create_timer(.1).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
	await get_tree().create_timer(1.3).timeout
	
func attack3_1():
	attackTimer = 11.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-1.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(1.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout
	
func attack3_2():
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,5)

func attack3_3():
	attackTimer = 11
	get_tree().create_tween().tween_property($head,"rotation",0.35, .15)
	for i in range(50):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6.7,1.1), randf_range(2.2,5.5), 1)
	await get_tree().create_timer(1).timeout
	get_tree().create_tween().tween_property($head,"rotation",0, .15)
	for i in range(50):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-3.3,3.3), randf_range(3.3,6.6), 1)
	await get_tree().create_timer(1).timeout
	get_tree().create_tween().tween_property($head,"rotation",-0.35, .15)
	for i in range(50):
		await get_tree().create_timer(.04).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-1.1,6.6), randf_range(2.2,5.5), 1)

func attack4_1(): #
	attackTimer = 10
	var variation = randi_range(1,3)
	position.y = -900
	if variation == 1:
		warn(Vector2(257,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 230
	elif variation == 2:
		warn(Vector2(550,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 570
	else:
		warn(Vector2(375,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 375

	await get_tree().create_timer(3).timeout
	variation = randi_range(1,3)
	position.y = -900
	if variation == 1:
		warn(Vector2(257,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 230
	elif variation == 2:
		warn(Vector2(550,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 570
	else:
		warn(Vector2(375,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 375
			
	await get_tree().create_timer(3).timeout
	variation = randi_range(1,3)
	position.y = -900
	if variation == 1:
		warn(Vector2(257,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 230
	elif variation == 2:
		warn(Vector2(550,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 570
	else:
		warn(Vector2(375,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 375
			
	await get_tree().create_timer(3).timeout
	variation = randi_range(1,4)
	
func attack4_2():
	attackTimer = 17.5
	$AnimationPlayer.play("flybyR") #comes from left
	for i in range(100):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(1).timeout
	$AnimationPlayer.play("flybyL") #comes from right
	for i in range(100):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(1).timeout
	$AnimationPlayer.play("flybyR") #comes from right
	for i in range(100):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(.5).timeout
	$AnimationPlayer.play("flybyL") #comes from right
	for i in range(100):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)

func attack5_1(): #
	attackTimer = 4
	var variation = randi_range(1,3)
	position.y = -900
	if variation == 1:
		warn(Vector2(257,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 230
	elif variation == 2:
		warn(Vector2(550,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 570
	else:
		warn(Vector2(375,70))
		$AnimationPlayer.play("swoop_down")
		position.x = 375
		
func attack5_2():
	attackTimer = 8
	$AnimationPlayer.play("flybyR") #comes from left
	for i in range(100):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)
	await get_tree().create_timer(1).timeout
	$AnimationPlayer.play("flybyL") #comes from right
	for i in range(100):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-2,2), randf_range(2,5), 1)

func attack5_3():
	#await get_tree().create_timer(2).timeout
	attackTimer = 9
	for i in range(80):
		await get_tree().create_timer(.15).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout

func attack6_1():
	attackTimer = 3
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
	await get_tree().create_timer(.3).timeout
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
		
func attack6_2(): #
	attackTimer = 7
	windPush(550, 6)
	for i in range(150):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(4,10), 1)

func attack6_3():
	attackTimer = 11.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-2.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(2.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout
	
func attack7_1():
	attackTimer = 3
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
	await get_tree().create_timer(.3).timeout
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
		
func attack7_2(): #
	attackTimer = 7
	windPush(550, 6)
	for i in range(150):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(4,10), 1)

func attack7_3():
	attackTimer = 11.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-2.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(2.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout
	
func attack8_1():
	attackTimer = 3
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
	await get_tree().create_timer(.3).timeout
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
		
func attack8_2(): #
	attackTimer = 7
	windPush(550, 6)
	for i in range(150):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(4,10), 1)

func attack8_3():
	attackTimer = 11.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-2.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(2.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout

func attack9_1():
	attackTimer = 3
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
	await get_tree().create_timer(.3).timeout
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
		
func attack9_2(): #
	attackTimer = 7
	windPush(550, 6)
	for i in range(150):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(4,10), 1)

func attack9_3():
	attackTimer = 11.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-2.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(2.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout
	
func attack10_1():
	attackTimer = 3
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
	await get_tree().create_timer(.3).timeout
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
		
func attack10_2(): #
	attackTimer = 7
	windPush(550, 6)
	for i in range(150):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(4,10), 1)

func attack10_3():
	attackTimer = 11.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-2.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(2.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout
	
func attack11_1():
	attackTimer = 1.5
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
	await get_tree().create_timer(.3).timeout
	$AnimationPlayer.play("tailStab")
	await get_tree().create_timer(.35).timeout
	for i in range(16):
		await get_tree().create_timer(.024).timeout
		spawn_acid($tail1/tail2/tail3/tailTipLocation.global_position,1,6)
		
func attack11_2(): #
	attackTimer = 5.5
	windPush(550, 6)
	for i in range(150):
		await get_tree().create_timer(.03).timeout
		spawn_fireball($head/mouthAttackLocation.global_position, randf_range(-6,6), randf_range(4,10), 1)

func attack11_3():
	attackTimer = 7.3
	#await get_tree().create_timer(2).timeout
	for i in range(40):
		await get_tree().create_timer(.025).timeout
		#if randi_range(0,1) == 0:
		spawn_steam($head/steamVentLocation1.global_position, randf_range(-2.5,.5), -4, 1, .6)
		#else:
		spawn_steam($head/steamVentLocation2.global_position, randf_range(2.5,-.5), -4, 1, .6)
	await get_tree().create_timer(1).timeout
	
	for i in range(50):
		await get_tree().create_timer(.2).timeout
		spawn_steam(Vector2(750, randi_range(25,625)), randi_range(-2,-3), 0, 1)
		spawn_steam(Vector2(0, randi_range(25,625)), randi_range(2,3), 0, 1)
	await get_tree().create_timer(.7).timeout
