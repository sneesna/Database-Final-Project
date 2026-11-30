@tool
extends "res://addons/dialogic/Modules/Character/default_portrait.gd"

const FRAMING := preload("res://Assets/sprites/court_portrait_framing.tres")
@onready var portrait_root: Node2D = get_node(".")


func _ready() -> void:
	portrait_root.set_notify_local_transform(true)
	get_viewport().size_changed.connect(_frame_sprite, CONNECT_DEFERRED)


func _notification(what: int) -> void:
	if what == CanvasItem.NOTIFICATION_LOCAL_TRANSFORM_CHANGED and is_node_ready():
		_frame_sprite()


func _set_mirror(mirror: bool) -> void:
	super(mirror)
	_frame_sprite()


func _frame_sprite() -> void:
	if not is_node_ready():
		return
	var sprite: Sprite2D = $Portrait
	if not sprite.texture or is_zero_approx(portrait_root.scale.y):
		return
	var view := get_viewport().get_visible_rect().size
	var slot_scale := portrait_root.scale.y
	if sprite.texture.resource_path.begins_with("res://Assets/sprites/Small/"):
		# The court cast's offsets in Dialogic were placed on the 1920 x 1080 painting.
		# Dialogic scales the art on resize, but its character offsets stay in pixels.
		var offset_adjustment := portrait_root.position * (view.y / 1080.0 - 1.0)
		sprite.position = sprite.get_rect().size * Vector2(-0.5, -1) + offset_adjustment / slot_scale
		return
	if not FRAMING.eyes.has(sprite.texture):
		return
	var holder := get_parent()
	var stage := holder.get_parent() as DialogicNode_PortraitContainer if holder else null
	if stage == null:
		return

	# Dialogic scales the whole portrait to its stage slot. Frame the image
	# inside it so the actor still follows the slot and its entrance animation.
	var zoom: float = FRAMING.scale_for(view) / slot_scale
	var eyes: Vector2 = FRAMING.eyes[sprite.texture]
	if sprite.flip_h:
		eyes.x = sprite.texture.get_width() - eyes.x
	sprite.scale = Vector2.ONE * zoom
	var eye_offset: float = (FRAMING.eye_height(view) - stage.get_global_rect().end.y) / slot_scale
	sprite.position = Vector2(0, eye_offset) - eyes * zoom
