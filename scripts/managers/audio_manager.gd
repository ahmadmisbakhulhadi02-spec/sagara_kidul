extends Node
## AudioManager (Autoload)
## Mengelola musik latar (BGM), efek suara (SFX), sulih suara (Voice Over),
## dan efek suara bintang kemenangan (ascending golden chime) untuk Sagara Kidul.

const BGM_PATHS: Dictionary = {
	"menu": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_menu.ogg",
	"level1_2": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_level1_2.ogg",
	"level3": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_level3.ogg",
	"komik": "res://assets/audio/Audio_Sagara_Kidul/bgm/bgm_komik.ogg",
}

const SFX_FILES: Dictionary = {
	"click": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_ui_click.wav",
	"page_turn": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_page_turn.wav",
	"correct": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_pilih_benar.wav",
	"wrong": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_pilih_salah.wav",
	"hazard": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_kena_rintangan.wav",
	"cave_whisper": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_gua_bisikan.wav",
	"magic_heal": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_magic_heal.wav",
	"level_clear": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_level_clear.wav",
	"achievement": "res://assets/audio/Audio_Sagara_Kidul/sfx/sfx_level_clear.wav",
}

const VOICE_FILES: Dictionary = {
	"bisikan_gua": "res://assets/audio/Audio_Sagara_Kidul/voice/vo_bisikan_gua.wav",
}

var bgm_player: AudioStreamPlayer
var sfx_player: AudioStreamPlayer
var voice_player: AudioStreamPlayer
var star_player: AudioStreamPlayer
var fallback_tones: Dictionary = {}
var star_chimes: Array[AudioStreamWAV] = []
var current_bgm_path: String = ""


func _ready() -> void:
	# Tetap aktif saat game sedang dijeda (Pause) agar klik tombol tetap bersuara.
	process_mode = Node.PROCESS_MODE_ALWAYS

	bgm_player = AudioStreamPlayer.new()
	add_child(bgm_player)

	sfx_player = AudioStreamPlayer.new()
	add_child(sfx_player)

	voice_player = AudioStreamPlayer.new()
	add_child(voice_player)

	star_player = AudioStreamPlayer.new()
	add_child(star_player)

	_build_fallback_tones()
	_build_star_chimes()
	apply_volumes()


## Menerapkan volume BGM, SFX, Voice, dan Star Chime dari pengaturan di GameManager.
func apply_volumes() -> void:
	bgm_player.volume_db = _linear_to_safe_db(GameManager.bgm_volume)
	sfx_player.volume_db = _linear_to_safe_db(GameManager.sfx_volume)
	voice_player.volume_db = _linear_to_safe_db(GameManager.sfx_volume)
	star_player.volume_db = _linear_to_safe_db(GameManager.sfx_volume)


## Memutar musik latar berdasarkan kata kunci ("menu", "level1_2", "level3", "komik").
func play_bgm_key(bgm_key: String) -> void:
	var path: String = BGM_PATHS.get(bgm_key, "")
	if path != "":
		play_bgm(path)


## Memutar musik latar jika file BGM tersedia dan otomatis mengaktifkan loop.
func play_bgm(bgm_path: String) -> void:
	if not ResourceLoader.exists(bgm_path):
		return

	if current_bgm_path == bgm_path and bgm_player.playing:
		return

	var stream: AudioStream = load(bgm_path)
	if stream == null:
		return

	if stream is AudioStreamOggVorbis:
		stream.loop = true

	current_bgm_path = bgm_path
	bgm_player.stream = stream
	apply_volumes()
	bgm_player.play()


## Memutar sulih suara (Voice Over), misalnya "bisikan_gua".
func play_voice(voice_name: String) -> void:
	if GameManager.sfx_volume <= 0.01:
		return
	var voice_path: String = VOICE_FILES.get(voice_name, "")
	if voice_path == "" or not ResourceLoader.exists(voice_path):
		return
	var stream: AudioStream = load(voice_path)
	if stream == null:
		return
	apply_volumes()
	voice_player.stream = stream
	voice_player.play()


## Memutar efek suara denting bintang emas naik nada (star_number = 1, 2, atau 3).
func play_star_sfx(star_number: int) -> void:
	if GameManager.sfx_volume <= 0.01 or star_chimes.is_empty():
		return
	var idx: int = clampi(star_number - 1, 0, star_chimes.size() - 1)
	apply_volumes()
	star_player.stream = star_chimes[idx]
	star_player.play()


## Memutar efek suara: "click", "page_turn", "correct", "wrong", "hazard", "cave_whisper", "magic_heal", "level_clear", "achievement".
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


## Membuat 3 denting lonceng bintang emas bernada naik (C6 -> E6 -> G6+C7) untuk animasi menang level.
func _build_star_chimes() -> void:
	star_chimes.clear()
	star_chimes.append(_create_bell_chime(1046.5, 0.0, 0.34, 0.34))      # Bintang 1: C6
	star_chimes.append(_create_bell_chime(1318.5, 0.0, 0.36, 0.36))      # Bintang 2: E6
	star_chimes.append(_create_bell_chime(1568.0, 2093.0, 0.48, 0.38))   # Bintang 3: G6 + kilau C7


func _create_bell_chime(freq_main: float, freq_sparkle: float, duration_sec: float, amplitude: float) -> AudioStreamWAV:
	var sample_rate: int = 22050
	var total_samples: int = int(sample_rate * duration_sec)
	var data := PackedByteArray()
	data.resize(total_samples * 2)

	for i in range(total_samples):
		var t: float = float(i) / float(sample_rate)
		var attack: float = minf(t / 0.008, 1.0)
		var decay_main: float = exp(-t * 7.5)
		var decay_over: float = exp(-t * 14.0)
		var s: float = (
			sin(TAU * freq_main * t) * 0.65 * decay_main
			+ sin(TAU * freq_main * 2.0 * t) * 0.25 * decay_over
			+ sin(TAU * freq_main * 3.0 * t) * 0.10 * exp(-t * 20.0)
		)
		if freq_sparkle > 0.0 and t > 0.055:
			var ts: float = t - 0.055
			s += sin(TAU * freq_sparkle * ts) * 0.42 * exp(-ts * 8.0)
		var sample_val: float = clampf(s * amplitude * attack, -0.95, 0.95)
		var pcm: int = clampi(int(sample_val * 32767.0), -32768, 32767)
		data.encode_s16(i * 2, pcm)

	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav


## Membuat nada singkat sementara (AudioStreamWAV) sebagai placeholder SFX.
func _build_fallback_tones() -> void:
	fallback_tones["click"] = _create_tone(520.0, 0.06, 0.22)
	fallback_tones["page_turn"] = _create_tone(440.0, 0.07, 0.18)
	fallback_tones["correct"] = _create_two_tone(587.3, 880.0, 0.11, 0.28)
	fallback_tones["wrong"] = _create_two_tone(320.0, 230.0, 0.14, 0.28)
	fallback_tones["hazard"] = _create_tone(180.0, 0.2, 0.32)
	fallback_tones["cave_whisper"] = _create_two_tone(392.0, 523.2, 0.16, 0.26)
	fallback_tones["magic_heal"] = _create_two_tone(523.2, 1046.5, 0.2, 0.28)
	fallback_tones["level_clear"] = _create_two_tone(659.2, 987.8, 0.18, 0.3)
	fallback_tones["achievement"] = fallback_tones["level_clear"]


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
