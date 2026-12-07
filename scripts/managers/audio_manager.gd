extends Node
## AudioManager (Autoload)
## Mengelola musik latar (BGM) dan efek suara (SFX) untuk Sagara Kidul.
## Jika file audio asli (.ogg / .wav) sudah ditaruh di assets/audio/, otomatis dipakai.
## Jika belum ada, AudioManager memakai nada SFX sementara agar pengujian Beta tetap bersuara.

const SFX_FILES: Dictionary = {
	"click": "res://assets/audio/sfx_click.wav",
	"correct": "res://assets/audio/sfx_correct.wav",
	"wrong": "res://assets/audio/sfx_wrong.wav",
	"hazard": "res://assets/audio/sfx_hazard.wav",
	"achievement": "res://assets/audio/sfx_achievement.wav",
}

var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var fallback_tones: Dictionary = {}


func _ready() -> void:
	# Tetap aktif saat game sedang dijeda (Pause) agar klik tombol tetap bersuara.
	process_mode = Node.PROCESS_MODE_ALWAYS

	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)

	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)

	_build_fallback_tones()
	apply_volumes()


## Menerapkan volume BGM dan SFX dari pengaturan di GameManager.
func apply_volumes() -> void:
	bgm_player.volume_db = _linear_to_safe_db(GameManager.bgm_volume)
	sfx_player.volume_db = _linear_to_safe_db(GameManager.sfx_volume)


## Memutar musik latar jika file BGM tersedia di folder assets/audio/.
func play_bgm(bgm_path: String) -> void:
	if not ResourceLoader.exists(bgm_path):
		return

	var stream: AudioStream = load(bgm_path)
	if stream == null:
		return

	if bgm_player.stream == stream and bgm_player.playing:
		return

	bgm_player.stream = stream
	apply_volumes()
	bgm_player.play()


## Memutar efek suara: "click", "correct", "wrong", "hazard", atau "achievement".
func play_sfx(sfx_name: String) -> void:
	if GameManager.sfx_volume <= 0.01:
		return

	apply_volumes()

	var custom_path: String = SFX_FILES.get(sfx_name, "")
	if custom_path != "" and ResourceLoader.exists(custom_path):
		var custom_stream: AudioStream = load(custom_path)
		if custom_stream != null:
			sfx_player.stream = custom_stream
			sfx_player.play()
			return

	if fallback_tones.has(sfx_name):
		sfx_player.stream = fallback_tones[sfx_name]
		sfx_player.play()


func _linear_to_safe_db(value: float) -> float:
	if value <= 0.01:
		return -80.0
	return linear_to_db(clampf(value, 0.01, 1.0))


## Membuat nada singkat sementara (AudioStreamWAV) sebagai placeholder SFX.
func _build_fallback_tones() -> void:
	fallback_tones["click"] = _create_tone(520.0, 0.06, 0.22)
	fallback_tones["correct"] = _create_two_tone(587.3, 880.0, 0.11, 0.28)
	fallback_tones["wrong"] = _create_two_tone(320.0, 230.0, 0.14, 0.28)
	fallback_tones["hazard"] = _create_tone(180.0, 0.2, 0.32)
	fallback_tones["achievement"] = _create_two_tone(659.2, 987.8, 0.18, 0.3)


func _create_tone(freq_hz: float, duration_sec: float, amplitude: float) -> AudioStreamWAV:
	return _create_two_tone(freq_hz, freq_hz, duration_sec * 0.5, amplitude)


func _create_two_tone(freq_a: float, freq_b: float, half_duration: float, amplitude: float) -> AudioStreamWAV:
	var sample_rate: int = 22050
	var half_samples: int = int(sample_rate * half_duration)
	var total_samples: int = half_samples * 2
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	for i in range(total_samples):
		var freq: float = freq_a if i < half_samples else freq_b
		var t: float = float(i) / float(sample_rate)
		var env: float = 1.0 - (float(i) / float(total_samples))
		var sample_val: float = sin(TAU * freq * t) * amplitude * env
		var pcm: int = clampi(int(sample_val * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, pcm)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav
