class_name GameState
extends Node

signal changed
signal control_used(control_name: String)
signal subtitle_requested(speaker: String, line: String)
signal ending_reached(title: String, line: String)

var audience: AudienceState = AudienceState.new()
var aerialist: ActorState = ActorState.new("空中飞人", 38.0, 26.0, 42.0)

var anomaly: float = 0.0
var spotlight_x: float = 160.0
var spotlight_color_index: int = 0
var spotlight_color: Color = Color(0.95, 0.72, 0.24, 0.62)
var music_track: int = 0
var curtain_closed: bool = false
var machine_engaged: bool = false
var show_time: float = 0.0
var mode: String = "intro"
var chapter_phase: String = "intro"
var phase_title: String = "黑幕"
var objective: String = "按 Space 继续。"
var black_title: String = ""
var black_body: String = ""
var black_hint: String = "Space 继续"
var final_choice_open: bool = false
var prep_actions: Dictionary = {}
var light_ready: bool = false
var music_ready: bool = false
var wire_locked: bool = false
var safety_ready: bool = false
var clown_warned: bool = false

var music_names: Array[String] = [
	"Broken Waltz",
	"Jazz Noir",
	"Distorted Circus",
	"Silence"
]

var spotlight_colors: Array[Color] = [
	Color(0.95, 0.72, 0.24, 0.62),
	Color(0.58, 0.05, 0.06, 0.64),
	Color(0.04, 0.10, 0.27, 0.68)
]

var spotlight_color_names: Array[String] = [
	"金黄",
	"暗红",
	"深蓝"
]

var spotlight_color_effects: Array[String] = [
	"稳定她，提高信任",
	"刺激观众，增加异常",
	"压低气氛，降低恐慌"
]

func _ready() -> void:
	audience.changed.connect(_on_nested_changed)
	aerialist.changed.connect(_on_actor_changed)

func _process(delta: float) -> void:
	if mode != "show" or final_choice_open:
		return
	show_time += delta
	var distance: float = absf(spotlight_x - get_aerialist_x())
	if distance < 26.0:
		aerialist.adjust(-1.8 * delta, -1.2 * delta, 1.6 * delta)
		audience.apply(1.2 * delta, -0.8 * delta, -0.7 * delta, 0.3 * delta)
	else:
		aerialist.adjust(1.5 * delta, 1.0 * delta, -0.9 * delta)
		audience.apply(-0.5 * delta, 0.6 * delta, 0.9 * delta, 0.4 * delta)
	anomaly = clampf(anomaly + delta * (0.55 + audience.mania * 0.012 + aerialist.panic * 0.008), 0.0, 100.0)
	changed.emit()

func start_show() -> void:
	mode = "show"
	set_phase("main_stage", "主舞台", "A/D 移动追光。让光束跟住空中飞人。")
	show_time = 0.0
	curtain_closed = false
	final_choice_open = false
	emit_subtitle("团长", "演出必须继续。")
	changed.emit()

func set_phase(new_phase: String, new_title: String, new_objective: String) -> void:
	chapter_phase = new_phase
	phase_title = new_title
	objective = new_objective
	if not prep_actions.has(chapter_phase):
		prep_actions[chapter_phase] = 0
	changed.emit()

func set_black_screen(title: String, body: String, hint: String) -> void:
	black_title = title
	black_body = body
	black_hint = hint
	changed.emit()

func reset_for_new_run() -> void:
	audience.cheer = 34.0
	audience.silence = 42.0
	audience.fear = 16.0
	audience.mania = 8.0
	aerialist.stress = 38.0
	aerialist.panic = 26.0
	aerialist.trust = 42.0
	anomaly = 0.0
	spotlight_x = 160.0
	spotlight_color_index = 0
	spotlight_color = spotlight_colors[spotlight_color_index]
	music_track = 0
	curtain_closed = false
	machine_engaged = false
	show_time = 0.0
	mode = "intro"
	chapter_phase = "intro"
	phase_title = "黑幕"
	objective = "按 Space 继续。"
	black_title = ""
	black_body = ""
	black_hint = "Space 继续"
	final_choice_open = false
	prep_actions.clear()
	light_ready = false
	music_ready = false
	wire_locked = false
	safety_ready = false
	clown_warned = false
	changed.emit()

func move_spotlight(delta_x: float) -> void:
	if mode != "show":
		return
	spotlight_x = clampf(spotlight_x + delta_x, 38.0, 282.0)
	changed.emit()

func cycle_spotlight_color() -> void:
	if mode != "show" or final_choice_open:
		return
	spotlight_color_index = (spotlight_color_index + 1) % spotlight_colors.size()
	spotlight_color = spotlight_colors[spotlight_color_index]
	match spotlight_color_index:
		0:
			aerialist.adjust(-3.0, -2.0, 4.0)
			audience.apply(3.0, -1.0, -2.0, 0.0)
			emit_subtitle("", "金黄追光让她重新看见钢丝。")
		1:
			aerialist.adjust(2.0, 4.0, -1.0)
			audience.apply(1.0, -2.0, 3.0, 8.0)
			anomaly = clampf(anomaly + 6.0, 0.0, 100.0)
			emit_subtitle("", "暗红灯色让观众兴奋起来。")
		2:
			aerialist.adjust(1.0, -4.0, 0.0)
			audience.apply(-4.0, 5.0, 2.0, -2.0)
			anomaly = clampf(anomaly + 1.5, 0.0, 100.0)
			emit_subtitle("", "深蓝灯色压住了呼吸声。")
	control_used.emit("灯色")
	changed.emit()

func use_control(control_name: String) -> void:
	if mode == "ending" or mode == "intro" or final_choice_open:
		return
	if mode == "prep":
		_use_prep_control(control_name)
		return
	match control_name:
		"spotlight":
			var distance: float = absf(spotlight_x - get_aerialist_x())
			if distance < 28.0:
				aerialist.adjust(-8.0, -8.0, 9.0)
				audience.apply(7.0, -5.0, -3.0, 2.0)
				emit_subtitle("空中飞人", "我看见光了。")
			else:
				aerialist.adjust(6.0, 5.0, -5.0)
				audience.apply(-3.0, 2.0, 6.0, 3.0)
				emit_subtitle("", "光偏了一点。")
		"music":
			music_track = (music_track + 1) % music_names.size()
			if music_track == 0:
				audience.apply(8.0, -4.0, -2.0, 0.0)
				aerialist.adjust(-3.0, -2.0, 1.0)
			elif music_track == 3:
				audience.apply(-7.0, 8.0, 7.0, 1.0)
				aerialist.adjust(4.0, 6.0, -2.0)
			else:
				audience.apply(2.0, -2.0, 1.0, 5.0)
				anomaly = clampf(anomaly + 4.0, 0.0, 100.0)
			emit_subtitle("", music_names[music_track])
		"curtain":
			curtain_closed = not curtain_closed
			if curtain_closed:
				audience.apply(-5.0, 7.0, -5.0, 4.0)
				aerialist.adjust(1.0, -2.0, -3.0)
				emit_subtitle("小丑", "幕布会替你保守秘密。")
			else:
				audience.apply(5.0, -5.0, 4.0, 2.0)
				emit_subtitle("", "舞台重新张开。")
		"machine":
			machine_engaged = not machine_engaged
			if machine_engaged:
				aerialist.adjust(-5.0, 3.0, 2.0)
				audience.apply(4.0, -2.0, 1.0, 5.0)
				anomaly = clampf(anomaly + 6.0, 0.0, 100.0)
				emit_subtitle("", "钢丝被机械拉紧。")
			else:
				aerialist.adjust(4.0, 4.0, -1.0)
				audience.apply(-2.0, 2.0, 4.0, 1.0)
				emit_subtitle("", "齿轮停下了。")
	control_used.emit(control_name)
	changed.emit()

func trigger_crisis() -> void:
	if final_choice_open:
		return
	final_choice_open = true
	mode = "choice"
	set_phase("high_wire", "高空钢丝区", "A/D 追光稳定她。1-4 控制演出，等待最后选择。")
	aerialist.adjust(18.0, 20.0, -4.0)
	audience.apply(-12.0, -8.0, 20.0, 18.0)
	anomaly = clampf(anomaly + 18.0, 0.0, 100.0)
	emit_subtitle("", "她快抓不住了。")
	changed.emit()

func choose_ending(choice: int) -> void:
	if not final_choice_open:
		return
	final_choice_open = false
	mode = "ending"
	set_phase("ending", "谢幕", "第一章结束。")
	match choice:
		1:
			if aerialist.trust >= 44.0 and aerialist.stress < 88.0:
				set_black_screen("结局：救她", "你关掉主灯。\n观众在黑暗里嘘声。\n她落进安全网，像落进一口井。\n\n第二天，海报上没有她的名字。", "按 R 重新开始第一章")
				ending_reached.emit("救她", "聚光灯抓住了她的影子。她没有坠落。")
			else:
				set_black_screen("结局：迟到的手", "你选择救她。\n但舞台比你更快。\n掌声停在半空。\n\n小丑把一枚头骨放回口袋。", "按 R 重新开始第一章")
				ending_reached.emit("救她", "你伸手太晚。掌声停在半空。")
		2:
			set_black_screen("结局：继续演出", "她坠落时，音乐没有停。\n团长向观众鞠躬。\n你把聚光灯移向空荡的钢丝。\n\n掌声比死亡更准时。", "按 R 重新开始第一章")
			ending_reached.emit("继续演出", "掌声比死亡更准时。")
		3:
			set_black_screen("结局：幕布之后", "幕布落下。\n机器继续运转。\n观众离场时都在微笑。\n\n后台多了一只没有标签的箱子。", "按 R 重新开始第一章")
			ending_reached.emit("掩盖死亡", "幕布落下时，观众仍在微笑。")
	changed.emit()

func get_aerialist_x() -> float:
	return 98.0 + sin(show_time * 0.72) * 52.0 + minf(show_time, 28.0) * 2.0

func emit_subtitle(speaker: String, line: String) -> void:
	subtitle_requested.emit(speaker, line)

func get_phase_action_count(phase: String = "") -> int:
	var key: String = chapter_phase if phase == "" else phase
	return int(prep_actions.get(key, 0))

func get_spotlight_color_name() -> String:
	return spotlight_color_names[spotlight_color_index]

func get_spotlight_color_effect() -> String:
	return spotlight_color_effects[spotlight_color_index]

func _use_prep_control(control_name: String) -> void:
	prep_actions[chapter_phase] = get_phase_action_count() + 1
	match chapter_phase:
		"backstage":
			_use_backstage_control(control_name)
		"control_room":
			_use_control_room_control(control_name)
		"main_stage":
			_use_main_stage_prep_control(control_name)
		_:
			emit_subtitle("", "控制台没有回应。")
	changed.emit()

func _use_backstage_control(control_name: String) -> void:
	match control_name:
		"spotlight":
			light_ready = true
			aerialist.adjust(-2.0, -1.0, 3.0)
			emit_subtitle("", "旧灯泡亮了一下。玻璃里有人眨眼。")
		"music":
			music_ready = true
			audience.apply(0.0, 2.0, 1.0, 2.0)
			emit_subtitle("", "留声机吐出断裂的华尔兹。")
		"curtain":
			clown_warned = true
			anomaly = clampf(anomaly + 4.0, 0.0, 100.0)
			emit_subtitle("小丑", "别修幕布。它知道什么时候落下。")
		"machine":
			wire_locked = true
			aerialist.adjust(-3.0, -2.0, 2.0)
			emit_subtitle("", "钢丝扣锁紧。指尖沾到冷汗。")

func _use_control_room_control(control_name: String) -> void:
	match control_name:
		"spotlight":
			light_ready = true
			spotlight_x = get_aerialist_x()
			aerialist.adjust(-4.0, -4.0, 5.0)
			emit_subtitle("", "追光轨道开始记住她的位置。")
		"music":
			music_ready = true
			music_track = 0
			audience.apply(4.0, -2.0, -1.0, 0.0)
			emit_subtitle("", "破碎华尔兹校准完成。")
		"curtain":
			curtain_closed = not curtain_closed
			emit_subtitle("", "幕布试落。灰尘像黑雪。")
		"machine":
			safety_ready = true
			wire_locked = true
			aerialist.adjust(-4.0, -3.0, 4.0)
			emit_subtitle("", "安全绞盘咬住齿轮。")

func _use_main_stage_prep_control(control_name: String) -> void:
	match control_name:
		"spotlight":
			audience.apply(5.0, -3.0, -2.0, 1.0)
			emit_subtitle("", "光柱落在空椅之间。观众开始呼吸。")
		"music":
			music_track = (music_track + 1) % music_names.size()
			audience.apply(2.0, -1.0, 0.0, 2.0)
			emit_subtitle("", music_names[music_track])
		"curtain":
			curtain_closed = not curtain_closed
			emit_subtitle("团长", "只开一条缝。让他们渴。")
		"machine":
			machine_engaged = not machine_engaged
			anomaly = clampf(anomaly + 2.0, 0.0, 100.0)
			emit_subtitle("", "舞台底下传来回答。")

func _on_nested_changed(_snapshot: Dictionary) -> void:
	changed.emit()

func _on_actor_changed(_actor: ActorState) -> void:
	changed.emit()
