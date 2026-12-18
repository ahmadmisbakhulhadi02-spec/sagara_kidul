extends Area2D
class_name MudZone
## Genangan lumpur licin di tepi sungai (Level 3).
## Memperlambat kecepatan jalan Putri Kadita sementara (tanpa mengurangi skor)
## agar manuver menghindari tanaman berbahaya & mulut jembatan makin menantang.

@export var slow_factor: float = 0.55

var is_player_inside: bool = false


func _ready() -> void:
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _draw() -> void:
	# Tepi lumpur basah yang kontras agar langsung terlihat jelas di atas jalan tanah
	draw_circle(Vector2(0, 0), 46.0, Color(0.38, 0.27, 0.16, 0.92))
	draw_circle(Vector2(-26, 6), 31.0, Color(0.38, 0.27, 0.16, 0.90))
	draw_circle(Vector2(28, -6), 29.0, Color(0.38, 0.27, 0.16, 0.90))
	# Isi genangan lumpur gelap licin
	draw_circle(Vector2(0, 0), 40.0, Color(0.18, 0.12, 0.07, 0.95))
	draw_circle(Vector2(-24, 6), 25.0, Color(0.18, 0.12, 0.07, 0.94))
	draw_circle(Vector2(26, -6), 23.0, Color(0.18, 0.12, 0.07, 0.94))
	# Pola pusaran/genangan basah di tengah
	draw_circle(Vector2(-6, -4), 24.0, Color(0.26, 0.18, 0.11, 0.88))
	draw_circle(Vector2(14, 10), 14.0, Color(0.28, 0.20, 0.12, 0.85))
	# Kilau air & gelembung lumpur
	draw_line(Vector2(-20, -14), Vector2(4, -14), Color(0.86, 0.82, 0.70, 0.58), 3.0, true)
	draw_line(Vector2(6, 12), Vector2(22, 12), Color(0.86, 0.82, 0.70, 0.48), 2.5, true)
	draw_circle(Vector2(-14, 10), 4.0, Color(0.45, 0.34, 0.23, 0.85))
	draw_circle(Vector2(18, -8), 3.5, Color(0.45, 0.34, 0.23, 0.85))


func _on_body_entered(body: Node) -> void:
	if body is Player:
		is_player_inside = true
		body.set_speed_multiplier(slow_factor)


func _on_body_exited(body: Node) -> void:
	if body is Player and is_player_inside:
		is_player_inside = false
		body.set_speed_multiplier(1.0)
