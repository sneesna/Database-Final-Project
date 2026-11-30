extends Node2D

const Stage := preload("res://Scripts/court_stage.gd")
const CHALLENGES := {
	1: {"exhibit": 5, "question": 3},
	2: {"exhibit": 6, "question": 4},
	5: {"exhibit": 7, "question": 5},
}

var questions_db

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
	questions_db.read_only = true
	Stage.attach(self, null, Stage.Shot.SUSPECT, "Attaquer")
	_fit_testimony()
	get_viewport().size_changed.connect(_fit_testimony)
	Dialogic.start("sql_inj_sus")
	await Dialogic.timeline_ended
	updateText()
	$Testimony.show()


func _fit_testimony() -> void:
	var screen := get_viewport_rect().size
	var layout := Vector2(1920, 1080)
	var zoom := minf(screen.x / layout.x, screen.y / layout.y)
	$Testimony.scale = Vector2.ONE * zoom
	$Testimony.position = (screen - layout * zoom) * 0.5


func _on_back_button_pressed() -> void:
	if not answering and cur_slide > 0:
		cur_slide -= 1
		updateText()


func _on_next_button_pressed() -> void:
	if not answering and cur_slide < text.size() - 1:
		cur_slide += 1
		updateText()


func updateText() -> void:
	$Testimony/dialogueText.text = text[cur_slide]
	$Testimony/backButton.disabled = cur_slide == 0
	$Testimony/nextButton.disabled = cur_slide == text.size() - 1


func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.keycode == KEY_SPACE and event.pressed and not event.echo and $Testimony.visible:
		get_viewport().set_input_as_handled()
		_object_to_statement()


func _object_to_statement() -> void:
	if answering or not $Testimony.visible:
		return
	answering = true
	$Testimony.hide()
	if ans[cur_slide] == 1:
		var exhibit := await EvidenceInventory.prompt_for_evidence()
		if not is_inside_tree():
			return
		if exhibit != -1:
			var challenge: Dictionary = CHALLENGES[cur_slide]
			if exhibit == challenge.exhibit:
				cur_id = challenge.question
				_load_question()
				Dialogic.start("res://Timelines/sql_inj_sus_q%d.dtl" % cur_id)
				await Dialogic.timeline_ended
				if Dialogic.VAR.health > 0:
					ans[cur_slide] = 2
					correct += 1
			else:
				Dialogic.start("sql_inj_sus_evi")
				await Dialogic.timeline_ended
	else:
		Dialogic.start("sql_inj_sus_already" if ans[cur_slide] == 2 else "sql_inj_sus_txt")
		await Dialogic.timeline_ended

	Global.health = Dialogic.VAR.health
	if Global.health <= 0:
		get_tree().change_scene_to_file("res://Scenes/end_lose.tscn")
	elif correct == 3:
		get_tree().change_scene_to_file("res://Scenes/end_game.tscn")
	else:
		answering = false
		$Testimony.show()


func _load_question() -> void:
	questions_db.open_db()
	questions_db.query_with_bindings("SELECT Question, Ans1, Ans2, Ans3, CorrAns FROM injection WHERE ID = ?", [cur_id])
	var row: Dictionary = questions_db.query_result[0]
	Dialogic.VAR.Sql_Injection.Suspect.q = row.Question
	Dialogic.VAR.Sql_Injection.Suspect.a1 = row.Ans1
	Dialogic.VAR.Sql_Injection.Suspect.a2 = row.Ans2
	Dialogic.VAR.Sql_Injection.Suspect.a3 = row.Ans3
	Dialogic.VAR.Sql_Injection.Suspect.corr = row.CorrAns
	questions_db.close_db()
