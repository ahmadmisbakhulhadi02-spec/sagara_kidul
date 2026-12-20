extends StaticBody2D
class_name SafeBush
## Semak taman biasa (tanpa duri) di Level 1:
## Tampilan seragam dengan Semak Berduri (semak hijau rimbun bulat),
## tetapi TIDAK memiliki duri dan berfungsi sebagai penghalang solid / pagar hidup.


func _ready() -> void:
	queue_redraw()


func _draw() -> void:
	# Bayangan lembut di bawah semak
	draw_circle(Vector2(2, 24), 38.0, Color(0, 0, 0, 0.24))
	# Badan semak hijau rimbun berlapis (mirip Semak Berduri, tanpa duri!)
	draw_circle(Vector2(0, 2), 36.0, Color(0.14, 0.30, 0.14, 1.0))
	draw_circle(Vector2(-18, 6), 24.0, Color(0.16, 0.34, 0.15, 1.0))
	draw_circle(Vector2(18, 6), 24.0, Color(0.16, 0.34, 0.15, 1.0))
	draw_circle(Vector2(-12, -12), 23.0, Color(0.22, 0.44, 0.19, 1.0))
	draw_circle(Vector2(13, -10), 22.0, Color(0.22, 0.44, 0.19, 1.0))
	draw_circle(Vector2(0, -16), 21.0, Color(0.28, 0.52, 0.22, 1.0))
	# Highlight daun halus di bagian atas
	draw_circle(Vector2(-8, -18), 9.0, Color(0.38, 0.64, 0.28, 0.85))
	draw_circle(Vector2(10, -14), 8.0, Color(0.38, 0.64, 0.28, 0.85))
	draw_circle(Vector2(0, -2), 10.0, Color(0.32, 0.56, 0.24, 0.80))
