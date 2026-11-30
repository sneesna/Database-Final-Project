extends "res://Scripts/authored_layout.gd"

func _ready() -> void:
	super()
	$Summary/Title.text = "%s · %s" % [Global.CASES[Global.gameMode].folder, Global.result_title]
	$Summary/Score.text = "%d%%" % Global.score
	$Summary/Practice.visible = Global.result_title != "Practice quiz"
	_show_save_status()

func _show_save_status() -> void:
	$Summary/Retry.visible = Global.score_pending
	if Global.userID == 0:
		$Summary/Status.text = "Guest score"
	elif Global.score_pending:
		$Summary/Status.text = "Couldn’t save your score."
	else:
		$Summary/Status.text = "Saved to leaderboard"

func _on_retry_pressed() -> void:
	Global.save_pending_score()
	_show_save_status()

func _on_practice_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Quiz_Screen.tscn")

func _on_leaderboard_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Leaderboard.tscn")

func _on_back_button_pressed() -> void:
	get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")
