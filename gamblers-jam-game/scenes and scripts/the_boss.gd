extends Sprite2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Global.phaseTimer = 0
	Global.bossPhase = 0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	$tempPhaseLabel.text = "hi! im on phase " + str(Global.bossPhase) + '!'
	$"../put crank here/put crank here".text = str(Global.bossPhase)
	print(Global.phaseTimer)
	Global.phaseTimer -= delta
	
	if Global.phaseTimer <= 0:
		Global.bossPhase += 1
		if Global.bossPhase == 1:  # i feel like these times might still be too long for each phase but idk we'll see
			Global.phaseTimer = 120 
		elif Global.bossPhase == 11:
			Global.phaseTimer = 60
		else:
			Global.phaseTimer = 40
	
	
