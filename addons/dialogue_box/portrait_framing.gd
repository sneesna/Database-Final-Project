@tool
extends Resource

## Midpoint between the eyes in each original PNG, measured from its top left.
@export var eyes: Dictionary[Texture2D, Vector2] = {}


func scale_for(view_size: Vector2) -> float:
	return 0.48 * minf(view_size.x / 1280.0, view_size.y / 720.0)


func eye_height(view_size: Vector2) -> float:
	return roundf(view_size.y * 0.445)


func speaker_center(view_size: Vector2) -> float:
	var center := view_size.x * 0.165
	var art_scale := scale_for(view_size)
	# Leave room for the widest pose without moving the nameplate between speakers.
	for eye: Vector2 in eyes.values():
		center = maxf(center, view_size.x * 0.02 + eye.x * art_scale)
	return roundf(center)


func thumbnail_for(texture: Texture2D) -> Texture2D:
	if not eyes.has(texture):
		return texture
	var eye := eyes[texture]
	# Give every face the same crop, including room above the tallest ears.
	var headroom := 280.0
	for point: Vector2 in eyes.values():
		headroom = maxf(headroom, point.y + 12.0)
	var side := ceilf(maxf(560.0, headroom / 0.72))
	var top_left := (eye - Vector2(side * 0.5, headroom)).round()
	var frame := Rect2(top_left, Vector2.ONE * side)
	var crop := frame.intersection(Rect2(Vector2.ZERO, texture.get_size()))
	var thumbnail := AtlasTexture.new()
	thumbnail.atlas = texture
	thumbnail.region = crop
	thumbnail.margin = Rect2(crop.position - frame.position, frame.size - crop.size)
	thumbnail.filter_clip = true
	return thumbnail
