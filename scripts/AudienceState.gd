class_name AudienceState
extends RefCounted

signal changed(snapshot: Dictionary)

var cheer: float = 34.0
var silence: float = 42.0
var fear: float = 16.0
var mania: float = 8.0

func apply(cheer_delta: float, silence_delta: float, fear_delta: float, mania_delta: float) -> void:
	cheer = clampf(cheer + cheer_delta, 0.0, 100.0)
	silence = clampf(silence + silence_delta, 0.0, 100.0)
	fear = clampf(fear + fear_delta, 0.0, 100.0)
	mania = clampf(mania + mania_delta, 0.0, 100.0)
	changed.emit(snapshot())

func snapshot() -> Dictionary:
	return {
		"cheer": cheer,
		"silence": silence,
		"fear": fear,
		"mania": mania,
		"dominant": dominant(),
	}

func dominant() -> String:
	var values: Dictionary = {
		"欢呼": cheer,
		"沉默": silence,
		"恐惧": fear,
		"狂热": mania,
	}
	var best_key: String = "沉默"
	var best_value: float = -1.0
	for key in values:
		if values[key] > best_value:
			best_key = key
			best_value = values[key]
	return best_key
