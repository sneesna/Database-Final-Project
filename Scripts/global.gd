extends Node

# PUT SETTINGS STUFF HERE TOO
var font_on = false
var font_btn = null
var dyslexiaFont = preload("res://Assets/fonts/comici.ttf")
var fontSize = 0 # 0 uses each control's normal text size
var masterVolume = 100.0 #Default is 100% I guess
var sfxVolume = 100.0

var music_off = false
var bgMusic_btn = true

var sfx_off = false
var sfx_btn = true

var blips_off = false
var blips_btn = true

# User ID defaults to 0 (guest)
var userID = 0

# Game mode default to 1 (sql injection variant 1)
var gameMode = 1

# How many total questions did you answer? for score, default 0
var questionsAns = 0

# Your health, default 5
var health = 5

# Score defaults to 0
var score = 0

const sfxSound = preload("res://Assets/audio/Old ROBLOX Splat Tripping Sound.mp3")
