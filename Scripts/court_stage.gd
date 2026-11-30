class_name CourtStage
extends Control

enum Shot { COURT, WITNESS, SUSPECT }

const COURT := preload("res://Assets/courtroom_bg.png")
const STAND := preload("res://Assets/stand_bg.png")
const REVERSE_STAND := preload("res://Assets/stand_flipped_bg.png")
const FRAMING := preload("res://Assets/sprites/court_portrait_framing.tres")
const DialogueBox := preload("res://addons/dialogue_box/dialogue_box.gd")
const CAST := {
	"You": preload("res://Assets/sprites/player_def.png"),
	"Wrong": preload("res://Assets/sprites/defense_def.png"),
	"Judge": preload("res://Assets/sprites/judge.png"),
	"Witness": preload("res://Assets/sprites/witness.png"),
	"Suspect": preload("res://Assets/sprites/suspect.png"),
}

var _phase: Shot
var _shot: Shot
var _defendant: String
var _attorney: String
var _speaker := ""
var _pose: Texture2D


static func attach(parent: Node, dialogue: DialogueBox, phase: Shot, defendant_name := "Quest") -> void:
	var stage := CourtStage.new()
	stage.name = "CourtStage"
	stage.mouse_filter = Control.MOUSE_FILTER_IGNORE
	stage._phase = phase
	stage._shot = phase
	stage._defendant = defendant_name
	stage._attorney = "Wrong" if phase == Shot.SUSPECT else "You"
	parent.add_child(stage)
	parent.move_child(stage, 0)
	stage._fit_viewport()
	stage.get_viewport().size_changed.connect(stage._fit_viewport)
	if dialogue == null:
		return
	dialogue.show_speaker_portrait = false
	dialogue.dialogue_started.connect(stage._on_dialogue.bind(dialogue))
	dialogue.dialogue_finished.connect(stage._on_dialogue_finished)


func _fit_viewport() -> void:
	# Some courtroom scenes have a Node2D root, which has no layout rectangle.
	size = get_viewport_rect().size
	queue_redraw()


func _on_dialogue(dialogue: DialogueBox) -> void:
	_speaker = dialogue.char_name
	_pose = dialogue.char_image
	_shot = _phase
	match _speaker:
		"Judge":
			_shot = Shot.COURT
		"You", "Wrong":
			_attorney = _speaker
		_:
			if _speaker == _defendant:
				_shot = Shot.SUSPECT
				if _phase == Shot.COURT:
					_attorney = "Wrong"
			_speaker = "Suspect" if _shot == Shot.SUSPECT else "Witness"
	queue_redraw()


func _on_dialogue_finished() -> void:
	# Questions and evidence pickers stay over the stand between lines.
	_shot = _phase
	_speaker = ""
	_pose = null
	queue_redraw()


func _draw() -> void:
	if size.x <= 0 or size.y <= 0:
		return
	# All three paintings are 1920 x 1080. Keep the seats and actors together on resize.
	var canvas := COURT.get_size()
	var zoom := minf(size.x / canvas.x, size.y / canvas.y)
	draw_rect(Rect2(Vector2.ZERO, size), Color("#281a16"))
	draw_set_transform((size - canvas * zoom) * 0.5, 0, Vector2.ONE * zoom)
	match _shot:
		Shot.COURT:
			draw_texture(COURT, Vector2.ZERO)
			_actor("Judge", Vector2(960, 116), 0.32)
			_actor("Wrong", Vector2(308, 703), 0.55)
			_actor("You", Vector2(1590, 730), 0.51)
		Shot.WITNESS:
			draw_texture(STAND, Vector2.ZERO)
			_actor(_attorney, Vector2(580, 320), 0.66, 594)
			_actor("Witness", Vector2(1570, 638), 0.75)
		Shot.SUSPECT:
			draw_texture(REVERSE_STAND, Vector2.ZERO)
			_actor("Suspect", Vector2(350, 638), 0.75)
			_actor(_attorney, Vector2(1340, 320), 0.66, 594)


func _actor(role: String, eye_position: Vector2, actor_scale: float, desk_edge := INF) -> void:
	var texture: Texture2D = CAST[role]
	if _speaker == role and _pose and _pose != preload("res://addons/dialogue_box/assets/character_placeholder.png"):
		texture = _pose
	var image_size := texture.get_size()
	var eyes: Vector2 = FRAMING.eyes.get(texture, image_size * Vector2(0.5, 0.38))
	var top_left := eye_position - eyes * actor_scale
	# Only the part of the attorney above the painted desktop is visible.
	image_size.y = minf(image_size.y, (desk_edge - top_left.y) / actor_scale)
	draw_texture_rect_region(texture, Rect2(top_left, image_size * actor_scale), Rect2(Vector2.ZERO, image_size))
