extends Area2D
class_name MudZone
## Genangan lumpur Pixel Art di hutan/tepi sungai (Level 2 & Level 3).
## Memiliki 2 jenis dengan nama label sama ("Lumpur"):
## - "slow"     : Lumpur kental yang memperlambat langkah Kadita.
## - "slippery" : Lumpur licin yang membuat Kadita meluncur dengan inersia.

const TEX_MUD: Texture2D = preload("res://assets/objects/stage2_mud_puddle.png")

@export_enum("slow", "slippery") var mud_type: String = "slow"
@export var slow_factor: float = 0.52

var is_player_inside: bool = false


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	body_entered.connect(_on_body_entered)
	body_exited.connect(_on_body_exited)
	queue_redraw()


func _draw() -> void:
	# Render aset Pixel Art stage2_mud_puddle.png selaras dengan radius kolisi ~82px
	var tint := Color(1.0, 1.0, 1.0, 0.96) if mud_type == "slippery" else Color(0.90, 0.86, 0.82, 0.97)
	draw_texture_rect(TEX_MUD, Rect2(-93.0, -80.0, 186.0, 160.0), false, tint)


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
