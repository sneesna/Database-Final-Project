extends Node

# PUT SETTINGS STUFF HERE TOO
var font_on = false
var font_btn = null
var dyslexiaFont = preload("res://Assets/fonts/comici.ttf")
var fontSize = 0 # 0 uses each control's normal text size
var masterVolume = 100.0 #Default is 100% I guess
var sfxVolume = 100.0

var music_off = false
var bgMusic_btn = true

var sfx_off = false
var sfx_btn = true

var blips_off = false
var blips_btn = true

# User ID defaults to 0 (guest)
var userID = 0

# Game mode default to 1 (sql injection variant 1)
const DENIAL_OF_SERVICE := 2
const DEFAULT_DEFENDANT := "Dayton Attaquer"
# Each case has a scene folder, a defendant for the endings, and a question table.
const CASES := {
	1: {"folder": "SQL Injection", "defendant": DEFAULT_DEFENDANT, "table": "injection", "trial_questions": 5},
	DENIAL_OF_SERVICE: {"folder": "Denial of Service", "defendant": "Reed Quest", "table": "service", "trial_questions": 10},
	3: {"folder": "Access Control", "defendant": DEFAULT_DEFENDANT, "table": "access", "trial_questions": 10},
}
var gameMode = 1
var last_answer := -1
var _asking_question := false

var defendant_name: String:
	get: return CASES.get(gameMode, {}).get("defendant", DEFAULT_DEFENDANT)

# How many total questions did you answer? for score, default 0
var questionsAns = 0

# All three trials use the same health counter.
signal health_changed(hp: int)
const MAX_HEALTH := 5
var health: int = MAX_HEALTH:
	set(value):
		value = clampi(value, 0, MAX_HEALTH)
		if value != health:
			health = value
			health_changed.emit(health)

# Score defaults to 0
var score = 0
var result_title := ""
var score_pending := false


func open_accounts() -> SQLite:
	const PROJECT_DB := "res://Databases/accounts.db"
	# Use the project database in Godot. Exported games need a writable copy.
	var path := PROJECT_DB if OS.has_feature("editor") else "user://accounts.db"
	if path != PROJECT_DB and not FileAccess.file_exists(path):
		var temp := "user://accounts-%d.tmp" % OS.get_process_id()
		if DirAccess.copy_absolute(PROJECT_DB, temp) != OK:
			return null
		if FileAccess.file_exists(path):
			DirAccess.remove_absolute(temp)
		elif DirAccess.rename_absolute(temp, path) != OK and not FileAccess.file_exists(path):
			return null
	var db := SQLite.new()
	db.path = path
	return db if db.open_db() else null


func finish_trial(won: bool) -> void:
	var percent := 0
	if won and questionsAns > 0:
		percent = roundi(100.0 * CASES[gameMode].trial_questions / questionsAns)
	finish_score(percent, "Trial won" if won else "Trial lost")


func finish_score(percent: int, title: String) -> void:
	score = clampi(percent, 0, 100)
	result_title = title
	score_pending = userID != 0
	save_pending_score()


func save_pending_score() -> void:
	if not score_pending:
		return
	var db := open_accounts()
	if db != null:
		# Save the finished run to the same scores table the leaderboard reads.
		score_pending = not db.query_with_bindings("INSERT INTO scores (UserID, Score) VALUES (?, ?)", [userID, score])
		db.close_db()

const sfxSound = preload("res://Assets/audio/Old ROBLOX Splat Tripping Sound.mp3")


func case_scene_path(scene_name: String) -> String:
	return "res://Scenes/%s/%s.tscn" % [CASES[gameMode].folder, scene_name]


## A Dialogic "do" event waits here. Branch on last_answer (1, 2, ...) afterwards.
func ask_question(heading: String, prompt: String, options: Array) -> int:
	if _asking_question:
		return -1
	last_answer = -1
	var scene := get_tree().current_scene
	for box in get_tree().get_nodes_in_group(&"question_box"):
		if scene != null and (box == scene or scene.is_ancestor_of(box)):
			_asking_question = true
			last_answer = await box.ask(heading, prompt, options)
			_asking_question = false
			break
	return last_answer

var quizscore = 0
var incorrectquiz = []
