extends Node

const GameStateScript = preload("res://scripts/GameState.gd")
const StageViewScript = preload("res://scripts/StageView.gd")
const HUDScript = preload("res://ui/HUD.gd")
const DemoFlowScript = preload("res://scripts/DemoFlow.gd")
const AudioDirectorScript = preload("res://scripts/AudioDirector.gd")

var state: GameState
var stage_view: StageView
var hud: HUD
var flow: DemoFlow
var audio_director: AudioDirector

func _ready() -> void:
	get_viewport().canvas_item_default_texture_filter = Viewport.DEFAULT_CANVAS_ITEM_TEXTURE_FILTER_NEAREST
	state = GameStateScript.new()
	add_child(state)
	stage_view = StageViewScript.new()
	add_child(stage_view)
	stage_view.bind(state)
	hud = HUDScript.new()
	add_child(hud)
	hud.bind(state)
	flow = DemoFlowScript.new()
	add_child(flow)
	flow.bind(state)
	audio_director = AudioDirectorScript.new()
	add_child(audio_director)
	audio_director.bind(state)
	hud.advance_requested.connect(Callable(flow, "advance"))
	hud.control_requested.connect(Callable(state, "use_control"))
	hud.ending_chosen.connect(Callable(state, "choose_ending"))
	hud.color_cycle_requested.connect(Callable(state, "cycle_spotlight_color"))
	hud.restart_requested.connect(Callable(flow, "restart"))
	flow.start()

func _process(delta: float) -> void:
	if Input.is_key_pressed(KEY_A):
		state.move_spotlight(-80.0 * delta)
	if Input.is_key_pressed(KEY_D):
		state.move_spotlight(80.0 * delta)
