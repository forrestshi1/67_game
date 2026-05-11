class_name PerformerPanel
extends Control

var state: GameState

func bind(new_state: GameState) -> void:
	state = new_state
	state.changed.connect(Callable(self, "queue_redraw"))
	queue_redraw()

func _draw() -> void:
	if state == null:
		return
	draw_rect(Rect2(Vector2.ZERO, size), Color(0.0, 0.0, 0.0, 0.56))
	draw_rect(Rect2(1, 1, size.x - 2, size.y - 2), Color(0.05, 0.02, 0.02, 0.78), false, 1.0)
	_draw_label("空中飞人", Vector2(6, 10), 8)
	_draw_label(_risk_text(), Vector2(6, 22), 7)
	_draw_bar("Stress", state.aerialist.stress, Vector2(5, 38), Color(0.58, 0.05, 0.06, 1.0))
	_draw_bar("Panic", state.aerialist.panic, Vector2(5, 52), Color(0.04, 0.10, 0.27, 1.0))
	_draw_bar("Trust", state.aerialist.trust, Vector2(5, 66), Color(0.83, 0.58, 0.16, 1.0))

func _draw_bar(label: String, value: float, pos: Vector2, color: Color) -> void:
	_draw_label(label, pos, 6)
	draw_rect(Rect2(pos.x + 29, pos.y + 1, 42, 5), Color(0.02, 0.02, 0.02, 1.0))
	var width: float = clampf(value, 0.0, 100.0) / 100.0 * 42.0
	draw_rect(Rect2(pos.x + 29, pos.y + 1, width, 5), color)
	draw_rect(Rect2(pos.x + 29, pos.y + 1, 42, 5), Color(0.92, 0.76, 0.37, 0.45), false, 1.0)

func _draw_label(text: String, pos: Vector2, font_size: int) -> void:
	var font: Font = ThemeDB.get_fallback_font()
	draw_string(font, pos, text, HORIZONTAL_ALIGNMENT_LEFT, -1.0, font_size, Color(0.92, 0.76, 0.37, 1.0))

func _risk_text() -> String:
	if state.aerialist.panic > 82.0:
		return "即将失控"
	if state.aerialist.stress > 78.0:
		return "压力过高"
	if state.aerialist.trust < 35.0:
		return "不信任你"
	return "还能坚持"
