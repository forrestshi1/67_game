class_name ScanlineOverlay
extends Control

var _strength: float = 0.08
var strength: float = 0.08:
	set(value):
		_strength = value
		queue_redraw()
	get:
		return _strength

func _draw() -> void:
	for y in range(0, int(size.y), 3):
		draw_rect(Rect2(0, y, size.x, 1), Color(0.0, 0.0, 0.0, _strength))
	for y in range(1, int(size.y), 17):
		draw_rect(Rect2(0, y, size.x, 1), Color(0.88, 0.66, 0.20, _strength * 0.22))
