extends RefCounted


## Returns finished questions keyed by their database ID.
static func load_for_case(mode: int) -> Dictionary[int, Dictionary]:
	var questions: Dictionary[int, Dictionary] = {}
	if not Global.CASES.has(mode):
		return questions

	var db := SQLite.new()
	db.path = "res://Databases/questions.db"
	db.read_only = true
	if not db.open_db():
		return questions

	var table: String = Global.CASES[mode].table
	if db.query("SELECT ID, Question, Ans1, Ans2, Ans3, CorrAns FROM %s ORDER BY ID" % table):
		for row: Dictionary in db.query_result:
			var prompt: Variant = row.Question
			var correct: Variant = row.CorrAns
			if prompt is String and not prompt.strip_edges().is_empty() and correct is int:
				if correct >= 1 and correct <= answer_options(row).size():
					questions[row.ID] = row
	db.close_db()
	return questions


static func show_load_error(scene: Node, case_name: String) -> void:
	var prompt = preload("res://addons/dialogue_box/question_box.tscn").instantiate()
	scene.add_child(prompt)
	if await prompt.ask(case_name, "The case questions could not be loaded.", ["Main menu"]) == 1:
		scene.get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")


## CorrAns counts from 1. Leave Ans3 blank for a two-choice question.
static func answer_options(row: Dictionary) -> Array[String]:
	var choices: Array[String] = []
	for column in ["Ans1", "Ans2", "Ans3"]:
		var answer: Variant = row.get(column)
		if column == "Ans3" and (answer == null or (answer is String and answer.strip_edges().is_empty())):
			break
		if not answer is String or answer.strip_edges().is_empty():
			return []
		choices.append(answer)
	return choices
