extends Node

## Self-contained procedural AudioManager (CC0 / royalty-free synthesized SFX + gentle forest BGM).

var _bgm_player := AudioStreamPlayer.new()
var _sfx_player := AudioStreamPlayer.new()
var _sounds: Dictionary = {}
var muted: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_bgm_player)
	add_child(_sfx_player)

	_sounds["fly"] = _load_or("res://assets/audio/fly_start.wav", _make_sweep(340.0, 680.0, 0.16, 0.25))
	_sounds["fly_end"] = _load_or("res://assets/audio/fly_end.wav", _make_sweep(560.0, 320.0, 0.12, 0.22))
	_sounds["wrong"] = _load_or("res://assets/audio/wrong.wav", _make_sweep(210.0, 130.0, 0.22, 0.30))
	_sounds["monster"] = _load_or("res://assets/audio/monster.wav", _make_sweep(420.0, 620.0, 0.14, 0.24))
	_sounds["branch_break"] = _load_or("res://assets/audio/branch_break.wav", _make_sweep(180.0, 75.0, 0.28, 0.35))
	_sounds["win"] = _load_or("res://assets/audio/level_complete.wav", _make_arpeggio([523.25, 659.25, 783.99, 1046.5], 0.11, 0.28))
	_sounds["fail"] = _load_or("res://assets/audio/level_fail.wav", _make_arpeggio([349.23, 293.66, 220.0], 0.18, 0.28))
	_sounds["pop"] = _load_or("res://assets/audio/button_tap.wav", _make_sweep(480.0, 720.0, 0.08, 0.22))

	_bgm_player.finished.connect(func() -> void:
		if not muted and _bgm_player.stream != null:
			_bgm_player.play()
	)
	_play_random_bgm()


func _play_random_bgm() -> void:
	var tracks: Array[AudioStream] = []
	for p in ["res://assets/audio/bgm.mp3", "res://assets/audio/bgm.ogg", "res://assets/audio/backgroud_music.mp3"]:
		if ResourceLoader.exists(p):
			var s := load(p) as AudioStream
			if s != null:
				tracks.append(s)
	for i in range(8):
		for ext in [".mp3", ".ogg", ".wav"]:
			var tp := "res://assets/audio/bgm_%d%s" % [i, ext]
			if ResourceLoader.exists(tp):
				var s := load(tp) as AudioStream
				if s != null:
					tracks.append(s)
	if tracks.is_empty():
		_bgm_player.stream = _make_bgm_loop()
	else:
		_bgm_player.stream = tracks[randi() % tracks.size()]
	_bgm_player.volume_db = -14.0
	_bgm_player.play()


func set_bgm_for_theme(theme_idx: int) -> void:
	var stream := _load_or("res://assets/audio/bgm_%d.ogg" % theme_idx, _load_or("res://assets/audio/bgm.ogg", _make_bgm_loop()))
	if _bgm_player.stream != stream:
		_bgm_player.stream = stream
		if not muted:
			_bgm_player.play()
	elif not _bgm_player.playing and not muted:
		_bgm_player.play()


func _load_or(res_path: String, fallback: AudioStream) -> AudioStream:
	for ext_path in [res_path, res_path.get_basename() + ".ogg", res_path.get_basename() + ".mp3"]:
		if ResourceLoader.exists(ext_path):
			var s := load(ext_path) as AudioStream
			if s != null:
				return s
	return fallback


func play_sfx(name: String, pitch: float = 1.0) -> void:
	if muted or not _sounds.has(name):
		return
	var p := AudioStreamPlayer.new()
	p.stream = _sounds[name]
	p.pitch_scale = pitch
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()


func play_monster_voice(bid: String) -> void:
	var pitch := 1.0
	match bid:
		"classic_red": pitch = 0.85
		"fluffy_silkie": pitch = 1.08
		"tiny_bantam": pitch = 1.32
		"polish_crested": pitch = 0.95
	play_sfx("monster", pitch)


func _make_sweep(f0: float, f1: float, dur: float, amp: float) -> AudioStreamWAV:
	var rate := 22050
	var count := int(dur * rate)
	var data := PackedByteArray()
	data.resize(count * 2)
	var phase := 0.0
	for i in range(count):
		var t := float(i) / float(count)
		var freq := lerpf(f0, f1, t)
		phase += TAU * freq / float(rate)
		var env := sin(t * PI)
		var sample := int(clampf(sin(phase) * env * amp, -1.0, 1.0) * 32767.0)
		data.encode_s16(i * 2, sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _make_arpeggio(notes: Array, step_dur: float, amp: float) -> AudioStreamWAV:
	var rate := 22050
	var step_samples := int(step_dur * rate)
	var total := step_samples * notes.size()
	var data := PackedByteArray()
	data.resize(total * 2)
	for n_idx in range(notes.size()):
		var freq := float(notes[n_idx])
		for i in range(step_samples):
			var t := float(i) / float(step_samples)
			var env := (1.0 - t) * minf(1.0, t * 12.0)
			var val := sin(TAU * freq * float(i) / float(rate)) * env * amp
			var sample := int(clampf(val, -1.0, 1.0) * 32767.0)
			data.encode_s16((n_idx * step_samples + i) * 2, sample)
	var wav := AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = rate
	wav.data = data
	return wav


func _make_bgm_loop() -> AudioStreamWAV:
	var melody := [523.25, 659.25, 783.99, 659.25, 587.33, 698.46, 880.0, 698.46]
	var wav := _make_arpeggio(melody, 0.36, 0.16)
	wav.loop_mode = AudioStreamWAV.LOOP_FORWARD
	wav.loop_end = wav.data.size() / 2
	return wav
