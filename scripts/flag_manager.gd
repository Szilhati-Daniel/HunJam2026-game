extends Node

var has_candle: bool = true
var has_rope: bool = true
var has_paint: bool = true

var entered_level1 := false
var entered_level2 := false
var entered_level3 := false

var player_health: int = 100

var altar_talk_flags := {
	"welcome": false,
	"after_level1": false,
	"after_candle": false,
	"after_level2": false,
	"after_rope": false,
	"after_level3": false,
	"after_paint": false
}

func _ready():
	reset()

func reset():
	has_candle = false
	has_rope = false
	has_paint = false
	player_health = 100
