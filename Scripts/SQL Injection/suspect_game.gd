extends Node2D

var questions_db

var eval_length = 6
var cur_slide = 0
var correct = 0

var cur_id = 1

var answering = false

var text = [
	"I was at home that night, tucked in front of my computer.",
	"As someone who enjoys testing company websites in his free time, I like to submit bug reports to these websites when I find errors in their code or logic.",
	"I don’t understand why I’m suddenly suspected just for that! Apparently all these companies I thought I was helping are gossipping about me.",
	"Anyway...",
	" I was just surfing the web. I… I found a new company website, and clicked, and investigated! As I always do! I had to log in before making a bug report, so I did!",
	"And then I was arrested, it’s ridiculous! Besides, user input, in a bug report of all things, can never affect a database! There’s not even any evidence that records were deleted!"
]
# 0 for wrong to check, 1 for checkable, 2 for already checked
var ans = [0, 1, 1, 0, 0, 1]

func _ready() -> void:
	Music.play_track("confrontation")
	questions_db = SQLite.new()
	questions_db.path = "res://Databases/questions.db"
	
	Dialogic.start("sql_inj_sus")
	
	await Dialogic.timeline_ended
	
	# CROSS EVAL !! Show them
	updateText()
	$dialogueBackground.visible = true
	$dialogueText.visible = true
	$backButton.visible = true
	$nextButton.visible = true
	
	# Flicking through them: Done
	# Be able to object! (SPACE)

func _on_back_button_pressed() -> void:
	if answering == true:
		return
	
	# Check if you are on the first text
	if cur_slide == 0:
		pass
		# You cannot go back if you are on the first text
	else:
		# Go back a text and update the email information to reflect the previous text
		cur_slide = cur_slide - 1
		updateText()

func _on_next_button_pressed() -> void:
	if answering == true:
		return
	
	# Check if you are on the last text
	if cur_slide == eval_length-1:
		pass
		# Cannot go back on the last text
	else:
		# Go forward a text and update the email information to reflect the next text
		cur_slide = cur_slide + 1
		updateText()

func updateText():
	$dialogueText.text = text[cur_slide]

# If you pressed space, OBJECTION!
func _input(event):
	if answering == true:
		return
	
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_SPACE:
			# Check: is it 0, 1 or 2?
			if ans[cur_slide] == 0:
				# Nothing suspicious
				Dialogic.start("sql_inj_sus_txt")
			if ans[cur_slide] == 1:
				ans[cur_slide] = 2
				answering = true
				var right_evidence = false
				# Select evidence
				
				while right_evidence == false:
					var exhibit := await EvidenceInventory.prompt_for_evidence()
					if (cur_slide == 1 && exhibit == 5):
						right_evidence = true
					else:
						if (cur_slide == 2 && exhibit == 6):
							right_evidence = true
						else:
							if (cur_slide == 5 && exhibit == 7):
								right_evidence = true
							else:
								# You're wrong
								Dialogic.start("sql_inj_sus_evi")
								await Dialogic.timeline_ended
								Global.health = Dialogic.VAR.health
								if Global.health <= 0:
									get_tree().change_scene_to_file("res://Scenes/end_lose.tscn")
				
				# CAN'T BE DONE YET skip for now
				# Answer question
				answerQuestion()
				# OBJECTION!
				if cur_id == 3:
					Dialogic.start("sql_inj_sus_q3")
				if cur_id == 4:
					Dialogic.start("sql_inj_sus_q4")
				if cur_id == 5:
					Dialogic.start("sql_inj_sus_q5")
			if ans[cur_slide] == 2:
				# Already answered
				Dialogic.start("sql_inj_sus_already")
	await Dialogic.timeline_ended
	answering = false

func answerQuestion() -> void:
	if cur_slide == 1:
		cur_id = 3
	if cur_slide == 2:
		cur_id = 4
	if cur_slide == 5:
		cur_id = 5
	
	questions_db.open_db()
	
	# Open db and set the variables
	# Do query for question 1
	var this_q = "SELECT Question, Ans1, Ans2, Ans3, CorrAns FROM injection WHERE ID = " + str(cur_id) + ";"
	questions_db.query(this_q)
	
	var quer = questions_db.query_result
	
	Dialogic.VAR.Sql_Injection.Suspect.q = quer[0]["Question"]
	Dialogic.VAR.Sql_Injection.Suspect.a1 = quer[0]["Ans1"]
	Dialogic.VAR.Sql_Injection.Suspect.a2 = quer[0]["Ans2"]
	Dialogic.VAR.Sql_Injection.Suspect.a3 = quer[0]["Ans3"]
	Dialogic.VAR.Sql_Injection.Suspect.corr = quer[0]["CorrAns"]
	
	# Do dialogic question
	Global.health = Dialogic.VAR.health
	if Global.health <= 0:
		get_tree().change_scene_to_file("res://Scenes/end_lose.tscn")
	
	correct = correct + 1
	
	# Do you have all 3?
	if correct == 3:
		get_tree().change_scene_to_file("res://Scenes/end_game.tscn")
