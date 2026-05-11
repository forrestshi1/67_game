class_name DemoFlow
extends Node

signal show_started

var state: GameState
var phase_lines: Dictionary = {}
var phase_index: int = 0
var intro_index: int = 0
var fired_beats: Dictionary = {}
var ending_seen: bool = false
var intro_cards: Array[Dictionary] = [
	{
		"title": "午夜马戏团",
		"body": "这座马戏团永远在夜里营业。\n观众越来越少。\n演出从未停止。",
		"hint": "Space 继续"
	},
	{
		"title": "舞台监督",
		"body": "你不负责拯救任何人。\n你负责灯光、音乐、幕布、机关。\n\n演出开始后，用 A/D 移动追光。",
		"hint": "Space 继续"
	},
	{
		"title": "空中飞人之夜",
		"body": "今晚，她要走上最高的钢丝。\n她害怕坠落。\n\n但她似乎已经死过一次。",
		"hint": "Space 开始第一章"
	}
]

func bind(new_state: GameState) -> void:
	state = new_state
	phase_lines = _load_cues()
	state.ending_reached.connect(Callable(self, "_on_ending"))

func start() -> void:
	state.reset_for_new_run()
	fired_beats.clear()
	ending_seen = false
	intro_index = 0
	_show_next_intro()

func restart() -> void:
	start()

func advance() -> void:
	if state == null:
		return
	if state.mode == "intro":
		_show_next_intro()
	elif state.mode == "prep":
		_show_next_prep()
	elif state.mode == "ending":
		state.set_black_screen(state.black_title, state.black_body, "按 R 重新开始第一章")

func _process(_delta: float) -> void:
	if state == null or state.mode != "show":
		return
	_fire_timed_beat(4.0, "enter", "空中飞人", "钢丝在等她。", {"cheer": 8.0, "silence": -5.0, "fear": 1.0, "mania": 1.0})
	_fire_timed_beat(10.0, "first_sway", "", "钢丝开始摇晃。", {"cheer": -4.0, "silence": 2.0, "fear": 7.0, "mania": 3.0})
	_fire_timed_beat(16.0, "ringmaster", "团长", "别让观众发现。", {"cheer": 1.0, "silence": -2.0, "fear": 3.0, "mania": 5.0})
	if state.show_time > 20.0 and state.chapter_phase != "high_wire":
		state.set_phase("high_wire", "高空钢丝区", "稳定钢丝。控制恐惧，不要让观众看见坠落。")
		state.emit_subtitle("", "她走到最高的地方。")
	_fire_timed_beat(23.0, "clown", "小丑", "他们喜欢快要发生的事。", {"cheer": 2.0, "silence": -3.0, "fear": 8.0, "mania": 8.0})
	_fire_timed_beat(31.0, "not_human", "", "后排观众的脸没有五官。", {"cheer": -6.0, "silence": -3.0, "fear": 10.0, "mania": 10.0})
	if state.show_time > 42.0 or state.aerialist.panic > 82.0 or state.anomaly > 78.0:
		state.trigger_crisis()

func _show_next_prep() -> void:
	var lines: Array = phase_lines.get(state.chapter_phase, []) as Array
	if phase_index >= lines.size():
		_try_advance_phase()
		return
	var cue: Dictionary = lines[phase_index]
	phase_index += 1
	state.emit_subtitle(str(cue.get("speaker", "")), str(cue.get("line", "")))

func _show_next_intro() -> void:
	if intro_index >= intro_cards.size():
		_begin_phase("backstage")
		return
	var card: Dictionary = intro_cards[intro_index]
	intro_index += 1
	state.mode = "intro"
	state.set_phase("intro", "黑幕", "按 Space 继续。")
	state.set_black_screen(str(card["title"]), str(card["body"]), str(card["hint"]))

func _begin_phase(phase: String) -> void:
	phase_index = 0
	match phase:
		"backstage":
			state.mode = "prep"
			state.set_phase("backstage", "后台", "检查至少两项：灯光、音乐、幕布、钢丝。")
		"control_room":
			state.mode = "prep"
			state.set_phase("control_room", "控制室", "校准至少三项控制，准备开幕。")
		"main_stage":
			state.mode = "prep"
			state.set_phase("main_stage", "主舞台", "开幕前最后确认。按 Space 开始演出。")
		_:
			state.mode = "prep"
			state.set_phase(phase, phase, "")
	_show_next_prep()

func _try_advance_phase() -> void:
	match state.chapter_phase:
		"backstage":
			if state.get_phase_action_count("backstage") < 2:
				state.emit_subtitle("", "后台还没准备好。用 1-4 检查设备。")
				return
			_begin_phase("control_room")
		"control_room":
			if state.get_phase_action_count("control_room") < 3:
				state.emit_subtitle("", "控制室还有开关没有确认。")
				return
			_begin_phase("main_stage")
		"main_stage":
			state.start_show()
			show_started.emit()
		_:
			state.start_show()
			show_started.emit()

func _fire_timed_beat(time_mark: float, key: String, speaker: String, line: String, audience_delta: Dictionary) -> void:
	if fired_beats.has(key) or state.show_time < time_mark:
		return
	fired_beats[key] = true
	state.emit_subtitle(speaker, line)
	state.audience.apply(
		float(audience_delta.get("cheer", 0.0)),
		float(audience_delta.get("silence", 0.0)),
		float(audience_delta.get("fear", 0.0)),
		float(audience_delta.get("mania", 0.0))
	)
	state.aerialist.adjust(4.0, 5.0, -1.0)
	state.anomaly = clampf(state.anomaly + 5.0, 0.0, 100.0)

func _load_cues() -> Dictionary:
	var file: FileAccess = FileAccess.open("res://dialogue/airborne_night.json", FileAccess.READ)
	if file == null:
		return _fallback_cues()
	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if parsed is Dictionary:
		return parsed as Dictionary
	return _fallback_cues()

func _fallback_cues() -> Dictionary:
	return {
		"backstage": [
			{"speaker": "团长", "line": "她今天状态不对。"},
			{"speaker": "空中飞人", "line": "今晚的钢丝比昨天更高。"},
			{"speaker": "小丑", "line": "观众已经闻到了雨。"},
			{"speaker": "", "line": "你的手停在旧控制表上。"},
		],
		"control_room": [
			{"speaker": "", "line": "控制室像一只潮湿的肺。"},
			{"speaker": "团长", "line": "灯光、音乐、机关。别让它们自由发挥。"},
			{"speaker": "小丑", "line": "有些开关按下去，就不会弹回来。"},
		],
		"main_stage": [
			{"speaker": "", "line": "幕布后面，观众正在安静地变多。"},
			{"speaker": "团长", "line": "开幕。"},
		],
	}

func _on_ending(_title: String, _line: String) -> void:
	ending_seen = true
