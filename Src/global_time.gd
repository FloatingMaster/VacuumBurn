extends Node

var current_time: float = 0.0
var time_scale: float = 1.0 # Можно менять для ускорения/замедления игры

func _process(delta: float):
	current_time += delta * time_scale
