class_name AmbientFireflies
extends Control
## Partikel cahaya senja / kunang-kunang hangat yang melayang halus di layar menu & peta.
## Ringan, tanpa tekstur eksternal, dan tidak menghalangi klik mouse.

@export var mote_count: int = 24
@export var base_color: Color = Color(1.0, 0.91, 0.62, 1.0)
@export var secondary_color: Color = Color(0.68, 0.95, 0.92, 1.0)

var _motes: Array[Dictionary] = []
var _time: float = 0.0


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var rng := RandomNumberGenerator.new()
	rng.seed = 202607
	for i in range(mote_count):
		_motes.append({
			"nx": rng.randf_range(0.04, 0.96),
			"ny": rng.randf_range(0.08, 0.92),
			"radius": rng.randf_range(2.0, 4.4),
			"speed_y": rng.randf_range(0.008, 0.022),
			"sway_amp": rng.randf_range(0.008, 0.024),
			"sway_freq": rng.randf_range(0.5, 1.25),
			"phase": rng.randf_range(0.0, TAU),
			"pulse_freq": rng.randf_range(1.1, 2.4),
			"use_alt": (i % 4 == 0),
		})


func _process(delta: float) -> void:
	_time += delta
	for m in _motes:
		m["ny"] = float(m["ny"]) - float(m["speed_y"]) * delta
		if float(m["ny"]) < -0.04:
			m["ny"] = 1.04
	queue_redraw()


func _draw() -> void:
	var sz: Vector2 = size
	if sz.x <= 1.0 or sz.y <= 1.0:
		return
	for m in _motes:
		var phase: float = float(m["phase"])
		var px: float = (float(m["nx"]) + sin(_time * float(m["sway_freq"]) + phase) * float(m["sway_amp"])) * sz.x
		var py: float = float(m["ny"]) * sz.y
		var pulse: float = 0.45 + 0.55 * (0.5 + 0.5 * sin(_time * float(m["pulse_freq"]) + phase))
		var r: float = float(m["radius"])
		var col: Color = secondary_color if bool(m["use_alt"]) else base_color
		draw_circle(Vector2(px, py), r * 3.2, Color(col.r, col.g, col.b, 0.08 * pulse))
		draw_circle(Vector2(px, py), r * 1.8, Color(col.r, col.g, col.b, 0.22 * pulse))
		draw_circle(Vector2(px, py), r * 0.78, Color(1.0, 0.98, 0.88, 0.75 * pulse))
