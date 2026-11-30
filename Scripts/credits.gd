extends "res://Scripts/authored_layout.gd"


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	super()


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func _on_back_btn_pressed() -> void:
	Sfx.play()
	get_tree().change_scene_to_file("res://Scenes/Main_Menu.tscn")
