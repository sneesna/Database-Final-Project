extends RefCounted

const SUSPECT := preload("res://Assets/sprites/suspect.png")

static func apply_to(dialogue) -> void:
	dialogue.portrait_framing = preload("res://Assets/sprites/court_portrait_framing.tres")
	dialogue.player_portrait = preload("res://Assets/sprites/player_def.png")
	dialogue.speaker_portraits.assign({
		"Judge": preload("res://Assets/sprites/judge.png"),
		"Wrong": preload("res://Assets/sprites/defense_def.png"),
		"Waites": preload("res://Assets/sprites/witness.png"),
		"Quest": SUSPECT,
	})
