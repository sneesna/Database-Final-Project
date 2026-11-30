extends CanvasLayer

const TRIAL_SCENES := [
	"Start_Game", "witness_game", "middle_game", "suspect_game", "end_game", "end_lose",
]


func _ready() -> void:
	layer = -100
	hide()
	var painting := TextureRect.new()
	painting.texture = preload("res://Assets/courtroom_bg.png")
	painting.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	painting.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	painting.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(painting)
	painting.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	get_tree().scene_changed.connect(_on_scene_changed)


func _on_scene_changed() -> void:
	# Keep the court visible while the old trial scene is removed and the next one loads.
	var scene := get_tree().current_scene
	if scene != null:
		visible = scene.scene_file_path.get_file().get_basename() in TRIAL_SCENES
