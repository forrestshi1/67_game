class_name StageView
extends Node2D

const BLACK = Color(0.0, 0.0, 0.0, 1.0)
const DARK_RED = Color(0.22, 0.02, 0.03, 1.0)
const GOLD = Color(0.83, 0.58, 0.16, 1.0)
const DEEP_BLUE = Color(0.02, 0.06, 0.16, 1.0)
const PALE_GOLD = Color(0.95, 0.76, 0.28, 1.0)
const BONE = Color(0.62, 0.61, 0.52, 1.0)
const DULL_CLOTH = Color(0.18, 0.21, 0.18, 1.0)
const AERIAL_SKIN = Color(0.62, 0.49, 0.40, 1.0)
const AERIAL_GREEN = Color(0.12, 0.30, 0.22, 1.0)
const AERIAL_DARK = Color(0.03, 0.04, 0.04, 1.0)
const AERIAL_HAIR = Color(0.05, 0.06, 0.05, 1.0)
const AERIAL_TRIM = Color(0.58, 0.50, 0.34, 1.0)

var state: GameState
var flicker: float = 0.0
var noise_seed: float = 0.0

func bind(new_state: GameState) -> void:
	state = new_state
	state.changed.connect(Callable(self, "queue_redraw"))

func _process(delta: float) -> void:
	flicker += delta * 11.0
	noise_seed += delta * 17.0
	queue_redraw()

func _draw() -> void:
	if state == null:
		return
	draw_rect(Rect2(Vector2.ZERO, Vector2(320, 180)), BLACK)
	_draw_backdrop()
	_draw_phase_context()
	if _has_audience():
		_draw_audience()
	_draw_spotlight()
	_draw_stage()
	_draw_performers()
	_draw_curtain()
	_draw_anomaly()

func _draw_backdrop() -> void:
	if state.chapter_phase == "backstage":
		draw_rect(Rect2(0, 0, 320, 140), Color(0.03, 0.04, 0.05, 1.0))
		draw_rect(Rect2(0, 104, 320, 34), Color(0.08, 0.02, 0.02, 1.0))
		for x in range(18, 310, 34):
			draw_rect(Rect2(x, 18, 3, 98), Color(0.22, 0.14, 0.04, 0.65))
		draw_rect(Rect2(210, 24, 58, 64), Color(0.01, 0.01, 0.01, 0.9))
		draw_rect(Rect2(214, 28, 50, 56), Color(0.08, 0.08, 0.07, 0.65))
		return
	if state.chapter_phase == "control_room":
		draw_rect(Rect2(0, 0, 320, 140), Color(0.01, 0.03, 0.07, 1.0))
		for y in range(18, 106, 15):
			draw_line(Vector2(0, y), Vector2(320, y + sin(noise_seed * 0.02 + y) * 3.0), Color(0.18, 0.11, 0.03, 0.35), 1.0)
		draw_rect(Rect2(22, 26, 78, 42), Color(0.0, 0.0, 0.0, 0.84))
		draw_rect(Rect2(218, 18, 70, 54), Color(0.0, 0.0, 0.0, 0.84))
		return
	draw_rect(Rect2(0, 0, 320, 116), DEEP_BLUE)
	draw_rect(Rect2(0, 92, 320, 28), Color(0.04, 0.0, 0.01, 1.0))
	draw_colored_polygon(PackedVector2Array([
		Vector2(0, 0), Vector2(52, 0), Vector2(40, 112), Vector2(0, 132)
	]), DARK_RED)
	draw_colored_polygon(PackedVector2Array([
		Vector2(320, 0), Vector2(268, 0), Vector2(280, 112), Vector2(320, 132)
	]), DARK_RED)
	for i in range(7):
		var x: int = 36 + i * 42
		var height: float = 18.0 + sin(noise_seed * 0.2 + i) * 5.0
		draw_rect(Rect2(x, 22, 2, 92 + height), Color(0.36, 0.20, 0.05, 0.65))
	draw_line(Vector2(34, 39), Vector2(286, 39), Color(0.40, 0.27, 0.07, 1.0), 1.0)

func _draw_phase_context() -> void:
	if state.chapter_phase == "backstage":
		draw_rect(Rect2(0, 136, 320, 44), Color(0.02, 0.01, 0.01, 1.0))
		draw_rect(Rect2(24, 112, 44, 16), Color(0.13, 0.07, 0.03, 1.0))
		draw_rect(Rect2(72, 116, 30, 12), Color(0.07, 0.04, 0.03, 1.0))
		draw_line(Vector2(222, 30), Vector2(244, 78), Color(0.36, 0.29, 0.11, 0.8), 1.0)
		draw_line(Vector2(252, 30), Vector2(236, 78), Color(0.36, 0.29, 0.11, 0.8), 1.0)
	if state.chapter_phase == "control_room":
		draw_rect(Rect2(0, 120, 320, 60), Color(0.0, 0.0, 0.0, 1.0))
		draw_rect(Rect2(42, 98, 236, 40), Color(0.06, 0.04, 0.03, 1.0))
		for i in range(9):
			var x: int = 56 + i * 24
			var lit: bool = i % 3 == 0 or state.anomaly > 40.0
			draw_circle(Vector2(x, 112), 3.0, PALE_GOLD if lit else Color(0.12, 0.04, 0.03, 1.0))
		draw_rect(Rect2(84, 124, 20, 7), DARK_RED)
		draw_rect(Rect2(142, 121, 38, 10), Color(0.08, 0.08, 0.06, 1.0))

func _has_audience() -> bool:
	return state.chapter_phase == "main_stage" or state.chapter_phase == "high_wire" or state.chapter_phase == "ending"

func _draw_audience() -> void:
	var snap: Dictionary = state.audience.snapshot()
	var mood_color: Color = Color(0.12, 0.08, 0.05, 1.0)
	if snap["dominant"] == "恐惧":
		mood_color = Color(0.02, 0.04, 0.13, 1.0)
	elif snap["dominant"] == "狂热":
		mood_color = Color(0.28, 0.02, 0.02, 1.0)
	elif snap["dominant"] == "欢呼":
		mood_color = Color(0.24, 0.15, 0.03, 1.0)
	draw_rect(Rect2(0, 118, 320, 18), mood_color)
	for i in range(40):
		var x: int = i * 8 + int(sin(i * 3.1) * 2.0)
		var h: int = 5 + int(absf(sin(i * 1.7 + noise_seed * 0.04)) * 7.0)
		var eye: bool = state.anomaly > 55.0 and i % 5 == 0
		draw_rect(Rect2(x, 130 - h, 5, h), BLACK)
		if eye:
			draw_rect(Rect2(x + 1, 128 - h, 1, 1), PALE_GOLD)

func _draw_spotlight() -> void:
	if state.mode != "show" and state.mode != "choice":
		return
	var intensity: float = 0.74 + sin(flicker) * 0.03
	if state.anomaly > 35.0:
		intensity += sin(flicker * 2.7) * state.anomaly * 0.002
	var color: Color = state.spotlight_color
	var head: Vector2 = Vector2(state.spotlight_x, 12)
	var pool: Vector2 = Vector2(state.spotlight_x, 116)
	for i in range(3):
		var spread: float = 28.0 + i * 14.0
		var top_width: float = 3.0 + i * 3.0
		var layer: Color = Color(color.r, color.g, color.b, clampf((0.24 - i * 0.055) * intensity, 0.04, 0.28))
		draw_colored_polygon(PackedVector2Array([
			head + Vector2(-top_width, 0),
			head + Vector2(top_width, 0),
			pool + Vector2(spread, 8),
			pool + Vector2(-spread, 8)
		]), layer)
	draw_rect(Rect2(state.spotlight_x - 7, 6, 14, 5), Color(0.10, 0.07, 0.02, 1.0))
	draw_line(Vector2(state.spotlight_x, 0), Vector2(state.spotlight_x, 6), Color(0.45, 0.32, 0.09, 0.9), 1.0)
	_draw_ellipse(pool + Vector2(0, 8), Vector2(48, 17), Color(color.r, color.g, color.b, 0.20 * intensity))
	_draw_ellipse(pool + Vector2(0, 8), Vector2(27, 9), Color(color.r, color.g, color.b, 0.16 * intensity))

func _draw_ellipse(center: Vector2, radius: Vector2, color: Color) -> void:
	var points: PackedVector2Array = PackedVector2Array()
	for i in range(24):
		var angle: float = TAU * float(i) / 24.0
		points.append(center + Vector2(cos(angle) * radius.x, sin(angle) * radius.y))
	draw_colored_polygon(points, color)

func _draw_stage() -> void:
	if state.chapter_phase == "backstage" or state.chapter_phase == "control_room":
		return
	draw_rect(Rect2(0, 136, 320, 44), Color(0.03, 0.0, 0.0, 1.0))
	draw_rect(Rect2(28, 126, 264, 12), Color(0.20, 0.02, 0.02, 1.0))
	for x in range(30, 292, 18):
		draw_rect(Rect2(x, 127, 12, 1), Color(0.56, 0.36, 0.07, 0.85))
	var wire_y: float = 48.0 + sin(state.show_time * 1.1) * (1.0 + state.aerialist.panic * 0.035)
	if state.machine_engaged:
		wire_y -= 2.0
	draw_line(Vector2(56, wire_y), Vector2(266, wire_y + sin(state.show_time) * 2.0), Color(0.74, 0.56, 0.20, 1.0), 1.0)
	draw_rect(Rect2(52, wire_y - 10, 4, 88), Color(0.05, 0.03, 0.02, 1.0))
	draw_rect(Rect2(264, wire_y - 10, 4, 88), Color(0.05, 0.03, 0.02, 1.0))

func _draw_performers() -> void:
	if state.chapter_phase == "backstage":
		_draw_aerialist_ground(Vector2(170, 122))
		_draw_ringmaster(Vector2(244, 122))
		_draw_clown(Vector2(82, 124), true)
		return
	if state.chapter_phase == "control_room":
		_draw_player_hands()
		_draw_clown(Vector2(262, 120), false)
		return
	var wire_y: float = 48.0 + sin(state.show_time * 1.1) * (1.0 + state.aerialist.panic * 0.035)
	var aerialist_pos: Vector2 = Vector2(state.get_aerialist_x(), wire_y - 5.0 + maxf(state.aerialist.panic - 70.0, 0.0) * 0.25)
	var shake: float = sin(flicker * 1.6) * state.aerialist.panic * 0.018
	_draw_aerialist_air(aerialist_pos + Vector2(shake, 0))
	_draw_ringmaster(Vector2(236, 116))
	_draw_clown(Vector2(68, 120), false)

func _draw_aerialist_ground(pos: Vector2) -> void:
	var head: Vector2 = pos + Vector2(0, -31)
	_draw_aerialist_head(head, false)
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(-5, -25),
		pos + Vector2(5, -25),
		pos + Vector2(4, -12),
		pos + Vector2(-4, -12)
	]), AERIAL_DARK)
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(-4, -23),
		pos + Vector2(4, -23),
		pos + Vector2(3, -14),
		pos + Vector2(0, -10),
		pos + Vector2(-3, -14)
	]), AERIAL_GREEN)
	draw_line(pos + Vector2(-3, -20), pos + Vector2(3, -20), AERIAL_TRIM, 1.0)
	draw_line(pos + Vector2(0, -21), pos + Vector2(0, -13), AERIAL_TRIM, 1.0)
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(-4, -12),
		pos + Vector2(-12, -6),
		pos + Vector2(-5, -3),
		pos + Vector2(0, -10)
	]), AERIAL_GREEN)
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(4, -12),
		pos + Vector2(11, -7),
		pos + Vector2(5, -3),
		pos + Vector2(0, -10)
	]), AERIAL_GREEN)
	draw_line(pos + Vector2(-5, -19), pos + Vector2(-12, -14), AERIAL_DARK, 3.0)
	draw_line(pos + Vector2(5, -19), pos + Vector2(12, -13), AERIAL_DARK, 3.0)
	draw_circle(pos + Vector2(-13, -13), 2.0, AERIAL_SKIN)
	draw_circle(pos + Vector2(13, -12), 2.0, AERIAL_SKIN)
	draw_line(pos + Vector2(-2, -9), pos + Vector2(-8, 10), AERIAL_DARK, 3.0)
	draw_line(pos + Vector2(2, -9), pos + Vector2(8, 9), AERIAL_DARK, 3.0)
	draw_line(pos + Vector2(-8, 10), pos + Vector2(-13, 10), BLACK, 2.0)
	draw_line(pos + Vector2(8, 9), pos + Vector2(13, 10), BLACK, 2.0)

func _draw_aerialist_air(pos: Vector2) -> void:
	var lean: float = sin(state.show_time * 0.9) * 2.0
	var head: Vector2 = pos + Vector2(7 + lean, -18)
	var left_hand: Vector2 = pos + Vector2(-11 + lean, -22)
	var right_hand: Vector2 = pos + Vector2(13 + lean, -21)
	draw_line(left_hand + Vector2(-4, -42), left_hand, Color(0.38, 0.36, 0.30, 0.9), 1.0)
	draw_line(right_hand + Vector2(4, -42), right_hand, Color(0.38, 0.36, 0.30, 0.9), 1.0)
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(-4 + lean, -17),
		pos + Vector2(6 + lean, -15),
		pos + Vector2(3 + lean, -3),
		pos + Vector2(-7 + lean, -5)
	]), AERIAL_DARK)
	draw_colored_polygon(PackedVector2Array([
		pos + Vector2(-3 + lean, -15),
		pos + Vector2(5 + lean, -14),
		pos + Vector2(2 + lean, -6),
		pos + Vector2(-5 + lean, -7)
	]), AERIAL_GREEN)
	draw_line(pos + Vector2(-2 + lean, -13), pos + Vector2(3 + lean, -12), AERIAL_TRIM, 1.0)
	draw_line(pos + Vector2(-1 + lean, -14), pos + Vector2(-1 + lean, -7), AERIAL_TRIM, 1.0)
	draw_line(pos + Vector2(-4 + lean, -14), left_hand, AERIAL_DARK, 2.0)
	draw_line(pos + Vector2(5 + lean, -13), right_hand, AERIAL_DARK, 2.0)
	draw_circle(left_hand, 2.0, AERIAL_SKIN)
	draw_circle(right_hand, 2.0, AERIAL_SKIN)
	draw_line(pos + Vector2(-4 + lean, -4), pos + Vector2(-18 + lean, 9), AERIAL_DARK, 3.0)
	draw_line(pos + Vector2(2 + lean, -3), pos + Vector2(15 + lean, 8), AERIAL_DARK, 3.0)
	draw_line(pos + Vector2(-18 + lean, 9), pos + Vector2(-24 + lean, 7), BLACK, 2.0)
	draw_line(pos + Vector2(15 + lean, 8), pos + Vector2(21 + lean, 10), BLACK, 2.0)
	_draw_aerialist_head(head + Vector2(1, -1), true)

func _draw_aerialist_head(head: Vector2, profile: bool) -> void:
	draw_circle(head, 5.0, AERIAL_SKIN)
	draw_circle(head + Vector2(1, -1), 3.0, Color(0.72, 0.58, 0.48, 1.0))
	draw_rect(Rect2(head.x - 5, head.y - 6, 8, 3), AERIAL_HAIR)
	draw_rect(Rect2(head.x - 6, head.y - 3, 2, 6), AERIAL_HAIR)
	if profile:
		draw_rect(Rect2(head.x + 2, head.y - 1, 2, 1), BLACK)
		draw_rect(Rect2(head.x + 3, head.y + 2, 2, 1), Color(0.24, 0.06, 0.05, 1.0))
		for i in range(5):
			draw_rect(Rect2(head.x - 7 - i, head.y - 5 + i * 2, 2, 2), AERIAL_HAIR)
	else:
		draw_rect(Rect2(head.x - 2, head.y - 1, 1, 1), BLACK)
		draw_rect(Rect2(head.x + 2, head.y - 1, 1, 1), BLACK)
		for i in range(5):
			draw_rect(Rect2(head.x - 5 - i, head.y - 4 + i * 2, 2, 2), AERIAL_HAIR)

func _draw_player_hands() -> void:
	draw_rect(Rect2(106, 132, 34, 9), Color(0.07, 0.05, 0.04, 1.0))
	draw_rect(Rect2(184, 132, 34, 9), Color(0.07, 0.05, 0.04, 1.0))
	draw_circle(Vector2(138, 128), 5.0, Color(0.45, 0.38, 0.28, 1.0))
	draw_circle(Vector2(184, 128), 5.0, Color(0.45, 0.38, 0.28, 1.0))

func _draw_ringmaster(pos: Vector2) -> void:
	draw_rect(Rect2(pos.x - 3, pos.y - 21, 6, 21), BLACK)
	draw_rect(Rect2(pos.x - 7, pos.y - 18, 14, 8), DARK_RED)
	draw_circle(pos + Vector2(0, -25), 4.0, GOLD)
	draw_line(pos + Vector2(7, -14), pos + Vector2(17, 4), GOLD, 1.0)

func _draw_clown(pos: Vector2, seated: bool) -> void:
	var lean: float = sin(noise_seed * 0.05) * 1.4
	var body_top: float = pos.y - (23.0 if seated else 31.0)
	draw_colored_polygon(PackedVector2Array([
		Vector2(pos.x - 9 + lean, body_top + 4),
		Vector2(pos.x + 8 + lean, body_top + 2),
		Vector2(pos.x + 6, pos.y),
		Vector2(pos.x - 7, pos.y)
	]), DULL_CLOTH)
	draw_rect(Rect2(pos.x - 2 + lean, body_top + 4, 4, 20), Color(0.07, 0.07, 0.06, 1.0))
	draw_rect(Rect2(pos.x - 4 + lean, body_top + 11, 2, 2), DARK_RED)
	draw_rect(Rect2(pos.x + 2 + lean, body_top + 16, 2, 2), DARK_RED)
	draw_circle(Vector2(pos.x + lean, body_top - 3), 6.0, BONE)
	draw_rect(Rect2(pos.x - 1 + lean, body_top - 7, 6, 9), Color(0.12, 0.12, 0.11, 0.75))
	draw_rect(Rect2(pos.x - 4 + lean, body_top - 4, 2, 2), BLACK)
	draw_rect(Rect2(pos.x + 3 + lean, body_top - 4, 2, 2), DARK_RED)
	draw_line(Vector2(pos.x - 3 + lean, body_top + 1), Vector2(pos.x + 4 + lean, body_top + 2), DARK_RED, 1.0)
	draw_line(Vector2(pos.x - 3 + lean, body_top - 9), Vector2(pos.x - 13 + lean, body_top - 16), BLACK, 3.0)
	draw_line(Vector2(pos.x + 3 + lean, body_top - 9), Vector2(pos.x + 13 + lean, body_top - 15), Color(0.36, 0.38, 0.32, 1.0), 3.0)
	draw_circle(Vector2(pos.x - 15 + lean, body_top - 17), 2.0, BONE)
	draw_circle(Vector2(pos.x + 15 + lean, body_top - 16), 2.0, BONE)
	if seated:
		draw_line(Vector2(pos.x - 5, pos.y - 2), Vector2(pos.x - 13, pos.y + 8), BONE, 2.0)
		draw_line(Vector2(pos.x + 5, pos.y - 2), Vector2(pos.x + 14, pos.y + 7), Color(0.08, 0.08, 0.08, 1.0), 2.0)
	else:
		draw_line(Vector2(pos.x - 4, pos.y), Vector2(pos.x - 7, pos.y + 16), BONE, 2.0)
		draw_line(Vector2(pos.x + 4, pos.y), Vector2(pos.x + 8, pos.y + 16), Color(0.08, 0.08, 0.08, 1.0), 2.0)
	draw_line(Vector2(pos.x - 8 + lean, body_top + 11), Vector2(pos.x - 17, body_top + 25), BONE, 1.0)
	draw_line(Vector2(pos.x + 8 + lean, body_top + 10), Vector2(pos.x + 18, body_top + 18), BONE, 1.0)
	if state.chapter_phase == "high_wire" or state.chapter_phase == "control_room":
		draw_circle(Vector2(pos.x + 22, body_top + 14), 4.0, BONE)
		draw_rect(Rect2(pos.x + 20, body_top + 14, 4, 1), BLACK)

func _draw_curtain() -> void:
	if not state.curtain_closed:
		return
	draw_rect(Rect2(0, 0, 320, 138), Color(0.16, 0.01, 0.02, 0.92))
	for x in range(0, 320, 16):
		draw_rect(Rect2(x, 0, 8, 138), Color(0.28, 0.02, 0.03, 0.55))

func _draw_anomaly() -> void:
	var amount: float = state.anomaly
	if amount < 18.0:
		return
	for i in range(int(amount / 8.0)):
		var y: int = int(absf(sin(noise_seed + i * 4.2)) * 138.0)
		var alpha: float = clampf(amount / 190.0, 0.05, 0.38)
		draw_rect(Rect2(0, y, 320, 1), Color(0.95, 0.70, 0.19, alpha))
	if amount > 68.0:
		for i in range(4):
			var x: int = int(absf(sin(noise_seed * 0.07 + i)) * 300.0)
			draw_rect(Rect2(x, 12 + i * 28, 20, 2), Color(0.24, 0.0, 0.0, 0.55))
