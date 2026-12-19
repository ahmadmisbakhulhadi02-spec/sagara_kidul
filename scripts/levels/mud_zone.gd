extends Area2D
class_name MudZone
## Genangan lumpur di hutan/tepi sungai (Level 2 & Level 3).
## Memiliki 2 jenis dengan nama label sama ("Lumpur"):
## - "slow"     : Lumpur kental yang memperlambat langkah Kadita.
## - "slippery" : Lumpur licin yang membuat Kadita meluncur dengan inersia.

@export_enum("slow", "slippery") var mud_type: String = "slow"
@export var slow_factor: float = 0.52

var is_player_inside: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _draw() -> void:
	# Genangan lumpur organik ~3x lebih luas (radius ~82px) namun tetap rapi di dalam koridor
	var rim := Color(0.36, 0.25, 0.15, 0.90)
	var deep := Color(0.17, 0.11, 0.06, 0.95)
	var mid := Color(0.25, 0.17, 0.10, 0.88)
	var gloss := Color(0.86, 0.82, 0.70, 0.52)

	# Lapisan tepi lumpur basah organik
	draw_circle(Vector2(0, 0), 76.0, rim)
	draw_circle(Vector2(-38, 12), 48.0, rim)
	draw_circle(Vector2(42, -10), 46.0, rim)
	draw_circle(Vector2(14, 34), 42.0, rim)
	draw_circle(Vector2(-18, -32), 40.0, rim)

	# Isi lumpur gelap licin
	draw_circle(Vector2(0, 0), 66.0, deep)
	draw_circle(Vector2(-34, 10), 40.0, deep)
	draw_circle(Vector2(38, -8), 38.0, deep)
	draw_circle(Vector2(12, 30), 34.0, deep)
	draw_circle(Vector2(-16, -28), 32.0, deep)

	# Pusaran lumpur bagian dalam
	draw_circle(Vector2(-10, -6), 42.0, mid)
	draw_circle(Vector2(24, 16), 26.0, mid)

	# Kilau air lumpur & gelembung halus
	draw_line(Vector2(-36, -24), Vector2(8, -24), gloss, 3.5, true)
	draw_line(Vector2(12, 22), Vector2(44, 22), gloss, 3.0, true)
	draw_line(Vector2(-46, 18), Vector2(-22, 18), gloss, 2.5, true)
	draw_circle(Vector2(-24, 18), 6.0, Color(0.45, 0.34, 0.23, 0.85))
	draw_circle(Vector2(30, -14), 5.0, Color(0.45, 0.34, 0.23, 0.85))
	draw_circle(Vector2(6, -34), 4.5, Color(0.45, 0.34, 0.23, 0.85))


func _on_body_entered(body: Node) -> void:
	if body is Player:
		is_player_inside = true
		if mud_type == "slippery":
			body.set_slippery(true)
		else:
			body.set_speed_multiplier(slow_factor)


func _on_body_exited(body: Node) -> void:
	if body is Player and is_player_inside:
		is_player_inside = false
		if mud_type == "slippery":
			body.set_slippery(false)
		else:
			body.set_speed_multiplier(1.0)
