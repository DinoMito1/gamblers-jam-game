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
	print(snappedf(Global.phaseTimer, 0.01))
	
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
	print('do first attack')
	
