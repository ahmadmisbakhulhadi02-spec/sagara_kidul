extends CanvasLayer
class_name OnboardingHUD
## Komponen panduan pemain baru (ramah anak SD 7-12 tahun):
## 1. Kotak Misi Aktif (kiri atas di bawah TopBar) — selalu menampilkan 1-2 baris tujuan saat ini.
## 2. Tooltip Kontrol Awal (kiri bawah di atas FeedbackBar) — otomatis memudar hilang setelah
##    pemain sudah bergerak dan (opsional) melakukan interaksi pertama.

@export var require_interact_to_hide_tooltip: bool = false

var move_time_accum: float = 0.0
var has_moved_enough: bool = false
var has_interacted: bool = false
var tooltip_dismissed: bool = false

@onready var mission_title_label: Label = $MissionBox/Margin/VBox/MissionTitle
@onready var mission_detail_label: Label = $MissionBox/Margin/VBox/MissionDetail
@onready var controls_tooltip: PanelContainer = $ControlsTooltip
@onready var controls_label: Label = $ControlsTooltip/Margin/ControlsLabel


func _ready() -> void:
	controls_tooltip.visible = true
	controls_tooltip.modulate.a = 1.0


func _process(delta: float) -> void:
	if tooltip_dismissed:
		return

	var move_vec: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	if move_vec.length() > 0.1:
		move_time_accum += delta
		if move_time_accum >= 1.2:
			has_moved_enough = true
			_check_dismiss_tooltip()


## Memperbarui teks Kotak Misi Aktif (misal saat ganti dari Fase 1 ke Fase 2 di Stage 2).
func set_mission(title_text: String, detail_text: String) -> void:
	mission_title_label.text = title_text
	mission_detail_label.text = detail_text


## Mengatur teks Tooltip Kontrol awal sesuai kebutuhan level.
func set_controls_hint(text_value: String) -> void:
	controls_label.text = text_value


## Dipanggil ketika pemain melakukan interaksi pertama (misal memeriksa tanaman di Stage 1).
func notify_first_interaction() -> void:
	has_interacted = true
	_check_dismiss_tooltip()


func _check_dismiss_tooltip() -> void:
	if tooltip_dismissed:
		return
	if not has_moved_enough:
		return
	if require_interact_to_hide_tooltip and not has_interacted:
		return

	tooltip_dismissed = true
	var tween := create_tween()
	tween.tween_property(controls_tooltip, "modulate:a", 0.0, 0.55)
	tween.tween_callback(func() -> void: controls_tooltip.visible = false)
