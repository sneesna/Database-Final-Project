extends Node2D

var judge1 = ["Ahem.",
"Today's court is now in session for the trial of %s." % Global.DEFAULT_DEFENDANT]

var you2 = ["(I don't know whether I'm excited or nervous...)",
"(This is the first trial I'm taking on as a newly-fledged prosecutor! But...)"]
# Sweat
var you3 = ["(This is a murder case. No matter the outcome, I need to take this seriously and do well.)"]
# Normal
var you4 = ["The prosecution is ready, Your Honor!",
"(Bul ultimately, I'm ready! After all, I have access to the court evidence!)"]

var def5 = ["The defense is ready, Your Honor."]

var judge6 = ["Then the court is ready.",
"The prosecution, please give your opening statement."]

var you7 = ["Thank you, Your Honor. The suspect, %s, was arrested with links to the scene of the crime." % Global.DEFAULT_DEFENDANT,
"The prosecution has evidence that he committed this murder.",
"... and we have a witness who knows he did it."]

var judge8 = ["I see... Thank you, Prosecutor. Let's begin, you may call your witness."]

var you9 = ["Thank you, Your Honor. The prosecution calls the witness that was at the scene."]

# Start dialogue with:
# $DialogueBox.start_dialogue("name", ["line 1", "line 2, etc."])

# Make functions for cutscenes!

# Either make a function for switching characters or do it manually!

func _ready() -> void:
	Music.play_track("gameplay")
	# Reset health to 5 for if they're playing again
	Global.health = 5
	Global.questionsAns = 0
	Global.last_answer = -1
	Dialogic.VAR.health = Global.health
	
	# Initialize inventory
	EvidenceInventory.begin_case()
	
	#temp
	Global.gameMode = 2
	
	print("Game mode: ", Global.gameMode)
	# should contain briefing and autopsy as dummies
	
	Global.gameMode = randi_range(1, 3)
	if Global.gameMode == Global.DENIAL_OF_SERVICE:
		Dialogic.start("res://Timelines/DenialOfService/dos_start.dtl")
	else:
		Dialogic.start("start")
	await Dialogic.timeline_ended
	
	if Global.gameMode == 1:
		EvidenceInventory.award(8)
		EvidenceInventory.award(7)
		get_tree().change_scene_to_file("res://Scenes/Access Control/witness_game.tscn")
	if Global.gameMode == 2:
		get_tree().change_scene_to_file("res://Scenes/Access Control/witness_game.tscn")
	if Global.gameMode == 3:
		get_tree().change_scene_to_file("res://Scenes/Access Control/witness_game.tscn")
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
