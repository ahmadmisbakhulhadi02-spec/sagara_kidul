extends Area2D
class_name CheckpointZone
## Zona titik pengamatan untuk Level 2 & Level 3:
## - "cave"           : Gua Pertapaan (+25, membuka Kompas)
## - "correct_branch" : Titik jalur benar (+25, ditandai panel gelap "Jalur Benar ✓")
## - "dead_end"       : Jalan buntu (-15, TANPA ikon batu berlumut agar tidak menipu pemain)

signal zone_triggered(zone: CheckpointZone)

@export var zone_id: String = "point_1"
@export var zone_label: String = "Jalur Benar"
@export var completed_label: String = "Jalur Benar ✓"
@export var neutral_label: String = ""
@export var hide_label_until_triggered: bool = true
@export_enum("cave", "correct_branch", "dead_end") var zone_type: String = "correct_branch"
@export var requires_cave: bool = false
@export var custom_icon: Texture2D
@export var show_icon: bool = true
@export var auto_hide_completed_seconds: float = 0.0
@export_multiline var feedback_message: String = ""
@export var return_position: Vector2 = Vector2.ZERO

var is_completed: bool = false
var is_cooling_down: bool = false

@onready var sprite: Sprite2D = $Sprite2D
@onready var status_panel: PanelContainer = $StatusPanel
@onready var label: Label = $StatusPanel/Margin/Label


func _ready() -> void:
	if custom_icon != null:
		sprite.texture = custom_icon

	if zone_type == "cave":
		status_panel.position.y = -242.0
		sprite.visible = custom_icon != null and show_icon
	elif zone_type == "dead_end":
		sprite.visible = custom_icon != null and show_icon
	else:
		sprite.visible = show_icon

	if hide_label_until_triggered:
		if neutral_label != "":
			label.text = neutral_label
			status_panel.visible = true
		else:
			status_panel.visible = false
	else:
		label.text = zone_label
		status_panel.visible = true

	body_entered.connect(_on_body_entered)


func _on_body_entered(body: Node) -> void:
	if not (body is Player) or is_completed or is_cooling_down:
		return

	zone_triggered.emit(self)

	if zone_type == "dead_end":
		is_cooling_down = true
		await get_tree().create_timer(1.2).timeout
		is_cooling_down = false


func mark_completed() -> void:
	is_completed = true
	label.text = completed_label if completed_label != "" else (zone_label + " ✓")
	label.add_theme_color_override("font_color", Color(0.58, 0.98, 0.68, 1))
	status_panel.modulate.a = 1.0
	status_panel.visible = true
	if sprite.visible:
		var tween := create_tween()
		tween.tween_property(sprite, "modulate", Color(1.3, 1.4, 0.9, 1.0), 0.18)
		tween.tween_property(sprite, "modulate", Color(0.75, 0.96, 0.78, 0.85), 0.25)
	if auto_hide_completed_seconds > 0.0:
		var hide_tween := create_tween()
		hide_tween.tween_interval(auto_hide_completed_seconds)
		hide_tween.tween_property(status_panel, "modulate:a", 0.0, 0.4)
		hide_tween.tween_callback(func() -> void: status_panel.visible = false)
