@tool
extends Control
# dialogue box stuff

signal dialogue_started
signal line_started(index: int, text: String)
signal line_finished(index: int, text: String)
signal dialogue_finished
signal dialogue_cancelled

class Dialogue:
	signal ended(finished: bool)
	var speaker: String
	var lines: Array[String] = []
	var portrait: Texture2D
	var result: Variant = null
	var is_evidence_question := false
	var evidence_id := -1
	var open_picker: Node

	func end(finished: bool) -> void:
		result = finished
		ended.emit(finished)

const UI_SCENE = preload("res://addons/dialogue_box/dialogue_box_ui.tscn")
const PLAYER_PORTRAIT := preload("res://addons/dialogue_box/assets/character_placeholder.png")
const PortraitFraming := preload("res://addons/dialogue_box/portrait_framing.gd")
const FONT_VARIANTS = ["normal_font", "bold_font", "italics_font", "bold_italics_font", "mono_font"]
const FONT_SIZE_VARIANTS = ["normal_font_size", "bold_font_size", "italics_font_size", "bold_italics_font_size", "mono_font_size"]

@export_group("Dialogue")
@export var char_name = "Character"
@export_multiline var dialogue_lines: Array[String] = [
	"Hello! Welcome to the game.",
	"Press Next, Enter, or the gamepad accept button to keep going."
]
@export var char_image: Texture2D = PLAYER_PORTRAIT
## Default for "You". Pass a texture to start_dialogue to use a pose for one line.
@export var player_portrait: Texture2D = PLAYER_PORTRAIT
## Optional default pictures, keyed by the name on the dialogue box.
@export var speaker_portraits: Dictionary[String, Texture2D] = {}
@export var portrait_framing: PortraitFraming
## Turn off when the scene already draws the speaker on stage.
@export var show_speaker_portrait := true
@export var auto_start = true
# Set this to 0 to show all the text at once.
@export_range(0.0, 200.0, 1.0) var characters_per_second = 25.0
@export var advance_action: StringName = &"ui_accept"
@export var bbcode_enabled = true

@export_group("Appearance")
@export var background_texture: Texture2D = preload("res://addons/dialogue_box/assets/dialogue_background.png")
@export_range(12, 72) var text_font_size = 28
@export_range(12, 72) var name_font_size = 23
@export_range(12, 72) var button_font_size = 22
@export var reveal_text = "Show all"
@export var next_text = "Continue"
@export var close_text = "Continue"
@export var present_evidence_text = "Present evidence"

@export_group("Talking animation")
@export var animate_portrait = true
@export_range(0.0, 0.1, 0.005) var talk_squish = 0.025
# rotation is in degrees, keep it small
@export_range(0.0, 5.0, 0.1) var talk_rotation = 1.0

@export_group("Settings integration")
# settings from Global, if the project has it
@export var settings_path: NodePath = ^"/root/Global"
@export var click_sound_path: NodePath = ^"/root/Sfx"
@export var blips_off = false
@export var sfx_off = false
@export_range(0.0, 100.0) var masterVolume = 100.0
@export_range(0.0, 100.0) var sfxVolume = 100.0
@export var font_on = false
@export var dyslexiaFont: Font
@export var fontSize = 0

var current_line = 0
var is_typing = false
var char_index = 0
var is_active = false

var _ui: Control
var _layout_margins: MarginContainer
var _name_label: Label
var _name_box: PanelContainer
var _portrait: TextureRect
var _portrait_clip: Control
var _portrait_bounds: Dictionary[Texture2D, Rect2] = {}
var _header: HBoxContainer
var _panel: PanelContainer
var _content: MarginContainer
var _text: RichTextLabel
var _text_viewport: Control
var _next_button: Button
var _timer: Timer
var _blip: AudioStreamPlayer
var _pending: Array[Dialogue] = []
var _current: Dialogue
var _starting_dialogue = false
var _leaving_tree = false
var _generation = 0
var _parsed_text = ""
var _page_start := 0
var _page_end := 0
var _line_finished_emitted := false
var _effective_blips_off = false
var _effective_sfx_off = false
var _talk_time = 0.0
var _layout_queued = false
var _updating_layout = false
var _initial_fit_done = false


func _ready() -> void:
	_build_ui()
	# keep resize callbacks separate from building the UI
	if resized.is_connected(_update_layout):
		resized.disconnect(_update_layout)
	if not resized.is_connected(_queue_layout):
		resized.connect(_queue_layout)
	if not _header.resized.is_connected(_queue_layout):
		_header.resized.connect(_queue_layout)
	if not _text_viewport.resized.is_connected(_refresh_page_layout):
		_text_viewport.resized.connect(_refresh_page_layout, CONNECT_DEFERRED)
	if not Engine.is_editor_hint() and not get_viewport().size_changed.is_connected(_fit_to_screen):
		get_viewport().size_changed.connect(_fit_to_screen)
	update_settings()
	set_process(false)
	if Engine.is_editor_hint():
		_update_preview()
		_fit_to_screen.call_deferred()
		return
	mouse_filter = Control.MOUSE_FILTER_PASS
	_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	_fit_to_screen()
	_timer.timeout.connect(_on_type_timer_timeout)
	_next_button.pressed.connect(_on_next_button_pressed)
	visibility_changed.connect(_on_visibility_changed)
	if not _pending.is_empty():
		_play_next_dialogue()
	elif auto_start:
		start_dialogue(char_name, dialogue_lines, char_image)
	else:
		hide()


func _fit_to_screen() -> void:
	if not is_inside_tree():
		return
	if not _initial_fit_done:
		_initial_fit_done = true
		# Some scenes place the box under a scaled control or background sprite.
		top_level = true
		set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT, Control.PRESET_MODE_KEEP_SIZE)
		position = Vector2.ZERO
		scale = Vector2.ONE
		rotation = 0.0
	var screen_size = get_viewport_rect().size
	if Engine.is_editor_hint():
		screen_size = Vector2(
			ProjectSettings.get_setting("display/window/size/viewport_width", 1152),
			ProjectSettings.get_setting("display/window/size/viewport_height", 648)
		)
	if size != screen_size:
		size = screen_size
	update_settings()


func _queue_layout() -> void:
	if _layout_queued or _updating_layout or not is_inside_tree():
		return
	_layout_queued = true
	_update_layout.call_deferred()


func _update_preview() -> void:
	_name_label.text = char_name
	_text.text = dialogue_lines[0] if not dialogue_lines.is_empty() else ""
	_set_portrait(char_image)
	_name_box.visible = not char_name.strip_edges().is_empty()
	_header.visible = _name_box.visible


func _process(delta: float) -> void:
	if Engine.is_editor_hint():
		return
	if not animate_portrait or not is_typing or not is_active or not is_visible_in_tree() or _portrait.texture == null:
		_reset_portrait()
		return
	# a little squish and tilt while the text is appearing
	_talk_time += delta * 10.0
	var squish = sin(_talk_time) * talk_squish
	_portrait.scale = Vector2(1.0 + squish, 1.0 - squish)
	_portrait.rotation_degrees = sin(_talk_time * 0.5) * talk_rotation


func _reset_portrait() -> void:
	_talk_time = 0.0
	if is_instance_valid(_portrait):
		_portrait.scale = Vector2.ONE
		_portrait.rotation_degrees = 0.0


func _set_portrait(texture: Texture2D) -> void:
	_portrait.texture = texture
	_portrait.visible = show_speaker_portrait and texture != null


func _bounds_for(texture: Texture2D) -> Rect2:
	if _portrait_bounds.has(texture):
		return _portrait_bounds[texture]
	# A pose can have transparent padding around the character.
	var bounds := Rect2(Vector2.ZERO, texture.get_size())
	var image := texture.get_image()
	if image != null and (not image.is_compressed() or image.decompress() == OK):
		var ink := image.get_used_rect()
		if ink.has_area():
			bounds = Rect2(ink)
	_portrait_bounds[texture] = bounds
	return bounds


func _build_ui() -> void:
	# Add the layout for both the scene and the custom DialogueBox node.
	_ui = get_node_or_null("UI")
	# an editor script reload can leave the old layout behind
	if _ui != null and (not _ui.has_node("%TextViewport") or not _ui.has_node("%PortraitClip")):
		remove_child(_ui)
		_ui.queue_free()
		_ui = null
	if _ui == null:
		_ui = UI_SCENE.instantiate()
		add_child(_ui)
	_layout_margins = _ui.get_node("%LayoutMargins")
	_name_label = _ui.get_node("%NameLabel")
	_name_box = _ui.get_node("%NameBox")
	_portrait = _ui.get_node("%Portrait")
	_portrait_clip = _ui.get_node("%PortraitClip")
	_header = _ui.get_node("%Header")
	_panel = _ui.get_node("%Panel")
	_content = _ui.get_node("%Content")
	_text = _ui.get_node("%DialogueText")
	_text_viewport = _ui.get_node("%TextViewport")
	_next_button = _ui.get_node("%NextButton")
	_timer = _ui.get_node("TypeTimer")
	_blip = _ui.get_node("BlipSFX")
	for box: PanelContainer in [_panel, _name_box]:
		var frame := box.get_theme_stylebox("panel").duplicate() as StyleBoxTexture
		frame.texture = background_texture
		box.add_theme_stylebox_override("panel", frame)
	_text.bbcode_enabled = bbcode_enabled
	# keyboard input is handled below
	_next_button.action_mode = BaseButton.ACTION_MODE_BUTTON_PRESS


func _update_layout() -> void:
	_layout_queued = false
	if _updating_layout or not is_inside_tree():
		return
	# wait for initialization; never rebuild nodes from a resize callback
	if not is_instance_valid(_layout_margins) or not is_instance_valid(_portrait) or not is_instance_valid(_panel) or not is_instance_valid(_header):
		return
	_updating_layout = true
	var ui_scale := clampf(minf(size.x / 1280.0, size.y / 720.0), 0.60, 1.20)
	var side := roundi(clampf(size.x * 0.05, 12, 112))
	if not show_speaker_portrait:
		# Center the paper between actors who are already on the stage.
		side = maxi(side, roundi(minf(size.x * 0.22, (size.x - 600.0) * 0.5)))
	var bottom := roundi(clampf(size.y * 0.04, 8, 44))
	_layout_margins.add_theme_constant_override("margin_left", side)
	_layout_margins.add_theme_constant_override("margin_right", side)
	_layout_margins.add_theme_constant_override("margin_top", 0)
	_layout_margins.add_theme_constant_override("margin_bottom", bottom)

	var panel_height := roundi(clampf(size.y * 0.23, 106, 224))
	_panel.custom_minimum_size.y = panel_height
	var text_inset := roundi(34 * ui_scale)
	var vertical_inset := roundi(22 * ui_scale)
	_content.add_theme_constant_override("margin_left", text_inset)
	_content.add_theme_constant_override("margin_right", text_inset)
	_content.add_theme_constant_override("margin_top", vertical_inset)
	_content.add_theme_constant_override("margin_bottom", vertical_inset)

	var portrait_center := portrait_framing.speaker_center(size) if portrait_framing else roundf(size.x * 0.165)
	var font := _name_label.get_theme_font("font")
	var name_width := font.get_string_size(_name_label.text, HORIZONTAL_ALIGNMENT_LEFT, -1, _name_label.get_theme_font_size("font_size")).x
	var name_padding := _name_box.get_theme_stylebox("panel").get_minimum_size().x
	var badge_width := minf(size.x - 2 * side, maxf(144 * ui_scale, ceilf(name_width) + name_padding + 4))
	_name_box.custom_minimum_size.x = badge_width
	_ui.get_node("%NameInset").custom_minimum_size.x = maxi(0, roundi(portrait_center - side - badge_width * 0.5)) if show_speaker_portrait else 0

	var panel_top := size.y - bottom - panel_height
	_portrait_clip.size = Vector2(size.x, panel_top)
	if portrait_framing and portrait_framing.eyes.has(_portrait.texture):
		var art_scale := portrait_framing.scale_for(size)
		var eye := portrait_framing.eyes[_portrait.texture] * art_scale
		_portrait.size = _portrait.texture.get_size() * art_scale
		_portrait.position = (Vector2(portrait_center, portrait_framing.eye_height(size)) - eye).round()
		_portrait.pivot_offset = eye
	elif _portrait.texture != null:
		var bounds := _bounds_for(_portrait.texture)
		var portrait_width := minf(size.x * 0.28, size.y * 0.50)
		var portrait_top := roundf(size.y * 0.28)
		var scale_factor := minf(portrait_width / bounds.size.x, (size.y - portrait_top - bottom) / bounds.size.y)
		_portrait.size = _portrait.texture.get_size() * scale_factor
		_portrait.position = (Vector2(portrait_center - bounds.size.x * scale_factor * 0.5, portrait_top) - bounds.position * scale_factor).round()
		_portrait.pivot_offset = _portrait.size * Vector2(0.5, 1.0)
	_refresh_page_layout.call_deferred()
	_updating_layout = false


# Call this after changing the font or sound settings.
func update_settings() -> void:
	if not is_instance_valid(_ui):
		return
	var settings = get_node_or_null(settings_path) if not settings_path.is_empty() else null
	var use_font = bool(_setting(settings, &"font_on", font_on))
	var selected_font = _setting(settings, &"dyslexiaFont", dyslexiaFont)
	var selected_size = int(_setting(settings, &"fontSize", fontSize))
	_update_sound_settings()
	for control in [_name_label, _next_button]:
		if use_font and selected_font is Font:
			control.add_theme_font_override("font", selected_font)
		else:
			control.remove_theme_font_override("font")
	for variant in FONT_VARIANTS:
		if use_font and selected_font is Font:
			_text.add_theme_font_override(variant, selected_font)
		else:
			_text.remove_theme_font_override(variant)
	_update_font_sizes(selected_size)
	if _initial_fit_done:
		_queue_layout()


func _update_font_sizes(selected_size: int) -> void:
	var ui_scale := clampf(minf(size.x / 1280.0, size.y / 720.0), 0.6, 1.0)
	var body_size := roundi(text_font_size * ui_scale)
	var label_size := roundi(name_font_size * ui_scale)
	var cue_size := roundi(button_font_size * ui_scale)
	if selected_size > 0:
		var preferred_size := roundi(selected_size * ui_scale)
		body_size = maxi(preferred_size, roundi(body_size * 1.2))
		label_size = maxi(preferred_size, label_size)
		cue_size = maxi(preferred_size, cue_size)
	_name_label.add_theme_font_size_override("font_size", label_size)
	_next_button.add_theme_font_size_override("font_size", maxi(18, cue_size))
	for variant in FONT_SIZE_VARIANTS:
		_text.add_theme_font_size_override(variant, body_size)


func _update_sound_settings() -> void:
	var settings = get_node_or_null(settings_path) if not settings_path.is_empty() else null
	_effective_blips_off = bool(_setting(settings, &"blips_off", blips_off))
	_effective_sfx_off = bool(_setting(settings, &"sfx_off", sfx_off))
	var master = clampf(float(_setting(settings, &"masterVolume", masterVolume)), 0.0, 100.0)
	var sfx = clampf(float(_setting(settings, &"sfxVolume", sfxVolume)), 0.0, 100.0)
	_blip.volume_linear = (master / 100.0) * (sfx / 100.0)
	if _effective_blips_off or _effective_sfx_off or is_zero_approx(_blip.volume_linear):
		_blip.stop()
	_blip.bus = &"SFX" if AudioServer.get_bus_index(&"SFX") >= 0 else &"Master"


func _setting(settings: Node, property: StringName, fallback: Variant) -> Variant:
	if is_instance_valid(settings) and property in settings:
		var value = settings.get(property)
		if value != null:
			return value
	return fallback


# wait your turn if another speaker is talking
func start_dialogue(new_name: String, new_lines: Array, new_image: Texture2D = null) -> bool:
	return await _queue_dialogue(Dialogue.new(), new_name, new_lines, new_image)


## Shows a question and returns the presented exhibit ID, or -1 when cancelled.
func ask_for_evidence(speaker: String, question: String, portrait: Texture2D = null) -> int:
	var dialogue := Dialogue.new()
	dialogue.is_evidence_question = true
	await _queue_dialogue(dialogue, speaker, [question], portrait)
	return dialogue.evidence_id


func _queue_dialogue(dialogue: Dialogue, new_name: String, new_lines: Array, new_image: Texture2D) -> bool:
	if _leaving_tree:
		return false
	dialogue.speaker = new_name
	for line in new_lines:
		dialogue.lines.append(str(line))
	dialogue.portrait = new_image
	if new_image == null and not new_name.is_empty():
		dialogue.portrait = player_portrait if new_name.nocasecmp_to("You") == 0 else speaker_portraits.get(new_name)
	_pending.append(dialogue)
	if is_node_ready():
		if is_active:
			_update_prompt()
		else:
			_play_next_dialogue()
	# an empty dialogue can finish right away
	if dialogue.result != null:
		return dialogue.result
	return await dialogue.ended


func _play_next_dialogue() -> void:
	if _starting_dialogue or _current != null:
		return
	_starting_dialogue = true
	while _current == null and not _pending.is_empty():
		_current = _pending.pop_front()
		_show_dialogue(_current)
	_starting_dialogue = false


func _show_dialogue(dialogue: Dialogue) -> void:
	char_name = dialogue.speaker
	dialogue_lines = dialogue.lines
	char_image = dialogue.portrait
	_generation += 1
	var generation = _generation
	_stop_typing()
	current_line = 0
	_name_label.text = char_name
	_name_box.visible = not char_name.strip_edges().is_empty()
	_set_portrait(char_image)
	_header.visible = _name_box.visible
	_text.bbcode_enabled = bbcode_enabled
	is_active = true
	show()
	dialogue_started.emit()
	if generation != _generation or not is_active:
		return
	if dialogue_lines.is_empty():
		finish_dialogue()
		return
	show_current_line()


func show_current_line() -> void:
	if not is_active:
		return
	if current_line < 0 or current_line >= dialogue_lines.size():
		finish_dialogue()
		return
	_generation += 1
	_stop_typing()
	update_settings()
	_text.text = dialogue_lines[current_line]
	_parsed_text = _text.get_parsed_text()
	_page_start = 0
	_line_finished_emitted = false
	_start_page()


func _start_page() -> void:
	char_index = _page_start
	_text.visible_characters = char_index
	is_typing = true
	_update_prompt()
	_measure_page()
	var generation = _generation
	if _page_start == 0:
		line_started.emit(current_line, dialogue_lines[current_line])
	# A connected signal might have started a different conversation.
	if generation != _generation or not is_active or not is_typing:
		return
	if characters_per_second <= 0.0 or char_index >= _page_end:
		reveal_current_line()
	else:
		set_process(true)
		_timer.start(1.0 / characters_per_second)


func _measure_page() -> void:
	# Move the fully shaped text behind a clip so BBCode spans may cross page breaks.
	var count := _text.get_line_count()
	if count == 0 or _text.get_total_character_count() == 0:
		_page_end = 0
		_text.position.y = 0
		return
	var first := maxi(0, _text.get_character_line(_page_start))
	var top := _text.get_line_offset(first)
	var bottom := top + _text_viewport.size.y
	var next := first + 1
	while next < count and _text.get_line_offset(next) + _text.get_line_height(next) <= bottom:
		next += 1
	_page_end = _text.get_line_range(next).x if next < count else _text.get_total_character_count()
	_text.position.y = -top


func _refresh_page_layout() -> void:
	if Engine.is_editor_hint() or not is_active or _current == null:
		return
	_measure_page()
	if (is_typing and char_index >= _page_end) or (not is_typing and char_index != _page_end):
		_finish_page()


func next_line() -> void:
	if not is_active or not is_visible_in_tree():
		return
	if is_typing:
		reveal_current_line()
	elif _page_end < _text.get_total_character_count():
		_page_start = _page_end
		_start_page()
	elif current_line + 1 < dialogue_lines.size():
		current_line += 1
		show_current_line()
	elif _current.is_evidence_question:
		if _current.open_picker == null:
			_pick_evidence(_current)
	else:
		finish_dialogue()


func _pick_evidence(question: Dialogue) -> void:
	var inventory := get_node_or_null("/root/EvidenceInventory")
	if inventory == null:
		push_warning("This dialogue question needs the EvidenceInventory autoload.")
		_end_dialogue(true)
		return
	question.open_picker = inventory
	var picked_id: int = await inventory.prompt_for_evidence()
	if not is_active or _current != question:
		return
	question.open_picker = null
	question.evidence_id = picked_id
	_end_dialogue(picked_id < 0)


func reveal_current_line() -> void:
	if not is_active or not is_typing:
		return
	_finish_page()


func _finish_page() -> void:
	_stop_typing()
	char_index = _page_end
	_text.visible_characters = char_index
	_update_prompt()
	if char_index >= _text.get_total_character_count() and not _line_finished_emitted:
		_line_finished_emitted = true
		line_finished.emit(current_line, dialogue_lines[current_line])


# close the dialogue and stop the sound
func finish_dialogue() -> void:
	_end_dialogue(false)


func cancel_dialogue() -> void:
	var skipped = _pending
	_pending = []
	if is_active:
		_end_dialogue(true)
	elif _current != null:
		# a finished signal can cancel the queue between speakers
		hide()
	for dialogue in skipped:
		dialogue.end(false)


func _end_dialogue(cancelled: bool) -> void:
	if not is_active:
		return
	_generation += 1
	is_active = false
	if is_instance_valid(_current.open_picker):
		_current.open_picker.cancel_evidence_prompt()
		_current.open_picker = null
	_stop_typing()
	if _pending.is_empty():
		if _next_button.has_focus():
			_next_button.release_focus()
		hide()
	if cancelled:
		dialogue_cancelled.emit()
	else:
		dialogue_finished.emit()
	_current.end(not cancelled)
	_current = null
	_play_next_dialogue()


func _stop_typing() -> void:
	is_typing = false
	set_process(false)
	_reset_portrait()
	_timer.stop()
	_blip.stop()


func _on_type_timer_timeout() -> void:
	if not is_typing:
		return
	if not is_active or not is_visible_in_tree():
		cancel_dialogue()
		return
	char_index = mini(char_index + 1, _page_end)
	_text.visible_characters = char_index
	_update_sound_settings()
	# no blips for spaces or BBCode tags
	if not _effective_blips_off and not _effective_sfx_off and char_index % 2 == 0:
		if char_index <= _parsed_text.length() and not _parsed_text[char_index - 1].strip_edges().is_empty():
			_blip.pitch_scale = randf_range(0.92, 1.12)
			_blip.play()
	if char_index >= _page_end:
		reveal_current_line()


func _update_prompt() -> void:
	var last_page := _page_end >= _text.get_total_character_count()
	var last_line = last_page and current_line == dialogue_lines.size() - 1 and _pending.is_empty()
	var evidence_question := _current != null and _current.is_evidence_question
	var prompt = close_text if last_line else next_text
	if evidence_question and last_page:
		prompt = present_evidence_text
	if is_typing:
		prompt = reveal_text
	# Reserve the action width throughout a question so its final page doesn't rewrap.
	var width := _next_button.custom_minimum_size.y
	if evidence_question:
		var font := _next_button.get_theme_font("font")
		var label_width := font.get_string_size(tr(present_evidence_text), HORIZONTAL_ALIGNMENT_LEFT, -1, _next_button.get_theme_font_size("font_size")).x
		width = maxf(width, ceilf(label_width) + _next_button.get_theme_stylebox("normal").get_minimum_size().x)
	_next_button.text = tr(present_evidence_text) if evidence_question and last_page and not is_typing else "›"
	if _next_button.custom_minimum_size.x != width:
		_next_button.custom_minimum_size.x = width
		# Instant text needs the new column width before it signals that the line is complete.
		_text_viewport.get_parent().notification(Container.NOTIFICATION_SORT_CHILDREN)
	_next_button.tooltip_text = tr(prompt)
	_next_button.accessibility_name = tr(prompt)


func _on_next_button_pressed() -> void:
	if not is_active or _current.open_picker != null:
		return
	update_settings()
	var click_sound = get_node_or_null(click_sound_path) if not click_sound_path.is_empty() else null
	if not _effective_sfx_off and is_instance_valid(click_sound) and click_sound.has_method("play"):
		click_sound.call("play")
	next_line()


func _gui_input(event: InputEvent) -> void:
	if not (event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT and event.pressed):
		return
	if Engine.is_editor_hint() or not is_active or not can_process() or _current.is_evidence_question:
		return
	# Consume the press before the next line can open an answer or evidence UI.
	accept_event()
	_on_next_button_pressed()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		return
	if Engine.is_editor_hint() or not is_active or not is_visible_in_tree() or _current.open_picker != null:
		return
	# the button already handles accept when focused, so do not advance twice
	if _next_button.has_focus() and event.is_action(&"ui_accept"):
		return
	var action_pressed = advance_action != &"" and InputMap.has_action(advance_action) and event.is_action_pressed(advance_action)
	# allow the gamepad A button with the default action too
	if advance_action == &"ui_accept" and event is InputEventJoypadButton:
		action_pressed = action_pressed or (event.button_index == JOY_BUTTON_A and event.pressed)
	if action_pressed and not event.is_echo():
		get_viewport().set_input_as_handled()
		_on_next_button_pressed()


func _on_visibility_changed() -> void:
	if not is_visible_in_tree() and (is_active or not _pending.is_empty()):
		cancel_dialogue()


func _exit_tree() -> void:
	_leaving_tree = true
	cancel_dialogue()
	_leaving_tree = false
