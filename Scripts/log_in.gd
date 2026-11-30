extends "res://Scripts/authored_layout.gd"

func _on_submit_button_pressed() -> void:
	Sfx.play()
	# Get the username and password from the login form.
	var username: String = $user_input.text.strip_edges()
	var password: String = $pass_input.text
	if username.is_empty() or password.is_empty():
		$error_label.text = "Enter a username and password."
		return
	# Open the account database and check the stored password hash.
	var db := Global.open_accounts()
	if db == null:
		$error_label.text = "Could not open the account database."
		return
	var ok := db.query_with_bindings("SELECT UserID FROM users WHERE Username = ? AND Password = ?", [username, password.sha256_text()])
	var rows := db.query_result
	db.close_db()
	if not ok or rows.is_empty():
		$error_label.text = "Username or password is incorrect."
		return
	# Username and password are valid. Use this user's ID for their scores.
	Global.userID = rows[0].UserID
	get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")

func _on_back_button_pressed() -> void:
	# Return to login screen without signing in.
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Signup_Screen.tscn")
