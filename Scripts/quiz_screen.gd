extends "res://Scripts/authored_layout.gd"

const CaseQuestions := preload("res://Scripts/case_questions.gd")
const SELECTED := preload("res://Assets/quiz_mode/checkbox_selected.png")
const UNSELECTED := preload("res://Assets/quiz_mode/checkbox.png")
const NEXT := preload("res://Assets/arrow.png")
const NEXT_HOVER := preload("res://Assets/arrow_hov.png")
const SUBMIT := preload("res://Assets/quiz_mode/small_submit.png")
const SUBMIT_HOVER := preload("res://Assets/quiz_mode/small_submit_hov.png")

var questions: Array[Dictionary] = []
var answers: Array[int] = []
var current := 0
var submitted := false

func _ready() -> void:
	super()
	$missingQBox.hide()
	$opBKG.hide()
	# The last five questions in each case table are the quiz questions.
	var bank := CaseQuestions.load_for_case(Global.gameMode)
	for id in range(6, 11):
		if not bank.has(id):
			$questionItself.text = "This quiz could not be loaded."
			$aChoicebox.hide()
			$nextQ.hide()
			$prevQ.hide()
			return
		questions.append(bank[id])
		answers.append(0)
	_apply_font()
	for index in $aChoicebox.get_child_count():
		var label: RichTextLabel = $aChoicebox.get_child(index).get_child(1)
		label.mouse_filter = Control.MOUSE_FILTER_STOP
		label.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		label.gui_input.connect(_on_answer_text_input.bind(index + 1))
	_show_question()

func _on_answer_text_input(event: InputEvent, number: int) -> void:
	if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed:
		get_viewport().set_input_as_handled()
		_select(number)

func _show_question() -> void:
	# Update the question and show any answer the player already picked.
	var row := questions[current]
	var options := CaseQuestions.answer_options(row)
	$questionItself.text = row.Question
	$questionCount.text = "%s\nQuestion %d / %d" % [Global.CASES[Global.gameMode].folder, current + 1, questions.size()]
	for i in $aChoicebox.get_child_count():
		var choice := $aChoicebox.get_child(i)
		choice.visible = i < options.size()
		if choice.visible:
			choice.get_child(0).texture_normal = SELECTED if answers[current] == i + 1 else UNSELECTED
			choice.get_child(0).accessibility_name = options[i]
			choice.get_child(1).text = options[i]
	$prevQ.disabled = current == 0
	var last := current == questions.size() - 1
	$nextQ.tooltip_text = "Submit answers" if last else "Next question"
	$nextQ.texture_normal = SUBMIT if last else NEXT
	$nextQ.texture_hover = SUBMIT_HOVER if last else NEXT_HOVER
	$nextQ.flip_h = false if last else true
	var position = Vector2(1498, 421)
	var org_pos = Vector2(1581, 420)
	$nextQ.global_position = position if last else org_pos

func _select(number: int) -> void:
	if not $missingQBox.visible and not $opBKG.visible:
		answers[current] = number
		_show_question()

func _on_prev_q_pressed() -> void:
	if current > 0 and not $missingQBox.visible and not $opBKG.visible:
		current -= 1
		_show_question()

func _on_next_q_pressed() -> void:
	if submitted or $missingQBox.visible or $opBKG.visible:
		return
	if current < questions.size() - 1:
		current += 1
		_show_question()
		return
	# Check if all questions were answered before submitting.
	var missing := PackedStringArray()
	for i in answers.size():
		if answers[i] == 0:
			missing.append(str(i + 1))
	if not missing.is_empty():
		$missingQBox/qText.text = ", ".join(missing)
		$missingQBox.position = Vector2(960, 500)
		$missingQBox.show()
		return
	submitted = true
	# Compare each choice to CorrAns from that question's database row.
	Global.incorrectquiz.clear()
	for i in answers.size():
		if answers[i] != questions[i].CorrAns:
			Global.incorrectquiz.append(questions[i].ID)
	Global.quizscore = roundi(100.0 * (answers.size() - Global.incorrectquiz.size()) / answers.size())
	Global.finish_score(Global.quizscore, "Practice quiz")
	get_tree().change_scene_to_file("res://Scenes/Results.tscn")

func _on_texture_button_pressed() -> void:
	$missingQBox.hide()

func _on_menu_button_pressed() -> void:
	if not $missingQBox.visible:
		$opBKG.position = Vector2(960, 540)
		$opBKG.show()
		$opBKG/optionsMenu/overallVolume.value = Global.masterVolume
		$opBKG/optionsMenu/sfxVolume.value = Global.sfxVolume
		$opBKG/optionsMenu/musicVolume.value = db_to_linear(AudioServer.get_bus_volume_db(AudioServer.get_bus_index("Music"))) * 100
		$opBKG/optionsMenu/largeText.button_pressed = Global.fontSize > 0

func _on_save_opt_pressed() -> void:
	Global.masterVolume = $opBKG/optionsMenu/overallVolume.value
	Global.sfxVolume = $opBKG/optionsMenu/sfxVolume.value
	Global.fontSize = 32 if $opBKG/optionsMenu/largeText.button_pressed else 0
	for bus in ["Master", "Music", "SFX"]:
		var volume: float = {"Master": Global.masterVolume, "Music": $opBKG/optionsMenu/musicVolume.value, "SFX": Global.sfxVolume}[bus]
		AudioServer.set_bus_volume_db(AudioServer.get_bus_index(bus), linear_to_db(volume / 100.0))
	_apply_font()
	$opBKG.hide()

func _apply_font() -> void:
	var font_size := maxi(25, int(Global.fontSize))
	$questionItself.add_theme_font_size_override("normal_font_size", font_size)
	for choice in $aChoicebox.get_children():
		choice.get_child(1).add_theme_font_size_override("normal_font_size", font_size)

func _on_quit_game_pressed() -> void:
	TrialHUD.ask_to_leave()
