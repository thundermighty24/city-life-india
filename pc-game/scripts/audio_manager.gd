extends Node

const SAMPLE_RATE := 22050
var ambience_player: AudioStreamPlayer
var market_ambience_player: AudioStreamPlayer
var waterfront_ambience_player: AudioStreamPlayer
var rain_ambience_player: AudioStreamPlayer
var weather_ambience_target_db := -80.0
var event_cooldowns: Dictionary = {}
var rng := RandomNumberGenerator.new()
var engine_players: Dictionary = {}

func _ready() -> void:
	rng.seed = 731942
	_build_ambience()
	_play_ambience()
	_build_market_ambience()
	_build_waterfront_ambience()
	_build_rain_ambience()

func _build_ambience() -> void:
	ambience_player = AudioStreamPlayer.new()
	ambience_player.name = "CoastalAmbience"
	ambience_player.volume_db = -25.0
	ambience_player.stream = _make_ambience_loop()
	add_child(ambience_player)

func _play_ambience() -> void:
	if is_instance_valid(ambience_player):
		ambience_player.play()

func _build_market_ambience() -> void:
	market_ambience_player = AudioStreamPlayer.new()
	market_ambience_player.name = "FishMarketAmbience"
	market_ambience_player.volume_db = -80.0
	market_ambience_player.stream = _make_market_ambience_loop()
	add_child(market_ambience_player)
	market_ambience_player.play()

func update_market_ambience(listener_position: Vector3) -> void:
	if not is_instance_valid(market_ambience_player):
		return
	var market_center := Vector3(38.0, 0.0, 16.0)
	var distance := Vector2(listener_position.x - market_center.x, listener_position.z - market_center.z).length()
	var blend := 1.0 - clampf((distance - 7.0) / 34.0, 0.0, 1.0)
	market_ambience_player.volume_db = lerpf(-80.0, -23.0, blend)

func _build_waterfront_ambience() -> void:
	waterfront_ambience_player = AudioStreamPlayer.new()
	waterfront_ambience_player.name = "WaterfrontWavesAmbience"
	waterfront_ambience_player.volume_db = -80.0
	waterfront_ambience_player.stream = _make_waterfront_ambience_loop()
	add_child(waterfront_ambience_player)
	waterfront_ambience_player.play()

func update_waterfront_ambience(listener_position: Vector3) -> void:
	if not is_instance_valid(waterfront_ambience_player):
		return
	var waterfront_center := Vector3(-25.0, 0.0, -88.0)
	var distance := Vector2(listener_position.x - waterfront_center.x, listener_position.z - waterfront_center.z).length()
	var blend := 1.0 - clampf((distance - 10.0) / 48.0, 0.0, 1.0)
	waterfront_ambience_player.volume_db = lerpf(-80.0, -24.0, blend)

func _process(delta: float) -> void:
	if is_instance_valid(rain_ambience_player):
		rain_ambience_player.volume_db = move_toward(rain_ambience_player.volume_db, weather_ambience_target_db, delta * 8.0)

func _build_rain_ambience() -> void:
	rain_ambience_player = AudioStreamPlayer.new()
	rain_ambience_player.name = "MonsoonRainAmbience"
	rain_ambience_player.volume_db = -80.0
	rain_ambience_player.stream = _make_rain_ambience_loop()
	add_child(rain_ambience_player)
	rain_ambience_player.play()

func update_weather_ambience(next_weather: String) -> void:
	match next_weather:
		"rain":
			weather_ambience_target_db = -30.0
		"overcast":
			weather_ambience_target_db = -48.0
		_:
			weather_ambience_target_db = -80.0

func _make_rain_ambience_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 5
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var wind := sin(TAU * 0.22 * t) * 0.035 + sin(TAU * 0.41 * t + 0.7) * 0.018
		var rainfall := (rng.randf() * 2.0 - 1.0) * 0.12
		var patter := sin(TAU * 940.0 * t) * 0.018 + sin(TAU * 1470.0 * t + 0.3) * 0.012
		var drop_envelope := maxf(0.0, sin(TAU * 3.7 * t + 0.4))
		var sample := clampf(wind + rainfall + patter * drop_envelope, -0.65, 0.65)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _make_waterfront_ambience_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 6
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var swell := 0.5 + 0.5 * sin(TAU * t / 6.0 - PI * 0.5)
		var surf := sin(TAU * 74.0 * t) * 0.022 + sin(TAU * 112.0 * t + 0.6) * 0.012
		var breeze := sin(TAU * 0.17 * t) * 0.018
		var sea_noise := (rng.randf() * 2.0 - 1.0) * 0.018 * swell
		var sample := clampf((surf * swell) + breeze + sea_noise, -0.7, 0.7)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _make_market_ambience_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 5
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var crowd_murmur := sin(TAU * 185.0 * t) * 0.018 + sin(TAU * 231.0 * t + 0.7) * 0.012
		var stall_rattle := sin(TAU * 2.4 * t) * sin(TAU * 740.0 * t) * 0.008
		var distant_birds := sin(TAU * 1320.0 * t) * maxf(0.0, sin(TAU * 0.31 * t)) * 0.004
		var soft_noise := (rng.randf() * 2.0 - 1.0) * 0.006
		var sample := clampf(crowd_murmur + stall_rattle + distant_birds + soft_noise, -0.7, 0.7)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func play_event(event_name: String, world_position: Vector3 = Vector3.ZERO, spatial: bool = false) -> void:
	var now := Time.get_ticks_msec() / 1000.0
	var last_time := float(event_cooldowns.get(event_name, -100.0))
	if now - last_time < _cooldown_for(event_name):
		return
	event_cooldowns[event_name] = now
	var stream := _make_event_stream(event_name)
	if stream == null:
		return
	var player: Node
	if spatial:
		var spatial_player := AudioStreamPlayer3D.new()
		spatial_player.global_position = world_position
		spatial_player.max_distance = 32.0
		spatial_player.unit_size = 8.0
		player = spatial_player
	else:
		player = AudioStreamPlayer.new()
	player.stream = stream
	player.volume_db = _volume_for(event_name)
	if event_name == "footstep":
		player.pitch_scale = rng.randf_range(0.9, 1.12)
	elif event_name == "engine_rev":
		player.pitch_scale = rng.randf_range(0.94, 1.06)
	add_child(player)
	player.finished.connect(player.queue_free)
	player.play()


func update_engine_loop(vehicle_id: int, world_position: Vector3, speed_ratio: float, active: bool) -> void:
	var key := str(vehicle_id)
	var player := engine_players.get(key) as AudioStreamPlayer3D
	if not active:
		if is_instance_valid(player):
			player.stop()
			player.queue_free()
		engine_players.erase(key)
		return
	if not is_instance_valid(player):
		player = AudioStreamPlayer3D.new()
		player.name = "VehicleEngine_%s" % key
		player.stream = _make_engine_loop()
		player.volume_db = -21.0
		player.max_distance = 48.0
		player.unit_size = 10.0
		add_child(player)
		engine_players[key] = player
		player.play()
	player.global_position = world_position
	player.pitch_scale = lerpf(0.82, 1.8, clampf(speed_ratio, 0.0, 1.0))

func _make_engine_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var tone := sin(TAU * 58.0 * t) * 0.42
		tone += sin(TAU * 116.0 * t) * 0.2
		tone += sin(TAU * 174.0 * t) * 0.08
		var pulse := 0.88 + 0.12 * sin(TAU * 7.25 * t)
		var sample := clampf(tone * pulse, -0.8, 0.8)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _cooldown_for(event_name: String) -> float:
	match event_name:
		"footstep": return 0.24
		"engine_rev": return 0.42
		"horn": return 0.8
		_: return 0.05

func _volume_for(event_name: String) -> float:
	match event_name:
		"footstep": return -12.0
		"jump", "land": return -10.0
		"engine_rev": return -15.0
		"horn": return -8.0
		"interaction": return -13.0
		_: return -18.0

func _make_event_stream(event_name: String) -> AudioStreamWAV:
	var duration := 0.18
	var start_frequency := 180.0
	var end_frequency := 110.0
	var noise_amount := 0.0
	match event_name:
		"footstep":
			duration = 0.095
			start_frequency = 92.0
			end_frequency = 48.0
			noise_amount = 0.18
		"jump":
			duration = 0.22
			start_frequency = 150.0
			end_frequency = 360.0
		"land":
			duration = 0.16
			start_frequency = 105.0
			end_frequency = 42.0
			noise_amount = 0.22
		"engine_rev":
			duration = 0.34
			start_frequency = 75.0
			end_frequency = 145.0
			noise_amount = 0.035
		"horn":
			duration = 0.48
			start_frequency = 390.0
			end_frequency = 390.0
		"interaction":
			duration = 0.12
			start_frequency = 620.0
			end_frequency = 840.0
		_:
			return null
	return _synth_wave(duration, start_frequency, end_frequency, noise_amount, event_name == "horn")

func _make_ambience_loop() -> AudioStreamWAV:
	var frames := SAMPLE_RATE * 4
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var swell := 0.55 + 0.45 * sin(TAU * t / 4.0)
		var wave := sin(TAU * 0.19 * t) * 0.10 + sin(TAU * 0.31 * t + 0.8) * 0.055
		var breeze := (rng.randf() * 2.0 - 1.0) * 0.025
		var sample := clampf((wave + breeze) * swell, -0.8, 0.8)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	stream.loop_mode = AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin = 0
	stream.loop_end = frames
	return stream

func _synth_wave(duration: float, start_frequency: float, end_frequency: float, noise_amount: float, dual_tone: bool = false) -> AudioStreamWAV:
	var frames := maxi(1, int(SAMPLE_RATE * duration))
	var bytes := PackedByteArray()
	bytes.resize(frames * 2)
	for i in range(frames):
		var t := float(i) / SAMPLE_RATE
		var progress := float(i) / float(frames)
		var frequency := lerpf(start_frequency, end_frequency, progress)
		var envelope := pow(maxf(0.0, 1.0 - progress), 1.4)
		var tone := sin(TAU * frequency * t)
		if dual_tone:
			tone = (sin(TAU * 390.0 * t) + sin(TAU * 490.0 * t)) * 0.5
		var noise := (rng.randf() * 2.0 - 1.0) * noise_amount
		var sample := clampf((tone * 0.34 + noise) * envelope, -0.95, 0.95)
		bytes.encode_s16(i * 2, int(sample * 32767.0))
	var stream := AudioStreamWAV.new()
	stream.data = bytes
	stream.format = AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate = SAMPLE_RATE
	stream.stereo = false
	return stream
