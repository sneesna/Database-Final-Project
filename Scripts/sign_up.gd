extends "res://Scripts/authored_layout.gd"

func _on_submit_button_pressed() -> void:
	Sfx.play()
	# Get inputted username and password.
	var username: String = $user_input.text.strip_edges()
	var password: String = $pass_input.text
	if username.is_empty() or password.is_empty():
		$error_label.text = "Enter a username and password."
		return
	# Ensure username and password are 20 characters or less.
	if username.length() > 20 or password.length() > 20:
		$error_label.text = "Use 20 characters or fewer for each field."
		return
	# Open the account database.
	var db := Global.open_accounts()
	if db == null:
		$error_label.text = "Could not open the account database."
		return
	# Check and insert in one statement so two submissions cannot claim the same name.
	var inserted := db.query_with_bindings(
		"INSERT INTO users (Username, Password) SELECT ?, ? WHERE NOT EXISTS (SELECT 1 FROM users WHERE Username = ?)",
		[username, password.sha256_text(), username])
	if inserted:
		inserted = db.query("SELECT changes() AS added")
		if inserted and db.query_result[0].added == 0:
			db.close_db()
			$error_label.text = "Username is taken."
			return
	db.close_db()
	if not inserted:
		$error_label.text = "Could not create the account."
		return
	get_tree().change_scene_to_file("res://Scenes/Signup_Screen.tscn")

func _on_back_button_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Signup_Screen.tscn")
