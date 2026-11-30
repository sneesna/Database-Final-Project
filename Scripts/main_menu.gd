extends "res://Scripts/authored_layout.gd"

func _ready() -> void:
	super()
	if Global.userID == 0:
		$logout_button.text = "Sign in"
	var topics := $PracticeQuiz.get_popup() as PopupMenu
	for mode in Global.CASES:
		topics.add_item(Global.CASES[mode].folder, mode)
	topics.id_pressed.connect(_on_quiz_selected)

func _on_quiz_selected(mode: int) -> void:
	Global.gameMode = mode
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Quiz_Screen.tscn")

func _on_logout_button_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Signup_Screen.tscn")

func _on_quit_button_pressed() -> void:
	Sfx.play()
	get_tree().quit()


func _on_leaderboard_button_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Leaderboard.tscn")


func _on_settings_button_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Settings_Menu.tscn")


func _on_credits_button_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Credits.tscn")


func _on_game_button_pressed() -> void:
	Sfx.play()
	# Go to game start screen and randomize there
	get_tree().change_scene_to_file("res://Scenes/Start_Game.tscn")
