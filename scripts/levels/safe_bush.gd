extends StaticBody2D
class_name SafeBush
## Semak taman biasa (tanpa duri) di Level 1:
## Menggunakan sprite Pixel Art Top-Down semak berbunga taman sebagai penghalang solid / pagar hidup.

const TEX_SAFE_BUSH := preload("res://assets/environments/stage1_safe_bush.png")


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	queue_redraw()


func _draw() -> void:
	# Bayangan lembut di bawah semak
	draw_circle(Vector2(2, 22), 36.0, Color(0, 0, 0, 0.24))
	# Sprite Pixel Art Semak Taman
	draw_texture_rect(TEX_SAFE_BUSH, Rect2(-46, -42, 92, 84), false)
