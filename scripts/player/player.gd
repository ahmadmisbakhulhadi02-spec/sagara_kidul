extends CharacterBody2D
class_name Player
## Script pergerakan 2D Top-Down untuk karakter utama: Putri Kadita.
## Menggunakan tombol WASD atau Tombol Panah (diatur di Project Settings -> Input Map).

# Kecepatan jalan Putri Kadita (piksel per detik). Bisa diubah langsung di Inspector.
@export var move_speed: float = 260.0

# Bernilai false saat Kartu Info Tanaman atau layar Selesai sedang terbuka.
var can_move: bool = true

@onready var sprite: Sprite2D = $Sprite2D
@onready var camera: Camera2D = $Camera2D


## Mengatur batas kamera agar tidak keluar dari ukuran peta masing-masing level.
func set_camera_limits(left: int, top: int, right: int, bottom: int) -> void:
	if camera == null:
		return
	camera.limit_left = left
	camera.limit_top = top
	camera.limit_right = right
	camera.limit_bottom = bottom


func _physics_process(_delta: float) -> void:
	if not can_move:
		velocity = Vector2.ZERO
		move_and_slide()
		return

	# Membaca arah tombol WASD / Panah. Panjang vektor otomatis dinormalisasi agar gerak miring tidak terlalu cepat.
	var input_direction: Vector2 = Input.get_vector("move_left", "move_right", "move_up", "move_down")
	velocity = input_direction * move_speed
	move_and_slide()

	# Membalik arah gambar karakter saat berjalan ke kiri atau kanan.
	if input_direction.x < -0.05:
		sprite.flip_h = true
	elif input_direction.x > 0.05:
		sprite.flip_h = false
