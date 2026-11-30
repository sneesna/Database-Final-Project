extends CanvasLayer

@onready var bar: HBoxContainer = %TrialBar
@onready var prompt: ColorRect = %Confirmation
var leaving := false
var practice_quiz := false
var previous_focus: Control
var damage_flash: Tween


func _ready() -> void:
	hide()
	get_tree().scene_changed.connect(_scene_changed)
	get_viewport().size_changed.connect(_fit)
	Global.health_changed.connect(_show_health)
	# SQL Injection applies penalties inside its Dialogic timelines.
	Dialogic.VAR.variable_changed.connect(_on_timeline_variable)
	%LeaveButton.pressed.connect(ask_to_leave)
	%Stay.pressed.connect(_keep_playing)
	%Leave.pressed.connect(_leave_to_menu)


func _scene_changed() -> void:
	var scene := get_tree().current_scene
	practice_quiz = scene != null and scene.scene_file_path == "res://Scenes/Quiz_Screen.tscn"
	visible = practice_quiz or (scene != null and scene.scene_file_path.get_file().get_basename() in CourtBackdrop.TRIAL_SCENES)
	if visible:
		%Badge.visible = not practice_quiz
		%LeaveButton.text = "Leave quiz" if practice_quiz else "Leave trial"
		%Leave.text = %LeaveButton.text
		%Title.text = "Leave this practice quiz?" if practice_quiz else "Leave this trial?"
		%Stay.text = "Continue quiz" if practice_quiz else "Keep playing"
		_fit()
		if not practice_quiz:
			_show_health(Global.health)


func _fit() -> void:
	var viewport_size := get_viewport().get_visible_rect().size
	var zoom := clampf(viewport_size.y / 720.0, 0.85, 1.5)
	if Global.fontSize > 0:
		zoom *= 1.2
	zoom = minf(zoom, minf(viewport_size.x / 510.0, viewport_size.y / 360.0))
	if zoom > 0:
		$Layout.scale = Vector2.ONE * zoom
		$Layout.size = viewport_size / zoom


func _on_timeline_variable(info: Dictionary) -> void:
	if info.variable == "health" and Global.gameMode == 1:
		Global.health = int(info.new_value)


func _show_health(hp: int) -> void:
	if visible and hp < %Meter.value:
		if damage_flash:
			damage_flash.kill()
		%Health.modulate = Color.SALMON
		damage_flash = create_tween()
		damage_flash.tween_property(%Health, "modulate", Color.WHITE, 0.35)
	%Health.text = "HP  %d / %d" % [hp, Global.MAX_HEALTH]
	%Meter.max_value = Global.MAX_HEALTH
	%Meter.value = hp
	%Meter.self_modulate = Color.SALMON if hp <= 2 else Color.WHITE


func ask_to_leave() -> void:
	if not visible or prompt.visible or get_tree().paused or leaving:
		return
	_fit()
	previous_focus = get_viewport().gui_get_focus_owner()
	get_tree().paused = true
	bar.hide()
	prompt.show()
	%Stay.grab_focus()


func _keep_playing() -> void:
	if leaving:
		return
	prompt.hide()
	bar.show()
	get_tree().paused = false
	if is_instance_valid(previous_focus) and previous_focus != %LeaveButton and previous_focus.is_visible_in_tree():
		previous_focus.grab_focus()
	previous_focus = null


func _input(event: InputEvent) -> void:
	if prompt.visible and event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		_keep_playing()


func _leave_to_menu() -> void:
	if leaving or not prompt.visible:
		return
	leaving = true
	var exiting_trial := not practice_quiz
	var tree := get_tree()
	var error := tree.change_scene_to_file("res://Scenes/Main_Menu.tscn")
	if error == OK:
		# Free the old scene before ending Dialogic. Its timeline_ended listeners
		# would otherwise send the player on to the next part of the case.
		await tree.scene_changed
		if exiting_trial:
			if Dialogic.current_timeline != null:
				await Dialogic.end_timeline(true)
			EvidenceInventory.begin_case()
		Music.play_track("intro")
	leaving = false
	_keep_playing()
