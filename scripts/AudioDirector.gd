class_name AudioDirector
extends Node

var state: GameState
var player: AudioStreamPlayer
var playback: AudioStreamGeneratorPlayback
var sample_rate: float = 22050.0
var frame_index: int = 0
var noise_phase: float = 0.0

var bass_notes: Array[float] = [55.0, 55.0, 65.41, 51.91, 49.0, 49.0, 58.27, 43.65]
var melody_notes: Array[float] = [220.0, 261.63, 246.94, 196.0, 174.61, 196.0, 164.81, 146.83]

func bind(new_state: GameState) -> void:
	state = new_state
	_start_generator()

func _process(_delta: float) -> void:
	if playback == null:
		return
	_fill_audio_buffer()

func _start_generator() -> void:
	player = AudioStreamPlayer.new()
	player.name = "ProceduralBGM"
	player.volume_db = -16.0
	var stream: AudioStreamGenerator = AudioStreamGenerator.new()
	stream.mix_rate = sample_rate
	stream.buffer_length = 0.35
	player.stream = stream
	add_child(player)
	player.play()
	playback = player.get_stream_playback() as AudioStreamGeneratorPlayback

func _fill_audio_buffer() -> void:
	var frames: int = playback.get_frames_available()
	for i in range(frames):
		var frame: Vector2 = _make_frame()
		playback.push_frame(frame)
		frame_index += 1

func _make_frame() -> Vector2:
	var t: float = float(frame_index) / sample_rate
	var beat: float = t * _tempo() / 60.0
	var step: int = int(floor(beat * 3.0)) % bass_notes.size()
	var beat_frac: float = beat - floor(beat)
	var anomaly: float = 0.0 if state == null else state.anomaly / 100.0
	var fear: float = 0.0 if state == null else state.audience.fear / 100.0
	var mania: float = 0.0 if state == null else state.audience.mania / 100.0
	var bass: float = _organ(bass_notes[step], t) * (0.18 + fear * 0.08)
	var melody_gate: float = _pluck_envelope(beat_frac)
	var melody: float = _organ(melody_notes[step], t) * melody_gate * (0.10 + mania * 0.08)
	var waltz_hit: float = _tick(beat_frac) * (0.13 + mania * 0.06)
	var drone: float = _organ(27.5, t) * (0.12 + anomaly * 0.16)
	var hiss: float = _hiss(t) * (0.025 + anomaly * 0.09)
	var detune: float = sin(TAU * (0.13 + anomaly * 0.4) * t) * anomaly * 0.08
	var value: float = bass + melody + waltz_hit + drone + hiss + detune
	if state != null and state.music_track == 3:
		value = drone * 0.55 + hiss * 1.6
	value = clampf(value, -0.55, 0.55)
	return Vector2(value, value * (0.92 + sin(t * 0.7) * 0.05))

func _tempo() -> float:
	if state == null:
		return 72.0
	if state.mode == "choice":
		return 92.0
	if state.chapter_phase == "backstage":
		return 58.0
	if state.chapter_phase == "control_room":
		return 64.0
	return 74.0 + state.anomaly * 0.16

func _organ(freq: float, t: float) -> float:
	var wobble: float = 1.0 + sin(t * 1.7) * 0.006
	var a: float = sin(TAU * freq * wobble * t)
	var b: float = sin(TAU * freq * 2.01 * t) * 0.35
	var c: float = sin(TAU * freq * 0.5 * t) * 0.24
	return (a + b + c) / 1.59

func _pluck_envelope(beat_frac: float) -> float:
	var local: float = fposmod(beat_frac * 3.0, 1.0)
	return exp(-local * 8.0)

func _tick(beat_frac: float) -> float:
	var local: float = fposmod(beat_frac * 3.0, 1.0)
	if local > 0.10:
		return 0.0
	return (0.10 - local) * 7.0 * _hiss(float(frame_index) / sample_rate)

func _hiss(t: float) -> float:
	noise_phase = fposmod(noise_phase + 0.6180339, 1.0)
	var raw: float = sin((t * 9347.1 + noise_phase * 17.0) * 12.9898) * 43758.5453
	return fposmod(raw, 2.0) - 1.0

