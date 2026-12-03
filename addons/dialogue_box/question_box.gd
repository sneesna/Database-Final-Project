extends Control

signal _answered(number: int)

const PortraitFraming := preload("res://addons/dialogue_box/portrait_framing.gd")
@export var player_portrait: Texture2D = preload("res://addons/dialogue_box/assets/character_placeholder.png")
@export var portrait_framing: PortraitFraming
@onready var _card: PanelContainer = %ChoiceCard
@onready var _buttons: VBoxContainer = %Answers
var _asking := false
var _previous_focus: Control


func _ready() -> void:
	# Inherited trial scenes need these anchors restored in the exported game.
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	resized.connect(_fit)
	visibility_changed.connect(_on_visibility_changed)
	_fit()


## Returns the chosen answer number (starting at 1), or -1 if cancelled or unavailable.
func ask(heading: String, prompt: String, options: Array, portrait: Texture2D = null, disabled_answers: Array = []) -> int:
	if _asking or not is_node_ready() or not is_inside_tree() or options.is_empty():
		return -1
	for option in options:
		if option == null or str(option).strip_edges().is_empty():
			return -1
	while _buttons.get_child_count() < options.size():
		var button := Button.new()
		button.theme_type_variation = &"CaseAnswer"
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		button.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		button.pressed.connect(_select.bind(_buttons.get_child_count() + 1))
		_buttons.add_child(button)

	var first: Button
	for index in _buttons.get_child_count():
		var button := _buttons.get_child(index) as Button
		button.visible = index < options.size()
		if button.visible:
			button.text = str(options[index])
			button.disabled = index + 1 in disabled_answers
			button.focus_mode = Control.FOCUS_NONE if button.disabled else Control.FOCUS_ALL
			if first == null and not button.disabled:
				first = button
	if first == null:
		return -1

	if portrait == null and heading.nocasecmp_to("You") == 0:
		portrait = player_portrait
	%PlayerPortrait.texture = portrait_framing.thumbnail_for(portrait) if portrait_framing and portrait else portrait
	%PlayerPortrait.visible = portrait != null
	%Heading.text = heading
	%Heading.get_parent().visible = not heading.is_empty() or portrait != null
	%Prompt.text = prompt
	_fit()
	_previous_focus = get_viewport().gui_get_focus_owner()
	_asking = true
	show()
	if not is_visible_in_tree():
		cancel()
		return -1
	first.grab_focus()
	%Scroll.set_deferred("scroll_vertical", 0)
	return await _answered


func _select(number: int) -> void:
	if can_process() and not _buttons.get_child(number - 1).disabled:
		_finish(number)


func cancel() -> void:
	_finish(-1)


func _finish(number: int) -> void:
	if not _asking:
		return
	_asking = false
	hide()
	if is_instance_valid(_previous_focus) and _previous_focus.is_visible_in_tree() and _previous_focus.focus_mode != Control.FOCUS_NONE:
		_previous_focus.grab_focus()
	_previous_focus = null
	_answered.emit(number)


func _on_visibility_changed() -> void:
	if not is_visible_in_tree():
		cancel()


func _exit_tree() -> void:
	cancel()


func _fit() -> void:
	var settings := get_node_or_null("/root/Global")
	var large_text := 0
	if settings != null and "fontSize" in settings:
		large_text = int(settings.fontSize)
	if settings != null and "font_on" in settings and "dyslexiaFont" in settings:
		theme.default_font = settings.dyslexiaFont if settings.font_on else null

	var compact := size.y < 500
	_card.anchor_left = 0.04 if compact else 0.08
	_card.anchor_right = 1.0 - _card.anchor_left
	if compact:
		_card.anchor_top = 0.22 if large_text > 0 else 0.18
		_card.anchor_bottom = 0.96
	else:
		_card.anchor_top = 0.14 if large_text > 0 else 0.18
		_card.anchor_bottom = 1.0 - _card.anchor_top
	%PlayerPortrait.custom_minimum_size = Vector2.ONE * clampf(size.y * 64.0 / 720.0, 32.0, 64.0)
	var font_size := maxi(clampi(roundi(size.y / 34.0), 16, 32), large_text)
	theme.default_font_size = font_size
	for button: Button in _buttons.get_children():
		button.custom_minimum_size.y = font_size * 2.1
