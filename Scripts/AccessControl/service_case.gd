extends Control

const Stage := preload("res://Scripts/court_stage.gd")

const CaseQuestions := preload("res://Scripts/case_questions.gd")
const Lines := preload("res://Scripts/AccessControl/case_dialogue.gd")
const Portraits := preload("res://Scripts/DenialOfService/case_portraits.gd")

# New evidence IDs; existing D-01/D-02/D-03 IDs belong to the DoS case.
const LOGS := 201
const PERMS := 202
const CHALLENGES := {
	0: {"exhibit": LOGS, "question": 3, "objection": Lines.LOGS_OBJECTION},
	1: {"exhibit": PERMS, "question": 4, "objection": Lines.PERMS_OBJECTION},
	2: {"exhibit": LOGS, "question": 5, "objection": Lines.MONITOR_OBJECTION},
}

@export var suspect_phase := false
@export_group("Player poses")
@export var thinking_pose: Texture2D = preload("res://Assets/sprites/player_think.png")
@export var hurt_pose: Texture2D = preload("res://Assets/sprites/player_hurt.png")
@export var objection_pose: Texture2D = preload("res://Assets/sprites/player_object.png")
@export_group("Defense poses")
@export var defense_objection_pose: Texture2D = preload("res://Assets/sprites/defense_object.png")
@onready var dialogue = $DialogueBox
@onready var question_box = $QuestionBox
@onready var health_label: Label = %Health
var questions: Dictionary[int, Dictionary] = {}
var resolved: Array[int] = []

func _ready() -> void:
	Music.play_track("confrontation" if suspect_phase else "gameplay")
	Global.gameMode = 3

	theme = question_box.theme
	Portraits.apply_to(dialogue)
	Stage.attach(self, dialogue, Stage.Shot.SUSPECT if suspect_phase else Stage.Shot.WITNESS, "Attaquer")
	question_box.portrait_framing = dialogue.portrait_framing
	question_box.player_portrait = thinking_pose if thinking_pose != null else dialogue.player_portrait

	_show_health()

	questions = CaseQuestions.load_for_case(Global.gameMode)

	if not questions.has_all(range(1, 11)):
		push_error("The Access Control question bank is incomplete or could not be opened.")
		await question_box.ask(
			"Access Control",
			"The case questions could not be loaded.",
			["Main menu"]
		)
		get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")
		return

	if suspect_phase:
		print("ACCESS CONTROL: Starting suspect phase")
		await _suspect()
	else:
		print("ACCESS CONTROL: Starting witness phase")
		await _witness()

func _witness() -> void:
	if not await _speak(Lines.WITNESS_OPEN):
		return
	if not await _question(1):
		return
	if not await _speak(Lines.LOGS_ADMISSION, {}, LOGS):
		return
	if not await _question(2):
		return
	if not await _speak(Lines.PERMS_ADMISSION, {}, PERMS):
		return
	if not await _speak(Lines.WITNESS_CLOSE):
		return
	get_tree().change_scene_to_file("res://Scenes/middle_game.tscn")

func _suspect() -> void:
	if not await _speak(Lines.SUSPECT_OPEN):
		return
	if not await _speak(Lines.ASK_TO_EXAMINE):
		return
	var statement := 0
	while resolved.size() < CHALLENGES.size():
		var heading := "Attaquer  ·  Testimony %d / %d" % [statement + 1, Lines.TESTIMONY.size()]
		if statement in resolved:
			heading += "  ·  Resolved"
		var action: int = await question_box.ask(heading, Lines.TESTIMONY[statement], ["Previous statement", "Object", "Next statement"], Portraits.SUSPECT)
		match action:
			-1: return
			1: statement = posmod(statement - 1, Lines.TESTIMONY.size())
			2:
				if not await _challenge(statement):
					return
			3: statement = posmod(statement + 1, Lines.TESTIMONY.size())
	for id in range(6, 11):
		if not await _question(id):
			return
	get_tree().change_scene_to_file("res://Scenes/end_game.tscn")

func _challenge(statement: int) -> bool:
	if statement in resolved:
		return await dialogue.start_dialogue("You", [Lines.ALREADY_RESOLVED], thinking_pose)
	if not CHALLENGES.has(statement):
		return await _penalty(Lines.UNCHALLENGED)
	var challenge: Dictionary = CHALLENGES[statement]
	var exhibit := await EvidenceInventory.prompt_for_evidence()
	if exhibit == -1:
		await get_tree().process_frame
		return is_inside_tree()
	if exhibit != challenge.exhibit:
		return await _penalty(Lines.WRONG_EXHIBIT)
	if not await _question(challenge.question):
		return false
	_play_sfx($ObjectionSound)
	if not await _speak(challenge.objection, {"You": objection_pose}):
		return false
	resolved.append(statement)
	return true

func _question(id: int) -> bool:
	var row: Dictionary = questions[id]
	var options := CaseQuestions.answer_options(row)
	var recap := id >= 6
	var heading := "Recap  ·  %d / 5" % (id - 5) if recap else "You"
	var excluded: Array[int] = []
	while true:
		var number: int = await question_box.ask(heading, row.Question, options, null, excluded)
		if number == -1:
			return false
		Global.questionsAns += 1
		if number == int(row.CorrAns):
			_play_sfx($CorrectSound)
			if not recap:
				return await dialogue.start_dialogue("You", [Lines.FEEDBACK[id][number - 1]], thinking_pose)
			return true
		if recap:
			excluded.append(number)
		elif not await _penalty(Lines.FEEDBACK[id][number - 1]):
			return false
	return false

func _penalty(feedback: String) -> bool:
	Global.health = maxi(0, int(Global.health) - 1)
	Dialogic.VAR.health = Global.health
	_show_health()
	health_label.modulate = Color.SALMON
	create_tween().tween_property(health_label, "modulate", Color.WHITE, 0.35)
	if not Global.sfx_off:
		$Hit.volume_linear = (Global.masterVolume / 100.0) * (Global.sfxVolume / 100.0)
		$Hit.play()
	if not await dialogue.start_dialogue("You", [feedback], hurt_pose):
		return false
	if Global.health == 0:
		get_tree().change_scene_to_file("res://Scenes/end_lose.tscn")
		return false
	return true

func _speak(lines: Array, poses: Dictionary = {}, exhibit: int = 0) -> bool:
	for index in lines.size():
		var line: Array = lines[index]
		if exhibit != 0 and index == lines.size() - 1:
			EvidenceInventory.award(exhibit)
			_play_sfx($EvidenceSound)
		var portrait: Texture2D = poses.get(line[0])
		if line[0] == "You" and line[1].begins_with("("):
			portrait = thinking_pose
		if not await dialogue.start_dialogue(line[0], [line[1]], portrait):
			return false
	return true

func _show_health() -> void:
	health_label.text = "HP  %d / 5" % int(Global.health)

func _play_sfx(player: AudioStreamPlayer) -> void:
	if not Global.sfx_off:
		player.volume_linear = (Global.masterVolume / 100.0) * (Global.sfxVolume / 100.0)
		player.play()
