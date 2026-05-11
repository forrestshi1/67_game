class_name ActorState
extends RefCounted

signal changed(actor: ActorState)

var actor_name: String
var stress: float
var panic: float
var trust: float

func _init(new_name: String = "Actor", new_stress: float = 20.0, new_panic: float = 10.0, new_trust: float = 35.0) -> void:
	actor_name = new_name
	stress = new_stress
	panic = new_panic
	trust = new_trust

func adjust(stress_delta: float, panic_delta: float, trust_delta: float) -> void:
	stress = clampf(stress + stress_delta, 0.0, 100.0)
	panic = clampf(panic + panic_delta, 0.0, 100.0)
	trust = clampf(trust + trust_delta, 0.0, 100.0)
	changed.emit(self)

func snapshot() -> Dictionary:
	return {
		"name": actor_name,
		"stress": stress,
		"panic": panic,
		"trust": trust,
	}

