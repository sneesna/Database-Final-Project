extends AudioStreamPlayer

const TRACKS := {
	"intro": preload("res://Assets/audio/Intro.mp3"),
	"gameplay": preload("res://Assets/audio/GamePlay.mp3"),
	"confrontation": preload("res://Assets/audio/Confrontation.mp3"),
	"loss": preload("res://Assets/audio/LossScreen.mp3"),
	"victory": preload("res://Assets/audio/Victory.mp3"),
}

var current_track := ""

func play_track(track_name: String) -> void:
	if not TRACKS.has(track_name):
		push_warning("Unknown music track: %s" % track_name)
		return
	if current_track == track_name and playing:
		return
	current_track = track_name
	stream = TRACKS[track_name]
	if stream is AudioStreamMP3:
		stream.loop = true
	play()
