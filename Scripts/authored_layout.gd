extends Control

# Fit the menu artwork and its controls together when the window resizes.
func _ready() -> void:
	get_viewport().size_changed.connect(_fit_layout)
	_fit_layout()

func _fit_layout() -> void:
	var viewport_size := get_viewport_rect().size
	var design := Vector2(1920, 1080)
	var zoom := minf(viewport_size.x / design.x, viewport_size.y / design.y)
	set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
	size = design
	scale = Vector2.ONE * zoom
	position = (viewport_size - design * zoom) * 0.5
