class_name HUD
extends CanvasLayer

const ScanlineOverlayScript = preload("res://ui/ScanlineOverlay.gd")
const PerformerPanelScript = preload("res://ui/PerformerPanel.gd")

signal advance_requested
signal control_requested(control_name: String)
signal ending_chosen(choice: int)
signal color_cycle_requested
signal restart_requested

var state: GameState
var phase_label: Label
var top_label: Label
var control_label: Label
var performer_panel: PerformerPanel
var speaker_label: Label
var line_label: Label
var choice_label: Label
var guide_button: Button
var guide_bg: ColorRect
var guide_title: Label
var guide_scroll: ScrollContainer
var guide_content: Label
var crt: ColorRect
var scanlines: ScanlineOverlay
var blackout_bg: ColorRect
var blackout_title: Label
var blackout_body: Label
var blackout_hint: Label
var subtitle_timer: float = 0.0
var visible_line: String = ""
var full_line: String = ""
var guide_open: bool = false

func _ready() -> void:
	layer = 10
	_build_ui()

func bind(new_state: GameState) -> void:
	state = new_state
	state.changed.connect(Callable(self, "refresh"))
	state.subtitle_requested.connect(Callable(self, "show_subtitle"))
	state.ending_reached.connect(Callable(self, "show_ending"))
	performer_panel.bind(state)
	refresh()

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo:
		match event.keycode:
			KEY_SPACE:
				advance_requested.emit()
			KEY_1:
				if state != null and state.final_choice_open:
					ending_chosen.emit(1)
				else:
					control_requested.emit("spotlight")
			KEY_2:
				if state != null and state.final_choice_open:
					ending_chosen.emit(2)
				else:
					control_requested.emit("music")
			KEY_3:
				if state != null and state.final_choice_open:
					ending_chosen.emit(3)
				else:
					control_requested.emit("curtain")
			KEY_4:
				control_requested.emit("machine")
			KEY_Q, KEY_E:
				color_cycle_requested.emit()
			KEY_R:
				if state != null and state.mode == "ending":
					restart_requested.emit()

func _process(delta: float) -> void:
	if full_line.length() > visible_line.length():
		subtitle_timer += delta
		var count: int = mini(full_line.length(), int(subtitle_timer * 28.0))
		visible_line = full_line.substr(0, count)
		line_label.text = "“%s”" % visible_line
	var jitter: float = 0.0
	if state != null and state.anomaly > 40.0:
		jitter = sin(Time.get_ticks_msec() * 0.03) * minf(state.anomaly * 0.015, 1.8)
	line_label.position = Vector2(13.0 + jitter, line_label.position.y)
	_draw_scanline_strength()

func refresh() -> void:
	if state == null:
		return
	var black_visible: bool = state.mode == "intro" or state.mode == "ending"
	_set_game_ui_visible(not black_visible)
	blackout_bg.visible = black_visible
	blackout_title.visible = black_visible
	blackout_body.visible = black_visible
	blackout_hint.visible = black_visible
	if black_visible:
		blackout_title.text = state.black_title
		blackout_body.text = state.black_body
		blackout_hint.text = state.black_hint
		return
	var audience: Dictionary = state.audience.snapshot()
	phase_label.text = "%s  /  %s" % [state.phase_title, state.objective]
	top_label.text = "恐惧 %s  狂热 %s  当前:%s" % [
		_bar(audience["fear"]),
		_bar(audience["mania"]),
		audience["dominant"]
	]
	if state.mode == "prep":
		control_label.text = "[1] 灯光\n[2] 音乐\n[3] 幕布\n[4] 机关\nSpace 继续\n完成 %d" % state.get_phase_action_count()
		control_label.visible = true
	elif state.mode == "choice":
		control_label.visible = false
	else:
		control_label.visible = true
		control_label.text = "A/D 追光\n[1] 聚光判定\n[2] 音乐 %s\n[3] 幕布 %s\n[4] 机关 %s\nQ/E 灯色 %s" % [
			state.music_names[state.music_track],
			"闭合" if state.curtain_closed else "开启",
			"运转" if state.machine_engaged else "静止",
			state.get_spotlight_color_name(),
		]
	_update_guide_text()
	choice_label.visible = state.final_choice_open
	if state.final_choice_open:
		choice_label.text = "[1] 救她\n[2] 继续演出\n[3] 掩盖死亡"

func show_subtitle(new_speaker: String, new_line: String) -> void:
	full_line = new_line
	visible_line = ""
	subtitle_timer = 0.0
	speaker_label.text = new_speaker
	line_label.text = ""

func show_ending(title: String, line: String) -> void:
	speaker_label.text = title
	full_line = line
	visible_line = ""
	subtitle_timer = 0.0
	choice_label.visible = false

func _build_ui() -> void:
	phase_label = _make_label(Vector2(7, 3), Vector2(260, 10), 7)
	add_child(phase_label)
	top_label = _make_label(Vector2(7, 13), Vector2(260, 12), 8)
	add_child(top_label)
	control_label = _make_label(Vector2(7, 30), Vector2(91, 76), 8)
	add_child(control_label)
	guide_button = Button.new()
	guide_button.position = Vector2(272, 4)
	guide_button.size = Vector2(42, 15)
	guide_button.text = "引导"
	guide_button.focus_mode = Control.FOCUS_NONE
	guide_button.add_theme_font_size_override("font_size", 7)
	guide_button.pressed.connect(Callable(self, "_toggle_guide"))
	add_child(guide_button)
	_build_guide_panel()
	performer_panel = PerformerPanelScript.new()
	performer_panel.position = Vector2(228, 28)
	performer_panel.size = Vector2(88, 78)
	add_child(performer_panel)
	choice_label = _make_label(Vector2(112, 52), Vector2(96, 44), 9)
	choice_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	choice_label.visible = false
	add_child(choice_label)
	var dialogue_bg: ColorRect = ColorRect.new()
	dialogue_bg.position = Vector2(0, 140)
	dialogue_bg.size = Vector2(320, 40)
	dialogue_bg.color = Color(0.0, 0.0, 0.0, 0.82)
	add_child(dialogue_bg)
	speaker_label = _make_label(Vector2(10, 144), Vector2(100, 10), 8)
	add_child(speaker_label)
	line_label = _make_label(Vector2(13, 157), Vector2(296, 16), 9)
	add_child(line_label)
	crt = ColorRect.new()
	crt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	crt.position = Vector2.ZERO
	crt.size = Vector2(320, 180)
	crt.color = Color(0.0, 0.0, 0.0, 0.0)
	add_child(crt)
	scanlines = ScanlineOverlayScript.new()
	scanlines.mouse_filter = Control.MOUSE_FILTER_IGNORE
	scanlines.position = Vector2.ZERO
	scanlines.size = Vector2(320, 180)
	add_child(scanlines)
	_build_blackout()

func _build_guide_panel() -> void:
	guide_bg = ColorRect.new()
	guide_bg.position = Vector2(100, 24)
	guide_bg.size = Vector2(122, 104)
	guide_bg.color = Color(0.0, 0.0, 0.0, 0.82)
	guide_bg.visible = false
	add_child(guide_bg)
	guide_title = _make_label(Vector2(106, 30), Vector2(108, 10), 8)
	guide_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	guide_title.visible = false
	add_child(guide_title)
	guide_scroll = ScrollContainer.new()
	guide_scroll.position = Vector2(106, 44)
	guide_scroll.size = Vector2(108, 76)
	guide_scroll.visible = false
	add_child(guide_scroll)
	guide_content = _make_label(Vector2.ZERO, Vector2(100, 170), 7)
	guide_content.custom_minimum_size = Vector2(100, 170)
	guide_scroll.add_child(guide_content)

func _build_blackout() -> void:
	blackout_bg = ColorRect.new()
	blackout_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	blackout_bg.position = Vector2.ZERO
	blackout_bg.size = Vector2(320, 180)
	blackout_bg.color = Color(0.0, 0.0, 0.0, 0.96)
	add_child(blackout_bg)
	blackout_title = _make_label(Vector2(26, 34), Vector2(268, 18), 11)
	blackout_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(blackout_title)
	blackout_body = _make_label(Vector2(38, 64), Vector2(244, 66), 9)
	blackout_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	blackout_body.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	add_child(blackout_body)
	blackout_hint = _make_label(Vector2(76, 146), Vector2(168, 12), 8)
	blackout_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(blackout_hint)

func _toggle_guide() -> void:
	if state == null or state.mode == "intro" or state.mode == "ending":
		return
	guide_open = not guide_open
	_update_guide_text()
	guide_bg.visible = guide_open
	guide_title.visible = guide_open
	guide_scroll.visible = guide_open

func _update_guide_text() -> void:
	if state == null:
		return
	guide_title.text = "操作影响"
	if state.mode == "prep":
		guide_content.text = "准备阶段：\n\n1 灯光\n检查追光线路，提高空中飞人的信任。\n\n2 音乐\n校准曲目，改变观众情绪。\n\n3 幕布\n测试遮挡，必要时可以掩盖事故。\n\n4 机关\n检查钢丝与绞盘，影响高空稳定。\n\nSpace\n推进章节。"
	elif state.mode == "choice":
		guide_content.text = "最终选择：\n\n救她\n需要 Trust 足够高，Stress 不能太高。\n\n继续演出\n维持表演，牺牲演员。\n\n掩盖死亡\n落幕遮掩事故，马戏团继续巡演。"
	else:
		guide_content.text = "演出阶段：\n\nA/D\n移动追光。照住她会降低压力和恐慌。\n\n1 聚光判定\n照准：Stress↓ Panic↓ Trust↑\n照偏：Stress↑ Panic↑ Trust↓\n\n2 音乐\n影响观众，也会影响她的心理。\n\n3 幕布\n遮掩风险，但可能降低信任。\n\n4 机关\n拉紧钢丝，但会增加异常。\n\nQ/E 灯色\n%s：%s" % [
			state.get_spotlight_color_name(),
			state.get_spotlight_color_effect(),
		]

func _make_label(pos: Vector2, size: Vector2, font_size: int) -> Label:
	var label: Label = Label.new()
	label.position = pos
	label.size = size
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color(0.92, 0.76, 0.37, 1.0))
	label.add_theme_color_override("font_shadow_color", Color(0.0, 0.0, 0.0, 1.0))
	label.add_theme_constant_override("shadow_offset_x", 1)
	label.add_theme_constant_override("shadow_offset_y", 1)
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	return label

func _bar(value: float) -> String:
	var filled: int = int(round(clampf(value, 0.0, 100.0) / 14.3))
	var result: String = ""
	for i in range(7):
		result += "█" if i < filled else "░"
	return result

func _draw_scanline_strength() -> void:
	if state == null:
		return
	crt.color = Color(0.0, 0.0, 0.0, clampf(0.03 + state.anomaly * 0.0015, 0.03, 0.18))
	scanlines.strength = clampf(0.08 + state.anomaly * 0.002, 0.08, 0.28)

func _set_game_ui_visible(is_visible: bool) -> void:
	phase_label.visible = is_visible
	top_label.visible = is_visible
	control_label.visible = is_visible
	guide_button.visible = is_visible
	guide_bg.visible = is_visible and guide_open
	guide_title.visible = is_visible and guide_open
	guide_scroll.visible = is_visible and guide_open
	performer_panel.visible = is_visible and state != null and (state.mode == "show" or state.mode == "choice")
	speaker_label.visible = is_visible
	line_label.visible = is_visible
	choice_label.visible = is_visible and state != null and state.final_choice_open
