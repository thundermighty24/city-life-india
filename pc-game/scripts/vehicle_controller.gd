extends CharacterBody3D
class_name CityVehicle

@export var vehicle_id: String = "marina_sedan"
@export var max_forward_speed: float = 29.0
@export var max_reverse_speed: float = 10.0
@export var acceleration: float = 15.0
@export var braking: float = 28.0
@export var coast_drag: float = 5.5
@export var steering_rate: float = 1.55

var driver: CharacterBody3D
var driver_session_active := false
var previous_driver_camera: Camera3D
var previous_driver_mouse_mode: int = Input.MOUSE_MODE_CAPTURED
var driver_previous_visible := true
var driver_previous_physics_processing := true
var driver_previous_unhandled_input := true
var speed: float = 0.0
var fuel_level: float = 100.0
var dirt_level: float = 0.0
const MAX_FUEL := 100.0
const FUEL_USE_PER_SECOND := 0.055
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var vehicle_camera: Camera3D
var ignore_interact_until_release := false
var save_elapsed := 0.0
var lateral_velocity := 0.0
var suspension_bounce := 0.0
var suspension_velocity := 0.0
var impact_message_cooldown := 0.0
var mouse_sensitivity := 0.0022
var brake_lights: Array[MeshInstance3D] = []
var reverse_lights: Array[MeshInstance3D] = []
var front_headlights: Array[SpotLight3D] = []
var headlight_materials: Array[StandardMaterial3D] = []
var wet_road_factor := 1.0
var paint_index := 0
var vehicle_body: MeshInstance3D
var upgrade_levels: Dictionary = {"engine": 0, "handling": 0, "brakes": 0}
const PAINT_OPTIONS: Array[Color] = [Color(0.08, 0.31, 0.34), Color(0.72, 0.16, 0.09), Color(0.12, 0.19, 0.42), Color(0.72, 0.58, 0.22), Color(0.16, 0.42, 0.25), Color(0.78, 0.78, 0.74)]
const SUSPENSION_STIFFNESS := 34.0
const SUSPENSION_DAMPING := 8.5
const SAVE_PATH := "user://city_life_india_save.cfg"
const SAVE_STORE = preload("res://scripts/save_game_store.gd")

func _ready() -> void:
	add_to_group("city_vehicle")
	_build_camera()
	_load_vehicle_customisation()
	_load_fuel()
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression) and progression.has_method("register_owned_vehicle"):
		progression.call("register_owned_vehicle", "marina_sedan")
	_build_rear_lights()
	_build_front_lights()
	# Vehicles created after a weather transition inherit the live city conditions.
	var weather_world := get_tree().get_first_node_in_group("world_weather")
	if is_instance_valid(weather_world):
		set_weather_state(str(weather_world.get("weather_state")))

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "VehicleCameraPivot"
	camera_pivot.position = Vector3(0, 2.4, 0.4)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 7.5
	arm.margin = 0.25
	camera_pivot.add_child(arm)
	vehicle_camera = Camera3D.new()
	vehicle_camera.fov = 78.0
	vehicle_camera.current = false
	arm.add_child(vehicle_camera)

func _build_rear_lights() -> void:
	# Simple readable rear lamps communicate braking and reversing to nearby traffic.
	var brake_material := StandardMaterial3D.new()
	brake_material.albedo_color = Color(0.72, 0.025, 0.018)
	brake_material.emission_enabled = true
	brake_material.emission = Color(0.95, 0.015, 0.008)
	brake_material.emission_energy_multiplier = 0.35
	var reverse_material := StandardMaterial3D.new()
	reverse_material.albedo_color = Color(0.82, 0.86, 0.78)
	reverse_material.emission_enabled = true
	reverse_material.emission = Color(0.72, 0.82, 0.9)
	reverse_material.emission_energy_multiplier = 0.25
	for side in [-1.0, 1.0]:
		var brake_lamp := MeshInstance3D.new()
		var brake_mesh := BoxMesh.new()
		brake_mesh.size = Vector3(0.22, 0.12, 0.045)
		brake_lamp.mesh = brake_mesh
		brake_lamp.position = Vector3(side * 0.72, 0.72, 1.48)
		brake_lamp.material_override = brake_material
		brake_lamp.visible = false
		add_child(brake_lamp)
		brake_lights.append(brake_lamp)
		var reverse_lamp := MeshInstance3D.new()
		var reverse_mesh := BoxMesh.new()
		reverse_mesh.size = Vector3(0.16, 0.09, 0.04)
		reverse_lamp.mesh = reverse_mesh
		reverse_lamp.position = Vector3(side * 0.48, 0.68, 1.49)
		reverse_lamp.material_override = reverse_material
		reverse_lamp.visible = false
		add_child(reverse_lamp)
		reverse_lights.append(reverse_lamp)

func _build_front_lights() -> void:
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.88, 0.66)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.78, 0.48)
	lamp_material.emission_energy_multiplier = 0.0
	headlight_materials.append(lamp_material)
	for side in [-1.0, 1.0]:
		var lamp := MeshInstance3D.new()
		var mesh := BoxMesh.new()
		mesh.size = Vector3(0.3, 0.14, 0.055)
		lamp.mesh = mesh
		lamp.position = Vector3(side * 0.68, 0.62, -1.5)
		lamp.material_override = lamp_material
		add_child(lamp)
		var beam := SpotLight3D.new()
		beam.position = Vector3(side * 0.68, 0.58, -1.56)
		beam.rotation_degrees.x = -7.0
		beam.light_color = Color(1.0, 0.88, 0.7)
		beam.light_energy = 0.0
		beam.spot_range = 26.0
		beam.spot_angle = 34.0
		beam.shadow_enabled = false
		add_child(beam)
		front_headlights.append(beam)

func set_weather_state(next_weather: String) -> void:
	# Rain gently reduces grip and braking response; overcast roads are only slightly damp.
	match next_weather:
		"rain":
			wet_road_factor = 0.84
		"overcast":
			wet_road_factor = 0.96
		_:
			wet_road_factor = 1.0

func get_wet_road_factor() -> float:
	return wet_road_factor

func get_effective_braking() -> float:
	return braking * wet_road_factor

func get_effective_lateral_grip(speed_ratio: float, handbrake: bool = false) -> float:
	var ratio := clampf(speed_ratio, 0.0, 1.0)
	var dry_grip := 3.2 if handbrake else lerpf(12.0, 7.0, ratio)
	return dry_grip * wet_road_factor

func set_night_factor(night_factor: float) -> void:
	var brightness := clampf(night_factor, 0.0, 1.0)
	for beam in front_headlights:
		if is_instance_valid(beam):
			beam.light_energy = brightness * 2.0
	for material in headlight_materials:
		if is_instance_valid(material):
			material.emission_energy_multiplier = brightness * 1.6

func _update_rear_lights(braking_now: bool, reversing_now: bool) -> void:
	for lamp in brake_lights:
		if is_instance_valid(lamp):
			lamp.visible = braking_now
	for lamp in reverse_lights:
		if is_instance_valid(lamp):
			lamp.visible = reversing_now

func enter_driver(player: CharacterBody3D) -> bool:
	if driver_session_active or is_instance_valid(driver) or not is_instance_valid(player):
		return false
	# A bus passenger or another vehicle's driver cannot enter a second vehicle.
	if player.get("is_on_city_bus") == true or is_instance_valid(player.get("riding_city_bus")):
		return false
	for other_vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		if other_vehicle == self or not is_instance_valid(other_vehicle):
			continue
		if other_vehicle.get("driver") == player:
			return false
	driver_session_active = true
	previous_driver_camera = get_viewport().get_camera_3d()
	previous_driver_mouse_mode = Input.mouse_mode
	driver_previous_visible = player.visible
	driver_previous_physics_processing = player.is_physics_processing()
	driver_previous_unhandled_input = player.is_processing_unhandled_input()
	driver = player
	ignore_interact_until_release = true
	player.visible = false
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	var player_camera := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if is_instance_valid(player_camera):
		player_camera.current = false
	vehicle_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud:
		hud.show_message("Driving: W accelerate · S reverse · A/D steer · Space brake · Shift handbrake · E exit")
		hud.set_vehicle_speed(0.0)
	return true

func _restore_driver_camera_and_input() -> void:
	if is_instance_valid(vehicle_camera):
		vehicle_camera.current = false
	if is_instance_valid(previous_driver_camera):
		previous_driver_camera.make_current()
	previous_driver_camera = null
	Input.mouse_mode = previous_driver_mouse_mode

func _recover_abandoned_driver_session() -> void:
	# The player node was removed while driving. Restore the world camera and
	# release all vehicle-side driver state rather than leaving a stale camera active.
	_restore_driver_camera_and_input()
	driver = null
	driver_session_active = false
	speed = 0.0
	lateral_velocity = 0.0
	_update_rear_lights(false, false)

func exit_driver() -> void:
	if not driver_session_active:
		return
	if not is_instance_valid(driver):
		_recover_abandoned_driver_session()
		return
	var player := driver
	driver = null
	driver_session_active = false
	speed = 0.0
	lateral_velocity = 0.0
	player.global_position = global_position + global_basis.x * 2.2 + Vector3.UP * 0.15
	player.velocity = Vector3.ZERO
	player.visible = driver_previous_visible
	player.set_physics_process(driver_previous_physics_processing)
	player.set_process_unhandled_input(driver_previous_unhandled_input)
	var player_camera := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if is_instance_valid(player_camera):
		player_camera.make_current()
	elif is_instance_valid(previous_driver_camera):
		previous_driver_camera.make_current()
	previous_driver_camera = null
	Input.mouse_mode = previous_driver_mouse_mode
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud:
		hud.show_message("You exited the vehicle.")
		hud.set_vehicle_speed(-1.0)

func _unhandled_input(event: InputEvent) -> void:
	if driver == null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity * 0.82)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -0.55, 0.25)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_C:
		cycle_paint()
		return
	if event.is_action_released("interact"):
		ignore_interact_until_release = false
		return
	if event.is_action_pressed("interact"):
		if ignore_interact_until_release:
			return
		exit_driver()

func _physics_process(delta: float) -> void:
	if driver_session_active and not is_instance_valid(driver):
		_recover_abandoned_driver_session()
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = minf(velocity.y, 0.0)

	if driver != null:
		var throttle := Input.get_action_strength("move_forward")
		var reverse := Input.get_action_strength("move_back")
		var brake_pressed := Input.is_action_pressed("jump")
		var handbrake := Input.is_action_pressed("sprint")
		_update_rear_lights(brake_pressed or handbrake, reverse > 0.1 and throttle < 0.1)
		if fuel_level <= 0.0:
			throttle = 0.0
			reverse = 0.0
			if absf(speed) < 0.4:
				var empty_hud := get_tree().get_first_node_in_group("game_hud")
				if is_instance_valid(empty_hud) and empty_hud.has_method("show_message") and impact_message_cooldown <= 0.0:
					empty_hud.call("show_message", "Fuel empty. Visit Marina Fuel & Charge to refuel.")
				impact_message_cooldown = maxf(impact_message_cooldown, 3.0)
		var target_speed := throttle * max_forward_speed - reverse * max_reverse_speed
		if Input.is_action_just_pressed("horn"):
			var audio_manager := get_node_or_null("/root/AudioManager")
			if is_instance_valid(audio_manager) and audio_manager.has_method("play_event"):
				audio_manager.call("play_event", "horn", global_position, true)
		var rate := acceleration
		if brake_pressed or handbrake:
			target_speed = 0.0
			rate = get_effective_braking() if brake_pressed else get_effective_braking() * 0.72
		elif is_zero_approx(throttle) and is_zero_approx(reverse):
			target_speed = 0.0
			rate = coast_drag
		speed = move_toward(speed, target_speed, rate * delta)
		if absf(speed) > 0.5 and fuel_level > 0.0:
			fuel_level = maxf(0.0, fuel_level - FUEL_USE_PER_SECOND * delta * (0.65 + absf(speed) / max_forward_speed))
		if absf(speed) > 4.0:
			dirt_level = minf(100.0, dirt_level + delta * 0.018 * (absf(speed) / max_forward_speed))
			_apply_vehicle_dirt()

		var steer := Input.get_axis("move_left", "move_right")
		# Progressive steering improves low-speed control and stability at road speed.
		var speed_ratio := clampf(absf(speed) / max_forward_speed, 0.0, 1.0)
		var speed_factor := smoothstep(0.025, 0.42, speed_ratio)
		var high_speed_steering := lerpf(1.0, 0.62, speed_ratio)
		var steering_response := steering_rate * speed_factor * high_speed_steering * signf(speed)
		rotate_y(-steer * steering_response * delta)
		var drift_target := 0.0
		if handbrake:
			drift_target = -steer * minf(absf(speed) * 0.2, 4.8)
		var traction := get_effective_lateral_grip(speed_ratio, handbrake)
		lateral_velocity = move_toward(lateral_velocity, drift_target, traction * delta)

		var forward := -global_basis.z
		var right := global_basis.x
		velocity.x = forward.x * speed + right.x * lateral_velocity
		velocity.z = forward.z * speed + right.z * lateral_velocity
		var bump_force := 0.0
		if is_on_floor() and absf(speed) > 4.0:
			bump_force = sin(Time.get_ticks_msec() * 0.001 * minf(absf(speed) * 0.65, 12.0)) * 0.18
		suspension_velocity += (-SUSPENSION_STIFFNESS * suspension_bounce - SUSPENSION_DAMPING * suspension_velocity + bump_force) * delta
		suspension_bounce += suspension_velocity * delta
		position.y = maxf(0.25, position.y + suspension_bounce * delta)
	else:
		_update_rear_lights(false, false)
		speed = move_toward(speed, 0.0, coast_drag * delta)
		lateral_velocity = move_toward(lateral_velocity, 0.0, 10.0 * delta)
		velocity.x = move_toward(velocity.x, 0.0, coast_drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, coast_drag * delta)

	move_and_slide()
	impact_message_cooldown = maxf(impact_message_cooldown - delta, 0.0)
	if driver != null and get_slide_collision_count() > 0:
		var impact := get_slide_collision(0)
		var impact_normal := impact.get_normal()
		var forward_impact := absf(impact_normal.dot(-global_basis.z))
		if forward_impact > 0.45 and absf(speed) > 3.0:
			speed *= 0.58
			lateral_velocity *= 0.35
			if impact_message_cooldown <= 0.0:
				var hud := get_tree().get_first_node_in_group("game_hud")
				if hud:
					hud.show_message("Collision! Ease off and steer clear.")
				impact_message_cooldown = 1.8
	var audio_manager := get_node_or_null("/root/AudioManager")
	if is_instance_valid(audio_manager) and audio_manager.has_method("update_engine_loop"):
		if driver != null:
			audio_manager.call("update_engine_loop", get_instance_id(), global_position, absf(speed) / max_forward_speed, true)
		else:
			audio_manager.call("update_engine_loop", get_instance_id(), global_position, 0.0, false)
	save_elapsed += delta
	if save_elapsed >= 5.0:
		save_elapsed = 0.0
		save_now()
	if driver != null:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if hud:
			hud.set_vehicle_speed(absf(speed) * 3.6)

func _exit_tree() -> void:
	save_now()

func _vehicle_save_section() -> String:
	return "vehicle" if vehicle_id == "marina_sedan" else "vehicle_" + vehicle_id

func save_now() -> void:
	var config := SAVE_STORE.load_config(SAVE_PATH)
	var section := _vehicle_save_section()
	config.set_value(section, "position", [global_position.x, global_position.y, global_position.z])
	config.set_value(section, "rotation_y", rotation.y)
	config.set_value(section, "fuel_level", fuel_level)
	config.set_value(section, "dirt_level", dirt_level)
	SAVE_STORE.save_config(config, SAVE_PATH)

func refuel(amount: float) -> float:
	var added := minf(maxf(amount, 0.0), MAX_FUEL - fuel_level)
	fuel_level = minf(MAX_FUEL, fuel_level + added)
	save_now()
	return added

func _load_fuel() -> void:
	var config := ConfigFile.new()
	if FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_PATH + ".bak"):
		config = SAVE_STORE.load_config(SAVE_PATH)
	var section := _vehicle_save_section()
	fuel_level = clampf(float(config.get_value(section, "fuel_level", 100.0)), 0.0, MAX_FUEL)
	dirt_level = clampf(float(config.get_value(section, "dirt_level", 0.0)), 0.0, 100.0)

func _load_vehicle_customisation() -> void:
	var config := ConfigFile.new()
	if FileAccess.file_exists(SAVE_PATH) or FileAccess.file_exists(SAVE_PATH + ".bak"):
		config = SAVE_STORE.load_config(SAVE_PATH)
	var section := _vehicle_save_section()
	paint_index = clampi(int(config.get_value(section, "paint_index", 0)), 0, PAINT_OPTIONS.size() - 1)
	var saved_upgrades: Variant = config.get_value(section, "upgrades", upgrade_levels)
	if saved_upgrades is Dictionary:
		upgrade_levels = saved_upgrades
	_apply_upgrades()
	_apply_paint()
	_apply_vehicle_dirt()

func apply_upgrade(upgrade_id: String) -> void:
	if not upgrade_levels.has(upgrade_id):
		return
	upgrade_levels[upgrade_id] = mini(int(upgrade_levels[upgrade_id]) + 1, 3)
	_apply_upgrades()
	_save_customisation()

func _apply_upgrades() -> void:
	max_forward_speed = 29.0 + float(upgrade_levels.get("engine", 0)) * 3.0
	acceleration = 15.0 + float(upgrade_levels.get("engine", 0)) * 1.8
	steering_rate = 1.55 + float(upgrade_levels.get("handling", 0)) * 0.12
	braking = 28.0 + float(upgrade_levels.get("brakes", 0)) * 5.0

func _save_customisation() -> void:
	var config := SAVE_STORE.load_config(SAVE_PATH)
	var section := _vehicle_save_section()
	config.set_value(section, "paint_index", paint_index)
	config.set_value(section, "upgrades", upgrade_levels)
	SAVE_STORE.save_config(config, SAVE_PATH)

func cycle_paint() -> void:
	paint_index = (paint_index + 1) % PAINT_OPTIONS.size()
	_apply_paint()
	_save_customisation()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "Vehicle paint updated · %s" % _paint_name())

func _apply_paint() -> void:
	vehicle_body = get_node_or_null("VehicleBody") as MeshInstance3D
	if not is_instance_valid(vehicle_body):
		return
	var material := vehicle_body.material_override as StandardMaterial3D
	if material == null:
		material = StandardMaterial3D.new()
		vehicle_body.material_override = material
	material.albedo_color = PAINT_OPTIONS[paint_index]
	_apply_vehicle_dirt()

func _apply_vehicle_dirt() -> void:
	if not is_instance_valid(vehicle_body):
		vehicle_body = get_node_or_null("VehicleBody") as MeshInstance3D
	if not is_instance_valid(vehicle_body):
		return
	var material := vehicle_body.material_override as StandardMaterial3D
	if material == null:
		return
	material.albedo_color = PAINT_OPTIONS[paint_index].lerp(Color(0.28, 0.22, 0.15), clampf(dirt_level / 100.0, 0.0, 0.72))

func wash_vehicle() -> void:
	dirt_level = 0.0
	_apply_vehicle_dirt()
	save_now()

func _paint_name() -> String:
	var names := ["Harbour Teal", "Monsoon Red", "Coastal Blue", "Festival Gold", "Palm Green", "Pearl Silver"]
	return names[paint_index]
