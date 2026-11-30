extends Node2D

@onready var dialogue = $Control/DialogueBox

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Music.play_track("victory")
	if Global.gameMode == Global.DENIAL_OF_SERVICE:
		preload("res://Scripts/DenialOfService/case_portraits.gd").apply_to(dialogue)
	win_script()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
	
func win_script() -> void:
	$RichTextLabel.hide()
	var defendant := Global.defendant_name
	if Global.gameMode == 1:
		await dialogue.start_dialogue(defendant, [
			"Grrk! You… pesky Prosecutor!",
			"FINE! I did it!",
			"I killed Mr. Database!! It was ME!"
		])
	await dialogue.start_dialogue("Judge", [
		"… Well, that settles it! %s really is…" % defendant,
		"GUILTY!",
		"Order! Order in the court!"
	])

	var closing := ["(Wow, it really is over. I can’t believe I won my first ever case!)"]
	if Global.gameMode == 1:
		closing.append_array([
			"(Now %s’s victims may rest easy knowing he’s facing a life in prison.)" % defendant,
			"(And I learned valuable knowledge about %s too!)" % Global.CASES[Global.gameMode].folder
		])
	closing.append_array([
		"(Maybe I’ll learn more if I try again…)",
		"(But for now, I’m ready to wrap up this case!)"
	])
	await dialogue.start_dialogue("You", closing)
	
	get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")
	
	
	
	
	
	
	
	
