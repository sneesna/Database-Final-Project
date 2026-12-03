extends "res://Scripts/authored_layout.gd"

var account_db

# MAKE SURE TO CHANGE your_recent AND your_highest TO HAVE VALUES!
# it's defaulted to nothing in case the user is a guest (global var userID = 0)!!

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()
	$VBox/your_recent.hide()
	$VBox/your_high.hide()
	account_db = Global.open_accounts()
	if account_db == null:
		_show_unavailable()
		return

	# Show the user's recent and highest scores if they are logged in
	if Global.userID != 0:
		fill_user()
	
	# Fill the ranks with user scores
	fill_scores()
	
	# Close the database
	account_db.close_db()

func fill_user() -> void:
	# Get scores sorted by most recent (largest score id)
	var this_q = "SELECT ScoreID, Username, Score FROM scores JOIN users ON users.UserID = scores.UserID WHERE scores.UserID = " + str(Global.userID) + " ORDER BY ScoreID DESC;"
	account_db.query(this_q)
	
	var size = account_db.query_result.size()
	
	if (size <= 0):
		return
	
	$VBox/your_recent.show()
	$VBox/your_high.show()

	# Save recent rank for later but save as a variable
	var recent_id = account_db.query_result[0]["ScoreID"]
	
	# Fill in recent score
	$VBox/your_recent/user.text = account_db.query_result[0]["Username"]
	$VBox/your_recent/score.text = str(account_db.query_result[0]["Score"])
	
	# Query all scores sorted by score to find rank for both recent and high score
	this_q = "SELECT users.UserID, ScoreID, Username, Score FROM scores JOIN users ON users.UserID = scores.UserID ORDER BY Score DESC, ScoreID ASC;"
	account_db.query(this_q)
	
	size = account_db.query_result.size()
	
	if (size <= 0):
		return
	
	# Find score with recent_id in score list
	for i in range (0, size):
		if (recent_id == account_db.query_result[i]["ScoreID"]):
			$VBox/your_recent/rank.text = str(i + 1) + "."
			break
	
	for i in range (0, size):
		if (Global.userID == account_db.query_result[i]["UserID"]):
			# Fill in high score
			$VBox/your_high/user.text = account_db.query_result[i]["Username"]
			$VBox/your_high/score.text = str(account_db.query_result[i]["Score"])
			$VBox/your_high/rank.text = str(i + 1) + "."
			break

func fill_scores() -> void:
	var this_q = "SELECT Username, Score FROM scores JOIN users ON scores.UserID = users.UserID ORDER BY Score DESC, ScoreID ASC LIMIT 10;"
	if not account_db.query(this_q):
		_show_unavailable()
		return
	var scores: Array = account_db.query_result
	$VBox/Empty.visible = scores.is_empty()
	for index in range(10):
		var row := $VBox.get_node("rank_%d" % (index + 1)) as HBoxContainer
		row.visible = index < scores.size()
		if row.visible:
			row.get_node("user").text = scores[index]["Username"]
			row.get_node("score").text = str(scores[index]["Score"])

func _show_unavailable() -> void:
	for row in $VBox.get_children():
		row.visible = row == $VBox/title_label
	$VBox/title_label.text = "Leaderboard unavailable"

func _on_back_button_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")
