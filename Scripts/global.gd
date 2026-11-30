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
	1: {"folder": "SQL Injection", "defendant": DEFAULT_DEFENDANT, "table": "injection"},
	DENIAL_OF_SERVICE: {"folder": "Denial of Service", "defendant": "Reed Quest", "table": "service"},
	# Access still plays the Attaquer testimony. Swap in its own name when ready.
	3: {"folder": "Access Control", "defendant": DEFAULT_DEFENDANT, "table": "access"},
}
var gameMode = 1
var last_answer := -1
var _asking_question := false

var defendant_name: String:
	get: return CASES.get(gameMode, {}).get("defendant", DEFAULT_DEFENDANT)

# How many total questions did you answer? for score, default 0
var questionsAns = 0

# Your health, default 5
var health = 5

# Score defaults to 0
var score = 0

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
