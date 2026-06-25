extends Node

var players: Array[AudioStreamPlayer] = []
var low_spin_player: AudioStreamPlayer = null

func _ready():
	_create_players()

func _create_players():
	var sounds = {
		"hit": _gen_hit(),
		"pickup": _gen_pickup(),
		"player_death": _gen_player_death(),
		"enemy_death": _gen_enemy_death(),
		"wave_clear": _gen_wave_clear(),
		"wave_start": _gen_wave_start(),
	}
	for name in sounds:
		var p = AudioStreamPlayer.new()
		p.name = name
		p.stream = sounds[name]
		p.bus = &"Master"
		add_child(p)
		players.append(p)

	low_spin_player = AudioStreamPlayer.new()
	low_spin_player.name = "LowSpinWarning"
	low_spin_player.stream = _gen_low_spin_warning()
	low_spin_player.bus = &"Master"
	add_child(low_spin_player)

func play(name: String):
	for p in players:
		if p.name == name:
			p.pitch_scale = randf_range(0.9, 1.1)
			p.play()
			return

func set_low_spin_warning(enabled: bool):
	if enabled and not low_spin_player.playing:
		low_spin_player.play()
	elif not enabled and low_spin_player.playing:
		low_spin_player.stop()

static func _make_wav(samples: PackedByteArray, rate: int = 22050) -> AudioStreamWAV:
	var w = AudioStreamWAV.new()
	w.data = samples
	w.format = AudioStreamWAV.FORMAT_16_BITS
	w.mix_rate = rate
	w.stereo = false
	return w

static func _build_pcm(freq: float, duration: float, vol: float = 0.25, sweep: float = 0.0, noise: float = 0.0) -> PackedByteArray:
	var rate = 22050
	var n = int(rate * duration)
	var d = PackedByteArray()
	d.resize(n * 2)
	for i in range(n):
		var t = float(i) / rate
		var f = freq + sweep * t
		var v = sin(2.0 * PI * f * t) * vol * max(0.0, 1.0 - t / duration)
		v += (randf() * 2.0 - 1.0) * noise * max(0.0, 1.0 - t / duration)
		var s = int(clamp(v * 32767, -32768, 32767))
		d.encode_s16(i * 2, s)
	return d

static func _gen_hit() -> AudioStreamWAV:
	return _make_wav(_build_pcm(120, 0.15, 0.3, 0.0, 0.2))

static func _gen_pickup() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.35
	var n = int(rate * duration)
	var d = PackedByteArray()
	d.resize(n * 2)
	for i in range(n):
		var t = float(i) / rate
		var f = 600 + (t / duration) * 600
		var v = sin(2.0 * PI * f * t) * 0.25 * max(0.0, 1.0 - t / duration)
		v += sin(2.0 * PI * f * 1.5 * t) * 0.12 * max(0.0, 1.0 - t / duration)
		var s = int(clamp(v * 32767, -32768, 32767))
		d.encode_s16(i * 2, s)
	return _make_wav(d, rate)

static func _gen_player_death() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.8
	var n = int(rate * duration)
	var d = PackedByteArray()
	d.resize(n * 2)
	for i in range(n):
		var t = float(i) / rate
		var f = 400 - (t / duration) * 350
		var v = sin(2.0 * PI * f * t) * 0.3 * max(0.0, 1.0 - t / duration)
		var s = int(clamp(v * 32767, -32768, 32767))
		d.encode_s16(i * 2, s)
	return _make_wav(d, rate)

static func _gen_enemy_death() -> AudioStreamWAV:
	return _make_wav(_build_pcm(0, 0.12, 0.0, 0.0, 0.4))

static func _gen_low_spin_warning() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.5
	var n = int(rate * duration)
	var d = PackedByteArray()
	d.resize(n * 2)
	for i in range(n):
		var t = float(i) / rate
		var v = sin(2.0 * PI * 80 * t) * 0.15
		v += (randf() * 2.0 - 1.0) * 0.05
		v *= max(0.0, 1.0 - t / duration)
		var s = int(clamp(v * 32767, -32768, 32767))
		d.encode_s16(i * 2, s)
	var w = _make_wav(d, rate)
	w.loop_mode = AudioStreamWAV.LOOP_FORWARD
	w.loop_begin = 0
	w.loop_end = n
	return w

static func _gen_wave_clear() -> AudioStreamWAV:
	var rate = 22050
	var duration = 0.5
	var n = int(rate * duration)
	var d = PackedByteArray()
	d.resize(n * 2)
	var notes = [523, 659, 784]
	var note_len = n / 3
	for i in range(n):
		var t = float(i) / rate
		var note_idx = int(i / note_len)
		var f = notes[clamp(note_idx, 0, 2)] as float
		var local_t = (i % note_len) / float(note_len)
		var v = sin(2.0 * PI * f * t) * 0.25 * max(0.0, 1.0 - local_t / 1.0)
		var s = int(clamp(v * 32767, -32768, 32767))
		d.encode_s16(i * 2, s)
	return _make_wav(d, rate)

static func _gen_wave_start() -> AudioStreamWAV:
	return _make_wav(_build_pcm(90, 0.2, 0.35, 0.0, 0.15))
