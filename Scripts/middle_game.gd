extends Node2D


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Music.play_track("gameplay")
	#pass
	
	if Global.gameMode == Global.DENIAL_OF_SERVICE:
		Dialogic.start("res://Timelines/DenialOfService/dos_middle.dtl")
	else:
		Dialogic.start("middle")
	
	await Dialogic.timeline_ended
	if Global.gameMode == 1:
		get_tree().change_scene_to_file("res://Scenes/SQL Injection/suspect_game.tscn")
	if Global.gameMode == 2:
		get_tree().change_scene_to_file("res://Scenes/Denial of Service/suspect_game.tscn")
	if Global.gameMode == 3:
		get_tree().change_scene_to_file("res://Scenes/Access Control/suspect_game.tscn")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
