extends Sprite2D

var attackTimer : float = 3 # seconds until first attack

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.phaseTimer = 0
	Global.bossPhase = 0
	
	


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$tempPhaseLabel.text = "hi! im on phase " + str(Global.bossPhase) + '!'
	$"../put crank here/put crank here".text = str(Global.bossPhase)
	Global.phaseTimer -= delta
	attackTimer -= delta
	#print(snappedf(Global.phaseTimer, 0.01))
	
	$"../healthBar/healthBarHealth".scale.x = Global.playerHealth / 10.0 #replace 10 with max player health pls
	
	if Global.phaseTimer <= 0:
		Global.bossPhase += 1
		if Global.bossPhase == 1:  # i feel like these times might still be too long for each phase but idk we'll see
			Global.phaseTimer = 120 
		elif Global.bossPhase == 11:
			Global.phaseTimer = 60
		else:
			Global.phaseTimer = 40
	if attackTimer <= 0:
		attackTimer = 3.15 - (Global.bossPhase * .15) #attack cooldown shrinks with each phase
		if Global.bossPhase == 1:
			call("attack1_" + str(randi_range(1,1)) ) # set second number to how many attacks are in a phase

func attack1_1():
	spawn_fireball($mouthAttackLocation.global_position, 0, 4, 1)


func spawn_fireball(startPos = $mouthAttackLocation.global_position, moveSpeedx = 0, moveSpeedy = 4, damage=1):
	var tempAttack = $"../fireball".duplicate()
	tempAttack.position = startPos
	$"..".add_child(tempAttack)
	while tempAttack.position.y < 700:
		await get_tree().create_timer(.01).timeout
		#print(tempAttack.position)
		tempAttack.position.y += moveSpeedy
		if tempAttack.overlaps_body($"../Player") and Global.keyboardPlayerHurt==false: 
			Global.playerHealth -= 1
			Global.keyboardPlayerHurt = true
			tempAttack.queue_free()
			return
		if tempAttack.overlaps_body($"../MousePlayer")and Global.mousePlayerHurt==false:
			Global.playerHealth -= 1
			Global.mousePlayerHurt = true
			tempAttack.queue_free()
			return
	tempAttack.queue_free()
	return
	
	
