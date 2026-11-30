extends Control

const CaseQuestions := preload("res://Scripts/case_questions.gd")
const Lines := preload("res://Scripts/DenialOfService/case_dialogue.gd")
const Portraits := preload("res://Scripts/DenialOfService/case_portraits.gd")
const Stage := preload("res://Scripts/court_stage.gd")
const ROLL := 101
const SLIP := 102
const PHOTO := 103
const CHALLENGES := {
	1: {"exhibit": ROLL, "question": 3, "objection": Lines.ROLL_OBJECTION},
	2: {"exhibit": PHOTO, "question": 4, "objection": Lines.PHOTO_OBJECTION},
	3: {"exhibit": SLIP, "question": 5, "objection": Lines.SLIP_OBJECTION},
}

@export var suspect_phase := false
@export_group("Player poses")
## Leave a slot empty to use the regular bear.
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
	Global.gameMode = Global.DENIAL_OF_SERVICE
	theme = question_box.theme
	Portraits.apply_to(dialogue)
	Stage.attach(self, dialogue, Stage.Shot.SUSPECT if suspect_phase else Stage.Shot.WITNESS)
	question_box.portrait_framing = dialogue.portrait_framing
	question_box.player_portrait = thinking_pose if thinking_pose != null else dialogue.player_portrait
	# F6 on this scene starts at the witness if you still need the exhibits.
	if suspect_phase and not EvidenceInventory.has_item(PHOTO):
		get_tree().call_deferred("change_scene_to_file", Global.case_scene_path("witness_game"))
		return
	_show_health()
	questions = CaseQuestions.load_for_case(Global.gameMode)
	if not questions.has_all(range(1, 11)):
		push_error("The service question bank is incomplete or could not be opened.")
		if await question_box.ask("Denial of Service", "The case questions could not be loaded.", ["Main menu"]) != 1:
			return
		get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")
		return
	if suspect_phase:
		await _suspect()
	else:
		await _witness()


func _witness() -> void:
	var stages := [
		{"lines": Lines.WITNESS_OPEN, "question": 1},
		{"lines": Lines.ROLL_ADMISSION, "award": ROLL},
		{"lines": Lines.WITNESS_QUEUE, "question": 2},
		{"lines": Lines.SLIP_ADMISSION, "award": SLIP},
		{"lines": Lines.PHOTO_ADMISSION, "award": PHOTO},
		{"lines": Lines.WITNESS_CLOSE},
	]
	for stage in stages:
		if not await _speak(stage.lines, {}, stage.get("award", 0)):
			return
		if stage.has("question") and not await _question(stage.question):
			return
	get_tree().change_scene_to_file("res://Scenes/middle_game.tscn")


func _suspect() -> void:
	if not await _speak(Lines.SUSPECT_OPEN):
		return
	if not await dialogue.start_dialogue("Quest", Lines.TESTIMONY):
		return
	if not await _speak(Lines.ASK_TO_EXAMINE):
		return
	var statement := 0
	while resolved.size() < CHALLENGES.size():
		var heading := "Quest  ·  Testimony %d / %d" % [statement + 1, Lines.TESTIMONY.size()]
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
		# The record also cancels its prompt when the scene closes.
		await get_tree().process_frame
		return is_inside_tree()
	if exhibit != challenge.exhibit:
		return await _penalty(Lines.WRONG_EXHIBIT)
	if challenge.exhibit == ROLL and not await _speak(Lines.PRINTER_CHALLENGE, {"Wrong": defense_objection_pose}):
		return false
	if not await _question(challenge.question):
		return false
	if not await _speak(challenge.objection, {"You": objection_pose}):
		return false
	resolved.append(statement)
	return true


func _question(id: int) -> bool:
	var row := questions[id]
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
		# On the last line, the judge accepts the exhibit.
		if exhibit != 0 and index == lines.size() - 1:
			EvidenceInventory.award(exhibit)
		var portrait: Texture2D = poses.get(line[0])
		if line[0] == "You" and line[1].begins_with("("):
			portrait = thinking_pose
		if not await dialogue.start_dialogue(line[0], [line[1]], portrait):
			return false
	return true


func _show_health() -> void:
	health_label.text = "HP  %d / 5" % int(Global.health)
