extends Node2D

var questions_db

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	Music.play_track("gameplay")
	questions_db = SQLite.new()
	questions_db.path = "res://Databases/questions.db"
	
	questions_db.open_db()
	
	# Do query for question 1
	var this_q = "SELECT Question, Ans1, Ans2, Ans3, CorrAns FROM injection WHERE ID = 1 OR ID = 2;"
	questions_db.query(this_q)
	
	print("Query: ", questions_db.query_result)
	
	var quer1 = questions_db.query_result[0]
	Dialogic.VAR.Sql_Injection.Witness.q1 = quer1["Question"]
	Dialogic.VAR.Sql_Injection.Witness.a11 = quer1["Ans1"]
	Dialogic.VAR.Sql_Injection.Witness.a12 = quer1["Ans2"]
	Dialogic.VAR.Sql_Injection.Witness.a13 = quer1["Ans3"]
	Dialogic.VAR.Sql_Injection.Witness.corr1 = quer1["CorrAns"]
	
	var quer2 = questions_db.query_result[1]
	Dialogic.VAR.Sql_Injection.Witness.q2 = quer2["Question"]
	Dialogic.VAR.Sql_Injection.Witness.a21 = quer2["Ans1"]
	Dialogic.VAR.Sql_Injection.Witness.a22 = quer2["Ans2"]
	Dialogic.VAR.Sql_Injection.Witness.a23 = quer2["Ans3"]
	Dialogic.VAR.Sql_Injection.Witness.corr2 = quer2["CorrAns"]
	
	questions_db.close_db()
	
	Dialogic.start("sql_inj_wit")
	
	# done
	await Dialogic.timeline_ended
	
	#EvidenceInventory.award(2)
	
	Global.health = Dialogic.VAR.health
	if Global.health <= 0:
		get_tree().change_scene_to_file("res://Scenes/end_lose.tscn")
	else:
		get_tree().change_scene_to_file("res://Scenes/middle_game.tscn")


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass
