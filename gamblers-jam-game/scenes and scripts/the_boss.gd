extends Sprite2D

var attackTimer : float = 3 # seconds until first attack

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.phaseTimer = 0
	Global.bossPhase = 0
	
	$"../musicPlayer".play()
	
	
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$tempPhaseLabel.text = "hi! im on phase " + str(Global.bossPhase) + '!'
	$"../put crank here/put crank here".text = str(Global.bossPhase)
	Global.phaseTimer -= delta
	attackTimer -= delta
	
	if Global.keyboardPlayerHurt==false:
		if $Area2D.overlaps_body($"../Player") or $Area2D.overlaps_body($"../MousePlayer"): 
			Global.playerHealth -= 0.5
			Global.keyboardPlayerHurt = true
			$"../damageSoundPlayer".play()
		
	
	if $"../healthBar/healthBarHealth".scale.x != Global.playerHealth / 10.0: #replace 10 with max player health pls
		get_tree().create_tween().tween_property($"../healthBar/healthBarHealth", "scale:x", Global.playerHealth/10.0,.2)
	if Global.phaseTimer <= 0:
		Global.bossPhase += 1
		if Global.bossPhase == 1:  # i feel like these times might still be too long for each phase but idk we'll see
			Global.phaseTimer = 120 
		elif Global.bossPhase == 11:
			Global.phaseTimer = 60
		else:
			Global.phaseTimer = 40

	#BOSS ATTACK STUFF
	if attackTimer <= 0:
		attackTimer = 3.15 - (Global.bossPhase * .15) #attack cooldown shrinks with each phase
		
		if Global.forceAttack != "":
			call(Global.forceAttack)
		
		elif Global.bossPhase == 1:
			Global.forceAttack = "attack1_1" # covers first 10 seconds
			#call("attack1_" + str(randi_range(1,1)) ) # set second number to how many attacks are in a phase


func spawn_fireball(startPos = $mouthAttackLocation.global_position, moveSpeedx = 0, moveSpeedy = 4, damage=1):
	var tempAttack = $"../fireball".duplicate()
	tempAttack.position = startPos
	$"..".add_child(tempAttack)
	while tempAttack.position.y < 700:
		await get_tree().create_timer(.01).timeout
		#print(tempAttack.position)
		tempAttack.position.y += moveSpeedy
		tempAttack.position.x += moveSpeedx
		if Global.keyboardPlayerHurt==false:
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
	get_tree().create_tween().tween_property(Global, "windPushSpeed", windSpeed, time/4)
	await get_tree().create_timer(time).timeout
	get_tree().create_tween().tween_property(Global, "windPushSpeed", 0, time/4)
	#Global.forceAttack = "attack1_2"
	
func attack1_1():
	attackTimer = 12
	for i in range(350):
		await get_tree().create_timer(.02).timeout
		spawn_fireball($mouthAttackLocation.global_position, randf_range(-4,4), randf_range(2,5), 1)
	Global.forceAttack = "attack1_2"
	
func attack1_2():
	attackTimer = 8
	windPush(400, 4)
