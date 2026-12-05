class_name Synth
extends RefCounted
## Erzeugt alle Sounds und die Musik rein synthetisch (keine Fremd-Assets, keine Lizenzfragen).

const RATE := 22050


static func _to_stream(samples: PackedFloat32Array, loop: bool = false) -> AudioStreamWAV:
	var bytes := PackedByteArray()
	bytes.resize(samples.size() * 2)
	for i in samples.size():
		var v := clampf(samples[i], -1.0, 1.0)
		bytes.encode_s16(i * 2, int(v * 32000.0))
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = RATE
	s.stereo = false
	s.data = bytes
	if loop:
		s.loop_mode = AudioStreamWAV.LOOP_FORWARD
		s.loop_begin = 0
		s.loop_end = samples.size()
	return s


static func _buf(seconds: float) -> PackedFloat32Array:
	var b := PackedFloat32Array()
	b.resize(int(seconds * RATE))
	b.fill(0.0)
	return b


static func _tone(b: PackedFloat32Array, start: float, dur: float, freq: float, amp: float, decay: float = 6.0, harmonics: Array = [1.0], attack: float = 0.005) -> void:
	var s0 := int(start * RATE)
	var n := int(dur * RATE)
	for i in n:
		var idx := s0 + i
		if idx >= b.size():
			break
		var t := float(i) / RATE
		var env := minf(1.0, t / attack) * exp(-decay * t)
		var v := 0.0
		for h in harmonics.size():
			v += sin(TAU * freq * (h + 1) * t) * float(harmonics[h])
		b[idx] += v * env * amp


static func _noise(b: PackedFloat32Array, start: float, dur: float, amp: float, decay: float, lowpass: float, rng: RandomNumberGenerator) -> void:
	var s0 := int(start * RATE)
	var n := int(dur * RATE)
	var y := 0.0
	for i in n:
		var idx := s0 + i
		if idx >= b.size():
			break
		var t := float(i) / RATE
		y += (rng.randf_range(-1.0, 1.0) - y) * lowpass
		b[idx] += y * amp * exp(-decay * t)


static func make(name: String) -> AudioStreamWAV:
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(name)
	match name:
		"ui_click":
			var b := _buf(0.08)
			_tone(b, 0.0, 0.08, 1320.0, 0.25, 50.0)
			return _to_stream(b)
		"ui_hover":
			var b := _buf(0.05)
			_tone(b, 0.0, 0.05, 990.0, 0.08, 70.0)
			return _to_stream(b)
		"pickup":
			var b := _buf(0.45)
			_tone(b, 0.0, 0.3, 659.25, 0.25, 9.0, [1.0, 0.3])
			_tone(b, 0.1, 0.35, 987.77, 0.25, 8.0, [1.0, 0.3])
			return _to_stream(b)
		"success":
			var b := _buf(1.0)
			_tone(b, 0.0, 0.6, 523.25, 0.2, 5.0, [1.0, 0.4, 0.1])
			_tone(b, 0.12, 0.6, 659.25, 0.2, 5.0, [1.0, 0.4, 0.1])
			_tone(b, 0.24, 0.8, 783.99, 0.22, 4.0, [1.0, 0.4, 0.1])
			return _to_stream(b)
		"deny":
			var b := _buf(0.25)
			_tone(b, 0.0, 0.25, 220.0, 0.18, 12.0, [1.0, 0.5])
			return _to_stream(b)
		"phone_vibrate":
			var b := _buf(1.1)
			for p in 2:
				var s0 := int((p * 0.55) * RATE)
				for i in int(0.38 * RATE):
					var t := float(i) / RATE
					var am := 0.6 + 0.4 * sin(TAU * 24.0 * t)
					b[s0 + i] += (sin(TAU * 172.0 * t) + 0.4 * sin(TAU * 344.0 * t)) * 0.25 * am * minf(1.0, t * 60.0)
			return _to_stream(b)
		"msg_in":
			var b := _buf(0.6)
			_tone(b, 0.0, 0.4, 1174.66, 0.2, 9.0, [1.0, 0.2])
			_tone(b, 0.11, 0.45, 1567.98, 0.2, 8.0, [1.0, 0.2])
			return _to_stream(b)
		"msg_out":
			var b := _buf(0.35)
			_noise(b, 0.0, 0.35, 0.18, 10.0, 0.25, rng)
			_tone(b, 0.0, 0.2, 880.0, 0.08, 18.0)
			return _to_stream(b)
		"heartbeat":
			var b := _buf(1.0)
			for beat: float in [0.0, 0.22]:
				for i in int(0.25 * RATE):
					var t := float(i) / RATE
					var f := 70.0 - 30.0 * t
					b[int(beat * RATE) + i] += sin(TAU * f * t) * exp(-16.0 * t) * (0.9 if beat == 0.0 else 0.65)
			return _to_stream(b)
		"bark":
			var b := _buf(0.3)
			for i in b.size():
				var t := float(i) / RATE
				var f := 520.0 - 900.0 * t
				b[i] += (sin(TAU * f * t) * 0.6 + rng.randf_range(-0.4, 0.4)) * exp(-14.0 * t) * minf(1.0, t * 200.0) * 0.4
			return _to_stream(b)
		"step":
			var b := _buf(0.12)
			_noise(b, 0.0, 0.12, 0.25, 40.0, 0.18, rng)
			return _to_stream(b)
		"door":
			var b := _buf(0.6)
			_noise(b, 0.0, 0.6, 0.3, 8.0, 0.05, rng)
			_tone(b, 0.0, 0.3, 90.0, 0.3, 14.0)
			return _to_stream(b)
		"car_door":
			var b := _buf(0.5)
			_noise(b, 0.0, 0.2, 0.5, 30.0, 0.3, rng)
			_tone(b, 0.0, 0.4, 65.0, 0.5, 12.0)
			return _to_stream(b)
		"page":
			var b := _buf(0.4)
			_noise(b, 0.0, 0.4, 0.2, 9.0, 0.5, rng)
			return _to_stream(b)
		"amb_crickets":
			var b := _buf(6.0)
			_noise(b, 0.0, 6.0, 0.05, 0.0, 0.01, rng)
			var t0 := 0.0
			while t0 < 5.6:
				var f := rng.randf_range(4200.0, 4800.0)
				for k in 3:
					_tone(b, t0 + k * 0.05, 0.035, f, 0.035, 60.0)
				t0 += rng.randf_range(0.18, 0.5)
			return _to_stream(b, true)
		"amb_forest":
			var b := _buf(8.0)
			var y := 0.0
			for i in b.size():
				y += (rng.randf_range(-1.0, 1.0) - y) * 0.02
				var t := float(i) / RATE
				b[i] += y * 0.35 * (0.7 + 0.3 * sin(TAU * t / 8.0))
			for k in 5:
				var st := rng.randf_range(0.2, 7.0)
				var base := rng.randf_range(2200.0, 3600.0)
				for j in rng.randi_range(2, 4):
					var s0 := int((st + j * 0.13) * RATE)
					for i in int(0.09 * RATE):
						if s0 + i >= b.size():
							break
						var t := float(i) / RATE
						var f := base + 1400.0 * t / 0.09
						b[s0 + i] += sin(TAU * f * t) * 0.05 * sin(PI * t / 0.09)
			return _to_stream(b, true)
		"amb_room":
			var b := _buf(5.0)
			var y := 0.0
			for i in b.size():
				y += (rng.randf_range(-1.0, 1.0) - y) * 0.01
				b[i] = y * 0.25
			return _to_stream(b, true)
		"engine":
			var b := _buf(4.0)
			for i in b.size():
				var t := float(i) / RATE
				b[i] = (sin(TAU * 48.0 * t) * 0.3 + sin(TAU * 96.0 * t) * 0.15 + rng.randf_range(-0.05, 0.05)) * (0.8 + 0.2 * sin(TAU * 3.0 * t))
			return _to_stream(b, true)
		"bird_flutter":
			var b := _buf(1.2)
			for k in 10:
				_noise(b, k * 0.09, 0.07, 0.25, 30.0, 0.4, rng)
			_tone(b, 0.3, 0.2, 3200.0, 0.08, 15.0)
			return _to_stream(b)
	var silent := _buf(0.05)
	return _to_stream(silent)


## Leitmotiv: sanftes "Klavier" (additive Synthese), 4 Takte Akkorde + Melodie, Loop.
static func make_music(name: String) -> AudioStreamWAV:
	var bpm := 72.0 if name == "theme" else 60.0
	var beat := 60.0 / bpm
	# Akkordfolge (Grundtöne in Hz): F – C – Dm – Bb  /  F – C – Bb – C
	var chords := [
		[174.61, 220.0, 261.63], [130.81, 164.81, 196.0], [146.83, 174.61, 220.0], [116.54, 146.83, 174.61],
		[174.61, 220.0, 261.63], [130.81, 164.81, 196.0], [116.54, 146.83, 174.61], [130.81, 164.81, 196.0],
	]
	var melody := [
		[0, 523.25, 1.5], [1.5, 587.33, 0.5], [2, 659.25, 2],
		[4, 659.25, 1], [5, 587.33, 1], [6, 523.25, 2],
		[8, 587.33, 1.5], [9.5, 523.25, 0.5], [10, 440.0, 2],
		[12, 466.16, 1], [13, 523.25, 1], [14, 587.33, 2],
		[16, 523.25, 1.5], [17.5, 587.33, 0.5], [18, 659.25, 1], [19, 698.46, 1],
		[20, 783.99, 2], [22, 659.25, 2],
		[24, 698.46, 1], [25, 659.25, 1], [26, 587.33, 2],
		[28, 523.25, 3],
	]
	var bars := chords.size()
	var total := bars * 4 * beat
	var b := _buf(total + 0.01)
	var piano := [1.0, 0.4, 0.15]
	for bi in bars:
		var t0: float = bi * 4 * beat
		var ch: Array = chords[bi]
		# Arpeggio
		for k in 8:
			var note: float = ch[k % 3] * (2.0 if k >= 3 and k < 6 else 1.0)
			_tone(b, t0 + k * beat * 0.5, beat * 1.6, note, 0.07, 1.6, piano, 0.01)
		# Bass
		_tone(b, t0, beat * 4.0, ch[0] * 0.5, 0.11, 0.7, [1.0, 0.3], 0.02)
		# Streicher-Pad
		if name != "theme_quiet":
			for n in ch:
				var s0 := int(t0 * RATE)
				var dur := int(4 * beat * RATE)
				for i in dur:
					if s0 + i >= b.size():
						break
					var tt := float(i) / dur
					var env := sin(PI * tt) * 0.022
					b[s0 + i] += sin(TAU * n * 2.0 * float(i) / RATE) * env
	if name != "tender":
		for m in melody:
			_tone(b, m[0] * beat, m[2] * beat + 1.5, m[1], 0.12, 1.3, piano, 0.008)
	else:
		for m in melody:
			_tone(b, m[0] * beat, m[2] * beat + 2.0, m[1] * 0.5, 0.11, 0.9, piano, 0.01)
	# Weiches Fade an Loop-Grenzen gegen Klicks
	var fade := int(0.05 * RATE)
	for i in fade:
		var f := float(i) / fade
		b[i] *= f
		b[b.size() - 1 - i] *= f
	return _to_stream(b, true)
