extends Area2D
class_name SporeCloud
## Rintangan Kabut Spora Beracun (Level 2 — Labirin Tengah Hutan):
## Menggunakan aset Pixel Art stage2_spore_mushroom.png di pusat dengan 3 fase siklus:
## 1. AMAN (2.2s)        : Jamur spora tidur di tanah (kolisi nonaktif).
## 2. PERINGATAN (0.9s)  : Berkedip kuning-ungu sebagai tanda akan meledak.
## 3. AKTIF (1.8s)       : Awan spora ungu-hijau mengembang (kolisi aktif, -10).

signal hazard_hit(warning_message: String, hit_position: Vector2)

const TEX_SPORE_MUSH: Texture2D = preload("res://assets/objects/stage2_spore_mushroom.png")

@export var warning_message: String = "Awas Kabut Spora Beracun (-10)! Tunggu spora mereda sebelum lewat."
@export var safe_duration: float = 2.2
@export var telegraph_duration: float = 0.9
@export var active_duration: float = 1.8
@export var phase_offset: float = 0.0
@export var cooldown_seconds: float = 1.5

enum Phase { SAFE, TELEGRAPH, ACTIVE }

var current_phase: Phase = Phase.SAFE
var phase_timer: float = 0.0
var is_on_cooldown: bool = false
var player_inside_hazard: Player = null
var pill_tween: Tween = null

@onready var col_shape: CollisionShape2D = $CollisionShape2D
@onready var proximity_area: Area2D = $ProximityArea
@onready var name_pill: PanelContainer = $NamePill


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	name_pill.visible = false
	name_pill.modulate.a = 0.0
	proximity_area.body_entered.connect(_on_proximity_entered)
	proximity_area.body_exited.connect(_on_proximity_exited)
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)

	# Terapkan phase_offset agar tiap kabut spora punya ritme berbeda
	var cycle_len: float = safe_duration + telegraph_duration + active_duration
	var t: float = fmod(maxf(phase_offset, 0.0), cycle_len)
	if t < safe_duration:
		current_phase = Phase.SAFE
		phase_timer = safe_duration - t
	elif t < safe_duration + telegraph_duration:
		current_phase = Phase.TELEGRAPH
		phase_timer = (safe_duration + telegraph_duration) - t
	else:
		current_phase = Phase.ACTIVE
		phase_timer = cycle_len - t
	queue_redraw()


func _process(delta: float) -> void:
	phase_timer -= delta
	if phase_timer <= 0.0:
		match current_phase:
			Phase.SAFE:
				current_phase = Phase.TELEGRAPH
				phase_timer = telegraph_duration
			Phase.TELEGRAPH:
				current_phase = Phase.ACTIVE
				phase_timer = active_duration
				if player_inside_hazard != null:
					_trigger_hit(player_inside_hazard)
			Phase.ACTIVE:
				current_phase = Phase.SAFE
				phase_timer = safe_duration
	queue_redraw()


func _draw() -> void:
	# Bayangan tanah + Jamur Spora Pixel Art di pusat
	draw_circle(Vector2(0, 14), 28.0, Color(0, 0, 0, 0.26))
	var mush_mod := Color(1, 1, 1, 1)
	if current_phase == Phase.TELEGRAPH:
		var glow: float = 1.0 + 0.35 * abs(sin(phase_timer * 14.0))
		mush_mod = Color(glow, glow * 0.95, 0.85, 1.0)
	draw_texture_rect(TEX_SPORE_MUSH, Rect2(-36, -42, 72, 78), false, mush_mod)

	match current_phase:
		Phase.SAFE:
			draw_arc(Vector2.ZERO, 125.0, 0.0, TAU, 44, Color(0.55, 0.35, 0.65, 0.28), 2.5)
		Phase.TELEGRAPH:
			var blink: float = 0.45 + 0.45 * abs(sin(phase_timer * 14.0))
			draw_circle(Vector2.ZERO, 126.0, Color(0.95, 0.84, 0.28, 0.22 * blink))
			draw_arc(Vector2.ZERO, 126.0, 0.0, TAU, 48, Color(1.0, 0.82, 0.24, 0.92 * blink), 5.0)
		Phase.ACTIVE:
			var pulse: float = 1.0 + sin(phase_timer * 7.0) * 0.04
			var r: float = 126.0 * pulse
			draw_circle(Vector2.ZERO, r, Color(0.50, 0.16, 0.60, 0.56))
			draw_circle(Vector2(-48, -26), r * 0.54, Color(0.42, 0.72, 0.28, 0.50))
			draw_circle(Vector2(50, 28), r * 0.52, Color(0.62, 0.24, 0.72, 0.54))
			draw_circle(Vector2(34, -42), r * 0.46, Color(0.74, 0.88, 0.32, 0.44))
			draw_circle(Vector2(-36, 42), r * 0.44, Color(0.46, 0.76, 0.30, 0.44))
			draw_arc(Vector2.ZERO, r, 0.0, TAU, 52, Color(0.84, 0.96, 0.38, 0.88), 4.0)


func _on_body_entered(body: Node) -> void:
	if body is Player:
		player_inside_hazard = body
		if current_phase == Phase.ACTIVE:
			_trigger_hit(body)


func _on_body_exited(body: Node) -> void:
	if body == player_inside_hazard:
		player_inside_hazard = null


func _trigger_hit(player_body: Player) -> void:
	if is_on_cooldown:
		return
	is_on_cooldown = true
	player_body.play_hurt_blink(1.2)
	player_body.shake_camera(6.5, 0.22)
	hazard_hit.emit(warning_message, player_body.global_position + Vector2(0, -45))
	await get_tree().create_timer(cooldown_seconds).timeout
	is_on_cooldown = false
	if player_inside_hazard != null and current_phase == Phase.ACTIVE:
		_trigger_hit(player_inside_hazard)


func _on_proximity_entered(body: Node) -> void:
	if body is Player:
		name_pill.visible = true
		if pill_tween != null and pill_tween.is_running():
			pill_tween.kill()
		pill_tween = create_tween()
		pill_tween.tween_property(name_pill, "modulate:a", 1.0, 0.16)


func _on_proximity_exited(body: Node) -> void:
	if body is Player:
		if pill_tween != null and pill_tween.is_running():
			pill_tween.kill()
		pill_tween = create_tween()
		pill_tween.tween_property(name_pill, "modulate:a", 0.0, 0.16)
		pill_tween.tween_callback(func() -> void: name_pill.visible = false)
