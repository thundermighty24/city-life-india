extends Node3D
const PLAYER_SCRIPT = preload("res://scripts/player_controller.gd")
const NPC_SCRIPT = preload("res://scripts/npc_interactable.gd")
const CLUE_SCRIPT = preload("res://scripts/story_clue.gd")
const STORY_SCRIPT = preload("res://scripts/story_mission_manager.gd")
const VEHICLE_SCRIPT = preload("res://scripts/vehicle_controller.gd")
const PEDESTRIAN_SCRIPT = preload("res://scripts/ambient_pedestrian.gd")
const TRAFFIC_SCRIPT = preload("res://scripts/ambient_traffic_car.gd")
const AUTO_RICKSHAW_SCRIPT = preload("res://scripts/ambient_auto_rickshaw.gd")
const AUTO_RICKSHAW_STAND_SCRIPT = preload("res://scripts/auto_rickshaw_stand.gd")
const HARBOUR_FERRY_SCRIPT = preload("res://scripts/harbour_ferry_terminal.gd")
const HARBOUR_FISH_AUCTION_SCRIPT = preload("res://scripts/harbour_fish_auction.gd")
const HARBOUR_FISHING_SPOT_SCRIPT = preload("res://scripts/harbour_fishing_spot.gd")
const HARBOUR_SEAFOOD_DELIVERY_SCRIPT = preload("res://scripts/harbour_seafood_delivery.gd")
const COASTAL_SEAFOOD_RESTAURANT_SCRIPT = preload("res://scripts/coastal_seafood_restaurant.gd")
const MOTORCYCLE_SCRIPT = preload("res://scripts/ambient_motorcycle.gd")
const CITY_BUS_SCRIPT = preload("res://scripts/ambient_city_bus.gd")
const BUS_STOP_SCRIPT = preload("res://scripts/bus_stop_interactable.gd")
const MARKET_VENDOR_SCRIPT = preload("res://scripts/market_vendor.gd")
const ROADSIDE_SHOPKEEPER_SCRIPT = preload("res://scripts/roadside_shopkeeper.gd")
const COURIER_JOB_SCRIPT = preload("res://scripts/courier_job_point.gd")
const CITY_WORK_CONTRACT_SCRIPT = preload("res://scripts/city_work_contract.gd")
const TAXI_CAREER_SCRIPT = preload("res://scripts/taxi_career_point.gd")
const CITY_BUS_CAREER_SCRIPT = preload("res://scripts/city_bus_career_point.gd")
const POLICE_SERVICE_SCRIPT = preload("res://scripts/police_service_point.gd")
const COMBAT_TARGET_SCRIPT = preload("res://scripts/combat_target.gd")
const RESIDENTIAL_AMENITY_SCRIPT = preload("res://scripts/residential_amenity_interactable.gd")
const FIRE_RESCUE_SERVICE_SCRIPT = preload("res://scripts/fire_rescue_service_point.gd")
const CITY_HEALTHCARE_SCRIPT = preload("res://scripts/city_healthcare_point.gd")
const CITY_EDUCATION_SCRIPT = preload("res://scripts/city_education_point.gd")
const CITY_BANKING_SCRIPT = preload("res://scripts/city_banking_point.gd")
const LEDGER_CLUE_SCRIPT = preload("res://scripts/ledger_clue.gd")
const TRANSFER_ORDER_SCRIPT = preload("res://scripts/transfer_order_clue.gd")
const ROUTE_NOTE_SCRIPT = preload("res://scripts/east_harbour_route_note.gd")
const BUILDING_ENTRY_SCRIPT = preload("res://scripts/building_entry.gd")
const OLD_TOWN_PARCEL_SCRIPT = preload("res://scripts/old_town_parcel.gd")
const DOCK_TERMINAL_SCRIPT = preload("res://scripts/dock_terminal_clue.gd")
const APPROVAL_LEDGER_SCRIPT = preload("res://scripts/approval_ledger_clue.gd")
const SECURITY_REGISTER_SCRIPT = preload("res://scripts/security_register_clue.gd")
const RESTRICTED_MANIFEST_SCRIPT = preload("res://scripts/restricted_manifest_clue.gd")
const WORLD_PROGRESSION_SCRIPT = preload("res://scripts/world_progression_manager.gd")
const WORLD_INVENTORY_SCRIPT = preload("res://scripts/world_inventory_manager.gd")
const GRAPHICS_UPGRADE_SCRIPT = preload("res://scripts/graphics_upgrade_manager.gd")

var world_sun: DirectionalLight3D
var world_environment: Environment
var world_sky_material: ProceduralSkyMaterial
var world_clock_hours := 9.5
var world_clock_accumulator := 0.0
var world_street_lights: Array[OmniLight3D] = []
var world_vehicle_headlights: Array[SpotLight3D] = []
var world_window_materials: Array[StandardMaterial3D] = []
var junction_signal_elapsed := 0.0
var junction_signal_phase := -1
var junction_signal_lamps: Array[Dictionary] = []
var last_lamp_night_factor := -1.0
var weather_state := "clear"
var weather_elapsed := 0.0
var weather_cycle_index := 0
var rain_particles: CPUParticles3D
var weather_puddles: Array[MeshInstance3D] = []
func _process(delta: float) -> void:
	# One complete in-game day lasts 24 real minutes. Preserve fractional
	# seconds so frame timing never slowly loses time from the city clock.
	world_clock_accumulator += delta
	if world_clock_accumulator >= 1.0:
		var elapsed_seconds := world_clock_accumulator
		world_clock_hours = fmod(world_clock_hours + elapsed_seconds / 60.0, 24.0)
		world_clock_accumulator = fmod(world_clock_accumulator, 1.0)
	weather_elapsed += delta
	if weather_elapsed >= 360.0:
		weather_elapsed = fmod(weather_elapsed, 360.0)
		_advance_weather_cycle()
	_update_weather_follow_camera()
	_update_world_lighting()
	_update_junction_signal_lights(delta)

func sleep_until_morning() -> void:
	# Sleeping advances the shared city clock to the next morning.
	world_clock_hours = 7.0
	world_clock_accumulator = 0.0
	_update_world_lighting(true)

func _advance_weather_cycle() -> void:
	weather_cycle_index = (weather_cycle_index + 1) % 3
	var states: Array[String] = ["clear", "overcast", "rain"]
	set_weather_state(states[weather_cycle_index])

func get_weather_text() -> String:
	match weather_state:
		"overcast":
			return "OVERCAST · MONSOON CLOUDS"
		"rain":
			return "MONSOON RAIN"
		_:
			return "CLEAR SKIES"

func set_weather_state(next_state: String) -> bool:
	if next_state not in ["clear", "overcast", "rain"]:
		return false
	weather_state = next_state
	for city_vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		if is_instance_valid(city_vehicle) and city_vehicle.has_method("set_weather_state"):
			city_vehicle.call("set_weather_state", weather_state)
	var audio_manager := get_node_or_null("/root/AudioManager")
	if is_instance_valid(audio_manager) and audio_manager.has_method("update_weather_ambience"):
		audio_manager.call("update_weather_ambience", weather_state)
	if is_instance_valid(rain_particles):
		rain_particles.emitting = weather_state == "rain"
	var road_wetness := 1.0 if weather_state == "rain" else (0.18 if weather_state == "overcast" else 0.0)
	for surface in get_tree().get_nodes_in_group("weather_response_surface"):
		if is_instance_valid(surface) and surface is MeshInstance3D:
			var wet_material := (surface as MeshInstance3D).material_override as ShaderMaterial
			if is_instance_valid(wet_material):
				wet_material.set_shader_parameter("wetness_amount", road_wetness)
	for puddle in weather_puddles:
		if is_instance_valid(puddle):
			puddle.visible = weather_state == "rain"
			var puddle_material := (puddle as MeshInstance3D).material_override as ShaderMaterial
			if is_instance_valid(puddle_material):
				puddle_material.set_shader_parameter("ripple_strength", 1.0 if weather_state == "rain" else 0.0)
	if is_instance_valid(world_environment):
		world_environment.fog_enabled = weather_state == "rain"
		world_environment.fog_light_color = Color(0.39, 0.48, 0.53)
		world_environment.fog_density = 0.0018 if weather_state == "rain" else 0.0
	_update_world_lighting(true)
	return true

func _update_weather_follow_camera() -> void:
	if not is_instance_valid(rain_particles) or not rain_particles.emitting:
		return
	var player := get_tree().get_first_node_in_group("city_player")
	if is_instance_valid(player):
		rain_particles.global_position = player.global_position + Vector3(0.0, 13.0, 0.0)

func get_world_clock_hours() -> float:
	return world_clock_hours

func get_world_clock_text() -> String:
	var hour := int(floor(world_clock_hours))
	var minute := int(floor((world_clock_hours - float(hour)) * 60.0))
	var suffix := "AM" if hour < 12 else "PM"
	var display_hour := hour % 12
	if display_hour == 0:
		display_hour = 12
	return "%02d:%02d %s" % [display_hour, minute, suffix]

func _is_hour_in_window(hour: float, start_hour: float, end_hour: float) -> bool:
	if start_hour < end_hour:
		return hour >= start_hour and hour < end_hour
	return hour >= start_hour or hour < end_hour


func get_pedestrian_activity_multiplier(profile: String = "all_day") -> float:
	# Broad activity rhythms are driven by the city clock; routes stay fixed and deterministic.
	var hour := fposmod(world_clock_hours, 24.0)
	var activity := 1.0
	match profile:
		"market":
			if _is_hour_in_window(hour, 6.0, 22.0):
				activity = 1.0
			elif _is_hour_in_window(hour, 5.0, 23.5):
				activity = 0.68
			else:
				activity = 0.25
		"commuter":
			if _is_hour_in_window(hour, 6.0, 10.0) or _is_hour_in_window(hour, 16.0, 20.0):
				activity = 1.0
			elif _is_hour_in_window(hour, 5.0, 22.0):
				activity = 0.52
			else:
				activity = 0.18
		"evening":
			if _is_hour_in_window(hour, 15.0, 23.0):
				activity = 1.0
			elif _is_hour_in_window(hour, 10.0, 15.0):
				activity = 0.62
			elif _is_hour_in_window(hour, 6.0, 10.0):
				activity = 0.76
			else:
				activity = 0.24
		"residential":
			activity = 1.0 if _is_hour_in_window(hour, 6.0, 22.0) else 0.35
		"all_day":
			activity = 1.0
		_:
			activity = 1.0
	var weather_factor := 1.0
	if weather_state == "overcast":
		weather_factor = 0.96
	elif weather_state == "rain":
		weather_factor = 0.88
	return clampf(activity * weather_factor, 0.2, 1.0)


func get_ambient_traffic_speed_multiplier() -> float:
	# Rush-hour congestion and monsoon conditions affect every ambient vehicle class.
	var hour := fposmod(world_clock_hours, 24.0)
	var speed_factor := 0.86 if (_is_hour_in_window(hour, 7.0, 9.5) or _is_hour_in_window(hour, 16.5, 19.5)) else 1.0
	if weather_state == "overcast":
		speed_factor *= 0.94
	elif weather_state == "rain":
		speed_factor *= 0.76
	return clampf(speed_factor, 0.55, 1.0)


func _update_world_lighting(force_dynamic_update: bool = false) -> void:
	if not is_instance_valid(world_sun) or not is_instance_valid(world_environment) or not is_instance_valid(world_sky_material):
		return
	var daylight := clampf(sin((world_clock_hours - 6.0) / 12.0 * PI), 0.0, 1.0)
	var warmth := 1.0 - clampf(absf(world_clock_hours - 7.0) / 5.0, 0.0, 1.0)
	warmth = maxf(warmth, 1.0 - clampf(absf(world_clock_hours - 17.0) / 5.0, 0.0, 1.0))
	# Always calculate from the time-of-day baseline. Weather multipliers must not
	# compound across frames, otherwise a long rainy period would black out the city.
	var sun_energy := 0.08 + daylight * 1.2
	var sun_color := Color(1.0, 0.62, 0.38).lerp(Color(1.0, 0.96, 0.86), daylight)
	var ambient_energy := 0.22 + daylight * 0.72
	var sky_top_color := Color(0.012, 0.025, 0.09).lerp(Color(0.12, 0.32, 0.48), daylight)
	var sky_horizon_color := Color(0.035, 0.045, 0.12).lerp(Color(0.72, 0.78, 0.72), daylight)
	world_sun.rotation_degrees.x = lerpf(12.0, -168.0, world_clock_hours / 24.0)
	if warmth > 0.0:
		sky_horizon_color = sky_horizon_color.lerp(Color(0.92, 0.42, 0.22), warmth * (1.0 - daylight) * 0.65)
	# Cloud cover softens direct sunlight; monsoon rain darkens the sky while
	# retaining the time-of-day baseline on every update.
	if weather_state == "overcast":
		sun_energy *= 0.78
		sun_color = sun_color.lerp(Color(0.68, 0.75, 0.79), 0.38)
		ambient_energy *= 0.88
		sky_top_color = sky_top_color.lerp(Color(0.34, 0.40, 0.44), 0.46)
		sky_horizon_color = sky_horizon_color.lerp(Color(0.60, 0.64, 0.64), 0.36)
	elif weather_state == "rain":
		sun_energy *= 0.48
		sun_color = sun_color.lerp(Color(0.58, 0.66, 0.72), 0.62)
		ambient_energy *= 0.76
		sky_top_color = sky_top_color.lerp(Color(0.19, 0.25, 0.31), 0.72)
		sky_horizon_color = sky_horizon_color.lerp(Color(0.37, 0.44, 0.48), 0.62)
	world_sun.light_energy = sun_energy
	world_sun.light_color = sun_color
	world_environment.ambient_light_energy = ambient_energy
	world_sky_material.sky_top_color = sky_top_color
	world_sky_material.sky_horizon_color = sky_horizon_color
	# Dynamic lamp updates are throttled: the sun and sky remain smooth every frame,
	# while dozens of street lights and traffic headlights only refresh when the
	# night factor changes enough to be visually meaningful.
	var lamp_night_factor := 1.0 - smoothstep(0.08, 0.48, daylight)
	if force_dynamic_update or last_lamp_night_factor < 0.0 or absf(lamp_night_factor - last_lamp_night_factor) >= 0.01:
		last_lamp_night_factor = lamp_night_factor
		for street_light in world_street_lights:
			if is_instance_valid(street_light):
				street_light.light_energy = lamp_night_factor * 0.72
		for vehicle_headlight in world_vehicle_headlights:
			if is_instance_valid(vehicle_headlight):
				vehicle_headlight.light_energy = lamp_night_factor * 2.4
		for window_material in world_window_materials:
			if is_instance_valid(window_material):
				window_material.emission_energy_multiplier = lamp_night_factor * 0.85
		for city_vehicle in get_tree().get_nodes_in_group("city_vehicle"):
			if is_instance_valid(city_vehicle) and city_vehicle.has_method("set_night_factor"):
				city_vehicle.call("set_night_factor", lamp_night_factor)
		for traffic_car in get_tree().get_nodes_in_group("ambient_traffic"):
			if is_instance_valid(traffic_car) and traffic_car.has_method("set_night_factor"):
				traffic_car.set_night_factor(lamp_night_factor)

func _ready() -> void:
	add_to_group("world_weather")
	var progression := Node.new()
	progression.name = "WorldProgressionManager"
	progression.set_script(WORLD_PROGRESSION_SCRIPT)
	add_child(progression)
	var inventory_manager := Node.new()
	inventory_manager.name = "WorldInventoryManager"
	inventory_manager.set_script(WORLD_INVENTORY_SCRIPT)
	add_child(inventory_manager)
	_build_environment()
	_build_district()
	_build_main_junction_crosswalks()
	_build_junction_signal_props()
	_build_city_detail()
	_build_market_street()
	_build_old_town_district()
	_build_old_town_public_realm()
	_build_east_harbour_interiors()
	_spawn_clinic_service()
	_spawn_city_healthcare()
	_spawn_city_education()
	_spawn_city_banking()
	_build_roadside_businesses()
	_spawn_market_vendor()
	_spawn_neighbourhood_social_life()
	_build_city_mall()
	_spawn_courier_job()
	_spawn_city_work_contracts()
	_spawn_taxi_career()
	_spawn_city_bus_career()
	_spawn_police_services()
	_spawn_fire_rescue_services()
	var story := Node.new()
	story.name = "StoryMissionManager"
	story.set_script(STORY_SCRIPT)
	add_child(story)
	_spawn_story_characters()
	_spawn_story_clue()
	_spawn_second_story()
	_spawn_fourth_story()
	_spawn_east_harbour_story()
	_spawn_old_town_delivery_story()
	_spawn_restricted_dock_story()
	_build_port_security_approval_office()
	_build_senior_security_office()
	_build_restricted_archive()
	_build_secondary_harbour_storehouse()
	_build_lighthouse_rescue_shelter()
	_build_residential_quarter()
	_spawn_vehicle()
	_spawn_owned_vehicles_on_load()
	_spawn_garage_terminal()
	_spawn_property_office()
	_spawn_property_management()
	_spawn_city_services()
	_spawn_city_waste_management()
	_spawn_city_heritage_tours()
	_spawn_city_fitness_facilities()
	_spawn_city_night_market()
	_spawn_city_arcade_lounge()
	_spawn_city_entertainment_stage()
	_spawn_marina_grooming_studio()
	_spawn_marina_laundry_service()
	_spawn_marina_vehicle_service()
	_spawn_marina_fuel_station()
	_spawn_marina_car_wash()
	_spawn_marina_driving_school()
	_spawn_marina_city_toll()
	_spawn_marina_smart_parking()
	_spawn_marina_roadside_assistance()
	_spawn_marina_vehicle_inspection()
	_spawn_marina_vehicle_registration()
	_spawn_owned_home_interior()
	_spawn_additional_owned_homes()
	_spawn_pedestrians()
	_spawn_old_town_pedestrians()
	_spawn_residential_pedestrians()
	_spawn_traffic()
	_spawn_auto_rickshaw_stand()
	_spawn_harbour_ferry_terminals()
	_spawn_harbour_fish_auction()
	_spawn_harbour_fishing_spot()
	_spawn_harbour_seafood_delivery()
	_spawn_coastal_seafood_restaurant()
	_spawn_player()
	_build_hud()
	_build_pause_menu()
	var graphics_upgrade := Node.new()
	graphics_upgrade.name = "GraphicsUpgradeManager"
	graphics_upgrade.set_script(GRAPHICS_UPGRADE_SCRIPT)
	add_child(graphics_upgrade)
func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
func _box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.material_override = _material(color)
	parent.add_child(item)
	return item
func _build_environment() -> void:
	var world := WorldEnvironment.new()
	var environment := Environment.new()
	environment.background_mode = Environment.BG_SKY
	var sky := Sky.new()
	var sky_material := ProceduralSkyMaterial.new()
	sky_material.sky_top_color = Color(0.12, 0.32, 0.48)
	sky_material.sky_horizon_color = Color(0.72, 0.78, 0.72)
	sky.sky_material = sky_material
	environment.sky = sky
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_SKY
	environment.tonemap_mode = Environment.TONE_MAPPER_FILMIC
	world.environment = environment
	world_environment = environment
	world_sky_material = sky_material
	add_child(world)
	world_sun = DirectionalLight3D.new()
	world_sun.rotation_degrees = Vector3(-48, -32, 0)
	world_sun.light_energy = 1.25
	world_sun.shadow_enabled = true
	add_child(world_sun)
	_build_weather_effects()
	_update_world_lighting()

func _build_weather_effects() -> void:
	# CPU rain is used so the effect works on the project's GL Compatibility renderer.
	rain_particles = CPUParticles3D.new()
	rain_particles.name = "MonsoonRainParticles"
	rain_particles.amount = 620
	rain_particles.lifetime = 1.2
	rain_particles.emitting = false
	rain_particles.local_coords = true
	rain_particles.visibility_aabb = AABB(Vector3(-75.0, -22.0, -75.0), Vector3(150.0, 45.0, 150.0))
	rain_particles.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	rain_particles.emission_box_extents = Vector3(65.0, 1.5, 65.0)
	rain_particles.direction = Vector3(0.0, -1.0, 0.0)
	rain_particles.spread = 5.0
	rain_particles.initial_velocity_min = 15.0
	rain_particles.initial_velocity_max = 21.0
	rain_particles.gravity = Vector3(0.0, -9.8, 0.0)
	rain_particles.scale_amount_min = 0.8
	rain_particles.scale_amount_max = 1.2
	rain_particles.color = Color(0.64, 0.78, 0.86, 0.55)
	var rain_drop := QuadMesh.new()
	rain_drop.size = Vector2(0.025, 0.42)
	var rain_material := StandardMaterial3D.new()
	rain_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	rain_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	rain_material.albedo_color = Color(0.64, 0.78, 0.86, 0.55)
	rain_material.roughness = 0.22
	rain_drop.material = rain_material
	rain_particles.mesh = rain_drop
	rain_particles.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(rain_particles)

	var puddle_positions: Array[Vector3] = [
		Vector3(-28.0, 0.13, 6.0), Vector3(22.0, 0.13, -6.0),
		Vector3(48.0, 0.13, 18.0), Vector3(93.0, 0.13, 76.0),
		Vector3(116.0, 0.13, 112.0), Vector3(270.0, 0.13, 91.0),
		Vector3(334.0, 0.13, 190.0), Vector3(374.0, 0.13, 190.0)
	]
	var puddle_shader := Shader.new()
	puddle_shader.code = """
shader_type spatial;
render_mode blend_mix, depth_draw_never, cull_disabled;
uniform vec4 puddle_tint : source_color = vec4(0.20, 0.30, 0.34, 0.42);
uniform float ripple_strength = 0.0;
void fragment() {
	float ripple_a = sin((UV.x * 19.0 + UV.y * 13.0) * 6.2831 - TIME * 2.1);
	float ripple_b = sin((UV.x * 11.0 - UV.y * 17.0) * 6.2831 - TIME * 1.4);
	float ripple = (ripple_a * 0.5 + ripple_b * 0.5) * ripple_strength;
	ALBEDO = puddle_tint.rgb + vec3(ripple * 0.025);
	METALLIC = 0.68;
	ROUGHNESS = 0.12;
	SPECULAR = 0.95;
	ALPHA = puddle_tint.a;
}
"""
	var puddle_material := ShaderMaterial.new()
	puddle_material.shader = puddle_shader
	puddle_material.set_shader_parameter("puddle_tint", Color(0.20, 0.30, 0.34, 0.42))
	puddle_material.set_shader_parameter("ripple_strength", 0.0)
	for index in range(puddle_positions.size()):
		var puddle := MeshInstance3D.new()
		puddle.name = "MonsoonPuddle_%02d" % (index + 1)
		var puddle_mesh := PlaneMesh.new()
		puddle_mesh.size = Vector2(3.0 + float(index % 3), 1.2 + float(index % 2) * 0.6)
		puddle.mesh = puddle_mesh
		puddle.position = puddle_positions[index]
		puddle.material_override = puddle_material
		puddle.add_to_group("weather_puddle_surface")
		puddle.visible = false
		puddle.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(puddle)
		weather_puddles.append(puddle)

func _build_district() -> void:
	_box(self, Vector3(240, 1, 240), Vector3(0, -0.5, 0), Color(0.25, 0.39, 0.28))
	_add_collision_box(Vector3(240, 1, 240), Vector3(0, -0.6, 0))
	_box(self, Vector3(180, 0.12, 15), Vector3(0, 0, 0), Color(0.12, 0.14, 0.15))
	_box(self, Vector3(15, 0.12, 180), Vector3(0, 0.01, 0), Color(0.12, 0.14, 0.15))
	_box(self, Vector3(180, 0.08, 2), Vector3(0, 0.08, 8.2), Color(0.88, 0.78, 0.54))
	_box(self, Vector3(180, 0.08, 2), Vector3(0, 0.08, -8.2), Color(0.88, 0.78, 0.54))
	_box(self, Vector3(190, 0.8, 34), Vector3(0, -0.15, -112), Color(0.08, 0.34, 0.42))
	_box(self, Vector3(190, 0.3, 8), Vector3(0, -0.05, -92), Color(0.78, 0.67, 0.48))
	_box(self, Vector3(32, 0.7, 12), Vector3(-25, 0.05, -88), Color(0.42, 0.31, 0.22))
	for x in [-36, -28, -20, -12]:
		_box(self, Vector3(2.2, 1.8, 2.2), Vector3(x, 1.0, -91), Color(0.48, 0.29, 0.16))
	for x in range(-72, 73, 24):
		for z in [-34, 34, 58]:
			var height := 9.0 + float(int(abs(x / 24.0)) % 3) * 3.0
			var palette: Array[Color] = [Color(0.72,0.54,0.39), Color(0.68,0.72,0.68), Color(0.72,0.43,0.31)]
			var color: Color = palette[posmod(x + z, 3)]
			_box(self, Vector3(15, height, 16), Vector3(x, height * 0.5, z), color)
			_add_collision_box(Vector3(15, height, 16), Vector3(x, height * 0.5, z))
	for x in range(-78, 79, 18):
		_add_palm(Vector3(x, 0, -88))
		_add_palm(Vector3(x, 0, -75))

func _build_main_junction_crosswalks() -> void:
	# Clearly marked zebra crossings at all four approaches to the Marina Quarter junction.
	# The crossing paint sits just above the road surface to avoid z-fighting.
	var crossing_material := Color(0.88, 0.87, 0.78)
	for approach in [-1.0, 1.0]:
		# Crossings for traffic travelling along the east-west avenue.
		for stripe in range(7):
			var stripe_x: float = approach * 11.5 + (float(stripe) - 3.0) * 0.95
			_box(self, Vector3(0.52, 0.035, 10.8), Vector3(stripe_x, 0.105, 0.0), crossing_material)
		# Crossings for traffic travelling along the north-south avenue.
		for stripe in range(7):
			var stripe_z: float = approach * 11.5 + (float(stripe) - 3.0) * 0.95
			_box(self, Vector3(10.8, 0.035, 0.52), Vector3(0.0, 0.115, stripe_z), crossing_material)
	# Stop bars reinforce the pedestrian priority area at each approach.
	for approach in [-1.0, 1.0]:
		_box(self, Vector3(0.28, 0.035, 12.4), Vector3(approach * 17.0, 0.11, 0.0), Color(0.92, 0.86, 0.62))
		_box(self, Vector3(12.4, 0.035, 0.28), Vector3(0.0, 0.12, approach * 17.0), Color(0.92, 0.86, 0.62))


func get_ambient_signal_speed_factor(vehicle_position: Vector3, vehicle_direction: Vector3) -> float:
	# Two-phase signal plan for the east-west Marina avenue. North/south traffic
	# is not routed through this junction yet, so this controller governs the
	# two existing opposing avenue flows only.
	var cycle_time := fmod(junction_signal_elapsed, 32.0)
	var eastbound_green := cycle_time < 9.0
	var westbound_green := cycle_time >= 16.0 and cycle_time < 25.0
	var green_for_vehicle := eastbound_green if vehicle_direction.x > 0.0 else westbound_green
	if green_for_vehicle:
		return 1.0
	var stop_line_x := -17.0 if vehicle_direction.x > 0.0 else 17.0
	var distance_to_line := (stop_line_x - vehicle_position.x) * signf(vehicle_direction.x)
	if distance_to_line < -1.0 or distance_to_line > 11.0:
		return 1.0
	if distance_to_line <= 0.9:
		return 0.0
	if distance_to_line < 4.0:
		return 0.22
	if distance_to_line < 7.0:
		return 0.48
	return 0.72

func is_junction_pedestrian_walk_phase() -> bool:
	var cycle_time := fmod(junction_signal_elapsed, 32.0)
	return (cycle_time >= 12.0 and cycle_time < 16.0) or (cycle_time >= 28.0 and cycle_time < 32.0)

func _build_junction_signal_props() -> void:
	# Four compact, visible signal heads around the main avenue junction. The 32-second
	# cycle reserves two protected pedestrian windows after each vehicle phase.
	for corner in [Vector2(-18.5, -8.2), Vector2(-18.5, 8.2), Vector2(18.5, -8.2), Vector2(18.5, 8.2)]:
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.065
		pole_mesh.bottom_radius = 0.085
		pole_mesh.height = 4.0
		pole.mesh = pole_mesh
		pole.position = Vector3(corner.x, 2.0, corner.y)
		pole.material_override = _material(Color(0.12, 0.14, 0.15))
		add_child(pole)
		var head := _box(self, Vector3(0.48, 1.12, 0.38), Vector3(corner.x, 4.05, corner.y), Color(0.045, 0.05, 0.055))
		for lamp_index in range(3):
			var lamp := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			sphere.radius = 0.14
			sphere.height = 0.28
			lamp.mesh = sphere
			lamp.position = Vector3(corner.x, 4.42 - float(lamp_index) * 0.36, corner.y - 0.205)
			var material := StandardMaterial3D.new()
			material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
			material.albedo_color = [Color(0.32, 0.035, 0.025), Color(0.38, 0.22, 0.025), Color(0.025, 0.3, 0.075)][lamp_index]
			material.emission_enabled = true
			material.emission = material.albedo_color
			material.emission_energy_multiplier = 0.22
			lamp.material_override = material
			add_child(lamp)
			junction_signal_lamps.append({"material": material, "lamp_index": lamp_index, "corner_x": corner.x})

func _update_junction_signal_lights(delta: float) -> void:
	junction_signal_elapsed = fmod(junction_signal_elapsed + maxf(delta, 0.0), 32.0)
	# The lamp materials only need changes when the 32-second signal phase changes,
	# not on every rendered frame.
	var next_phase := 0
	if junction_signal_elapsed >= 9.0 and junction_signal_elapsed < 11.0:
		next_phase = 1
	elif junction_signal_elapsed >= 11.0 and junction_signal_elapsed < 16.0:
		next_phase = 2
	elif junction_signal_elapsed >= 16.0 and junction_signal_elapsed < 25.0:
		next_phase = 3
	elif junction_signal_elapsed >= 25.0 and junction_signal_elapsed < 27.0:
		next_phase = 4
	elif junction_signal_elapsed >= 27.0:
		next_phase = 5
	if next_phase == junction_signal_phase:
		return
	junction_signal_phase = next_phase
	var east_green := junction_signal_elapsed < 9.0
	var east_amber := junction_signal_elapsed >= 9.0 and junction_signal_elapsed < 11.0
	var west_green := junction_signal_elapsed >= 16.0 and junction_signal_elapsed < 25.0
	var west_amber := junction_signal_elapsed >= 25.0 and junction_signal_elapsed < 27.0
	for lamp_data in junction_signal_lamps:
		var material: StandardMaterial3D = lamp_data["material"]
		var lamp_index: int = lamp_data["lamp_index"]
		var east_side: bool = float(lamp_data["corner_x"]) < 0.0
		var green_active := east_green if east_side else west_green
		var amber_active := east_amber if east_side else west_amber
		var active_index := 2 if green_active else (1 if amber_active else 0)
		material.emission_energy_multiplier = 1.4 if lamp_index == active_index else 0.08

func _build_market_street() -> void:
	# A compact fish-market lane beside Ravi's meeting point.
	_box(self, Vector3(54, 0.08, 18), Vector3(38, 0.06, 16), Color(0.48, 0.43, 0.34))
	for i in range(3):
		var x := 20.0 + float(i) * 18.0
		var stall := Node3D.new()
		stall.name = "FishMarketStall_%02d" % (i + 1)
		stall.position = Vector3(x, 0, 14.0)
		add_child(stall)
		_box(stall, Vector3(6.2, 1.05, 2.6), Vector3(0, 0.55, 0), Color(0.42, 0.27, 0.16))
		_box(stall, Vector3(6.6, 0.18, 3.0), Vector3(0, 1.12, 0), Color(0.76, 0.72, 0.59))
		var awning_colors: Array[Color] = [Color(0.68, 0.16, 0.12), Color(0.12, 0.36, 0.48), Color(0.72, 0.54, 0.16)]
		_box(stall, Vector3(6.8, 0.22, 3.2), Vector3(0, 2.62, 0), awning_colors[i])
		for post_x in [-3.0, 3.0]:
			_box(stall, Vector3(0.16, 2.7, 0.16), Vector3(post_x, 1.35, 0), Color(0.24, 0.2, 0.16))
		var support_collision := StaticBody3D.new()
		support_collision.name = "FishMarketStallSupportCollision"
		for post_x in [-3.0, 3.0]:
			var post_shape := CollisionShape3D.new()
			var post_box := BoxShape3D.new()
			post_box.size = Vector3(0.22, 2.7, 0.22)
			post_shape.shape = post_box
			post_shape.position = Vector3(post_x, 1.35, 0.0)
			support_collision.add_child(post_shape)
		stall.add_child(support_collision)
		var sign := Label3D.new()
		sign.text = ["FRESH FISH", "KADAL CAFE", "ICE & SUPPLIES"][i]
		sign.position = Vector3(0, 3.18, -1.42)
		sign.font_size = 32
		sign.outline_size = 8
		sign.modulate = Color(1.0, 0.94, 0.78)
		stall.add_child(sign)
		for crate_index in range(2):
			_box(stall, Vector3(0.85, 0.62, 0.75), Vector3(-2.0 + float(crate_index) * 1.0, 0.32, 1.8), Color(0.36, 0.25, 0.15))
		# Small, low-cost market displays make each stall feel stocked and distinct.
		var display_tray := _box(stall, Vector3(2.5, 0.12, 1.05), Vector3(0.0, 1.28, -0.15), Color(0.28, 0.22, 0.15))
		if i == 0:
			for fish_index in range(4):
				var fish := MeshInstance3D.new()
				var fish_mesh := SphereMesh.new()
				fish_mesh.radius = 0.24
				fish_mesh.height = 0.16
				fish.mesh = fish_mesh
				fish.scale = Vector3(1.5, 0.55, 0.72)
				fish.position = Vector3(-0.85 + float(fish_index) * 0.55, 1.48, -0.25)
				fish.material_override = _material([Color(0.62, 0.68, 0.66), Color(0.48, 0.57, 0.59)][fish_index % 2])
				stall.add_child(fish)
		elif i == 1:
			for snack_index in range(5):
				var snack := MeshInstance3D.new()
				var snack_mesh := SphereMesh.new()
				snack_mesh.radius = 0.17
				snack_mesh.height = 0.22
				snack.mesh = snack_mesh
				snack.scale = Vector3(1.0, 0.72, 1.0)
				snack.position = Vector3(-0.95 + float(snack_index) * 0.48, 1.48, -0.22)
				snack.material_override = _material(Color(0.72, 0.48, 0.18))
				stall.add_child(snack)
		else:
			for supply_index in range(3):
				_box(stall, Vector3(0.42, 0.36, 0.42), Vector3(-0.65 + float(supply_index) * 0.65, 1.5, -0.22), [Color(0.18, 0.42, 0.25), Color(0.72, 0.58, 0.22), Color(0.62, 0.24, 0.16)][supply_index])
		# Warm stall bulbs add a small pool of light at night.
		var stall_light := OmniLight3D.new()
		stall_light.position = Vector3(0.0, 2.28, -1.05)
		stall_light.light_color = Color(1.0, 0.72, 0.42)
		stall_light.light_energy = 0.0
		stall_light.omni_range = 5.5
		stall.add_child(stall_light)
		world_street_lights.append(stall_light)
		var counter_body := StaticBody3D.new()
		counter_body.position = Vector3(0, 0.55, 0)
		var counter_shape := CollisionShape3D.new()
		var counter_box := BoxShape3D.new()
		counter_box.size = Vector3(6.2, 1.05, 2.6)
		counter_shape.shape = counter_box
		counter_body.add_child(counter_shape)
		stall.add_child(counter_body)
	# Warm pools of light make the market lane readable after sunset.
	for lamp_x in [12.0, 30.0, 48.0, 60.0]:
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.07
		pole_mesh.bottom_radius = 0.11
		pole_mesh.height = 5.2
		pole.mesh = pole_mesh
		pole.position = Vector3(lamp_x, 2.6, 25.0)
		pole.material_override = _material(Color(0.18, 0.19, 0.18))
		add_child(pole)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(lamp_x, 5.0, 25.0)
		lamp.light_color = Color(1.0, 0.72, 0.42)
		lamp.light_energy = 0.65
		lamp.omni_range = 9.0
		add_child(lamp)
		world_street_lights.append(lamp)

func _home_box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> MeshInstance3D:
	var item := _box(parent, size, position, color)
	item.add_to_group("home_style_mesh")
	item.name = "home_furniture"
	return item

func _add_collision_box(size: Vector3, position: Vector3) -> void:
	var body := StaticBody3D.new()
	body.position = position
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	collision.shape = shape
	body.add_child(collision)
	add_child(body)
func _add_palm(at: Vector3) -> void:
	var trunk := MeshInstance3D.new()
	var trunk_mesh := CylinderMesh.new()
	trunk_mesh.top_radius = 0.13
	trunk_mesh.bottom_radius = 0.28
	trunk_mesh.height = 5.8
	trunk.mesh = trunk_mesh
	trunk.position = at + Vector3(0, 2.9, 0)
	trunk.material_override = _material(Color(0.35, 0.23, 0.14))
	add_child(trunk)
	var crown := MeshInstance3D.new()
	var crown_mesh := SphereMesh.new()
	crown_mesh.radius = 1.6
	crown_mesh.height = 1.0
	crown.mesh = crown_mesh
	crown.position = at + Vector3(0, 5.8, 0)
	crown.scale = Vector3(1.6, 0.7, 1.6)
	crown.material_override = _material(Color(0.12, 0.34, 0.16))
	add_child(crown)

func _build_roadside_businesses() -> void:
	# Two small coastal-town storefronts face the avenue's pedestrian edge.
	var shop_specs: Array[Dictionary] = [
		{"x": -48.0, "name": "CHAYA KADA", "wall": Color(0.76, 0.57, 0.35), "awning": Color(0.72, 0.18, 0.12), "keeper": "Rajan · Tea Shop", "line": "Strong Kerala tea, pazham pori and hot snacks. The morning ferry crew stops here every day.", "item_id": "snack_tea", "item_name": "Chaya & Snack", "price": 35, "message": "Fresh Kerala chaya and a pazham pori. Take a little break!", "stamina": 28.0},
		{"x": 48.0, "name": "COASTAL STORES", "wall": Color(0.62, 0.69, 0.58), "awning": Color(0.12, 0.36, 0.42), "keeper": "Fathima · General Store", "line": "Need bottled water or a phone recharge? We stay open late when the harbour is busy.", "item_id": "water_bottle", "item_name": "Water Bottle", "price": 20, "message": "A chilled bottle of water for the road. Thank you!", "stamina": 0.0}
	]
	for spec in shop_specs:
		var x: float = spec["x"]
		var shop := Node3D.new()
		shop.name = str(spec["name"]).replace(" ", "") + "Front"
		shop.position = Vector3(x, 0, 12.0)
		add_child(shop)
		_box(shop, Vector3(9.0, 3.8, 3.0), Vector3(0, 1.9, 0), spec["wall"])
		_box(shop, Vector3(9.4, 0.22, 3.4), Vector3(0, 3.85, 0), Color(0.22, 0.2, 0.17))
		_box(shop, Vector3(9.5, 0.22, 1.35), Vector3(0, 3.15, -1.9), spec["awning"])
		_box(shop, Vector3(5.4, 1.25, 0.18), Vector3(0, 1.45, -1.56), Color(0.12, 0.17, 0.16))
		_box(shop, Vector3(5.8, 0.18, 0.55), Vector3(0, 0.85, -1.85), Color(0.34, 0.24, 0.16))
		var sign := Label3D.new()
		sign.text = str(spec["name"])
		sign.position = Vector3(0, 2.72, -1.62)
		sign.font_size = 36
		sign.outline_size = 9
		sign.modulate = Color(1.0, 0.94, 0.78)
		shop.add_child(sign)
		for crate_x in [-3.0, 3.0]:
			_box(shop, Vector3(0.72, 0.72, 0.72), Vector3(crate_x, 0.36, -1.8), Color(0.42, 0.29, 0.16))
		var keeper := Node3D.new()
		keeper.name = "Shopkeeper"
		keeper.set_script(ROADSIDE_SHOPKEEPER_SCRIPT)
		keeper.set("shop_name", str(spec["keeper"]))
		keeper.set("greeting", str(spec["line"]))
		keeper.set("shop_item_id", str(spec.get("item_id", "")))
		keeper.set("shop_item_name", str(spec.get("item_name", "Local item")))
		keeper.set("shop_price", int(spec.get("price", 0)))
		keeper.set("shop_purchase_message", str(spec.get("message", "Thank you for shopping local.")))
		keeper.set("shop_stamina_recovery", float(spec.get("stamina", 0.0)))
		keeper.position = Vector3(0, 0, -2.5)
		shop.add_child(keeper)
		var light := OmniLight3D.new()
		light.position = Vector3(0, 3.0, -2.0)
		light.light_color = Color(1.0, 0.72, 0.43)
		light.light_energy = 0.35
		light.omni_range = 7.0
		shop.add_child(light)
		world_street_lights.append(light)

func _spawn_market_vendor() -> void:
	# Give the market lane several distinct stallkeepers, not one repeated vendor.
	var vendor_specs: Array[Dictionary] = [
		{
			"name": "SureshMarketVendor",
			"vendor_name": "Suresh · Fish Seller",
			"greeting": "Fresh catch from the coast this morning. The harbour has been unusually busy after dark.",
			"follow_up": "A sealed truck came through before dawn. No market delivery is supposed to arrive from the old warehouse. Ask Ravi about the old warehouse route.",
			"position": Vector3(20, 0, 10.6),
			"category": "food", "market_label": "SURESH · FRESH FISH & FOOD"
		},
		{
			"name": "AnithaMarketVendor",
			"vendor_name": "Anitha · Kadal Cafe",
			"greeting": "Hot tea, pazham pori and fresh snacks! The ferry workers usually stop here before their shift.",
			"follow_up": "The harbour road has been busier than usual this week. Everyone seems to be waiting for the same late-night delivery.",
			"position": Vector3(38, 0, 10.6),
			"category": "food", "market_label": "ANITHA · KADAL CAFE"
		},
		{
			"name": "BasheerMarketVendor",
			"vendor_name": "Basheer · Ice & Supplies",
			"greeting": "Need ice or fishing supplies? We open early for the boats and stay until the last catch comes in.",
			"follow_up": "Some crates arrived without the usual market markings. I told the harbour office, but nobody came to check.",
			"position": Vector3(56, 0, 10.6),
			"category": "supplies", "market_label": "BASHEER · ICE & SUPPLIES"
		}
	]
	for spec in vendor_specs:
		var vendor := Node3D.new()
		vendor.name = str(spec["name"])
		vendor.set_script(MARKET_VENDOR_SCRIPT)
		vendor.set("vendor_name", str(spec["vendor_name"]))
		vendor.set("greeting", str(spec["greeting"]))
		vendor.set("follow_up", str(spec["follow_up"]))
		vendor.set("shop_category", str(spec.get("category", "food")))
		vendor.set("market_label", str(spec.get("market_label", "MARINA MARKET · SHOP")))
		vendor.position = spec["position"]
		add_child(vendor)

func _spawn_neighbourhood_social_life() -> void:
	# Friendly optional neighbours in the three established districts.
	var neighbour_specs: Array[Dictionary] = [
		{"id":"asha_marina", "name":"Asha", "line":"The sea breeze is lovely today. I usually come here after my morning walk.", "position":Vector3(-60.0, 0.0, 32.0), "color":Color(0.28, 0.42, 0.62), "morning":Vector3(-4.0,0.0,-1.0), "afternoon":Vector3(1.0,0.0,3.5), "evening":Vector3(4.0,0.0,1.0)},
		{"id":"manu_east_harbour", "name":"Manu", "line":"East Harbour is changing quickly. The clinic and little shops make this lane feel like home.", "position":Vector3(82.0, 0.0, 76.0), "color":Color(0.20, 0.43, 0.32), "morning":Vector3(-3.0,0.0,1.0), "afternoon":Vector3(3.5,0.0,0.0), "evening":Vector3(0.0,0.0,-3.5)},
		{"id":"fathima_old_town", "name":"Fathima", "line":"Welcome to Old Town. Stop by the cafe when you have time; everyone is welcome.", "position":Vector3(119.0, 0.0, 99.0), "color":Color(0.62, 0.30, 0.18), "morning":Vector3(0.0,0.0,-3.5), "afternoon":Vector3(-3.5,0.0,0.0), "evening":Vector3(3.0,0.0,2.0)}
	]
	for spec in neighbour_specs:
		var neighbour := Node3D.new()
		neighbour.name = "Neighbour_" + str(spec["id"])
		neighbour.set_script(load("res://scripts/neighbour_interactable.gd"))
		neighbour.set("npc_id", str(spec["id"]))
		neighbour.set("character_name", str(spec["name"]))
		neighbour.set("opening_line", str(spec["line"]))
		neighbour.set("shirt_color", spec["color"])
		neighbour.set("morning_offset", spec["morning"])
		neighbour.set("afternoon_offset", spec["afternoon"])
		neighbour.set("evening_offset", spec["evening"])
		neighbour.position = spec["position"]
		add_child(neighbour)

	# A low-cost tea break at the existing Kadal Cafe market stall.
	var tea_break := Node3D.new()
	tea_break.name = "KadalCafeTeaBreak"
	tea_break.set_script(load("res://scripts/tea_break_interactable.gd"))
	tea_break.position = Vector3(38.0, 0.0, 6.5)
	add_child(tea_break)

	# Optional one-time social event inside the already-built Ferry View Cafe.
	var meetup := Node3D.new()
	meetup.name = "FerryViewCommunityMeetup"
	meetup.set_script(load("res://scripts/community_meetup_interactable.gd"))
	meetup.position = Vector3(170.0, 0.0, 78.0)
	add_child(meetup)

	# Seasonal Kerala festival activity in the Marina Quarter market lane.
	var onam_festival := Node3D.new()
	onam_festival.name = "MarinaOnamCelebration"
	onam_festival.set_script(load("res://scripts/onam_festival_interactable.gd"))
	onam_festival.position = Vector3(66.0, 0.0, 18.0)
	add_child(onam_festival)

	# Vishu celebration with a traditional Vishukkani display in Old Town.
	var vishu := Node3D.new()
	vishu.name = "OldTownVishuCelebration"
	vishu.set_script(load("res://scripts/kerala_festival_interactable.gd"))
	vishu.set("event_id", "old_town_vishu_celebration")
	vishu.set("festival_name", "Vishu Celebration")
	vishu.set("welcome_line", "Happy Vishu! Gather around the Vishukkani, enjoy the golden konna flowers and share new-year wishes with the neighbourhood.")
	vishu.set("reward_reputation", 20)
	vishu.set("relationship_reward", 6)
	vishu.set("display_style", "vishu")
	vishu.position = Vector3(126.0, 0.0, 106.0)
	add_child(vishu)

	# Thrissur Pooram-inspired cultural gathering at the central city square.
	var pooram := Node3D.new()
	pooram.name = "CitySquarePooramCelebration"
	pooram.set_script(load("res://scripts/kerala_festival_interactable.gd"))
	pooram.set("event_id", "city_square_pooram_celebration")
	pooram.set("festival_name", "City Square Pooram")
	pooram.set("welcome_line", "Welcome to the Pooram celebrations! Admire the colourful parasols, listen to the festive chenda rhythms and enjoy the shared cultural gathering.")
	pooram.set("reward_reputation", 22)
	pooram.set("relationship_reward", 7)
	pooram.set("display_style", "pooram")
	pooram.position = Vector3(42.0, 0.0, -18.0)
	add_child(pooram)

	# A relationship-gated waterfront date activity with Asha.
	var waterfront_date := Node3D.new()
	waterfront_date.name = "MarinaWaterfrontDateSpot"
	waterfront_date.set_script(load("res://scripts/waterfront_date_interactable.gd"))
	waterfront_date.position = Vector3(-66.0, 0.0, 39.0)
	add_child(waterfront_date)

	# A low-cost seaside family picnic in the open Marina waterfront park.
	var family_picnic := Node3D.new()
	family_picnic.name = "MarinaSeasideFamilyPicnic"
	family_picnic.set_script(load("res://scripts/family_picnic_interactable.gd"))
	family_picnic.position = Vector3(-78.0, 0.0, -66.0)
	add_child(family_picnic)

	# Volunteer beach-care point along the Marina waterfront promenade.
	var beach_cleanup := Node3D.new()
	beach_cleanup.name = "MarinaBeachCleanup"
	beach_cleanup.set_script(load("res://scripts/marina_beach_cleanup.gd"))
	beach_cleanup.position = Vector3(-105.0, 0.0, -65.0)
	add_child(beach_cleanup)

	# Free public recreation space for casual basketball and neighbourhood games.
	var sports_court := Node3D.new()
	sports_court.name = "MarinaCommunitySportsCourt"
	sports_court.set_script(load("res://scripts/community_sports_court.gd"))
	sports_court.position = Vector3(-90.0, 0.0, 35.0)
	add_child(sports_court)

	# A shared neighbourhood growing space with a repeatable care activity.
	var community_garden := Node3D.new()
	community_garden.name = "MarinaCommunityGarden"
	community_garden.set_script(load("res://scripts/marina_community_garden.gd"))
	community_garden.position = Vector3(-55.0, 0.0, 65.0)
	add_child(community_garden)

	# Restaurant dinner outing at Ferry View Cafe, near the community hub.
	var restaurant_date := Node3D.new()
	restaurant_date.name = "FerryViewRestaurantDate"
	restaurant_date.set_script(load("res://scripts/restaurant_date_interactable.gd"))
	restaurant_date.position = Vector3(174.0, 0.0, 82.0)
	add_child(restaurant_date)


func _spawn_city_fitness_facilities() -> void:
	var gym := Node3D.new()
	gym.name = "MarinaCommunityFitnessCentre"
	gym.set_script(load("res://scripts/city_fitness_facility.gd"))
	gym.set("facility_type", "gym")
	gym.set("facility_name", "Marina Community Fitness Centre")
	gym.set("session_fee", 40)
	gym.set("stamina_recovery", 16.0)
	gym.position = Vector3(-126.0, 0.0, 48.0)
	add_child(gym)
	var pool := Node3D.new()
	pool.name = "EastHarbourCommunitySwimmingPool"
	pool.set_script(load("res://scripts/city_fitness_facility.gd"))
	pool.set("facility_type", "pool")
	pool.set("facility_name", "East Harbour Community Swimming Pool")
	pool.set("session_fee", 35)
	pool.set("stamina_recovery", 14.0)
	pool.set("hygiene_recovery", 18.0)
	pool.position = Vector3(174.0, 0.0, 104.0)
	add_child(pool)

func _spawn_city_night_market() -> void:
	var plaza := Node3D.new()
	plaza.name = "MarinaNightMarketPlaza"
	plaza.position = Vector3(124.0, 0.0, -20.0)
	add_child(plaza)
	_box(plaza, Vector3(19.0,0.12,11.0), Vector3(0.0,0.06,0.0), Color(0.39,0.36,0.30))
	var specs: Array[Dictionary] = [
		{"name":"Kochi Street Kitchen", "item":"meal_coconut_rice", "item_name":"Thenga Choru", "price":95, "recovery":12.0, "color":Color(0.72,0.30,0.13), "position":Vector3(-6.0,0.0,-1.5)},
		{"name":"Malabar Seafood Grill", "item":"meal_fish_roast", "item_name":"Kerala Fish Roast", "price":135, "recovery":16.0, "color":Color(0.12,0.39,0.37), "position":Vector3(0.0,0.0,-1.5)},
		{"name":"Fathima's Chaya Corner", "item":"snack_tea", "item_name":"Chaya & Snack", "price":35, "recovery":8.0, "color":Color(0.69,0.49,0.16), "position":Vector3(6.0,0.0,-1.5)}
	]
	for spec in specs:
		var stall := Node3D.new()
		stall.name = str(spec["name"]).replace(" ","")
		stall.set_script(load("res://scripts/city_night_market_stall.gd"))
		stall.set("stall_name",str(spec["name"]))
		stall.set("item_id",str(spec["item"]))
		stall.set("item_name",str(spec["item_name"]))
		stall.set("item_price",int(spec["price"]))
		stall.set("stamina_recovery",float(spec["recovery"]))
		stall.set("stall_color",spec["color"])
		stall.position = spec["position"]
		plaza.add_child(stall)
	var heading := Label3D.new()
	heading.text = "MARINA NIGHT MARKET\nLOCAL FOOD · EVENING STREET LIFE"
	heading.position = Vector3(0.0,4.0,3.8)
	heading.font_size = 25
	heading.outline_size = 8
	heading.modulate = Color(1.0,0.86,0.61)
	plaza.add_child(heading)
	for x in [-8.0,8.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x,3.2,3.0)
		lamp.light_color = Color(1.0,0.62,0.32)
		lamp.light_energy = 1.0
		lamp.omni_range = 12.0
		plaza.add_child(lamp)
		world_street_lights.append(lamp)


func _spawn_city_arcade_lounge() -> void:
	var arcade := Node3D.new()
	arcade.name = "MarinaArcadeLounge"
	arcade.set_script(load("res://scripts/city_arcade_lounge.gd"))
	arcade.set("lounge_name", "Marina Arcade Lounge")
	arcade.set("session_fee", 50)
	arcade.set("stamina_recovery", 6.0)
	arcade.position = Vector3(136.0, 0.0, -52.0)
	add_child(arcade)



func _spawn_marina_grooming_studio() -> void:
	var studio := Node3D.new()
	studio.name = "MarinaGroomingStudio"
	studio.set_script(load("res://scripts/marina_grooming_studio.gd"))
	studio.set("studio_name", "Marina Grooming Studio")
	studio.set("session_fee", 120)
	studio.set("hygiene_recovery", 10.0)
	studio.position = Vector3(112.0, 0.0, -38.0)
	add_child(studio)



func _spawn_marina_laundry_service() -> void:
	var laundry := Node3D.new()
	laundry.name = "MarinaWashAndFold"
	laundry.set_script(load("res://scripts/marina_laundry_service.gd"))
	laundry.set("service_name", "Marina Wash & Fold")
	laundry.set("wash_fee", 45)
	laundry.set("hygiene_recovery", 22.0)
	laundry.position = Vector3(100.0, 0.0, -38.0)
	add_child(laundry)



func _spawn_marina_vehicle_service() -> void:
	var service := Node3D.new()
	service.name = "MarinaAutoCareGarage"
	service.position = Vector3(88, 0, -38)
	add_child(service)
	_box(service, Vector3(13, 0.3, 10), Vector3(0, 0.15, 0), Color(0.22, 0.25, 0.27))
	_box(service, Vector3(12, 0.35, 0.5), Vector3(0, 3.8, -4.6), Color(0.08, 0.32, 0.42))
	_box(service, Vector3(0.35, 4.0, 0.35), Vector3(-5.6, 1.9, -4.5), Color(0.72, 0.68, 0.56))
	_box(service, Vector3(0.35, 4.0, 0.35), Vector3(5.6, 1.9, -4.5), Color(0.72, 0.68, 0.56))
	for wheel_x in [-1.1, 1.1]:
		for wheel_z in [-1.2, 1.2]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.38
			wheel_mesh.bottom_radius = 0.38
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.position = Vector3(wheel_x, 0.42, wheel_z)
			wheel.rotation_degrees.z = 90
			wheel.material_override = _material(Color(0.045, 0.05, 0.055))
			service.add_child(wheel)
	_box(service, Vector3(2.5, 0.65, 3.4), Vector3(0, 0.95, 0), Color(0.72, 0.28, 0.12))
	_box(service, Vector3(2.1, 0.65, 1.2), Vector3(0, 1.58, -0.15), Color(0.18, 0.36, 0.46))
	var sign := Label3D.new()
	sign.text = "MARINA AUTO CARE"
	sign.position = Vector3(0, 4.1, -4.9)
	sign.font_size = 32
	sign.outline_size = 8
	sign.modulate = Color(1.0, 0.92, 0.72)
	service.add_child(sign)
	var mechanic := Node3D.new()
	mechanic.name = "MarinaMechanic"
	mechanic.set_script(load("res://scripts/marina_vehicle_service.gd"))
	service.add_child(mechanic)
	mechanic.position = Vector3(0, 0, 0)


func _spawn_marina_fuel_station() -> void:
	var station := Node3D.new()
	station.name = "MarinaFuelAndCharge"
	station.position = Vector3(65.0, 0.0, -38.0)
	station.set_script(load("res://scripts/marina_fuel_station.gd"))
	add_child(station)
	_box(station, Vector3(13.0, 0.24, 10.0), Vector3(0.0, 0.12, 0.0), Color(0.24, 0.27, 0.27))
	_box(station, Vector3(12.0, 0.28, 0.55), Vector3(0.0, 3.1, -4.5), Color(0.08, 0.28, 0.34))
	_box(station, Vector3(0.28, 3.2, 0.28), Vector3(-5.5, 1.55, -4.4), Color(0.78, 0.72, 0.55))
	_box(station, Vector3(0.28, 3.2, 0.28), Vector3(5.5, 1.55, -4.4), Color(0.78, 0.72, 0.55))
	var sign := Label3D.new()
	sign.text = "MARINA FUEL & CHARGE\\nFUEL · ₹3 / UNIT"
	sign.position = Vector3(0.0, 2.25, -4.82)
	sign.font_size = 24
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.94, 0.72)
	station.add_child(sign)
	for pump_x in [-3.1, 3.1]:
		var pump := Node3D.new()
		pump.name = "FuelPump"
		pump.position = Vector3(pump_x, 0.0, 0.0)
		station.add_child(pump)
		_box(pump, Vector3(1.15, 1.9, 0.9), Vector3(0.0, 1.05, -0.5), Color(0.88, 0.86, 0.76))
		_box(pump, Vector3(0.82, 0.42, 0.08), Vector3(0.0, 1.48, -0.965), Color(0.08, 0.22, 0.24))
		_box(pump, Vector3(0.16, 0.48, 0.12), Vector3(0.55, 1.35, -0.58), Color(0.12, 0.14, 0.16))
		_box(pump, Vector3(0.1, 0.7, 0.1), Vector3(0.72, 1.0, -0.25), Color(0.08, 0.08, 0.08))
	_box(station, Vector3(3.2, 0.18, 1.2), Vector3(0.0, 0.6, 3.0), Color(0.12, 0.34, 0.28))


func _spawn_marina_car_wash() -> void:
	var wash := Node3D.new()
	wash.name = "MarinaShineCarWash"
	wash.position = Vector3(43.0, 0.0, -38.0)
	wash.set_script(load("res://scripts/marina_car_wash.gd"))
	add_child(wash)
	_box(wash, Vector3(13.0, 0.24, 10.0), Vector3(0.0, 0.12, 0.0), Color(0.22, 0.28, 0.3))
	for side_x in [-5.2, 5.2]:
		_box(wash, Vector3(0.32, 4.0, 0.32), Vector3(side_x, 2.0, -1.0), Color(0.12, 0.36, 0.43))
		_box(wash, Vector3(0.32, 4.0, 0.32), Vector3(side_x, 2.0, 3.0), Color(0.12, 0.36, 0.43))
	_box(wash, Vector3(11.0, 0.45, 0.55), Vector3(0.0, 4.0, 1.0), Color(0.08, 0.28, 0.36))
	_box(wash, Vector3(10.2, 0.16, 0.35), Vector3(0.0, 3.68, 1.0), Color(0.12, 0.55, 0.62))
	for brush_x in [-3.1, 3.1]:
		var brush := MeshInstance3D.new()
		var brush_mesh := CylinderMesh.new()
		brush_mesh.top_radius = 0.42
		brush_mesh.bottom_radius = 0.42
		brush_mesh.height = 2.6
		brush.mesh = brush_mesh
		brush.position = Vector3(brush_x, 1.8, 0.0)
		brush.material_override = _material(Color(0.15, 0.55, 0.62))
		wash.add_child(brush)
	var sign := Label3D.new()
	sign.text = "MARINA SHINE CAR WASH\\nFULL WASH · ₹50"
	sign.position = Vector3(0.0, 4.35, -1.2)
	sign.font_size = 24
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.94, 0.78)
	wash.add_child(sign)


func _spawn_marina_driving_school() -> void:
	var school := Node3D.new()
	school.name = "MarinaDrivingSchool"
	school.position = Vector3(20.0, 0.0, -38.0)
	school.set_script(load("res://scripts/marina_driving_school.gd"))
	add_child(school)
	_box(school, Vector3(12.0, 0.25, 8.0), Vector3(0.0, 0.12, 0.0), Color(0.24, 0.3, 0.31))
	_box(school, Vector3(10.0, 3.2, 0.45), Vector3(0.0, 1.7, -3.6), Color(0.1, 0.31, 0.38))
	_box(school, Vector3(0.35, 3.4, 0.35), Vector3(-4.8, 1.7, -3.5), Color(0.76, 0.68, 0.5))
	_box(school, Vector3(0.35, 3.4, 0.35), Vector3(4.8, 1.7, -3.5), Color(0.76, 0.68, 0.5))
	var school_sign := Label3D.new()
	school_sign.text = "MARINA DRIVING SCHOOL\\nLEARN · PRACTISE · DRIVE"
	school_sign.position = Vector3(0.0, 2.8, -3.9)
	school_sign.font_size = 23
	school_sign.outline_size = 7
	school_sign.modulate = Color(1.0, 0.93, 0.72)
	school.add_child(school_sign)
	var desk := Node3D.new()
	desk.name = "DrivingSchoolRegistration"
	desk.set_script(load("res://scripts/marina_driving_school.gd"))
	school.add_child(desk)
	var positions := [Vector3(20.0, 0.0, -18.0), Vector3(-4.0, 0.0, -18.0), Vector3(-4.0, 0.0, -38.0)]
	var names := ["Harbour Turn", "Market Bend", "School Return"]
	for i in range(3):
		var checkpoint := Node3D.new()
		checkpoint.name = "DrivingTestCheckpoint%d" % (i + 1)
		checkpoint.set_script(load("res://scripts/marina_driving_school.gd"))
		checkpoint.set("role", "checkpoint")
		checkpoint.set("checkpoint_index", i)
		checkpoint.set("checkpoint_name", names[i])
		add_child(checkpoint)
		checkpoint.position = positions[i]


func _spawn_marina_city_toll() -> void:
	var toll := Node3D.new()
	toll.name = "MarinaCityTollPlaza"
	toll.position = Vector3(45.0, 0.0, 0.0)
	toll.set_script(load("res://scripts/marina_city_toll.gd"))
	add_child(toll)


func _spawn_marina_smart_parking() -> void:
	var parking := Node3D.new()
	parking.name = "MarinaSmartParking"
	parking.position = Vector3(-48.0, 0.0, 18.0)
	parking.set_script(load("res://scripts/marina_smart_parking.gd"))
	add_child(parking)
	_box(parking, Vector3(14.0, 0.18, 10.0), Vector3(0.0, 0.02, 0.0), Color(0.18, 0.2, 0.21))
	for bay_x in [-4.5, 0.0, 4.5]:
		_box(parking, Vector3(0.12, 0.05, 8.5), Vector3(bay_x, 0.15, 0.0), Color(0.94, 0.84, 0.58))
	var sign := Label3D.new()
	sign.text = "MARINA PUBLIC PARKING\\nSMART METER · 3 MINUTE PERMIT"
	sign.position = Vector3(0.0, 3.0, -5.2)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.93, 0.72)
	parking.add_child(sign)


func _spawn_marina_roadside_assistance() -> void:
	var station := Node3D.new()
	station.name = "MarinaRoadsideAssistance"
	station.position = Vector3(-72.0, 0.0, 24.0)
	station.set_script(load("res://scripts/marina_roadside_assistance.gd"))
	add_child(station)
	_box(station, Vector3(1.4, 0.65, 0.9), Vector3(-3.6, 0.35, 0.2), Color(0.82, 0.28, 0.12))
	_box(station, Vector3(1.5, 0.35, 0.95), Vector3(-3.6, 0.82, 0.2), Color(0.94, 0.88, 0.68))
	var rescue_sign := Label3D.new()
	rescue_sign.text = "MARINA RESCUE\nFUEL · 24 HOURS"
	rescue_sign.position = Vector3(-3.6, 2.0, 0.2)
	rescue_sign.font_size = 15
	rescue_sign.outline_size = 5
	station.add_child(rescue_sign)


func _spawn_marina_vehicle_inspection() -> void:
	var inspection := Node3D.new()
	inspection.name = "MarinaVehicleInspectionCentre"
	inspection.position = Vector3(-72.0, 0.0, 40.0)
	inspection.set_script(load("res://scripts/marina_vehicle_inspection.gd"))
	add_child(inspection)
	var board := Label3D.new()
	board.text = "MARINA RTO\nSAFETY & ROADWORTHINESS"
	board.position = Vector3(0.0, 4.2, -4.0)
	board.font_size = 19
	board.outline_size = 6
	board.modulate = Color(0.9, 0.94, 0.85)
	inspection.add_child(board)

func _spawn_marina_vehicle_registration() -> void:
	var registration := Node3D.new()
	registration.name = "MarinaVehicleRegistrationOffice"
	registration.position = Vector3(-58.0, 0.0, 40.0)
	registration.set_script(load("res://scripts/marina_vehicle_registration.gd"))
	add_child(registration)
	var board := Label3D.new()
	board.text = "MARINA RTO\nVEHICLE REGISTRATION & CERTIFICATES"
	board.position = Vector3(0.0, 4.0, -3.2)
	board.font_size = 18
	board.outline_size = 6
	board.modulate = Color(0.9, 0.94, 0.85)
	registration.add_child(board)

func _build_city_mall() -> void:
	# A new compact retail and leisure destination on the open western edge.
	var centre := Vector3(102.0, 0.0, -55.0)
	var mall := Node3D.new()
	mall.name = "MarinaCityCentre"
	mall.position = centre
	add_child(mall)
	_box(mall, Vector3(34.0, 7.0, 1.2), Vector3(0.0, 3.5, -8.5), Color(0.68, 0.70, 0.66))
	_box(mall, Vector3(1.2, 7.0, 18.0), Vector3(-16.5, 3.5, 0.0), Color(0.60, 0.64, 0.62))
	_box(mall, Vector3(1.2, 7.0, 18.0), Vector3(16.5, 3.5, 0.0), Color(0.60, 0.64, 0.62))
	_box(mall, Vector3(34.0, 0.8, 18.0), Vector3(0.0, 7.0, 0.0), Color(0.18, 0.23, 0.27))
	_box(mall, Vector3(34.5, 0.3, 19.0), Vector3(0.0, 7.45, 0.0), Color(0.76, 0.72, 0.62))
	# Bright entrance glazing and a broad pedestrian forecourt.
	_box(mall, Vector3(28.0, 4.2, 0.18), Vector3(0.0, 2.8, 8.0), Color(0.12, 0.25, 0.30))
	for window_x in [-12.0, -6.0, 6.0, 12.0]:
		_box(mall, Vector3(4.4, 3.5, 0.12), Vector3(window_x, 3.0, 8.12), Color(0.28, 0.56, 0.66))
	_box(mall, Vector3(7.0, 4.0, 0.24), Vector3(0.0, 2.7, 8.22), Color(0.20, 0.31, 0.34))
	_box(mall, Vector3(40.0, 0.14, 12.0), Vector3(0.0, 0.02, 14.0), Color(0.55, 0.53, 0.47))
	var mall_sign := Label3D.new()
	mall_sign.text = "MARINA CITY CENTRE"
	mall_sign.position = Vector3(0.0, 6.0, 8.3)
	mall_sign.font_size = 44
	mall_sign.outline_size = 10
	mall_sign.modulate = Color(1.0, 0.88, 0.58)
	mall.add_child(mall_sign)
	var subtitle := Label3D.new()
	subtitle.text = "SHOPPING  ·  CINEMA  ·  FAMILY TIME"
	subtitle.position = Vector3(0.0, 1.0, 8.35)
	subtitle.font_size = 18
	subtitle.outline_size = 5
	subtitle.modulate = Color(0.94, 0.96, 0.90)
	mall.add_child(subtitle)
	for lamp_x in [-14.0, 14.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(lamp_x, 5.2, 10.0)
		lamp.light_color = Color(1.0, 0.78, 0.52)
		lamp.light_energy = 0.75
		lamp.omni_range = 10.0
		mall.add_child(lamp)
		world_street_lights.append(lamp)
	var activity_specs: Array[Dictionary] = [
		{"node":"CoastalStyleBoutique", "type":"shopping", "title":"Coastal Style Boutique", "price":450, "item":"outfit_market_day", "event":"", "position":Vector3(89.0,0.0,-40.0)},
		{"node":"HarbourScreensCinema", "type":"cinema", "title":"Harbour Screens Cinema", "price":180, "item":"", "event":"", "position":Vector3(102.0,0.0,-40.0)},
		{"node":"FamilyFunDay", "type":"family_outing", "title":"Family Fun Day", "price":280, "item":"", "event":"marina_city_centre_family_day", "position":Vector3(115.0,0.0,-40.0)}
	]
	for spec in activity_specs:
		var activity := Node3D.new()
		activity.name = str(spec["node"])
		activity.set_script(load("res://scripts/mall_activity_interactable.gd"))
		activity.set("activity_type", str(spec["type"]))
		activity.set("activity_name", str(spec["title"]))
		activity.set("price", int(spec["price"]))
		activity.set("inventory_item_id", str(spec["item"]))
		activity.set("event_id", str(spec["event"]))
		activity.position = spec["position"]
		add_child(activity)

func _spawn_story_characters() -> void:
	var maya := Node3D.new()
	maya.name = "Maya"
	maya.set_script(NPC_SCRIPT)
	maya.set("character_name", "Maya")
	maya.set("opening_line", "Arjun, your sister called me. Your father's boat was found drifting offshore. Come to the harbour office—we need to find out why.")
	maya.position = Vector3(7, 0, -5)
	add_child(maya)
func _spawn_story_clue() -> void:
	var clue := Node3D.new()
	clue.name = "TornHarbourLog"
	clue.set_script(CLUE_SCRIPT)
	clue.position = Vector3(-25, 0, -88)
	add_child(clue)

func _build_secondary_harbour_storehouse() -> void:
	# Extend the secure service lane beyond the restricted archive to the true SH-06 destination.
	_box(self, Vector3(40.0, 0.14, 9.0), Vector3(270.0, 0.02, 91.0), Color(0.09, 0.11, 0.12))
	_add_collision_box(Vector3(40.0, 0.3, 9.0), Vector3(270.0, -0.12, 91.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(40.0, 0.16, 1.2), Vector3(270.0, 0.12, 91.0 + side * 5.0), Color(0.45, 0.44, 0.39))
	var exterior := Node3D.new()
	exterior.name = "SecondaryHarbourStorehouse6"
	exterior.position = Vector3(270.0, 0.0, 78.0)
	add_child(exterior)
	_box(exterior, Vector3(18.0, 5.2, 13.0), Vector3(0.0, 2.6, 0.0), Color(0.36, 0.40, 0.39))
	_add_collision_box(Vector3(18.0, 5.2, 13.0), exterior.position + Vector3(0.0, 2.6, 0.0))
	_box(exterior, Vector3(18.6, 0.32, 13.6), Vector3(0.0, 5.24, 0.0), Color(0.12, 0.16, 0.17))
	_box(exterior, Vector3(7.2, 3.0, 0.18), Vector3(0.0, 1.8, -6.62), Color(0.16, 0.23, 0.24))
	var sign := Label3D.new()
	sign.text = "SECONDARY HARBOUR STOREHOUSE 6\\nSH-06 · NIGHT CARGO"
	sign.position = Vector3(0.0, 4.35, -6.75)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(0.94, 0.84, 0.62)
	exterior.add_child(sign)
	var keeper := Node3D.new()
	keeper.name = "SecondaryHarbourStorehouseKeeper"
	keeper.set_script(NPC_SCRIPT)
	keeper.set("character_name", "Secondary Harbour Storehouse Keeper")
	keeper.set("opening_line", "The SH-06 loading ledger was changed after the night shift. I kept the original copy inside.")
	keeper.position = Vector3(262.0, 0.0, 72.0)
	add_child(keeper)
	var vikram := Node3D.new()
	vikram.name = "VikramKurup"
	vikram.set_script(NPC_SCRIPT)
	vikram.set("character_name", "Vikram Kurup")
	vikram.set("opening_line", "I was the port operations director. The radio log is the one record I could not make disappear.")
	vikram.position = Vector3(278.0, 0.0, 72.0)
	add_child(vikram)

	var anchor := Vector3(315.0, 0.0, 30.0)
	_box(self, Vector3(18.0, 0.25, 13.0), anchor + Vector3(0.0, -0.16, 0.0), Color(0.29, 0.32, 0.31))
	_box(self, Vector3(18.0, 4.2, 0.3), anchor + Vector3(0.0, 2.1, -6.5), Color(0.53, 0.56, 0.53))
	_box(self, Vector3(0.3, 4.2, 13.0), anchor + Vector3(-9.0, 2.1, 0.0), Color(0.47, 0.51, 0.49))
	_box(self, Vector3(0.3, 4.2, 13.0), anchor + Vector3(9.0, 2.1, 0.0), Color(0.47, 0.51, 0.49))
	_box(self, Vector3(18.0, 0.25, 0.3), anchor + Vector3(0.0, 4.2, -6.5), Color(0.12, 0.16, 0.17))
	_add_collision_box(Vector3(18.0, 0.3, 13.0), anchor + Vector3(0.0, -0.16, 0.0))
	_add_collision_box(Vector3(18.0, 4.2, 0.3), anchor + Vector3(0.0, 2.1, -6.5))
	_add_collision_box(Vector3(0.3, 4.2, 13.0), anchor + Vector3(-9.0, 2.1, 0.0))
	_add_collision_box(Vector3(0.3, 4.2, 13.0), anchor + Vector3(9.0, 2.1, 0.0))
	for rack_x in [-7.0, -4.0, 4.0, 7.0]:
		_box(self, Vector3(1.4, 3.0, 3.7), anchor + Vector3(rack_x, 1.5, -1.1), Color(0.24, 0.29, 0.28))
		for level in [0.7, 1.55, 2.4]:
			_box(self, Vector3(1.55, 0.1, 3.8), anchor + Vector3(rack_x, level, -1.1), Color(0.66, 0.47, 0.25))
	for crate_x in [-2.0, 2.0]:
		_box(self, Vector3(1.6, 1.15, 1.6), anchor + Vector3(crate_x, 0.58, 1.7), Color(0.42, 0.28, 0.15))
	var ledger := Node3D.new()
	ledger.name = "SH06WarehouseLedger"
	ledger.set_script(load("res://scripts/story_final_clue.gd"))
	ledger.set("clue_type", "warehouse_ledger")
	ledger.set("display_label", "SH-06 NIGHT LOADING LEDGER")
	ledger.position = anchor + Vector3(0.0, 0.0, -3.1)
	add_child(ledger)
	var radio := Node3D.new()
	radio.name = "FathersRadioMessage"
	radio.set_script(load("res://scripts/story_final_clue.gd"))
	radio.set("clue_type", "fathers_radio")
	radio.set("display_label", "ORIGINAL RADIO LOG · RAGHAVAN")
	radio.position = anchor + Vector3(2.6, 0.0, 1.4)
	add_child(radio)
	var door := Node3D.new()
	door.name = "SecondaryHarbourStorehouse6Entrance"
	door.set_script(BUILDING_ENTRY_SCRIPT)
	door.set("display_name", "Secondary Harbour Storehouse 6")
	door.set("destination_position", anchor + Vector3(0.0, 0.2, 4.2))
	door.set("return_position", Vector3(270.0, 0.0, 86.0))
	door.position = Vector3(270.0, 0.0, 84.7)
	add_child(door)
	var exit_point := Node3D.new()
	exit_point.name = "SecondaryHarbourStorehouse6Exit"
	exit_point.set_script(BUILDING_ENTRY_SCRIPT)
	exit_point.set("display_name", "Secondary Harbour Storehouse 6")
	exit_point.set("is_exit", true)
	exit_point.set("return_position", Vector3(270.0, 0.0, 86.0))
	exit_point.position = anchor + Vector3(0.0, 0.0, 4.2)
	add_child(exit_point)

func _build_lighthouse_rescue_shelter() -> void:
	# The Old Town coast-guard shelter closes the family story near the ferry square.
	var shelter := Node3D.new()
	shelter.name = "OldTownCoastGuardShelter"
	shelter.position = Vector3(148.0, 0.0, 122.0)
	add_child(shelter)
	_box(shelter, Vector3(13.0, 0.18, 8.0), Vector3(0.0, 0.09, 0.0), Color(0.37, 0.34, 0.28))
	_box(shelter, Vector3(13.0, 3.2, 0.28), Vector3(0.0, 1.6, -4.0), Color(0.72, 0.72, 0.62))
	_box(shelter, Vector3(0.28, 3.2, 8.0), Vector3(-6.5, 1.6, 0.0), Color(0.68, 0.69, 0.60))
	_box(shelter, Vector3(0.28, 3.2, 8.0), Vector3(6.5, 1.6, 0.0), Color(0.68, 0.69, 0.60))
	_box(shelter, Vector3(13.5, 0.34, 8.5), Vector3(0.0, 3.1, 0.0), Color(0.12, 0.25, 0.29))
	var sign := Label3D.new()
	sign.text = "OLD TOWN COAST GUARD\\nRESCUE SHELTER"
	sign.position = Vector3(0.0, 2.65, -4.18)
	sign.font_size = 19
	sign.outline_size = 5
	sign.modulate = Color(0.91, 0.94, 0.83)
	shelter.add_child(sign)
	_box(shelter, Vector3(3.0, 0.55, 1.1), Vector3(-2.0, 0.55, 0.3), Color(0.18, 0.32, 0.36))
	_box(shelter, Vector3(2.8, 0.55, 1.0), Vector3(2.2, 0.55, 0.3), Color(0.18, 0.32, 0.36))
	var officer := Node3D.new()
	officer.name = "HarbourRescueOfficer"
	officer.set_script(NPC_SCRIPT)
	officer.set("character_name", "Harbour Rescue Officer")
	officer.set("opening_line", "We brought in a fishing crew after a night rescue. One of them has been asking for his son.")
	officer.position = Vector3(144.0, 0.0, 119.0)
	add_child(officer)
	var father := Node3D.new()
	father.name = "FatherRaghavan"
	father.set_script(NPC_SCRIPT)
	father.set("character_name", "Raghavan Menon")
	father.set("opening_line", "Arjun? I never thought I would see you walk through that door.")
	father.position = Vector3(150.0, 0.0, 124.0)
	add_child(father)

func _build_residential_quarter() -> void:
	# A new walkable neighbourhood branches off the SH-06 service road.
	_box(self, Vector3(9.0, 0.14, 100.0), Vector3(300.0, 0.02, 140.0), Color(0.10, 0.12, 0.13))
	_add_collision_box(Vector3(9.0, 0.3, 100.0), Vector3(300.0, -0.12, 140.0))
	_box(self, Vector3(100.0, 0.14, 10.0), Vector3(354.0, 0.02, 190.0), Color(0.10, 0.12, 0.13))
	_add_collision_box(Vector3(100.0, 0.3, 10.0), Vector3(354.0, -0.12, 190.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(100.0, 0.16, 1.3), Vector3(354.0, 0.12, 190.0 + side * 5.8), Color(0.47, 0.45, 0.39))
	for mark_x in range(310, 403, 9):
		_box(self, Vector3(3.2, 0.035, 0.14), Vector3(float(mark_x), 0.12, 190.0), Color(0.87, 0.82, 0.67))
	var lamp_material := _material(Color(0.18, 0.21, 0.20))
	for lamp_x in [316.0, 354.0, 392.0]:
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.07
		pole_mesh.bottom_radius = 0.11
		pole_mesh.height = 4.8
		pole.mesh = pole_mesh
		pole.position = Vector3(lamp_x, 2.4, 190.0)
		pole.material_override = lamp_material
		add_child(pole)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(lamp_x, 4.7, 190.0)
		lamp.light_color = Color(1.0, 0.74, 0.49)
		lamp.light_energy = 0.42
		lamp.omni_range = 10.0
		add_child(lamp)
		world_street_lights.append(lamp)

	var house_x_positions: Array[float] = [320.0, 338.0, 356.0, 374.0, 392.0]
	var house_rows: Array[float] = [174.0, 206.0]
	var house_colors: Array[Color] = [
		Color(0.72, 0.56, 0.42), Color(0.64, 0.72, 0.68), Color(0.73, 0.48, 0.36),
		Color(0.64, 0.62, 0.48), Color(0.47, 0.65, 0.66), Color(0.76, 0.67, 0.50),
		Color(0.63, 0.48, 0.38), Color(0.58, 0.70, 0.62), Color(0.72, 0.59, 0.43),
		Color(0.62, 0.64, 0.71)
	]
	var house_index := 0
	for row_index in range(house_rows.size()):
		for col_index in range(house_x_positions.size()):
			house_index += 1
			var house_id := "ResidentialBuilding_%02d" % house_index
			var house := Node3D.new()
			house.name = house_id
			house.position = Vector3(house_x_positions[col_index], 0.0, house_rows[row_index])
			house.add_to_group("residential_buildings")
			add_child(house)
			var wall_color: Color = house_colors[house_index - 1]
			_box(house, Vector3(12.0, 4.3, 10.0), Vector3(0.0, 2.15, 0.0), wall_color)
			_add_collision_box(Vector3(12.0, 4.3, 10.0), house.position + Vector3(0.0, 2.15, 0.0))
			_box(house, Vector3(12.8, 0.34, 10.8), Vector3(0.0, 4.42, 0.0), Color(0.13, 0.18, 0.19))
			_box(house, Vector3(3.2, 0.55, 1.4), Vector3(0.0, 0.4, 5.45), wall_color.darkened(0.28))
			_box(house, Vector3(2.2, 2.8, 0.14), Vector3(0.0, 1.55, 5.02), Color(0.22, 0.18, 0.14))
			for window_x in [-3.8, 3.8]:
				_box(house, Vector3(2.25, 1.45, 0.12), Vector3(window_x, 2.55, 5.05), Color(0.10, 0.25, 0.30))
				_box(house, Vector3(2.4, 0.12, 0.22), Vector3(window_x, 1.77, 5.0), Color(0.76, 0.69, 0.53))
			var balcony := _box(house, Vector3(4.8, 0.14, 1.25), Vector3(0.0, 2.1, 5.65), Color(0.54, 0.56, 0.52))
			balcony.material_override = _material(Color(0.54, 0.56, 0.52))
			for rail_x in [-2.2, 2.2]:
				_box(house, Vector3(0.08, 0.75, 0.08), Vector3(rail_x, 2.48, 6.05), Color(0.18, 0.22, 0.22))
			_box(house, Vector3(4.4, 0.07, 0.07), Vector3(0.0, 2.86, 6.05), Color(0.18, 0.22, 0.22))
			var number := Label3D.new()
			number.text = "HOUSE %02d" % house_index
			number.position = Vector3(0.0, 3.6, 5.12)
			number.font_size = 18
			number.outline_size = 5
			number.modulate = Color(1.0, 0.94, 0.78)
			house.add_child(number)

			# Seven of ten residential addresses have working front-door and interior links.
			if house_index <= 7:
				var interior_anchor := Vector3(470.0 + float(house_index - 1) * 18.0, 0.0, 270.0)
				var street_door := house.position + Vector3(0.0, 0.0, 6.1) if row_index == 0 else house.position + Vector3(0.0, 0.0, -6.1)
				var entrance := Node3D.new()
				entrance.name = house_id + "_Entrance"
				entrance.set_script(BUILDING_ENTRY_SCRIPT)
				entrance.set("display_name", "Residential Home %02d" % house_index)
				entrance.set("destination_position", interior_anchor + Vector3(0.0, 0.2, 4.3))
				entrance.set("return_position", street_door + Vector3(0.0, 0.0, 1.2 if row_index == 0 else -1.2))
				entrance.position = street_door
				entrance.add_to_group("residential_enterable")
				add_child(entrance)
				var exit_point := Node3D.new()
				exit_point.name = house_id + "_Exit"
				exit_point.set_script(BUILDING_ENTRY_SCRIPT)
				exit_point.set("display_name", "Residential Home %02d" % house_index)
				exit_point.set("is_exit", true)
				exit_point.set("return_position", entrance.get("return_position"))
				exit_point.position = interior_anchor + Vector3(0.0, 0.0, 4.3)
				add_child(exit_point)

				# Furnished, independent interior with working household amenities.
				var interior := Node3D.new()
				interior.name = house_id + "_Interior"
				interior.add_to_group("residential_interiors")
				add_child(interior)
				_box(interior, Vector3(14.0, 0.22, 12.0), interior_anchor + Vector3(0.0, -0.12, 0.0), Color(0.36, 0.32, 0.27))
				_box(interior, Vector3(14.0, 3.8, 0.28), interior_anchor + Vector3(0.0, 1.9, -6.0), Color(0.78, 0.72, 0.62))
				_box(interior, Vector3(0.28, 3.8, 12.0), interior_anchor + Vector3(-7.0, 1.9, 0.0), Color(0.71, 0.68, 0.59))
				_box(interior, Vector3(0.28, 3.8, 12.0), interior_anchor + Vector3(7.0, 1.9, 0.0), Color(0.71, 0.68, 0.59))
				_box(interior, Vector3(14.0, 0.22, 0.28), interior_anchor + Vector3(0.0, 3.8, -6.0), Color(0.14, 0.18, 0.18))
				_add_collision_box(Vector3(14.0, 0.25, 12.0), interior_anchor + Vector3(0.0, -0.12, 0.0))
				_add_collision_box(Vector3(14.0, 3.8, 0.28), interior_anchor + Vector3(0.0, 1.9, -6.0))
				_add_collision_box(Vector3(0.28, 3.8, 12.0), interior_anchor + Vector3(-7.0, 1.9, 0.0))
				_add_collision_box(Vector3(0.28, 3.8, 12.0), interior_anchor + Vector3(7.0, 1.9, 0.0))
				# Bed, bedside table, kitchen counter, dining set, sofa, wardrobe and shower.
				_box(interior, Vector3(2.5, 0.42, 3.0), interior_anchor + Vector3(-4.0, 0.36, -1.4), Color(0.42, 0.25, 0.17))
				_box(interior, Vector3(2.35, 0.18, 2.8), interior_anchor + Vector3(-4.0, 0.67, -1.4), Color(0.85, 0.82, 0.72))
				_box(interior, Vector3(2.8, 1.05, 0.85), interior_anchor + Vector3(4.2, 0.52, -3.6), Color(0.30, 0.34, 0.32))
				_box(interior, Vector3(1.7, 0.18, 1.6), interior_anchor + Vector3(2.8, 0.85, 1.6), Color(0.39, 0.26, 0.16))
				_box(interior, Vector3(2.5, 0.58, 1.0), interior_anchor + Vector3(3.4, 0.42, 3.3), wall_color.darkened(0.25))
				_box(interior, Vector3(1.1, 2.25, 0.78), interior_anchor + Vector3(5.8, 1.12, 0.0), Color(0.35, 0.24, 0.17))
				_box(interior, Vector3(1.5, 1.9, 1.1), interior_anchor + Vector3(-5.8, 0.95, 3.2), Color(0.70, 0.78, 0.78))
				var room_light := OmniLight3D.new()
				room_light.position = interior_anchor + Vector3(0.0, 3.0, 0.0)
				room_light.light_color = Color(1.0, 0.82, 0.61)
				room_light.light_energy = 0.62
				room_light.omni_range = 12.0
				add_child(room_light)
				var room_title := Label3D.new()
				room_title.text = "HOME %02d · FAMILY RESIDENCE" % house_index
				room_title.position = interior_anchor + Vector3(0.0, 3.0, -5.75)
				room_title.font_size = 18
				room_title.outline_size = 5
				room_title.modulate = Color(1.0, 0.94, 0.78)
				add_child(room_title)
				var amenity_specs: Array[Dictionary] = [
					{"id":"bed", "name":"Bed · Rest", "position":Vector3(-4.0, 0.0, -1.4)},
					{"id":"kitchen", "name":"Kitchen · Prepare food", "position":Vector3(4.0, 0.0, -3.5)},
					{"id":"dining", "name":"Dining table · Eat", "position":Vector3(2.8, 0.0, 1.6)},
					{"id":"shower", "name":"Shower · Hygiene", "position":Vector3(-5.8, 0.0, 3.2)},
					{"id":"wardrobe", "name":"Wardrobe · Outfits", "position":Vector3(5.8, 0.0, 0.0)},
					{"id":"sofa", "name":"Sofa · Relax", "position":Vector3(3.4, 0.0, 3.3)},
					{"id":"television", "name":"Television · Local news", "position":Vector3(4.2, 0.0, -4.6)}
				]
				for amenity_spec in amenity_specs:
					var amenity := Node3D.new()
					amenity.name = house_id + "_" + str(amenity_spec["id"]).capitalize()
					amenity.set_script(RESIDENTIAL_AMENITY_SCRIPT)
					amenity.set("amenity_type", str(amenity_spec["id"]))
					amenity.set("display_name", str(amenity_spec["name"]))
					amenity.set("home_id", house_id)
					amenity.position = interior_anchor + amenity_spec["position"]
					interior.add_child(amenity)
			else:
				var locked_sign := Label3D.new()
				locked_sign.text = "PRIVATE RESIDENCE · NO PUBLIC ENTRY"
				locked_sign.position = Vector3(0.0, 3.45, 5.12)
				locked_sign.font_size = 13
				locked_sign.outline_size = 4
				locked_sign.modulate = Color(0.9, 0.76, 0.58)
				house.add_child(locked_sign)

func _spawn_vehicle() -> void:
	var car := CharacterBody3D.new()
	car.name = "MarinaSedan"
	car.set_script(VEHICLE_SCRIPT)
	car.position = Vector3(-8.5, 0.42, 3.0)
	var vehicle_save := ConfigFile.new()
	if vehicle_save.load("user://city_life_india_save.cfg") == OK:
		var saved_vehicle_position: Array = vehicle_save.get_value("vehicle", "position", [])
		if saved_vehicle_position.size() == 3:
			car.position = Vector3(float(saved_vehicle_position[0]), float(saved_vehicle_position[1]), float(saved_vehicle_position[2]))
		car.rotation.y = float(vehicle_save.get_value("vehicle", "rotation_y", 0.0))
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.05, 0.82, 4.25)
	collision.shape = shape
	collision.position.y = 0.0
	car.add_child(collision)
	var body := MeshInstance3D.new()
	var body_mesh := BoxMesh.new()
	body_mesh.size = Vector3(2.05, 0.62, 4.1)
	body.name = "VehicleBody"
	body.mesh = body_mesh
	body.position.y = 0.42
	body.material_override = _material(Color(0.08, 0.31, 0.34))
	car.add_child(body)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.72, 0.82, 1.95)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.08, 0.18)
	cabin.material_override = _material(Color(0.12, 0.2, 0.23))
	car.add_child(cabin)
	for x in [-1.0, 1.0]:
		for z in [-1.35, 1.35]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.43
			wheel_mesh.bottom_radius = 0.43
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(x, -0.02, z)
			wheel.material_override = _material(Color(0.035, 0.04, 0.045))
			car.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = 0.19
			hub_mesh.bottom_radius = 0.19
			hub_mesh.height = 0.3
			hub.mesh = hub_mesh
			hub.rotation.z = PI * 0.5
			hub.position = Vector3(x * 1.01, -0.02, z)
			hub.material_override = _material(Color(0.58, 0.6, 0.59))
			car.add_child(hub)
	# Sedan details: glazing, bumpers, grille, mirrors and readable rear lamps.
	var glass_material := _material(Color(0.055, 0.12, 0.15))
	glass_material.metallic = 0.18
	glass_material.roughness = 0.24
	var front_glass := MeshInstance3D.new()
	var front_glass_mesh := BoxMesh.new()
	front_glass_mesh.size = Vector3(1.48, 0.58, 0.08)
	front_glass.mesh = front_glass_mesh
	front_glass.position = Vector3(0, 1.16, -0.82)
	front_glass.rotation.x = deg_to_rad(-12.0)
	front_glass.material_override = glass_material
	car.add_child(front_glass)
	var rear_glass := MeshInstance3D.new()
	var rear_glass_mesh := BoxMesh.new()
	rear_glass_mesh.size = Vector3(1.48, 0.52, 0.08)
	rear_glass.mesh = rear_glass_mesh
	rear_glass.position = Vector3(0, 1.16, 1.18)
	rear_glass.rotation.x = deg_to_rad(12.0)
	rear_glass.material_override = glass_material
	car.add_child(rear_glass)
	for side in [-1.0, 1.0]:
		var side_glass := MeshInstance3D.new()
		var side_glass_mesh := BoxMesh.new()
		side_glass_mesh.size = Vector3(0.08, 0.48, 1.35)
		side_glass.mesh = side_glass_mesh
		side_glass.position = Vector3(side * 0.88, 1.15, 0.18)
		side_glass.material_override = glass_material
		car.add_child(side_glass)
		# Body-coloured door panels, dark handles and side protection strip.
		for door_z in [-0.48, 0.72]:
			var handle := MeshInstance3D.new()
			var handle_mesh := BoxMesh.new()
			handle_mesh.size = Vector3(0.045, 0.075, 0.28)
			handle.mesh = handle_mesh
			handle.position = Vector3(side * 1.035, 0.78, door_z)
			handle.material_override = _material(Color(0.055, 0.065, 0.07))
			car.add_child(handle)
		var side_moulding := MeshInstance3D.new()
		var moulding_mesh := BoxMesh.new()
		moulding_mesh.size = Vector3(0.045, 0.09, 2.0)
		side_moulding.mesh = moulding_mesh
		side_moulding.position = Vector3(side * 1.035, 0.39, 0.0)
		side_moulding.material_override = _material(Color(0.045, 0.12, 0.13))
		car.add_child(side_moulding)
		var mirror := MeshInstance3D.new()
		var mirror_mesh := BoxMesh.new()
		mirror_mesh.size = Vector3(0.24, 0.16, 0.3)
		mirror.mesh = mirror_mesh
		mirror.position = Vector3(side * 1.08, 1.02, -0.58)
		mirror.material_override = _material(Color(0.07, 0.1, 0.11))
		car.add_child(mirror)
	var front_bumper := MeshInstance3D.new()
	var front_bumper_mesh := BoxMesh.new()
	front_bumper_mesh.size = Vector3(1.92, 0.2, 0.16)
	front_bumper.mesh = front_bumper_mesh
	front_bumper.position = Vector3(0, 0.18, -2.08)
	front_bumper.material_override = _material(Color(0.12, 0.14, 0.15))
	car.add_child(front_bumper)
	var rear_bumper := MeshInstance3D.new()
	var rear_bumper_mesh := BoxMesh.new()
	rear_bumper_mesh.size = Vector3(1.92, 0.2, 0.16)
	rear_bumper.mesh = rear_bumper_mesh
	rear_bumper.position = Vector3(0, 0.18, 2.08)
	rear_bumper.material_override = _material(Color(0.12, 0.14, 0.15))
	car.add_child(rear_bumper)
	var grille := MeshInstance3D.new()
	var grille_mesh := BoxMesh.new()
	grille_mesh.size = Vector3(0.82, 0.2, 0.045)
	grille.mesh = grille_mesh
	grille.position = Vector3(0, 0.43, -2.105)
	grille.material_override = _material(Color(0.025, 0.035, 0.04))
	car.add_child(grille)
	for grille_y in [0.37, 0.43, 0.49]:
		var grille_bar := MeshInstance3D.new()
		var grille_bar_mesh := BoxMesh.new()
		grille_bar_mesh.size = Vector3(0.72, 0.025, 0.055)
		grille_bar.mesh = grille_bar_mesh
		grille_bar.position = Vector3(0, grille_y, -2.13)
		grille_bar.material_override = _material(Color(0.32, 0.37, 0.37))
		car.add_child(grille_bar)
	for side in [-1.0, 1.0]:
		var tail_lamp := MeshInstance3D.new()
		var tail_mesh := BoxMesh.new()
		tail_mesh.size = Vector3(0.42, 0.22, 0.08)
		tail_lamp.mesh = tail_mesh
		tail_lamp.position = Vector3(side * 0.68, 0.52, 2.08)
		var tail_material := _material(Color(0.72, 0.035, 0.025))
		tail_material.emission_enabled = true
		tail_material.emission = Color(0.45, 0.018, 0.012)
		tail_material.emission_energy_multiplier = 0.45
		tail_lamp.material_override = tail_material
		car.add_child(tail_lamp)
		var plate := MeshInstance3D.new()
		var plate_mesh := BoxMesh.new()
		plate_mesh.size = Vector3(0.72, 0.18, 0.035)
		plate.mesh = plate_mesh
		plate.position = Vector3(0, 0.42, 2.12)
		plate.material_override = _material(Color(0.82, 0.82, 0.72))
		car.add_child(plate)
	for x in [-0.68, 0.68]:
		var headlight := MeshInstance3D.new()
		var lamp := BoxMesh.new()
		lamp.size = Vector3(0.38, 0.16, 0.08)
		headlight.mesh = lamp
		headlight.position = Vector3(x, 0.5, -2.08)
		headlight.material_override = _material(Color(0.95, 0.84, 0.56))
		car.add_child(headlight)
		var beam := SpotLight3D.new()
		beam.position = Vector3(x, 0.52, -2.12)
		beam.light_color = Color(1.0, 0.88, 0.68)
		beam.light_energy = 0.0
		beam.spot_range = 28.0
		beam.spot_angle = 34.0
		beam.shadow_enabled = false
		car.add_child(beam)
		world_vehicle_headlights.append(beam)
	add_child(car)


func _spawn_owned_vehicles_on_load() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression) or not progression.has_method("get_owned_vehicles"):
		return
	var owned: Array[String] = progression.call("get_owned_vehicles")
	for vehicle_id in owned:
		if vehicle_id in ["east_harbour_hatch", "coastal_utility"]:
			spawn_owned_vehicle(vehicle_id)

func spawn_owned_vehicle(vehicle_id: String) -> bool:
	if vehicle_id not in ["east_harbour_hatch", "coastal_utility"]:
		return false
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression) or not bool(progression.call("owns_vehicle", vehicle_id)):
		return false
	var node_name := "OwnedVehicle_" + vehicle_id
	var existing := find_child(node_name, true, false) as CharacterBody3D
	if is_instance_valid(existing):
		var hud_existing := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud_existing):
			hud_existing.call("show_message", "%s is already parked in the city." % vehicle_id.replace("_", " ").capitalize())
		return true
	var vehicle := CharacterBody3D.new()
	vehicle.name = node_name
	vehicle.set_script(VEHICLE_SCRIPT)
	vehicle.set("vehicle_id", vehicle_id)
	var default_position := Vector3(29.0, 0.42, 17.0) if vehicle_id == "east_harbour_hatch" else Vector3(39.0, 0.42, 17.0)
	vehicle.position = default_position
	var config := ConfigFile.new()
	var section := "vehicle_" + vehicle_id
	if config.load("user://city_life_india_save.cfg") == OK:
		var saved_position: Variant = config.get_value(section, "position", [])
		if saved_position is Array and saved_position.size() == 3:
			var restored := Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
			if absf(restored.x) < 2000.0 and absf(restored.y) < 500.0 and absf(restored.z) < 2000.0:
				vehicle.position = restored
		vehicle.rotation.y = float(config.get_value(section, "rotation_y", 0.0))
	var body_size := Vector3(1.88, 0.6, 3.72) if vehicle_id == "east_harbour_hatch" else Vector3(2.18, 0.72, 4.48)
	var wheel_radius := 0.37 if vehicle_id == "east_harbour_hatch" else 0.48
	var wheel_x := 0.91 if vehicle_id == "east_harbour_hatch" else 1.08
	var wheel_z := 1.18 if vehicle_id == "east_harbour_hatch" else 1.42
	var body_color := Color(0.12, 0.30, 0.52) if vehicle_id == "east_harbour_hatch" else Color(0.34, 0.40, 0.31)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(body_size.x, 0.82, body_size.z + 0.18)
	collision.shape = shape
	vehicle.add_child(collision)
	var body := _box(vehicle, body_size, Vector3(0.0, 0.42, 0.0), body_color)
	body.name = "VehicleBody"
	if vehicle_id == "coastal_utility":
		_box(vehicle, Vector3(body_size.x * 0.86, 1.0, body_size.z * 0.43), Vector3(0.0, 1.18, -0.18), Color(0.12, 0.18, 0.20))
		_box(vehicle, Vector3(body_size.x * 0.92, 0.12, body_size.z * 0.38), Vector3(0.0, 0.86, body_size.z * 0.27), body_color.darkened(0.22))
		_box(vehicle, Vector3(body_size.x * 0.76, 0.16, body_size.z * 0.24), Vector3(0.0, 0.88, body_size.z * 0.27), Color(0.18, 0.22, 0.22))
	else:
		_box(vehicle, Vector3(body_size.x * 0.82, 0.78, body_size.z * 0.47), Vector3(0.0, 1.06, -0.08), Color(0.08, 0.16, 0.20))
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.055, 0.12, 0.16)
	glass.metallic = 0.18
	glass.roughness = 0.24
	var windscreen := _box(vehicle, Vector3(body_size.x * 0.76, 0.42, 0.07), Vector3(0.0, 1.30, -wheel_z * 0.48), Color(0.055, 0.12, 0.16))
	windscreen.material_override = glass
	var rear_window := _box(vehicle, Vector3(body_size.x * 0.72, 0.38, 0.07), Vector3(0.0, 1.28, wheel_z * 0.42), Color(0.055, 0.12, 0.16))
	rear_window.material_override = glass
	var tire_material := _material(Color(0.035, 0.04, 0.045))
	var hub_material := _material(Color(0.58, 0.60, 0.59))
	for side in [-1.0, 1.0]:
		for axle in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = wheel_radius
			wheel_mesh.bottom_radius = wheel_radius
			wheel_mesh.height = 0.28
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(side * wheel_x, -0.02, axle * wheel_z)
			wheel.material_override = tire_material
			vehicle.add_child(wheel)
			var hub := MeshInstance3D.new()
			var hub_mesh := CylinderMesh.new()
			hub_mesh.top_radius = wheel_radius * 0.43
			hub_mesh.bottom_radius = wheel_radius * 0.43
			hub_mesh.height = 0.30
			hub.mesh = hub_mesh
			hub.rotation.z = PI * 0.5
			hub.position = Vector3(side * (wheel_x + 0.01), -0.02, axle * wheel_z)
			hub.material_override = hub_material
			vehicle.add_child(hub)
	for side in [-1.0, 1.0]:
		_box(vehicle, Vector3(0.4, 0.18, 0.08), Vector3(side * body_size.x * 0.32, 0.56, -wheel_z - 0.02), Color(0.96, 0.84, 0.56))
		_box(vehicle, Vector3(0.4, 0.18, 0.08), Vector3(side * body_size.x * 0.32, 0.54, wheel_z + 0.02), Color(0.72, 0.035, 0.025))
	add_child(vehicle)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.call("show_message", "%s is ready. Walk up and press E to drive." % vehicle_id.replace("_", " ").capitalize())
	return true

func _spawn_pedestrians() -> void:
	var routes: Array[Array] = [
		[Vector3(18, 0, -18), Vector3(18, 0, -30), Vector3(18, 0, -18)],
		[Vector3(-18, 0, 18), Vector3(-18, 0, 30), Vector3(-18, 0, 18)],
		[Vector3(32, 0, 18), Vector3(44, 0, 18), Vector3(32, 0, 18)],
		[Vector3(-42, 0, -18), Vector3(-54, 0, -18), Vector3(-42, 0, -18)],
		[Vector3(54, 0, 45), Vector3(54, 0, 57), Vector3(54, 0, 45)]
	]
	var shirt_colors: Array[Color] = [Color(0.18,0.32,0.58), Color(0.55,0.24,0.13), Color(0.2,0.42,0.28), Color(0.55,0.48,0.2), Color(0.38,0.25,0.48)]
	# Market shoppers move between the stalls and the lane instead of standing still.
	var market_routes: Array[Array] = [
		[Vector3(13, 0, 28), Vector3(13, 0, 10), Vector3(18, 0, 10), Vector3(13, 0, 28)],
		[Vector3(38, 0, 28), Vector3(38, 0, 10), Vector3(43, 0, 10), Vector3(38, 0, 28)],
		[Vector3(56, 0, 28), Vector3(56, 0, 10), Vector3(51, 0, 10), Vector3(56, 0, 28)]
	]
	var market_colors: Array[Color] = [Color(0.68, 0.32, 0.12), Color(0.16, 0.36, 0.58), Color(0.48, 0.22, 0.42)]
	# Local customers pass the new storefronts, pause at the counters, then continue.
	var shop_routes: Array[Array] = [
		[Vector3(-56, 0, 18), Vector3(-51, 0, 9), Vector3(-45, 0, 9), Vector3(-40, 0, 18), Vector3(-56, 0, 18)],
		[Vector3(40, 0, 18), Vector3(45, 0, 9), Vector3(51, 0, 9), Vector3(56, 0, 18), Vector3(40, 0, 18)]
	]
	var shop_colors: Array[Color] = [Color(0.24, 0.42, 0.34), Color(0.58, 0.28, 0.16)]
	for i in range(shop_routes.size()):
		var customer := Node3D.new()
		customer.name = "RoadsideShopCustomer_%02d" % (i + 1)
		customer.set_script(PEDESTRIAN_SCRIPT)
		customer.set("route", shop_routes[i])
		customer.set("walk_speed", 0.78 + float(i) * 0.12)
		customer.set("routine_profile", "market")
		customer.set("shirt_color", shop_colors[i])
		customer.set("market_browse_waypoint_indices", [1, 2])
		customer.set("market_browse_look_target", Vector3(-48.0 if i == 0 else 48.0, 1.0, 10.0))
		customer.set("market_browse_duration", 3.2 + float(i) * 0.6)
		add_child(customer)
	for i in range(market_routes.size()):
		var shopper := Node3D.new()
		shopper.name = "MarketShopper_%02d" % (i + 1)
		shopper.set_script(PEDESTRIAN_SCRIPT)
		shopper.set("route", market_routes[i])
		shopper.set("walk_speed", 0.72 + float(i) * 0.1)
		shopper.set("routine_profile", "market")
		shopper.set("shirt_color", market_colors[i])
		shopper.set("market_browse_waypoint_indices", [1, 2])
		shopper.set("market_browse_look_target", Vector3(20.0 + float(i) * 18.0, 1.0, 14.0))
		shopper.set("market_browse_duration", 3.8 + float(i) * 0.4)
		add_child(shopper)

	for i in range(routes.size()):
		var pedestrian := Node3D.new()
		pedestrian.name = "MarinaPedestrian_%02d" % (i + 1)
		pedestrian.set_script(PEDESTRIAN_SCRIPT)
		pedestrian.set("route", routes[i])
		pedestrian.set("walk_speed", 0.9 + float(i) * 0.12)
		pedestrian.set("shirt_color", shirt_colors[i])
		add_child(pedestrian)

	# Extra sidewalk walkers create a more lived-in district without crowding the road.
	var sidewalk_routes: Array[Array] = [
		[Vector3(-66, 0, 24), Vector3(-48, 0, 24), Vector3(-30, 0, 24), Vector3(-66, 0, 24)],
		[Vector3(28, 0, -24), Vector3(46, 0, -24), Vector3(64, 0, -24), Vector3(28, 0, -24)],
		[Vector3(-62, 0, 48), Vector3(-44, 0, 48), Vector3(-26, 0, 48), Vector3(-62, 0, 48)],
		[Vector3(26, 0, 48), Vector3(44, 0, 48), Vector3(62, 0, 48), Vector3(26, 0, 48)]
	]
	var sidewalk_colors: Array[Color] = [
		Color(0.22, 0.40, 0.62), Color(0.68, 0.34, 0.16),
		Color(0.26, 0.48, 0.34), Color(0.58, 0.48, 0.22)
	]
	for i in range(sidewalk_routes.size()):
		var sidewalk_walker := Node3D.new()
		sidewalk_walker.name = "MarinaSidewalkWalker_%02d" % (i + 1)
		sidewalk_walker.set_script(PEDESTRIAN_SCRIPT)
		sidewalk_walker.set("route", sidewalk_routes[i])
		sidewalk_walker.set("walk_speed", 0.82 + float(i % 2) * 0.14)
		sidewalk_walker.set("shirt_color", sidewalk_colors[i])
		add_child(sidewalk_walker)

	# Pedestrians use the painted junction crosswalk and pause for nearby traffic.
	var crossing_routes: Array[Array] = [
		[Vector3(10.8, 0, -4.2), Vector3(10.8, 0, 4.2)],
		[Vector3(10.8, 0, 4.2), Vector3(10.8, 0, -4.2)]
	]
	var crossing_colors: Array[Color] = [Color(0.22, 0.38, 0.62), Color(0.62, 0.34, 0.16)]
	for i in range(crossing_routes.size()):
		var crossing_pedestrian := Node3D.new()
		crossing_pedestrian.name = "JunctionCrossingPedestrian_%02d" % (i + 1)
		crossing_pedestrian.set_script(PEDESTRIAN_SCRIPT)
		crossing_pedestrian.set("route", crossing_routes[i])
		crossing_pedestrian.set("walk_speed", 0.82 + float(i) * 0.08)
		crossing_pedestrian.set("shirt_color", crossing_colors[i])
		crossing_pedestrian.set("traffic_crossing_target_indices", [0, 1])
		crossing_pedestrian.set("crossing_clearance_radius", 8.5)
		add_child(crossing_pedestrian)

	# A matching pair uses the western zebra crossing so both sides of the
	# Marina junction have visible pedestrian activity.
	var west_crossing_routes: Array[Array] = [
		[Vector3(-10.8, 0, 4.2), Vector3(-10.8, 0, -4.2)],
		[Vector3(-10.8, 0, -4.2), Vector3(-10.8, 0, 4.2)]
	]
	var west_crossing_colors: Array[Color] = [Color(0.28, 0.46, 0.32), Color(0.64, 0.48, 0.18)]
	for i in range(west_crossing_routes.size()):
		var crossing_pedestrian := Node3D.new()
		crossing_pedestrian.name = "WestJunctionCrossingPedestrian_%02d" % (i + 1)
		crossing_pedestrian.set_script(PEDESTRIAN_SCRIPT)
		crossing_pedestrian.set("route", west_crossing_routes[i])
		crossing_pedestrian.set("walk_speed", 0.78 + float(i) * 0.08)
		crossing_pedestrian.set("shirt_color", west_crossing_colors[i])
		crossing_pedestrian.set("traffic_crossing_target_indices", [0, 1])
		crossing_pedestrian.set("crossing_clearance_radius", 8.5)
		add_child(crossing_pedestrian)


	# Marina City Centre visitors circulate around the entrance plaza and storefront frontage.
	var mall_routes: Array[Array] = [
		[Vector3(88, 0, -69), Vector3(96, 0, -70), Vector3(105, 0, -70), Vector3(113, 0, -68), Vector3(88, 0, -69)],
		[Vector3(115, 0, -48), Vector3(108, 0, -46), Vector3(99, 0, -46), Vector3(91, 0, -48), Vector3(115, 0, -48)],
		[Vector3(84, 0, -58), Vector3(90, 0, -52), Vector3(98, 0, -50), Vector3(84, 0, -58)]
	]
	var mall_colors: Array[Color] = [Color(0.18, 0.42, 0.58), Color(0.62, 0.28, 0.18), Color(0.32, 0.48, 0.28)]
	for i in range(mall_routes.size()):
		var mall_visitor := Node3D.new()
		mall_visitor.name = "MarinaMallVisitor_%02d" % (i + 1)
		mall_visitor.set_script(PEDESTRIAN_SCRIPT)
		mall_visitor.set("route", mall_routes[i])
		mall_visitor.set("walk_speed", 0.68 + float(i) * 0.09)
		mall_visitor.set("routine_profile", "evening")
		mall_visitor.set("shirt_color", mall_colors[i])
		add_child(mall_visitor)

	# Small groups of festival-goers add life to the Pooram square and Old Town Vishu area.
	var festival_routes: Array[Array] = [
		[Vector3(34, 0, -22), Vector3(39, 0, -24), Vector3(46, 0, -22), Vector3(49, 0, -16), Vector3(34, 0, -22)],
		[Vector3(48, 0, -12), Vector3(43, 0, -10), Vector3(36, 0, -12), Vector3(48, 0, -12)],
		[Vector3(119, 0, 101), Vector3(124, 0, 99), Vector3(130, 0, 102), Vector3(126, 0, 110), Vector3(119, 0, 101)],
		[Vector3(132, 0, 110), Vector3(128, 0, 113), Vector3(121, 0, 110), Vector3(132, 0, 110)]
	]
	var festival_colors: Array[Color] = [Color(0.68, 0.42, 0.12), Color(0.22, 0.48, 0.36), Color(0.58, 0.22, 0.28), Color(0.22, 0.36, 0.62)]
	for i in range(festival_routes.size()):
		var festival_visitor := Node3D.new()
		festival_visitor.name = "KeralaFestivalVisitor_%02d" % (i + 1)
		festival_visitor.set_script(PEDESTRIAN_SCRIPT)
		festival_visitor.set("route", festival_routes[i])
		festival_visitor.set("walk_speed", 0.62 + float(i % 2) * 0.12)
		festival_visitor.set("routine_profile", "evening")
		festival_visitor.set("shirt_color", festival_colors[i])
		add_child(festival_visitor)

	# Casual players and visitors bring the new Marina sports court to life.
	var sports_routes: Array[Array] = [
		[Vector3(-97, 0, 31), Vector3(-94, 0, 28), Vector3(-88, 0, 29), Vector3(-84, 0, 33), Vector3(-90, 0, 39), Vector3(-97, 0, 31)],
		[Vector3(-83, 0, 38), Vector3(-87, 0, 42), Vector3(-94, 0, 41), Vector3(-98, 0, 36), Vector3(-91, 0, 32), Vector3(-83, 0, 38)]
	]
	var sports_colors: Array[Color] = [Color(0.18, 0.42, 0.58), Color(0.72, 0.32, 0.16)]
	for i in range(sports_routes.size()):
		var sports_visitor := Node3D.new()
		sports_visitor.name = "MarinaSportsVisitor_%02d" % (i + 1)
		sports_visitor.set_script(PEDESTRIAN_SCRIPT)
		sports_visitor.set("route", sports_routes[i])
		sports_visitor.set("walk_speed", 0.72 + float(i) * 0.1)
		sports_visitor.set("shirt_color", sports_colors[i])
		add_child(sports_visitor)

func _spawn_residential_pedestrians() -> void:
	# Residents use the new housing sidewalks and keep clear of vehicle lanes and doorways.
	var routes: Array[Array] = [
		[Vector3(315.0, 0.0, 183.5), Vector3(334.0, 0.0, 183.5), Vector3(354.0, 0.0, 183.5), Vector3(374.0, 0.0, 183.5), Vector3(394.0, 0.0, 183.5), Vector3(315.0, 0.0, 183.5)],
		[Vector3(394.0, 0.0, 196.5), Vector3(374.0, 0.0, 196.5), Vector3(354.0, 0.0, 196.5), Vector3(334.0, 0.0, 196.5), Vector3(315.0, 0.0, 196.5), Vector3(394.0, 0.0, 196.5)],
		[Vector3(318.0, 0.0, 172.5), Vector3(318.0, 0.0, 182.5), Vector3(318.0, 0.0, 188.0), Vector3(318.0, 0.0, 172.5)],
		[Vector3(376.0, 0.0, 207.0), Vector3(376.0, 0.0, 197.0), Vector3(376.0, 0.0, 192.0), Vector3(376.0, 0.0, 207.0)],
		[Vector3(340.0, 0.0, 181.5), Vector3(348.0, 0.0, 185.0), Vector3(356.0, 0.0, 185.0), Vector3(364.0, 0.0, 181.5), Vector3(340.0, 0.0, 181.5)],
		[Vector3(364.0, 0.0, 198.5), Vector3(356.0, 0.0, 194.5), Vector3(348.0, 0.0, 194.5), Vector3(340.0, 0.0, 198.5), Vector3(364.0, 0.0, 198.5)]
	]
	var clothing_colors: Array[Color] = [
		Color(0.18, 0.38, 0.58), Color(0.62, 0.28, 0.16), Color(0.24, 0.43, 0.30),
		Color(0.62, 0.50, 0.20), Color(0.38, 0.28, 0.49), Color(0.18, 0.42, 0.43)
	]
	for index in range(routes.size()):
		var resident := Node3D.new()
		resident.name = "ResidentialPedestrian_%02d" % (index + 1)
		resident.set_script(PEDESTRIAN_SCRIPT)
		resident.set("route", routes[index])
		resident.set("walk_speed", 0.72 + float(index % 3) * 0.09)
		resident.set("routine_profile", "residential")
		resident.set("shirt_color", clothing_colors[index])
		resident.add_to_group("residential_pedestrians")
		add_child(resident)
	var neighbour_one := Node3D.new()
	neighbour_one.name = "ResidentialNeighbourAnjali"
	neighbour_one.set_script(NPC_SCRIPT)
	neighbour_one.set("character_name", "Anjali Menon")
	neighbour_one.set("opening_line", "We moved to this lane last summer. The evening sea breeze makes this neighbourhood feel like home.")
	neighbour_one.position = Vector3(330.0, 0.0, 187.0)
	add_child(neighbour_one)
	var neighbour_two := Node3D.new()
	neighbour_two.name = "ResidentialNeighbourAbdul"
	neighbour_two.set_script(NPC_SCRIPT)
	neighbour_two.set("character_name", "Abdul Rahman")
	neighbour_two.set("opening_line", "The new bus stop has made the market much easier to reach. I usually walk here after work.")
	neighbour_two.position = Vector3(386.0, 0.0, 193.0)
	add_child(neighbour_two)

func _spawn_player() -> void:
	var player := CharacterBody3D.new()
	player.name = "Arjun"
	player.set_script(PLAYER_SCRIPT)
	player.position = Vector3(-4, 0.95, 3)
	var save_config := ConfigFile.new()
	if save_config.load("user://city_life_india_save.cfg") == OK:
		var saved_position: Array = save_config.get_value("player", "position", [])
		if saved_position.size() == 3:
			player.position = Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
		player.rotation.y = float(save_config.get_value("player", "rotation_y", 0.0))
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		var selected_home := str(progression.call("get_current_home"))
		if not selected_home.is_empty() and progression.call("owns_property", selected_home):
			var home_spawn: Vector3 = progression.call("get_home_spawn", selected_home)
			if home_spawn != Vector3.ZERO:
				player.position = home_spawn
	add_child(player)
func _build_hud() -> void:
	var hud := CanvasLayer.new()
	hud.name = "GameHUD"
	hud.set_script(load("res://scripts/hud_controller.gd"))
	hud.add_to_group("game_hud")
	add_child(hud)
	var panel := PanelContainer.new()
	panel.name = "Panel"
	panel.position = Vector2(24, 24)
	panel.custom_minimum_size = Vector2(460, 140)
	var stack := VBoxContainer.new()
	stack.name = "VBoxContainer"
	stack.add_theme_constant_override("separation", 8)
	panel.add_child(stack)
	var title := Label.new()
	title.text = "CITY LIFE INDIA  /  MARINA QUARTER"
	title.add_theme_font_size_override("font_size", 17)
	stack.add_child(title)
	var objective := Label.new()
	objective.name = "Objective"
	objective.text = "STORY 01 · RETURN TO THE COAST\nFind Maya near the harbour office.\nWASD move · Mouse look · Shift sprint · Space jump · E interact / enter vehicle"
	objective.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	stack.add_child(objective)
	hud.add_child(panel)
	var dialogue_panel := PanelContainer.new()
	dialogue_panel.name = "DialoguePanel"
	dialogue_panel.anchor_left = 0.18
	dialogue_panel.anchor_right = 0.82
	dialogue_panel.anchor_top = 0.76
	dialogue_panel.anchor_bottom = 0.96
	dialogue_panel.visible = false
	var dialogue := Label.new()
	dialogue.name = "Dialogue"
	dialogue.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	dialogue_panel.add_child(dialogue)
	hud.add_child(dialogue_panel)
	var message := Label.new()
	message.name = "Message"
	message.position = Vector2(24, 174)
	message.visible = false
	hud.add_child(message)
	var speedometer := Label.new()
	speedometer.name = "Speedometer"
	speedometer.anchor_left = 0.78
	speedometer.anchor_right = 0.98
	speedometer.anchor_top = 0.9
	speedometer.anchor_bottom = 0.97
	speedometer.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	speedometer.add_theme_font_size_override("font_size", 22)
	speedometer.visible = false
	hud.add_child(speedometer)
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager:
		manager.register_hud(hud)

func _spawn_traffic() -> void:
	var traffic_routes: Array[Array] = [
		[Vector3(-82, 0.12, -4.8), Vector3(82, 0.12, -4.8)],
		[Vector3(82, 0.12, 4.8), Vector3(-82, 0.12, 4.8)],
		[Vector3(-82, 0.12, -1.8), Vector3(82, 0.12, -1.8)],
		[Vector3(82, 0.12, 1.8), Vector3(-82, 0.12, 1.8)]
	]
	var paint_colors: Array[Color] = [
		Color(0.72, 0.18, 0.12),
		Color(0.12, 0.34, 0.58),
		Color(0.72, 0.68, 0.52),
		Color(0.16, 0.18, 0.2)
	]
	for i in range(traffic_routes.size()):
		var traffic_car := Node3D.new()
		traffic_car.name = "MarinaTraffic_%02d" % (i + 1)
		traffic_car.set_script(TRAFFIC_SCRIPT)
		traffic_car.set("route", traffic_routes[i])
		traffic_car.set("cruise_speed", 5.8 + float(i % 2) * 1.2)
		traffic_car.set("paint_color", paint_colors[i])
		traffic_car.set("route_start_progress", [0.0, 0.0, 0.48, 0.48][i])
		add_child(traffic_car)
	# Auto-rickshaws share the avenue as slower local traffic, offset toward the road edges.
	var rickshaw_routes: Array[Array] = [
		[Vector3(-82, 0.12, -6.25), Vector3(82, 0.12, -6.25)],
		[Vector3(82, 0.12, 6.25), Vector3(-82, 0.12, 6.25)]
	]
	var rickshaw_colors: Array[Color] = [Color(0.12, 0.42, 0.22), Color(0.16, 0.36, 0.28)]
	for i in range(rickshaw_routes.size()):
		var rickshaw := Node3D.new()
		rickshaw.name = "MarinaAutoRickshaw_%02d" % (i + 1)
		rickshaw.set_script(AUTO_RICKSHAW_SCRIPT)
		rickshaw.set("route", rickshaw_routes[i])
		rickshaw.set("cruise_speed", 4.2 + float(i) * 0.45)
		rickshaw.set("body_color", rickshaw_colors[i])
		rickshaw.set("route_start_progress", [0.28, 0.72][i])
		add_child(rickshaw)
	# Motorcycles use the outer edges of the avenue, with helmeted riders and distinct paint.
	var motorcycle_routes: Array[Array] = [
		[Vector3(-82, 0.12, -7.05), Vector3(82, 0.12, -7.05)],
		[Vector3(82, 0.12, 7.05), Vector3(-82, 0.12, 7.05)]
	]
	var motorcycle_colors: Array[Color] = [Color(0.72, 0.12, 0.08), Color(0.08, 0.28, 0.58)]
	for i in range(motorcycle_routes.size()):
		var motorcycle := Node3D.new()
		motorcycle.name = "MarinaMotorcycle_%02d" % (i + 1)
		motorcycle.set_script(MOTORCYCLE_SCRIPT)
		motorcycle.set("route", motorcycle_routes[i])
		motorcycle.set("cruise_speed", 7.2 + float(i) * 0.8)
		motorcycle.set("bike_color", motorcycle_colors[i])
		motorcycle.set("route_start_progress", [0.62, 0.18][i])
		add_child(motorcycle)
	# A slower city bus runs a dedicated avenue route with a visible destination board.
	var city_bus := Node3D.new()
	city_bus.name = "MarinaCityBus"
	city_bus.set_script(CITY_BUS_SCRIPT)
	city_bus.set("route", [Vector3(-82, 0.12, -4.35), Vector3(36, 0.12, -4.35), Vector3(82, 0.12, -4.35), Vector3(36, 0.12, -4.35)])
	city_bus.set("cruise_speed", 5.2)
	city_bus.set("paint_color", Color(0.72, 0.12, 0.07))
	city_bus.set("destination", "MARINA - CENTRAL")
	city_bus.set("route_start_progress", 0.44)
	add_child(city_bus)
	_spawn_east_bus_stop()
	_spawn_old_town_bus_stop()

func _spawn_east_bus_stop() -> void:
	# A second public stop at the eastern end of the same Route 01 loop.
	var shelter := Node3D.new()
	shelter.name = "EastHarbourBusShelter"
	shelter.position = Vector3(82.0, 0.0, 10.2)
	add_child(shelter)
	var frame_color := Color(0.12, 0.22, 0.24)
	var roof_color := Color(0.18, 0.27, 0.28)
	var glass_color := Color(0.22, 0.38, 0.4)
	for post_x in [-2.0, 2.0]:
		_box(shelter, Vector3(0.14, 2.25, 0.14), Vector3(post_x, 1.12, 0.0), frame_color)
		_box(shelter, Vector3(0.07, 1.65, 2.2), Vector3(post_x, 1.0, 0.0), glass_color)
	_box(shelter, Vector3(4.6, 0.18, 2.8), Vector3(0.0, 2.28, 0.0), roof_color)
	_box(shelter, Vector3(2.8, 0.4, 0.58), Vector3(0.0, 0.48, 0.68), Color(0.36, 0.25, 0.16))
	var board := Label3D.new()
	board.name = "EastHarbourBusArrivalBoard"
	board.text = "ROUTE 01  ·  EAST HARBOUR\nROUTE ACTIVE · BUS ON CIRCUIT"
	board.position = Vector3(0.0, 1.72, -1.34)
	board.rotation.y = -PI * 0.5
	board.font_size = 17
	board.outline_size = 5
	board.modulate = Color(0.76, 0.94, 0.82)
	shelter.add_child(board)
	var stop_interaction := Node3D.new()
	stop_interaction.name = "EastHarbourBusStopInteraction"
	stop_interaction.set_script(BUS_STOP_SCRIPT)
	stop_interaction.set("route_name", "ROUTE 01")
	stop_interaction.set("destination", "EAST HARBOUR")
	stop_interaction.set("service_note", "Route 01 · Marina Quarter to East Harbour.")
	stop_interaction.set("arrival_board_name", "EastHarbourBusArrivalBoard")
	stop_interaction.position = Vector3(82.0, 0.0, 10.2)
	add_child(stop_interaction)
	# A small pair of commuters waits at East Harbour as Route 01 approaches.
	var east_waiting_routes: Array[Array] = [
		[Vector3(78.1, 0, 11.1), Vector3(78.35, 0, 11.1), Vector3(78.1, 0, 11.1)],
		[Vector3(86.0, 0, 11.15), Vector3(86.25, 0, 11.15), Vector3(86.0, 0, 11.15)]
	]
	var east_waiting_colors: Array[Color] = [Color(0.16, 0.34, 0.52), Color(0.58, 0.28, 0.14)]
	for i in range(east_waiting_routes.size()):
		var commuter := Node3D.new()
		commuter.name = "EastHarbourBusStopCommuter_%02d" % (i + 1)
		commuter.set_script(PEDESTRIAN_SCRIPT)
		commuter.set("route", east_waiting_routes[i])
		commuter.set("walk_speed", 0.95)
		commuter.set("shirt_color", east_waiting_colors[i])
		commuter.set("bus_stop_commuter", true)
		commuter.set("routine_profile", "commuter")
		commuter.set("bus_node_name", "MarinaCityBus")
		commuter.set("bus_stop_position", Vector3(82.0, 0.0, 10.2))
		commuter.set("queue_slot_position", Vector3(78.1 if i == 0 else 86.0, 0.0, 11.1 if i == 0 else 11.15))
		commuter.set("curb_wait_position", Vector3(78.1 if i == 0 else 86.0, 0.0, 7.8))
		add_child(commuter)

func _build_pause_menu() -> void:
	var pause_menu := CanvasLayer.new()
	pause_menu.name = "PauseMenu"
	pause_menu.set_script(load("res://scripts/pause_menu.gd"))
	add_child(pause_menu)

func _spawn_second_story() -> void:
	var ravi := Node3D.new()
	ravi.name = "Ravi"
	ravi.set_script(NPC_SCRIPT)
	ravi.set("character_name", "Ravi")
	ravi.set("opening_line", "The fish market has a long memory. What are you looking for?")
	ravi.position = Vector3(28, 0, 22)
	add_child(ravi)
	var manifest := Node3D.new()
	manifest.name = "WarehouseManifest"
	manifest.set_script(load("res://scripts/manifest_clue.gd"))
	manifest.position = Vector3(58, 0, 48)
	add_child(manifest)
	var clerk := Node3D.new()
	clerk.name = "HarbourRecordsClerk"
	clerk.set_script(NPC_SCRIPT)
	clerk.set("character_name", "Harbour Clerk")
	clerk.set("opening_line", "The harbour archives are restricted. If you are tracing an old cargo company, speak to Ravi first.")
	clerk.position = Vector3(-42, 0, -72)
	add_child(clerk)
	var ledger := Node3D.new()
	ledger.name = "OldCompanyLedger"
	ledger.set_script(LEDGER_CLUE_SCRIPT)
	ledger.position = Vector3(-48, 0, -82)
	add_child(ledger)

func _spawn_fourth_story() -> void:
	var inspector := Node3D.new()
	inspector.name = "PortInspector"
	inspector.set_script(NPC_SCRIPT)
	inspector.set("character_name", "Port Inspector")
	inspector.set("opening_line", "I oversee container-yard compliance. What do you need to know about the old port code?")
	inspector.position = Vector3(62, 0, -68)
	add_child(inspector)
	var office := Node3D.new()
	office.name = "ContainerYardOffice"
	office.position = Vector3(76, 0, -82)
	add_child(office)
	_box(office, Vector3(9, 3.8, 7), Vector3(0, 1.9, 0), Color(0.48, 0.42, 0.31))
	_box(office, Vector3(9.4, 0.25, 7.4), Vector3(0, 3.95, 0), Color(0.16, 0.22, 0.25))
	var order := Node3D.new()
	order.name = "PrivateTransferOrder"
	order.set_script(TRANSFER_ORDER_SCRIPT)
	order.position = Vector3(82, 0, -76)
	add_child(order)


func _build_city_detail() -> void:
	# Street geometry: sidewalks, kerbs, lane dashes and pedestrian crossings.
	var sidewalk := Color(0.48, 0.46, 0.40)
	for side in [-1.0, 1.0]:
		_box(self, Vector3(180, 0.18, 2.4), Vector3(0, 0.08, side * 9.6), sidewalk)
		_box(self, Vector3(2.4, 0.18, 180), Vector3(side * 9.6, 0.08, 0), sidewalk)
		_box(self, Vector3(180, 0.12, 0.18), Vector3(0, 0.18, side * 8.35), Color(0.78, 0.72, 0.57))
		_box(self, Vector3(0.18, 0.12, 180), Vector3(side * 8.35, 0.18, 0), Color(0.78, 0.72, 0.57))
	for x in range(-84, 85, 12):
		_box(self, Vector3(5.2, 0.035, 0.16), Vector3(float(x), 0.09, 0), Color(0.88, 0.82, 0.65))
	for z in range(-84, 85, 12):
		_box(self, Vector3(0.16, 0.035, 5.2), Vector3(0, 0.10, float(z)), Color(0.88, 0.82, 0.65))
	# Crosswalks at the central junction.
	for i in range(7):
		var offset := -5.4 + float(i) * 1.8
		_box(self, Vector3(1.0, 0.04, 5.8), Vector3(offset, 0.12, -10.8), Color(0.9, 0.88, 0.78))
		_box(self, Vector3(5.8, 0.04, 1.0), Vector3(10.8, 0.12, offset), Color(0.9, 0.88, 0.78))
	# Repeating windows and shopfront details give the blockout buildings scale.
	var glass_colors: Array[Color] = [Color(0.16, 0.34, 0.42), Color(0.22, 0.39, 0.46), Color(0.3, 0.43, 0.46)]
	for x in range(-72, 73, 24):
		for z in [-34, 34, 58]:
			var height := 9.0 + float(int(abs(x / 24.0)) % 3) * 3.0
			var glass: Color = glass_colors[posmod(x + z, glass_colors.size())]
			var levels := int(height / 2.4)
			for level in range(levels):
				var y := 1.6 + float(level) * 2.4
				for col in range(3):
					var wx := float(x) - 4.5 + float(col) * 4.5
					var front_window := _box(self, Vector3(1.65, 1.05, 0.08), Vector3(wx, y, float(z) - 8.04), glass)
					var front_window_material := front_window.material_override as StandardMaterial3D
					front_window_material.emission_enabled = true
					front_window_material.emission = Color(1.0, 0.66, 0.34)
					front_window_material.emission_energy_multiplier = 0.0
					world_window_materials.append(front_window_material)
					var rear_window := _box(self, Vector3(1.65, 1.05, 0.08), Vector3(wx, y, float(z) + 8.04), glass)
					var rear_window_material := rear_window.material_override as StandardMaterial3D
					rear_window_material.emission_enabled = true
					rear_window_material.emission = Color(1.0, 0.66, 0.34)
					rear_window_material.emission_energy_multiplier = 0.0
					world_window_materials.append(rear_window_material)
					# Small apartment balconies give the Marina blocks a lived-in Indian-city profile.
					if level % 2 == 0:
						var balcony := _box(self, Vector3(2.05, 0.12, 0.82), Vector3(wx, y - 0.72, float(z) - 8.42), Color(0.58, 0.58, 0.52))
						balcony.material_override = _material(Color(0.56, 0.56, 0.5))
						for rail_x in [-0.92, 0.92]:
							_box(self, Vector3(0.07, 0.72, 0.07), Vector3(wx + rail_x, y - 0.35, float(z) - 8.78), Color(0.18, 0.22, 0.22))
						_box(self, Vector3(1.9, 0.07, 0.07), Vector3(wx, y + 0.01, float(z) - 8.78), Color(0.2, 0.24, 0.24))
	# Ground-floor shop signs and compact AC condenser units add lived-in street detail.
	for x in range(-72, 73, 24):
		for z in [-34, 34, 58]:
			var shop_sign := Label3D.new()
			shop_sign.text = ["TEA & TIFFIN", "MOBILE REPAIR", "GENERAL STORE"][posmod(x + z, 3)]
			shop_sign.position = Vector3(float(x), 0.92, float(z) - 8.12)
			shop_sign.font_size = 24
			shop_sign.outline_size = 7
			shop_sign.modulate = Color(1.0, 0.82, 0.48)
			add_child(shop_sign)
			# Small striped awnings make the repeated ground-floor units read as active local shops.
			var awning_y := 2.15
			var awning_z := float(z) - 8.82
			_box(self, Vector3(6.2, 0.14, 1.45), Vector3(float(x), awning_y, awning_z), Color(0.72, 0.19, 0.12))
			for stripe in range(4):
				var stripe_x := float(x) - 2.325 + float(stripe) * 1.55
				_box(self, Vector3(0.76, 0.155, 1.48), Vector3(stripe_x, awning_y + 0.012, awning_z), Color(0.91, 0.82, 0.62))
			for support_x in [-2.85, 2.85]:
				_box(self, Vector3(0.09, 1.05, 0.09), Vector3(float(x) + support_x, 1.58, awning_z - 0.48), Color(0.24, 0.25, 0.23))
			for ac_x in [-4.4, 4.4]:
				var ac_unit := _box(self, Vector3(0.92, 0.62, 0.42), Vector3(float(x) + ac_x, 1.15, float(z) - 8.5), Color(0.72, 0.74, 0.7))
				ac_unit.material_override = _material(Color(0.72, 0.74, 0.7))
				for vent in range(3):
					_box(self, Vector3(0.035, 0.42, 0.035), Vector3(float(x) + ac_x - 0.22 + float(vent) * 0.22, 1.15, float(z) - 8.73), Color(0.28, 0.32, 0.32))
	# Rooftop water tanks and service pipes are common details on coastal Indian apartment blocks.
	for x in range(-72, 73, 24):
		for z in [-34, 34, 58]:
			var height := 9.0 + float(int(abs(x / 24.0)) % 3) * 3.0
			var tank := MeshInstance3D.new()
			var tank_mesh := CylinderMesh.new()
			tank_mesh.top_radius = 0.82
			tank_mesh.bottom_radius = 0.82
			tank_mesh.height = 1.55
			tank.mesh = tank_mesh
			tank.position = Vector3(float(x) + 4.0, height + 0.9, float(z) + 3.8)
			tank.material_override = _material(Color(0.18, 0.27, 0.31))
			add_child(tank)
			var tank_lid := MeshInstance3D.new()
			var lid_mesh := CylinderMesh.new()
			lid_mesh.top_radius = 0.86
			lid_mesh.bottom_radius = 0.86
			lid_mesh.height = 0.12
			tank_lid.mesh = lid_mesh
			tank_lid.position = Vector3(float(x) + 4.0, height + 1.72, float(z) + 3.8)
			tank_lid.material_override = _material(Color(0.24, 0.34, 0.37))
			add_child(tank_lid)
			var service_pipe := MeshInstance3D.new()
			var pipe_mesh := CylinderMesh.new()
			pipe_mesh.top_radius = 0.055
			pipe_mesh.bottom_radius = 0.055
			pipe_mesh.height = height
			service_pipe.mesh = pipe_mesh
			service_pipe.position = Vector3(float(x) + 5.2, height * 0.5, float(z) + 3.8)
			service_pipe.material_override = _material(Color(0.32, 0.36, 0.35))
			add_child(service_pipe)
	# Street lamps on both sides of the main avenue.
	for x in range(-72, 73, 24):
		for side in [-1.0, 1.0]:
			var pole := MeshInstance3D.new()
			var pole_mesh := CylinderMesh.new()
			pole_mesh.top_radius = 0.07
			pole_mesh.bottom_radius = 0.11
			pole_mesh.height = 5.8
			pole.mesh = pole_mesh
			pole.position = Vector3(float(x), 2.9, side * 11.0)
			pole.material_override = _material(Color(0.16, 0.18, 0.18))
			add_child(pole)
			var arm := _box(self, Vector3(1.25, 0.12, 0.12), Vector3(float(x) + 0.48, 5.55, side * 11.0), Color(0.16, 0.18, 0.18))
			var lamp := OmniLight3D.new()
			lamp.position = Vector3(float(x) + 1.0, 5.35, side * 11.0)
			lamp.light_color = Color(1.0, 0.78, 0.53)
			lamp.light_energy = 0.42
			lamp.omni_range = 10.0
			add_child(lamp)
			world_street_lights.append(lamp)
	# Simple Indian coastal-city street signage.
	var sign := Label3D.new()
	sign.text = "MARINA QUARTER  •  HARBOUR ROAD"
	sign.position = Vector3(0, 4.4, -10.0)
	sign.rotation_degrees.y = 180.0
	sign.font_size = 38
	sign.outline_size = 10
	sign.modulate = Color(0.98, 0.9, 0.68)
	add_child(sign)
	# Utility poles and overhead cables add a familiar Indian streetscape silhouette.
	for side in [-1.0, 1.0]:
		var pole_points: Array[Vector3] = []
		for pole_x in range(-72, 73, 24):
			var px := float(pole_x)
			var pz: float = side * 13.2
			var utility_pole := MeshInstance3D.new()
			var utility_mesh := CylinderMesh.new()
			utility_mesh.top_radius = 0.12
			utility_mesh.bottom_radius = 0.19
			utility_mesh.height = 8.4
			utility_pole.mesh = utility_mesh
			utility_pole.position = Vector3(px, 4.2, pz)
			utility_pole.material_override = _material(Color(0.42, 0.38, 0.29))
			add_child(utility_pole)
			_box(self, Vector3(1.45, 0.13, 0.14), Vector3(px, 7.55, pz), Color(0.28, 0.29, 0.27))
			pole_points.append(Vector3(px, 7.85, pz))
		for segment in range(pole_points.size() - 1):
			for wire_offset in [-0.48, 0.0, 0.48]:
				var wire_start: Vector3 = pole_points[segment] + Vector3(0, 0, wire_offset)
				var wire_end: Vector3 = pole_points[segment + 1] + Vector3(0, 0, wire_offset)
				var wire_vector := wire_end - wire_start
				var wire := MeshInstance3D.new()
				var wire_mesh := CylinderMesh.new()
				wire_mesh.top_radius = 0.018
				wire_mesh.bottom_radius = 0.018
				wire_mesh.height = wire_vector.length()
				wire.mesh = wire_mesh
				wire.position = (wire_start + wire_end) * 0.5
				wire.quaternion = Quaternion(Vector3.UP, wire_vector.normalized())
				wire.material_override = _material(Color(0.12, 0.13, 0.13))
				add_child(wire)
	# A compact coastal-city bus shelter adds a recognisable street landmark.
	var shelter := Node3D.new()
	shelter.name = "MarinaBusShelter"
	shelter.position = Vector3(36.0, 0.0, 10.2)
	add_child(shelter)
	var shelter_frame := _material(Color(0.12, 0.22, 0.24))
	var shelter_roof := _material(Color(0.18, 0.27, 0.28))
	var shelter_glass := _material(Color(0.22, 0.38, 0.4))
	for post_x in [-2.2, 2.2]:
		var post := _box(shelter, Vector3(0.14, 2.35, 0.14), Vector3(post_x, 1.18, 0.0), Color(0.12, 0.22, 0.24))
		post.material_override = shelter_frame
		var side_panel := _box(shelter, Vector3(0.08, 1.8, 2.5), Vector3(post_x, 1.05, 0.0), Color(0.22, 0.38, 0.4))
		side_panel.material_override = shelter_glass
	var roof := _box(shelter, Vector3(5.0, 0.18, 3.0), Vector3(0.0, 2.38, 0.0), Color(0.18, 0.27, 0.28))
	roof.material_override = shelter_roof
	_box(shelter, Vector3(3.0, 0.42, 0.62), Vector3(0.0, 0.48, 0.72), Color(0.36, 0.25, 0.16))
	var bus_sign := Label3D.new()
	bus_sign.text = "CITY BUS  •  MARINA"
	bus_sign.position = Vector3(0.0, 1.85, -1.42)
	bus_sign.font_size = 25
	bus_sign.outline_size = 6
	bus_sign.modulate = Color(1.0, 0.88, 0.56)
	shelter.add_child(bus_sign)
	var stop_interaction := Node3D.new()
	stop_interaction.name = "MarinaBusStopInteraction"
	stop_interaction.set_script(BUS_STOP_SCRIPT)
	stop_interaction.position = Vector3(36, 0, 10.2)
	add_child(stop_interaction)
	var arrival_board := Label3D.new()
	arrival_board.name = "MarinaBusArrivalBoard"
	arrival_board.text = "ROUTE 01  •  MARINA - CENTRAL\\nROUTE ACTIVE · BUS ON CIRCUIT"
	arrival_board.position = Vector3(2.34, 1.55, -1.38)
	arrival_board.rotation.y = -PI * 0.5
	arrival_board.font_size = 18
	arrival_board.outline_size = 5
	arrival_board.modulate = Color(0.76, 0.94, 0.82)
	shelter.add_child(arrival_board)
	# Waiting commuters linger beside the shelter and glance around between short steps.
	var waiting_routes: Array[Array] = [
		[Vector3(32.2, 0, 11.2), Vector3(32.55, 0, 11.2), Vector3(32.2, 0, 11.2)],
		[Vector3(40.0, 0, 11.15), Vector3(40.3, 0, 11.15), Vector3(40.0, 0, 11.15)]
	]
	var waiting_colors: Array[Color] = [Color(0.18, 0.38, 0.32), Color(0.52, 0.25, 0.16)]
	for i in range(waiting_routes.size()):
		var commuter := Node3D.new()
		commuter.name = "BusStopCommuter_%02d" % (i + 1)
		commuter.set_script(PEDESTRIAN_SCRIPT)
		commuter.set("route", waiting_routes[i])
		commuter.set("walk_speed", 0.95)
		commuter.set("shirt_color", waiting_colors[i])
		commuter.set("bus_stop_commuter", true)
		commuter.set("routine_profile", "commuter")
		commuter.set("bus_node_name", "MarinaCityBus")
		commuter.set("bus_stop_position", Vector3(36.0, 0.0, 10.2))
		commuter.set("queue_slot_position", Vector3(32.2 if i == 0 else 40.0, 0.0, 11.2 if i == 0 else 11.15))
		commuter.set("curb_wait_position", Vector3(32.2 if i == 0 else 40.0, 0.0, 7.8))
		add_child(commuter)

func _spawn_auto_rickshaw_stand() -> void:
	# A small Kerala-style auto stand connects Marina with East Harbour.
	var stand := Node3D.new()
	stand.name = "MarinaAutoRickshawStand"
	stand.set_script(AUTO_RICKSHAW_STAND_SCRIPT)
	stand.set("stand_name", "Marina Auto Stand")
	stand.set("destination_name", "East Harbour")
	stand.set("destination_position", Vector3(78.0, 0.0, 68.0))
	stand.set("fare", 25)
	stand.position = Vector3(-68.0, 0.0, 11.0)
	add_child(stand)
	_box(stand, Vector3(5.2, 0.16, 2.8), Vector3(0.0, 0.08, 0.0), Color(0.18, 0.22, 0.18))
	_box(stand, Vector3(0.16, 2.4, 0.16), Vector3(-2.25, 1.2, 0.0), Color(0.12, 0.16, 0.15))
	_box(stand, Vector3(0.16, 2.4, 0.16), Vector3(2.25, 1.2, 0.0), Color(0.12, 0.16, 0.15))
	_box(stand, Vector3(5.0, 0.18, 3.0), Vector3(0.0, 2.42, 0.0), Color(0.82, 0.62, 0.16))
	var sign := Label3D.new()
	sign.text = "AUTO STAND  ·  EAST HARBOUR ₹25"
	sign.position = Vector3(0.0, 2.05, -1.56)
	sign.font_size = 20
	sign.outline_size = 5
	sign.modulate = Color(1.0, 0.94, 0.78)
	stand.add_child(sign)
	var waiting_seat := _box(stand, Vector3(2.8, 0.42, 0.55), Vector3(0.0, 0.42, 0.85), Color(0.38, 0.24, 0.14))
	waiting_seat.name = "AutoStandBench"

func _spawn_courier_job() -> void:
	var dispatcher := Node3D.new()
	dispatcher.name = "CourierJobDispatcher"
	dispatcher.set_script(COURIER_JOB_SCRIPT)
	dispatcher.set("point_role", "dispatcher")
	dispatcher.position = Vector3(58.0, 0.0, 20.0)
	add_child(dispatcher)
	var parcel := Node3D.new()
	parcel.name = "CourierDeliveryParcel"
	parcel.set_script(COURIER_JOB_SCRIPT)
	parcel.set("point_role", "parcel")
	parcel.position = Vector3(-58.0, 0.0, 20.0)
	add_child(parcel)


func _spawn_city_work_contracts() -> void:
	# A central board connects three practical jobs across the Marina/East Harbour districts.
	var board := Node3D.new()
	board.name = "CityWorkBoard"
	board.set_script(CITY_WORK_CONTRACT_SCRIPT)
	board.set("point_role", "board")
	board.position = Vector3(76.0, 0.0, 28.0)
	add_child(board)
	var work_specs: Array[Dictionary] = [
		{"name":"MarinaMarketRestockPoint", "id":"market_restock", "label":"Marina Market Store Room", "position":Vector3(14.0,0.0,30.0)},
		{"name":"HarbourCargoWorkPoint", "id":"harbour_crates", "label":"Harbour Cargo Yard", "position":Vector3(92.0,0.0,-8.0)},
		{"name":"EastHarbourSupplyWorkPoint", "id":"neighbourhood_supplies", "label":"East Harbour Supply Point", "position":Vector3(126.0,0.0,92.0)}
	]
	for spec in work_specs:
		var work_point := Node3D.new()
		work_point.name = str(spec["name"])
		work_point.set_script(CITY_WORK_CONTRACT_SCRIPT)
		work_point.set("point_role", "worksite")
		work_point.set("contract_id", str(spec["id"]))
		work_point.set("display_name", str(spec["label"]))
		work_point.position = spec["position"]
		add_child(work_point)





func _spawn_fire_rescue_services() -> void:
	# Marina Fire & Rescue station and three community-focused emergency calls.
	var station := Node3D.new()
	station.name = "MarinaFireAndRescueStation"
	station.set_script(FIRE_RESCUE_SERVICE_SCRIPT)
	station.set("point_role", "station")
	station.set("point_title", "Marina Fire & Rescue Station")
	station.position = Vector3(146.0, 0.0, 18.0)
	add_child(station)
	var incident_specs: Array[Dictionary] = [
		{"name":"MarinaMarketSmokeAlert", "id":"market_smoke", "title":"MARINA MARKET · SMOKE ALERT", "brief":"A food stall has reported smoke from its cooking area. Help the vendor move visitors to a safe distance and alert the nearby shopkeepers.", "position":Vector3(48.0, 0.0, 28.0)},
		{"name":"EastHarbourClinicRescue", "id":"clinic_assistance", "title":"EAST HARBOUR CLINIC · RESCUE ASSISTANCE", "brief":"The clinic team needs help moving a mobility-impaired resident safely to the clinic entrance. Coordinate with the staff and clear the walkway.", "position":Vector3(94.0, 0.0, 59.0)},
		{"name":"MarinaBeachWaterfrontRescue", "id":"beach_rescue", "title":"MARINA BEACH · WATERFRONT RESCUE", "brief":"A beach visitor needs assistance near the waterfront. Reach the marked public-safety point and help guide them back to the designated safe area.", "position":Vector3(-100.0, 0.0, -60.0)}
	]
	for spec in incident_specs:
		var incident := Node3D.new()
		incident.name = str(spec["name"])
		incident.set_script(FIRE_RESCUE_SERVICE_SCRIPT)
		incident.set("point_role", "incident")
		incident.set("incident_id", str(spec["id"]))
		incident.set("point_title", str(spec["title"]))
		incident.set("incident_brief", str(spec["brief"]))
		incident.position = spec["position"]
		add_child(incident)

func _spawn_police_services() -> void:
	# A public-facing police station and three non-violent community response calls.
	var station := Node3D.new()
	station.name = "MarinaPoliceStation"
	station.set_script(POLICE_SERVICE_SCRIPT)
	station.set("point_role", "station")
	station.set("point_title", "Marina Police Station")
	station.position = Vector3(132.0, 0.0, 38.0)
	add_child(station)
	var incident_specs: Array[Dictionary] = [
		{"name":"MarinaMarketCommunityCall", "id":"market_assistance", "title":"MARINA MARKET · COMMUNITY ASSISTANCE", "brief":"A market trader has reported a lost child. Speak with the nearby family and help reunite them safely with their guardian.", "position":Vector3(48.0, 0.0, 28.0)},
		{"name":"EastHarbourClinicWelfareCall", "id":"clinic_welfare", "title":"EAST HARBOUR · WELFARE CHECK", "brief":"The clinic has requested a welfare check for an elderly resident who needs help getting home. Confirm they are safe and direct them to the clinic team.", "position":Vector3(94.0, 0.0, 59.0)},
		{"name":"MarinaBeachSafetyCall", "id":"beach_safety", "title":"MARINA BEACH · PUBLIC SAFETY CHECK", "brief":"Beach visitors have reported litter and a blocked public walkway. Check the area and help keep the public space safe and accessible.", "position":Vector3(-100.0, 0.0, -60.0)}
	]
	for spec in incident_specs:
		var incident := Node3D.new()
		incident.name = str(spec["name"])
		incident.set_script(POLICE_SERVICE_SCRIPT)
		incident.set("point_role", "incident")
		incident.set("incident_id", str(spec["id"]))
		incident.set("point_title", str(spec["title"]))
		incident.set("incident_brief", str(spec["brief"]))
		incident.position = spec["position"]
		add_child(incident)

	# A clearly marked, optional practice lane introduces the game's weapon controls safely.
	var range_floor := _box(self, Vector3(24.0, 0.16, 12.0), Vector3(155.0, 0.08, 56.0), Color(0.24, 0.29, 0.28))
	range_floor.name = "MarinaTrainingRangeFloor"
	var range_sign := Label3D.new()
	range_sign.name = "MarinaTrainingRangeSign"
	range_sign.text = "MARINA TRAINING RANGE\nPRACTICE TARGETS · OPTIONAL"
	range_sign.position = Vector3(155.0, 2.8, 49.5)
	range_sign.font_size = 22
	range_sign.outline_size = 7
	range_sign.modulate = Color(0.86, 0.94, 0.78)
	add_child(range_sign)
	for target_index in range(3):
		var training_target := StaticBody3D.new()
		training_target.name = "MarinaTrainingTarget_%02d" % (target_index + 1)
		training_target.set_script(COMBAT_TARGET_SCRIPT)
		training_target.set("target_name", "Training Target %d" % (target_index + 1))
		training_target.position = Vector3(147.0 + float(target_index) * 8.0, 0.0, 60.0)
		add_child(training_target)

func _spawn_city_bus_career() -> void:
	# Route 01 becomes a playable driver career while retaining its regular autonomous passenger service.
	var dispatch := Node3D.new()
	dispatch.name = "CityBusCareerDispatch"
	dispatch.set_script(CITY_BUS_CAREER_SCRIPT)
	dispatch.set("point_role", "dispatcher")
	dispatch.set("point_title", "CITY BUS DISPATCH · ROUTE 01")
	dispatch.position = Vector3(46.0, 0.0, 20.0)
	add_child(dispatch)
	var east_stop := Node3D.new()
	east_stop.name = "CityBusCareerEastHarbourStop"
	east_stop.set_script(CITY_BUS_CAREER_SCRIPT)
	east_stop.set("point_role", "stop")
	east_stop.set("stop_index", 0)
	east_stop.set("point_title", "EAST HARBOUR PASSENGER STOP")
	east_stop.position = Vector3(82.0, 0.0, -4.35)
	add_child(east_stop)
	var marina_stop := Node3D.new()
	marina_stop.name = "CityBusCareerMarinaStop"
	marina_stop.set_script(CITY_BUS_CAREER_SCRIPT)
	marina_stop.set("point_role", "stop")
	marina_stop.set("stop_index", 1)
	marina_stop.set("point_title", "MARINA CENTRAL PASSENGER STOP")
	marina_stop.position = Vector3(-82.0, 0.0, -4.35)
	add_child(marina_stop)

func _spawn_taxi_career() -> void:
	# Taxi dispatch and passenger stops use the player's existing Marina sedan.
	var stops: Array[Dictionary] = [
		{"name":"CityTaxiDispatch","role":"dispatcher","label":"Marina Taxi Stand","position":Vector3(58.0,0.0,20.0)},
		{"name":"TaxiPickupMarina","role":"pickup","label":"Marina Taxi Stand","position":Vector3(58.0,0.0,20.0)},
		{"name":"TaxiDropoffEastHarbour","role":"dropoff","label":"East Harbour Clinic Junction","position":Vector3(88.0,0.0,68.0)},
		{"name":"TaxiPickupEastHarbour","role":"pickup","label":"East Harbour Clinic Junction","position":Vector3(88.0,0.0,68.0)},
		{"name":"TaxiDropoffOldTown","role":"dropoff","label":"Old Town Provisions","position":Vector3(88.0,0.0,105.0)},
		{"name":"TaxiPickupMarketRoad","role":"pickup","label":"Marina Market Road","position":Vector3(38.0,0.0,16.0)},
		{"name":"TaxiDropoffMarinaFerry","role":"dropoff","label":"Marina Beach Ferry Pier","position":Vector3(-82.0,0.0,-80.0)}
	]
	for spec in stops:
		var point := Node3D.new()
		point.name = str(spec["name"])
		point.set_script(TAXI_CAREER_SCRIPT)
		point.set("point_role", str(spec["role"]))
		point.set("point_label", str(spec["label"]))
		point.position = spec["position"]
		add_child(point)


func _build_old_town_district() -> void:
	# East Harbour connects Marina Quarter to a compact, walkable neighbourhood.
	var asphalt := Color(0.11, 0.13, 0.14)
	var curb := Color(0.48, 0.46, 0.40)
	_box(self, Vector3(44, 0.14, 10), Vector3(94, 0.02, 82), asphalt)
	_box(self, Vector3(10, 0.14, 48), Vector3(99, 0.03, 88), asphalt)
	_add_collision_box(Vector3(44, 0.3, 10), Vector3(94, -0.12, 82))
	_add_collision_box(Vector3(10, 0.3, 48), Vector3(99, -0.12, 88))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(44, 0.16, 1.5), Vector3(94, 0.12, 82 + side * 6.0), curb)
		_box(self, Vector3(1.5, 0.16, 48), Vector3(99 + side * 6.0, 0.12, 88), curb)
	# Lane markings guide the player into the new district.
	for x in range(76, 115, 8):
		_box(self, Vector3(3.2, 0.035, 0.14), Vector3(float(x), 0.12, 82), Color(0.86, 0.81, 0.66))
	for z in range(68, 113, 8):
		_box(self, Vector3(0.14, 0.035, 3.2), Vector3(99, 0.13, float(z)), Color(0.86, 0.81, 0.66))
	# Neighbourhood blocks: a clinic, repair garage and small local shops.
	var buildings: Array[Dictionary] = [
		{"name":"EAST HARBOUR CLINIC", "pos":Vector3(88, 0, 68), "size":Vector3(12, 4.2, 8), "wall":Color(0.76,0.72,0.61), "accent":Color(0.72,0.16,0.14)},
		{"name":"RAFIQ AUTO WORKS", "pos":Vector3(111, 0, 68), "size":Vector3(10, 3.8, 8), "wall":Color(0.54,0.57,0.52), "accent":Color(0.12,0.32,0.38)},
		{"name":"OLD TOWN PROVISIONS", "pos":Vector3(88, 0, 105), "size":Vector3(12, 3.8, 8), "wall":Color(0.68,0.52,0.34), "accent":Color(0.68,0.28,0.12)},
		{"name":"FERRY VIEW CAFE", "pos":Vector3(111, 0, 105), "size":Vector3(10, 3.8, 8), "wall":Color(0.68,0.65,0.49), "accent":Color(0.18,0.38,0.28)}
	]
	for spec in buildings:
		var building := Node3D.new()
		building.name = str(spec["name"]).replace(" ", "")
		building.position = spec["pos"]
		add_child(building)
		var size: Vector3 = spec["size"]
		_box(building, size, Vector3(0, size.y * 0.5, 0), spec["wall"])
		_add_collision_box(size, building.position + Vector3(0, size.y * 0.5, 0))
		_box(building, Vector3(size.x + 0.5, 0.22, size.z + 0.4), Vector3(0, size.y + 0.12, 0), Color(0.18,0.2,0.19))
		_box(building, Vector3(size.x * 0.72, 1.25, 0.16), Vector3(0, 1.45, -size.z * 0.5 - 0.09), Color(0.1,0.15,0.16))
		_box(building, Vector3(size.x * 0.82, 0.2, 1.1), Vector3(0, 3.0, -size.z * 0.5 - 0.5), spec["accent"])
		var sign := Label3D.new()
		sign.text = str(spec["name"])
		sign.position = Vector3(0, 2.65, -size.z * 0.5 - 0.62)
		sign.font_size = 25
		sign.outline_size = 6
		sign.modulate = Color(1.0, 0.93, 0.75)
		building.add_child(sign)
		var light := OmniLight3D.new()
		light.position = Vector3(0, 2.8, -size.z * 0.5 - 1.2)
		light.light_color = Color(1.0, 0.72, 0.43)
		light.light_energy = 0.32
		light.omni_range = 7.0
		building.add_child(light)
		world_street_lights.append(light)
	# Recognisable street furniture and greenery make the new block feel inhabited.
	for x in [82.0, 116.0]:
		_add_palm(Vector3(x, 0, 91))
		_box(self, Vector3(2.2, 0.42, 0.72), Vector3(x, 0.45, 77), Color(0.34,0.25,0.17))
	for lamp_x in [82.0, 110.0]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(lamp_x, 4.2, 88)
		lamp.light_color = Color(1.0, 0.76, 0.5)
		lamp.light_energy = 0.48
		lamp.omni_range = 9.0
		add_child(lamp)
		world_street_lights.append(lamp)
	# Local characters add optional conversations and point the player toward stories.
	var clinic_worker := Node3D.new()
	clinic_worker.name = "DrLeela"
	clinic_worker.set_script(NPC_SCRIPT)
	clinic_worker.set("character_name", "Dr. Leela")
	clinic_worker.set("opening_line", "The harbour workers come here after long shifts. Lately, several have asked about strange night movements near the old ferry depot.")
	clinic_worker.position = Vector3(84.0, 0, 62.0)
	add_child(clinic_worker)
	var mechanic := Node3D.new()
	mechanic.name = "RafiqTheMechanic"
	mechanic.set_script(NPC_SCRIPT)
	mechanic.set("character_name", "Rafiq the Mechanic")
	mechanic.set("opening_line", "Welcome to East Harbour. I repair the delivery vans that use the back road. One driver keeps asking me to hide his route sheets.")
	mechanic.position = Vector3(107.0, 0, 62.0)
	add_child(mechanic)
	var cafe_owner := Node3D.new()
	cafe_owner.name = "FerryViewCafeOwner"
	cafe_owner.set_script(NPC_SCRIPT)
	cafe_owner.set("character_name", "Meera")
	cafe_owner.set("opening_line", "Tea is fresh. If you are looking for the ferry depot, take the lane behind the provision shop.")
	cafe_owner.position = Vector3(107.0, 0, 99.0)
	add_child(cafe_owner)

func _spawn_east_harbour_story() -> void:
	# Dr. Leela and Rafiq are created with the district so there is only
	# one interactable instance of each character. This function adds
	# the mission clue independently.
	var note := Node3D.new()
	note.name = "EastHarbourRouteNote"
	note.set_script(ROUTE_NOTE_SCRIPT)
	note.position = Vector3(99, 0, 91)
	add_child(note)

func _spawn_city_banking() -> void:
	# In-game State Bank branch and adjacent self-service machines.
	var branch := Node3D.new()
	branch.name = "StateBankOfIndiaMarinaBranch"
	branch.set_script(CITY_BANKING_SCRIPT)
	branch.set("point_role", "branch")
	branch.set("display_name", "State Bank of India · Marina Branch")
	branch.position = Vector3(-112.0, 0.0, -24.0)
	add_child(branch)
	var deposit_atm := Node3D.new()
	deposit_atm.name = "MarinaBankCashDepositATM"
	deposit_atm.set_script(CITY_BANKING_SCRIPT)
	deposit_atm.set("point_role", "deposit_atm")
	deposit_atm.position = Vector3(-105.0, 0.0, -24.0)
	add_child(deposit_atm)
	var withdraw_atm := Node3D.new()
	withdraw_atm.name = "MarinaBankCashWithdrawalATM"
	withdraw_atm.set_script(CITY_BANKING_SCRIPT)
	withdraw_atm.set("point_role", "withdraw_atm")
	withdraw_atm.position = Vector3(-102.0, 0.0, -24.0)
	add_child(withdraw_atm)
	var savings_desk := Node3D.new()
	savings_desk.name = "MarinaBankSavingsDesk"
	savings_desk.set_script(CITY_BANKING_SCRIPT)
	savings_desk.set("point_role", "savings_desk")
	savings_desk.position = Vector3(-112.0, 0.0, -20.0)
	add_child(savings_desk)

func _spawn_city_education() -> void:
	# A combined school and college campus on the quieter western neighbourhood edge.
	var campus := Node3D.new()
	campus.name = "CitySchoolAndCollegeCampus"
	campus.set_script(CITY_EDUCATION_SCRIPT)
	campus.set("point_role", "campus")
	campus.set("point_title", "City School & College")
	campus.position = Vector3(-100.0, 0.0, 72.0)
	add_child(campus)
	# A distinct college wing gives the shared campus a larger educational footprint.
	_box(self, Vector3(10.0, 3.2, 7.0), Vector3(-84.0, 1.6, 72.0), Color(0.68, 0.75, 0.72))
	_box(self, Vector3(10.4, 0.24, 7.4), Vector3(-84.0, 3.32, 72.0), Color(0.15, 0.28, 0.34))
	var college_sign := Label3D.new()
	college_sign.text = "CITY COLLEGE"
	college_sign.position = Vector3(-84.0, 4.1, 68.2)
	college_sign.font_size = 22
	college_sign.outline_size = 5
	college_sign.modulate = Color(1.0, 0.95, 0.78)
	add_child(college_sign)
	var assignment_specs: Array[Dictionary] = [
		{"name":"MarinaSchoolSupplyDrive", "id":"market_supplies", "title":"SCHOOL SUPPLY DRIVE", "brief":"Help organise donated notebooks and stationery for local school students. Sort the supplies and confirm the collection is ready.", "position":Vector3(34.0,0.0,20.0)},
		{"name":"EastHarbourLibraryResearch", "id":"library_research", "title":"LIBRARY RESEARCH TASK", "brief":"Help the library team organise reference books for a student research session. Complete the reading-room support task.", "position":Vector3(190.0,0.0,82.0)},
		{"name":"OldTownCommunityTutoring", "id":"community_tutoring", "title":"COMMUNITY TUTORING", "brief":"Meet the community learning volunteer and help prepare a small group study session for younger students.", "position":Vector3(116.0,0.0,94.0)}
	]
	for spec in assignment_specs:
		var assignment := Node3D.new()
		assignment.name = str(spec["name"])
		assignment.set_script(CITY_EDUCATION_SCRIPT)
		assignment.set("point_role", "assignment")
		assignment.set("assignment_id", str(spec["id"]))
		assignment.set("point_title", str(spec["title"]))
		assignment.set("assignment_brief", str(spec["brief"]))
		assignment.position = spec["position"]
		add_child(assignment)
	var study_corner := Node3D.new()
	study_corner.name = "EastHarbourLibraryStudyCorner"
	study_corner.set_script(CITY_EDUCATION_SCRIPT)
	study_corner.set("point_role", "study")
	study_corner.position = Vector3(192.5, 0.0, 83.5)
	add_child(study_corner)

func _spawn_city_healthcare() -> void:
	# The general hospital is a separate walkable room in the East Harbour service courtyard.
	var hospital := Node3D.new()
	hospital.name = "EastHarbourGeneralHospital"
	hospital.set_script(CITY_HEALTHCARE_SCRIPT)
	hospital.set("point_role", "hospital")
	hospital.set("point_title", "East Harbour General Hospital")
	hospital.position = Vector3(190.0, 0.0, 60.0)
	add_child(hospital)
	var incident_specs: Array[Dictionary] = [
		{"name":"MarinaMarketFirstAidSupport", "id":"market_first_aid", "title":"MARINA MARKET · FIRST-AID SUPPORT", "brief":"A market visitor is feeling unwell. Find the marked point, keep the area calm and alert the nearby first-aid volunteer.", "position":Vector3(50.0,0.0,31.0)},
		{"name":"EastHarbourPatientTransferSupport", "id":"harbour_patient", "title":"EAST HARBOUR · PATIENT TRANSFER SUPPORT", "brief":"A patient needs help reaching the clinic transport pickup area. Coordinate with the hospital team and keep the access path clear.", "position":Vector3(108.0,0.0,70.0)},
		{"name":"MarinaBeachWellbeingCheck", "id":"beach_wellbeing", "title":"MARINA BEACH · WELLBEING CHECK", "brief":"A beach visitor needs a wellbeing check. Meet the community health volunteer and help them reach the designated support point.", "position":Vector3(-94.0,0.0,-54.0)}
	]
	for spec in incident_specs:
		var point := Node3D.new()
		point.name = str(spec["name"])
		point.set_script(CITY_HEALTHCARE_SCRIPT)
		point.set("point_role", "incident")
		point.set("incident_id", str(spec["id"]))
		point.set("point_title", str(spec["title"]))
		point.set("incident_brief", str(spec["brief"]))
		point.position = spec["position"]
		add_child(point)

func _spawn_clinic_service() -> void:
	# The clinic desk sits inside the walkable East Harbour clinic.
	var service := Node3D.new()
	service.name = "EastHarbourClinicService"
	service.set_script(load("res://scripts/clinic_service_interactable.gd"))
	service.position = Vector3(150.0, 0.0, 60.0)
	add_child(service)

func _build_east_harbour_interiors() -> void:
	# Four small, fully walkable interiors are placed in a quiet service
	# courtyard beyond the visible district and reached through door prompts.
	var rooms: Array[Dictionary] = [
		{"name":"East Harbour Clinic", "outside":Vector3(88, 0, 63.2), "inside":Vector3(150, 0, 60), "accent":Color(0.72,0.16,0.14), "kind":"clinic"},
		{"name":"Rafiq Auto Works", "outside":Vector3(111, 0, 63.2), "inside":Vector3(170, 0, 60), "accent":Color(0.12,0.32,0.38), "kind":"garage"},
		{"name":"Old Town Provisions", "outside":Vector3(88, 0, 100.8), "inside":Vector3(150, 0, 82), "accent":Color(0.68,0.28,0.12), "kind":"shop"},
		{"name":"Ferry View Cafe", "outside":Vector3(111, 0, 100.8), "inside":Vector3(170, 0, 82), "accent":Color(0.18,0.38,0.28), "kind":"cafe"},
		{"name":"East Harbour Community Library", "outside":Vector3(132, 0, 100.8), "inside":Vector3(190, 0, 82), "accent":Color(0.18,0.38,0.32), "kind":"library"},
		{"name":"East Harbour General Hospital", "outside":Vector3(132, 0, 63.2), "inside":Vector3(190, 0, 60), "accent":Color(0.16,0.48,0.40), "kind":"hospital"}
	]
	for room_index in range(rooms.size()):
		var room: Dictionary = rooms[room_index]
		var anchor: Vector3 = room["inside"]
		_box(self, Vector3(12, 0.25, 10), anchor + Vector3(0, -0.16, 0), Color(0.34,0.32,0.28))
		# Back and side walls leave the south side open as the entrance.
		_box(self, Vector3(12, 3.4, 0.3), anchor + Vector3(0, 1.7, -5), Color(0.72,0.69,0.61))
		_box(self, Vector3(0.3, 3.4, 10), anchor + Vector3(-6, 1.7, 0), Color(0.68,0.65,0.58))
		_box(self, Vector3(0.3, 3.4, 10), anchor + Vector3(6, 1.7, 0), Color(0.68,0.65,0.58))
		_box(self, Vector3(12, 0.25, 0.3), anchor + Vector3(0, 3.4, -5), Color(0.18,0.2,0.19))
		_add_collision_box(Vector3(12,0.3,10), anchor + Vector3(0,-0.16,0))
		_add_collision_box(Vector3(12,3.4,0.3), anchor + Vector3(0,1.7,-5))
		_add_collision_box(Vector3(0.3,3.4,10), anchor + Vector3(-6,1.7,0))
		_add_collision_box(Vector3(0.3,3.4,10), anchor + Vector3(6,1.7,0))
		_box(self, Vector3(3.8,0.18,0.5), anchor + Vector3(0,1.0,-2.8), room["accent"])
		var sign := Label3D.new()
		sign.text = str(room["name"]).to_upper()
		sign.position = anchor + Vector3(0,2.65,-4.72)
		sign.font_size = 22
		sign.outline_size = 5
		sign.modulate = Color(1.0,0.94,0.78)
		add_child(sign)
		# Distinct furnishings make each interior recognisable.
		match str(room["kind"]):
			"clinic":
				_box(self, Vector3(2.4,0.65,1.1), anchor + Vector3(-2,0.55,0), Color(0.82,0.82,0.76))
				_box(self, Vector3(0.6,1.2,0.6), anchor + Vector3(3,0.6,-1), Color(0.76,0.78,0.72))
				_box(self, Vector3(1.8,0.08,0.7), anchor + Vector3(3,1.25,-1), Color(0.2,0.48,0.42))
			"garage":
				_box(self, Vector3(3.5,0.55,1.8), anchor + Vector3(0,0.55,-1), Color(0.18,0.2,0.22))
				_box(self, Vector3(0.4,1.8,0.4), anchor + Vector3(-4,0.9,-2), Color(0.7,0.42,0.12))
			"shop":
				_box(self, Vector3(4.5,1.0,1.0), anchor + Vector3(0,0.65,-1.7), Color(0.48,0.28,0.14))
				for shelf_x in [-3.5,3.5]:
					_box(self, Vector3(0.7,2.0,2.8), anchor + Vector3(shelf_x,1.0,1.2), Color(0.42,0.29,0.17))
			"cafe":
				for table_x in [-3.0,3.0]:
					_box(self, Vector3(1.5,0.16,1.5), anchor + Vector3(table_x,0.9,0), Color(0.38,0.22,0.13))
					for chair_z in [-0.9,0.9]:
						_box(self, Vector3(0.55,0.8,0.55), anchor + Vector3(table_x,0.4,chair_z), Color(0.2,0.32,0.25))
			"hospital":
				_box(self, Vector3(2.8,0.62,1.3), anchor + Vector3(-2.5,0.48,0.2), Color(0.82,0.84,0.82))
				_box(self, Vector3(2.2,0.12,1.0), anchor + Vector3(-2.5,0.86,0.2), Color(0.22,0.48,0.42))
				_box(self, Vector3(2.4,0.75,0.9), anchor + Vector3(2.8,0.55,-1.0), Color(0.76,0.79,0.76))
				_box(self, Vector3(1.4,0.12,0.7), anchor + Vector3(2.8,0.98,-1.0), Color(0.18,0.46,0.4))
				_box(self, Vector3(1.8,0.85,0.7), anchor + Vector3(0.0,0.55,-2.0), Color(0.7,0.73,0.7))
		if str(room["kind"]) == "library":
			for shelf_x in [-4.2, 4.2]:
				_box(self, Vector3(0.45, 2.1, 3.2), anchor + Vector3(shelf_x, 1.05, -1.0), Color(0.38, 0.25, 0.16))
			for seat_x in [-2.8, 2.8]:
				_box(self, Vector3(1.2, 0.55, 0.65), anchor + Vector3(seat_x, 0.3, 1.0), Color(0.24, 0.34, 0.3))
			var library_activity := Node3D.new()
			library_activity.name = "CommunityLibraryActivity"
			library_activity.set_script(load("res://scripts/community_library_interactable.gd"))
			library_activity.position = anchor
			add_child(library_activity)
		var door := Node3D.new()
		door.name = str(room["name"]).replace(" ","") + "Entrance"
		door.set_script(BUILDING_ENTRY_SCRIPT)
		door.set("display_name", room["name"])
		door.set("destination_position", anchor + Vector3(0,0.2,2.6))
		door.set("return_position", room["outside"] + Vector3(0,0,1.8))
		door.position = room["outside"]
		add_child(door)
		var exit_point := Node3D.new()
		exit_point.name = str(room["name"]).replace(" ","") + "Exit"
		exit_point.set_script(BUILDING_ENTRY_SCRIPT)
		exit_point.set("display_name", room["name"])
		exit_point.set("is_exit", true)
		exit_point.set("return_position", room["outside"] + Vector3(0,0,1.8))
		exit_point.position = anchor + Vector3(0,0,2.6)
		add_child(exit_point)


func _spawn_old_town_delivery_story() -> void:
	# Extend the East Harbour lane to the ferry depot so the new story area is connected.
	_box(self, Vector3(32.0, 0.14, 9.0), Vector3(119.0, 0.02, 91.0), Color(0.11, 0.13, 0.14))
	_add_collision_box(Vector3(32.0, 0.3, 9.0), Vector3(119.0, -0.12, 91.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(32.0, 0.16, 1.2), Vector3(119.0, 0.12, 91.0 + side * 5.0), Color(0.48, 0.46, 0.40))
	for mark_x in range(108, 133, 7):
		_box(self, Vector3(3.0, 0.035, 0.14), Vector3(float(mark_x), 0.12, 91.0), Color(0.86, 0.81, 0.66))
	var courier := Node3D.new()
	courier.name = "OldTownCourier"
	courier.set_script(NPC_SCRIPT)
	courier.set("character_name", "Imran the Courier")
	courier.set("opening_line", "I run deliveries between East Harbour and the old ferry depot. Someone paid me to leave a parcel there.")
	courier.position = Vector3(116.0, 0.0, 91.0)
	add_child(courier)
	var depot := Node3D.new()
	depot.name = "OldFerryDepotLoadingArea"
	depot.position = Vector3(129.0, 0.0, 91.0)
	add_child(depot)
	_box(depot, Vector3(9.0, 2.8, 6.0), Vector3(0.0, 1.4, 0.0), Color(0.43, 0.39, 0.31))
	_box(depot, Vector3(9.6, 0.22, 6.6), Vector3(0.0, 2.9, 0.0), Color(0.16, 0.2, 0.21))
	var depot_sign := Label3D.new()
	depot_sign.text = "OLD FERRY DEPOT  •  LOADING BAY"
	depot_sign.position = Vector3(0.0, 2.25, -3.15)
	depot_sign.font_size = 22
	depot_sign.outline_size = 5
	depot_sign.modulate = Color(1.0, 0.88, 0.63)
	depot.add_child(depot_sign)
	for crate_pos in [Vector3(-2.3, 0.55, 1.5), Vector3(2.2, 0.55, 1.5), Vector3(-2.3, 1.55, 1.5)]:
		_box(depot, Vector3(1.5, 1.05, 1.35), crate_pos, Color(0.39, 0.25, 0.13))
	var parcel := Node3D.new()
	parcel.name = "OldTownSealedParcel"
	parcel.set_script(OLD_TOWN_PARCEL_SCRIPT)
	parcel.position = Vector3(129.0, 0.0, 94.5)
	add_child(parcel)


func _spawn_restricted_dock_story() -> void:
	# A secure waterfront spur extends the old ferry road to Gate 03.
	_box(self, Vector3(34.0, 0.14, 9.0), Vector3(153.0, 0.02, 91.0), Color(0.10, 0.12, 0.13))
	_add_collision_box(Vector3(34.0, 0.3, 9.0), Vector3(153.0, -0.12, 91.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(34.0, 0.16, 1.2), Vector3(153.0, 0.12, 91.0 + side * 5.0), Color(0.46, 0.45, 0.39))
	var gate := Node3D.new()
	gate.name = "RestrictedDockGate03"
	gate.position = Vector3(153.0, 0.0, 91.0)
	add_child(gate)
	_box(gate, Vector3(0.55, 4.8, 9.0), Vector3(-4.6, 2.4, 0.0), Color(0.20, 0.25, 0.27))
	_box(gate, Vector3(0.55, 4.8, 9.0), Vector3(4.6, 2.4, 0.0), Color(0.20, 0.25, 0.27))
	_box(gate, Vector3(9.7, 0.55, 0.65), Vector3(0.0, 4.65, 0.0), Color(0.15, 0.19, 0.21))
	_box(gate, Vector3(0.35, 2.2, 8.5), Vector3(0.0, 1.1, 0.0), Color(0.36, 0.42, 0.43))
	var gate_sign := Label3D.new()
	gate_sign.text = "GATE 03  •  AUTHORISED ACCESS ONLY"
	gate_sign.position = Vector3(0.0, 5.2, -0.5)
	gate_sign.font_size = 24
	gate_sign.outline_size = 6
	gate_sign.modulate = Color(1.0, 0.78, 0.45)
	gate.add_child(gate_sign)
	var booth := Node3D.new()
	booth.name = "Gate03SecurityBooth"
	booth.position = Vector3(159.0, 0.0, 84.0)
	add_child(booth)
	_box(booth, Vector3(5.0, 3.0, 4.0), Vector3(0.0, 1.5, 0.0), Color(0.56, 0.61, 0.58))
	_box(booth, Vector3(5.3, 0.22, 4.3), Vector3(0.0, 3.1, 0.0), Color(0.16, 0.2, 0.22))
	_box(booth, Vector3(2.5, 1.0, 0.12), Vector3(0.0, 2.0, -2.08), Color(0.13, 0.28, 0.32))
	var officer := Node3D.new()
	officer.name = "HarbourSecurityOfficer"
	officer.set_script(NPC_SCRIPT)
	officer.set("character_name", "Officer Dev")
	officer.set("opening_line", "This entrance is restricted. If you have a genuine access query, tell me which gate record you are checking.")
	officer.position = Vector3(156.0, 0.0, 88.0)
	add_child(officer)
	var terminal := Node3D.new()
	terminal.name = "RestrictedDockTerminal"
	terminal.set_script(DOCK_TERMINAL_SCRIPT)
	terminal.position = Vector3(159.0, 0.0, 86.5)
	add_child(terminal)

func _build_port_security_approval_office() -> void:
	_box(self, Vector3(28.0, 0.14, 9.0), Vector3(178.0, 0.02, 91.0), Color(0.10, 0.12, 0.13))
	_add_collision_box(Vector3(28.0, 0.3, 9.0), Vector3(178.0, -0.12, 91.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(28.0, 0.16, 1.2), Vector3(178.0, 0.12, 91.0 + side * 5.0), Color(0.46, 0.45, 0.39))
	var office := Node3D.new()
	office.name = "PortSecurityApprovalOffice"
	office.position = Vector3(178.0, 0.0, 82.0)
	add_child(office)
	_box(office, Vector3(12.0, 4.0, 8.0), Vector3(0.0, 2.0, 0.0), Color(0.55, 0.60, 0.58))
	_add_collision_box(Vector3(12.0, 4.0, 8.0), office.position + Vector3(0.0, 2.0, 0.0))
	_box(office, Vector3(12.5, 0.25, 8.5), Vector3(0.0, 4.05, 0.0), Color(0.14, 0.19, 0.21))
	var sign := Label3D.new()
	sign.text = "PORT SECURITY  •  APPROVAL DESK"
	sign.position = Vector3(0.0, 3.55, -4.2)
	sign.font_size = 22
	sign.outline_size = 5
	office.add_child(sign)
	var clerk := Node3D.new()
	clerk.name = "PortApprovalClerk"
	clerk.set_script(NPC_SCRIPT)
	clerk.set("character_name", "Kavya Nair")
	clerk.set("opening_line", "Welcome to the Port Security Approval Desk. Do you have an access scan reference?")
	clerk.position = Vector3(174.5, 0.0, 78.0)
	add_child(clerk)
	var anchor := Vector3(220.0, 0.0, 60.0)
	_box(self, Vector3(12.0, 0.25, 10.0), anchor + Vector3(0.0, -0.16, 0.0), Color(0.32, 0.35, 0.34))
	_box(self, Vector3(12.0, 3.5, 0.3), anchor + Vector3(0.0, 1.75, -5.0), Color(0.65, 0.68, 0.64))
	_box(self, Vector3(0.3, 3.5, 10.0), anchor + Vector3(-6.0, 1.75, 0.0), Color(0.59, 0.63, 0.60))
	_box(self, Vector3(0.3, 3.5, 10.0), anchor + Vector3(6.0, 1.75, 0.0), Color(0.59, 0.63, 0.60))
	_box(self, Vector3(12.0, 0.25, 0.3), anchor + Vector3(0.0, 3.5, -5.0), Color(0.14, 0.18, 0.19))
	_add_collision_box(Vector3(12.0,0.3,10.0), anchor + Vector3(0.0,-0.16,0.0))
	_add_collision_box(Vector3(12.0,3.5,0.3), anchor + Vector3(0.0,1.75,-5.0))
	_add_collision_box(Vector3(0.3,3.5,10.0), anchor + Vector3(-6.0,1.75,0.0))
	_add_collision_box(Vector3(0.3,3.5,10.0), anchor + Vector3(6.0,1.75,0.0))
	_box(self, Vector3(4.8, 1.0, 1.0), anchor + Vector3(0.0, 0.65, -2.8), Color(0.31,0.22,0.15))
	_box(self, Vector3(2.2, 0.12, 1.3), anchor + Vector3(0.0, 1.22, -2.8), Color(0.12,0.26,0.30))
	_box(self, Vector3(0.9, 0.7, 0.12), anchor + Vector3(0.0, 1.65, -2.95), Color(0.10,0.68,0.60))
	for cabinet_x in [-4.3, 4.3]:
		_box(self, Vector3(1.0, 2.2, 2.6), anchor + Vector3(cabinet_x, 1.1, -1.0), Color(0.30,0.36,0.37))
	for chair_x in [-2.5, 2.5]:
		_box(self, Vector3(0.75,0.8,0.75), anchor + Vector3(chair_x,0.4,1.0), Color(0.18,0.28,0.29))
	var ledger := Node3D.new()
	ledger.name = "PortApprovalLedger"
	ledger.set_script(APPROVAL_LEDGER_SCRIPT)
	ledger.position = anchor + Vector3(0.0, 0.0, -1.7)
	add_child(ledger)
	var door := Node3D.new()
	door.name = "PortSecurityApprovalOfficeEntrance"
	door.set_script(BUILDING_ENTRY_SCRIPT)
	door.set("display_name", "Port Security Approval Office")
	door.set("destination_position", anchor + Vector3(0.0,0.2,2.6))
	door.set("return_position", Vector3(178.0,0.0,96.0))
	door.position = Vector3(178.0,0.0,86.2)
	add_child(door)
	var exit_point := Node3D.new()
	exit_point.name = "PortSecurityApprovalOfficeExit"
	exit_point.set_script(BUILDING_ENTRY_SCRIPT)
	exit_point.set("display_name", "Port Security Approval Office")
	exit_point.set("is_exit", true)
	exit_point.set("return_position", Vector3(178.0,0.0,96.0))
	exit_point.position = anchor + Vector3(0.0,0.0,2.6)
	add_child(exit_point)

func _build_senior_security_office() -> void:
	# A final service lane branches from the approval desk toward the senior office.
	_box(self, Vector3(28.0, 0.14, 9.0), Vector3(206.0, 0.02, 91.0), Color(0.09, 0.11, 0.12))
	_add_collision_box(Vector3(28.0, 0.3, 9.0), Vector3(206.0, -0.12, 91.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(28.0, 0.16, 1.2), Vector3(206.0, 0.12, 91.0 + side * 5.0), Color(0.45, 0.44, 0.39))
	var building := Node3D.new()
	building.name = "SeniorSecurityOfficeExterior"
	building.position = Vector3(205.0, 0.0, 81.0)
	add_child(building)
	_box(building, Vector3(14.0, 4.5, 10.0), Vector3(0.0, 2.25, 0.0), Color(0.43, 0.51, 0.53))
	_add_collision_box(Vector3(14.0, 4.5, 10.0), building.position + Vector3(0.0, 2.25, 0.0))
	_box(building, Vector3(14.5, 0.3, 10.5), Vector3(0.0, 4.55, 0.0), Color(0.12, 0.17, 0.20))
	_box(building, Vector3(4.5, 1.0, 0.18), Vector3(0.0, 3.4, -5.1), Color(0.12, 0.24, 0.30))
	var sign := Label3D.new()
	sign.text = "SENIOR SECURITY OFFICE  •  RECORDS"
	sign.position = Vector3(0.0, 3.9, -5.2)
	sign.font_size = 20
	sign.outline_size = 5
	sign.modulate = Color(0.86, 0.91, 0.88)
	building.add_child(sign)
	var archivist := Node3D.new()
	archivist.name = "SeniorSecurityArchivist"
	archivist.set_script(NPC_SCRIPT)
	archivist.set("character_name", "Nisha Thomas")
	archivist.set("opening_line", "The senior security records are restricted. Do you have an authorised request?")
	archivist.position = Vector3(200.0, 0.0, 77.0)
	add_child(archivist)
	var anchor := Vector3(248.0, 0.0, 60.0)
	_box(self, Vector3(14.0, 0.25, 12.0), anchor + Vector3(0.0, -0.16, 0.0), Color(0.30, 0.34, 0.35))
	_box(self, Vector3(14.0, 3.8, 0.3), anchor + Vector3(0.0, 1.9, -6.0), Color(0.55, 0.60, 0.61))
	_box(self, Vector3(0.3, 3.8, 12.0), anchor + Vector3(-7.0, 1.9, 0.0), Color(0.52, 0.57, 0.58))
	_box(self, Vector3(0.3, 3.8, 12.0), anchor + Vector3(7.0, 1.9, 0.0), Color(0.52, 0.57, 0.58))
	_box(self, Vector3(14.0, 0.25, 0.3), anchor + Vector3(0.0, 3.8, -6.0), Color(0.12, 0.16, 0.18))
	_add_collision_box(Vector3(14.0,0.3,12.0), anchor + Vector3(0.0,-0.16,0.0))
	_add_collision_box(Vector3(14.0,3.8,0.3), anchor + Vector3(0.0,1.9,-6.0))
	_add_collision_box(Vector3(0.3,3.8,12.0), anchor + Vector3(-7.0,1.9,0.0))
	_add_collision_box(Vector3(0.3,3.8,12.0), anchor + Vector3(7.0,1.9,0.0))
	_box(self, Vector3(5.0, 1.0, 1.2), anchor + Vector3(0.0,0.65,-3.8), Color(0.24,0.19,0.15))
	_box(self, Vector3(2.0, 0.12, 1.0), anchor + Vector3(0.0,1.22,-3.8), Color(0.10,0.22,0.27))
	for cabinet_x in [-5.0, 5.0]:
		_box(self, Vector3(1.2,2.5,3.0), anchor + Vector3(cabinet_x,1.25,-1.0), Color(0.22,0.29,0.32))
	var register := Node3D.new()
	register.name = "SeniorSecurityRegister"
	register.set_script(SECURITY_REGISTER_SCRIPT)
	register.position = anchor + Vector3(0.0,0.0,-2.4)
	add_child(register)
	var door := Node3D.new()
	door.name = "SeniorSecurityOfficeEntrance"
	door.set_script(BUILDING_ENTRY_SCRIPT)
	door.set("display_name", "Senior Security Office")
	door.set("destination_position", anchor + Vector3(0.0,0.2,3.2))
	door.set("return_position", Vector3(205.0,0.0,96.0))
	door.position = Vector3(205.0,0.0,86.2)
	add_child(door)
	var exit_point := Node3D.new()
	exit_point.name = "SeniorSecurityOfficeExit"
	exit_point.set_script(BUILDING_ENTRY_SCRIPT)
	exit_point.set("display_name", "Senior Security Office")
	exit_point.set("is_exit", true)
	exit_point.set("return_position", Vector3(205.0,0.0,96.0))
	exit_point.position = anchor + Vector3(0.0,0.0,3.2)
	add_child(exit_point)


func _build_restricted_archive() -> void:
	_box(self, Vector3(30.0, 0.14, 9.0), Vector3(235.0, 0.02, 91.0), Color(0.09, 0.11, 0.12))
	_add_collision_box(Vector3(30.0, 0.3, 9.0), Vector3(235.0, -0.12, 91.0))
	for side in [-1.0, 1.0]:
		_box(self, Vector3(30.0, 0.16, 1.2), Vector3(235.0, 0.12, 91.0 + side * 5.0), Color(0.45, 0.44, 0.39))
	var building := Node3D.new()
	building.name = "RestrictedArchiveExterior"
	building.position = Vector3(235.0, 0.0, 81.0)
	add_child(building)
	_box(building, Vector3(15.0, 4.8, 11.0), Vector3(0.0, 2.4, 0.0), Color(0.39, 0.46, 0.48))
	_add_collision_box(Vector3(15.0, 4.8, 11.0), building.position + Vector3(0.0, 2.4, 0.0))
	_box(building, Vector3(15.5, 0.3, 11.5), Vector3(0.0, 4.85, 0.0), Color(0.11, 0.16, 0.19))
	var sign := Label3D.new()
	sign.text = "RESTRICTED ARCHIVE  •  RECORDS BLOCK"
	sign.position = Vector3(0.0, 4.0, -5.7)
	sign.font_size = 20
	sign.outline_size = 5
	sign.modulate = Color(0.88, 0.91, 0.82)
	building.add_child(sign)
	var custodian := Node3D.new()
	custodian.name = "RestrictedArchiveCustodian"
	custodian.set_script(NPC_SCRIPT)
	custodian.set("character_name", "Joseph Mathew")
	custodian.set("opening_line", "The restricted archive stores transfer records that are not included in the public harbour register.")
	custodian.position = Vector3(230.0, 0.0, 77.0)
	add_child(custodian)
	var anchor := Vector3(278.0, 0.0, 60.0)
	_box(self, Vector3(16.0, 0.25, 13.0), anchor + Vector3(0.0, -0.16, 0.0), Color(0.29, 0.32, 0.32))
	_box(self, Vector3(16.0, 4.0, 0.3), anchor + Vector3(0.0, 2.0, -6.5), Color(0.54, 0.57, 0.55))
	_box(self, Vector3(0.3, 4.0, 13.0), anchor + Vector3(-8.0, 2.0, 0.0), Color(0.50, 0.54, 0.53))
	_box(self, Vector3(0.3, 4.0, 13.0), anchor + Vector3(8.0, 2.0, 0.0), Color(0.50, 0.54, 0.53))
	_box(self, Vector3(16.0, 0.25, 0.3), anchor + Vector3(0.0, 4.0, -6.5), Color(0.11, 0.15, 0.16))
	_add_collision_box(Vector3(16.0,0.3,13.0), anchor + Vector3(0.0,-0.16,0.0))
	_add_collision_box(Vector3(16.0,4.0,0.3), anchor + Vector3(0.0,2.0,-6.5))
	_add_collision_box(Vector3(0.3,4.0,13.0), anchor + Vector3(-8.0,2.0,0.0))
	_add_collision_box(Vector3(0.3,4.0,13.0), anchor + Vector3(8.0,2.0,0.0))
	for shelf_x in [-6.0, -3.0, 3.0, 6.0]:
		_box(self, Vector3(1.0, 2.8, 4.0), anchor + Vector3(shelf_x,1.4,-1.0), Color(0.26,0.31,0.30))
		for shelf_y in [0.7, 1.5, 2.3]:
			_box(self, Vector3(0.12,0.08,3.2), anchor + Vector3(shelf_x + 0.56,shelf_y,-1.0), Color(0.68,0.53,0.31))
	_box(self, Vector3(4.5,0.9,1.1), anchor + Vector3(0.0,0.55,-3.8), Color(0.24,0.19,0.15))
	var manifest := Node3D.new()
	manifest.name = "RestrictedTransferManifest"
	manifest.set_script(RESTRICTED_MANIFEST_SCRIPT)
	manifest.position = anchor + Vector3(0.0,0.0,-2.5)
	add_child(manifest)
	var door := Node3D.new()
	door.name = "RestrictedArchiveEntrance"
	door.set_script(BUILDING_ENTRY_SCRIPT)
	door.set("display_name", "Restricted Archive")
	door.set("destination_position", anchor + Vector3(0.0,0.2,4.0))
	door.set("return_position", Vector3(235.0,0.0,97.0))
	door.position = Vector3(235.0,0.0,87.0)
	add_child(door)
	var exit_point := Node3D.new()
	exit_point.name = "RestrictedArchiveExit"
	exit_point.set_script(BUILDING_ENTRY_SCRIPT)
	exit_point.set("display_name", "Restricted Archive")
	exit_point.set("is_exit", true)
	exit_point.set("return_position", Vector3(235.0,0.0,97.0))
	exit_point.position = anchor + Vector3(0.0,0.0,4.0)
	add_child(exit_point)

func _spawn_garage_terminal() -> void:
	var terminal := Node3D.new()
	terminal.name = "RafiqAutoWorksGarage"
	terminal.set_script(load("res://scripts/garage_terminal.gd"))
	terminal.position = Vector3(-14.0, 0.0, 3.0)
	add_child(terminal)
	var sign := Label3D.new()
	sign.text = "RAFIQ AUTO WORKS\nSERVICE · TUNING · PAINT"
	sign.position = Vector3(-14.0, 2.4, 1.2)
	sign.font_size = 24
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.84, 0.48)
	add_child(sign)

func _spawn_property_management() -> void:
	var management := Node3D.new()
	management.name = "MarinaEstatesPropertyManagement"
	management.set_script(load("res://scripts/property_management_terminal.gd"))
	management.position = Vector3(24.0, 0.0, 24.0)
	add_child(management)

func _spawn_city_services() -> void:
	var services := Node3D.new()
	services.name = "MarinaCityServicesCentre"
	services.set_script(load("res://scripts/city_services_terminal.gd"))
	services.position = Vector3(30.0, 0.0, 24.0)
	add_child(services)
	var sign := Label3D.new()
	sign.text = "CITY SERVICES\nELECTRICITY · WATER · INSURANCE"
	sign.position = Vector3(30.0, 2.7, 22.8)
	sign.font_size = 20
	sign.outline_size = 6
	sign.modulate = Color(0.72, 0.91, 0.88)
	add_child(sign)

func _spawn_city_waste_management() -> void:
	var depot := Node3D.new()
	depot.name = "CityCleanTeamDepot"
	depot.set_script(load("res://scripts/city_waste_management_point.gd"))
	depot.set("role", "depot")
	depot.position = Vector3(36.0, 0.0, 32.0)
	add_child(depot)
	var collection_specs: Array[Dictionary] = [
		{"id":1, "name":"Marina Market Recycling Point", "position":Vector3(52.0,0.0,25.0)},
		{"id":2, "name":"East Harbour Recycling Point", "position":Vector3(92.0,0.0,82.0)},
		{"id":3, "name":"Old Town Recycling Point", "position":Vector3(116.0,0.0,108.0)}
	]
	for spec in collection_specs:
		var point := Node3D.new()
		point.name = "WasteCollectionPoint_%d" % int(spec["id"])
		point.set_script(load("res://scripts/city_waste_management_point.gd"))
		point.set("role", "collection")
		point.set("collection_id", int(spec["id"]))
		point.set("location_name", str(spec["name"]))
		point.position = spec["position"]
		add_child(point)

func _spawn_city_heritage_tours() -> void:
	var desk := Node3D.new()
	desk.name = "KeralaCityToursDesk"
	desk.set_script(load("res://scripts/city_heritage_tour_point.gd"))
	desk.set("role", "desk")
	desk.position = Vector3(30.0, 0.0, -8.0)
	add_child(desk)
	var landmark_specs: Array[Dictionary] = [
		{"id":1, "name":"Marina Lighthouse Viewpoint", "position":Vector3(-122.0,0.0,-92.0)},
		{"id":2, "name":"Old Town Heritage Lane", "position":Vector3(116.0,0.0,118.0)},
		{"id":3, "name":"East Harbour Maritime Quarter", "position":Vector3(164.0,0.0,36.0)}
	]
	for spec in landmark_specs:
		var point := Node3D.new()
		point.name = "HeritageTourStop_%d" % int(spec["id"])
		point.set_script(load("res://scripts/city_heritage_tour_point.gd"))
		point.set("role", "landmark")
		point.set("landmark_id", int(spec["id"]))
		point.set("landmark_name", str(spec["name"]))
		point.position = spec["position"]
		add_child(point)

func _spawn_property_office() -> void:
	var office := Node3D.new()
	office.name = "MarinaEstatesPropertyOffice"
	office.set_script(load("res://scripts/property_office_terminal.gd"))
	office.position = Vector3(18.0, 0.0, 24.0)
	add_child(office)
	var sign := Label3D.new()
	sign.text = "MARINA ESTATES\nHOMES · RENTALS · OWNERSHIP"
	sign.position = Vector3(18.0, 2.5, 22.8)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(0.94, 0.83, 0.58)
	add_child(sign)


func _spawn_owned_home_interior() -> void:
	_spawn_home_customizer("marina_room", "Marina Quarter Starter Apartment", Vector3(188.0, 0.0, 108.0))
	# A compact first-home interior, kept separate from the public street.
	var anchor := Vector3(188.0, 0.0, 108.0)
	var wall := Color(0.78, 0.72, 0.61)
	_home_box(self, Vector3(12.0, 0.25, 10.0), anchor + Vector3(0, -0.16, 0), Color(0.38, 0.34, 0.28))
	_home_box(self, Vector3(12.0, 3.4, 0.3), anchor + Vector3(0, 1.7, -5), wall)
	_home_box(self, Vector3(0.3, 3.4, 10.0), anchor + Vector3(-6, 1.7, 0), wall)
	_home_box(self, Vector3(0.3, 3.4, 10.0), anchor + Vector3(6, 1.7, 0), wall)
	_home_box(self, Vector3(12.0, 0.25, 0.3), anchor + Vector3(0, 3.4, -5), Color(0.18, 0.2, 0.19))
	_add_collision_box(Vector3(12.0, 0.3, 10.0), anchor + Vector3(0, -0.16, 0))
	_add_collision_box(Vector3(12.0, 3.4, 0.3), anchor + Vector3(0, 1.7, -5))
	_add_collision_box(Vector3(0.3, 3.4, 10.0), anchor + Vector3(-6, 1.7, 0))
	_add_collision_box(Vector3(0.3, 3.4, 10.0), anchor + Vector3(6, 1.7, 0))
	_home_box(self, Vector3(3.8, 0.18, 0.5), anchor + Vector3(0, 1.0, -2.8), Color(0.12, 0.34, 0.42))
	# Bed, side table, wardrobe, sofa and a small dining table.
	_home_box(self, Vector3(2.4, 0.42, 3.0), anchor + Vector3(-3.2, 0.38, -1.2), Color(0.42, 0.25, 0.19))
	_home_box(self, Vector3(2.3, 0.18, 2.8), anchor + Vector3(-3.2, 0.68, -1.2), Color(0.78, 0.76, 0.68))
	_home_box(self, Vector3(0.9, 0.8, 0.8), anchor + Vector3(-4.8, 0.4, 1.6), Color(0.34, 0.22, 0.15))
	_home_box(self, Vector3(1.4, 2.4, 0.8), anchor + Vector3(4.7, 1.2, -2.4), Color(0.36, 0.22, 0.14))
	_home_box(self, Vector3(2.8, 0.5, 1.0), anchor + Vector3(2.8, 0.45, 1.8), Color(0.16, 0.32, 0.34))
	_home_box(self, Vector3(1.6, 0.16, 1.6), anchor + Vector3(0.2, 0.85, 2.0), Color(0.42, 0.28, 0.17))
	var title := Label3D.new()
	title.text = "MARINA QUARTER · YOUR HOME"
	title.position = anchor + Vector3(0, 2.65, -4.72)
	title.font_size = 24
	title.outline_size = 6
	title.modulate = Color(1.0, 0.94, 0.78)
	add_child(title)
	var entrance := Node3D.new()
	entrance.name = "MarinaRoomEntrance"
	entrance.set_script(load("res://scripts/owned_property_entry.gd"))
	entrance.set("property_id", "marina_room")
	entrance.set("display_name", "Marina Quarter Starter Apartment")
	entrance.set("destination_position", anchor + Vector3(0, 0.2, 3.0))
	entrance.set("return_position", Vector3(28.0, 0.95, 34.0))
	entrance.position = Vector3(28.0, 0.0, 30.0)
	add_child(entrance)
	var street_sign := Label3D.new()
	street_sign.text = "MARINA QUARTER · APARTMENT 01"
	street_sign.position = Vector3(28.0, 2.4, 28.6)
	street_sign.font_size = 18
	street_sign.outline_size = 6
	street_sign.modulate = Color(0.94, 0.83, 0.58)
	add_child(street_sign)
	var exit_point := Node3D.new()
	exit_point.name = "MarinaRoomExit"
	exit_point.set_script(load("res://scripts/owned_property_entry.gd"))
	exit_point.set("property_id", "marina_room")
	exit_point.set("display_name", "Marina Quarter Starter Apartment")
	exit_point.set("is_exit", true)
	exit_point.set("destination_position", anchor + Vector3(0, 0.2, 3.0))
	exit_point.set("return_position", Vector3(28.0, 0.95, 34.0))
	exit_point.position = anchor + Vector3(0, 0.0, 3.0)
	add_child(exit_point)



func _spawn_home_customizer(property_id: String, property_name: String, center: Vector3) -> void:
	var terminal := Node3D.new()
	terminal.name = property_id + "_InteriorDesigner"
	terminal.set_script(load("res://scripts/home_customization_terminal.gd"))
	terminal.set("property_id", property_id)
	terminal.set("property_name", property_name)
	terminal.set("home_center", center)
	terminal.position = center
	add_child(terminal)
	var bed := Node3D.new()
	bed.name = property_id + "_RestPoint"
	bed.set_script(load("res://scripts/home_bed_interactable.gd"))
	bed.set("property_id", property_id)
	bed.set("property_name", property_name)
	bed.set("spawn_position", center + Vector3(0.0, 0.95, 3.7))
	bed.position = center + Vector3(-3.2, 0.0, -1.2)
	add_child(bed)
	_spawn_home_lifestyle_furniture(property_id, center)

func _spawn_home_lifestyle_furniture(property_id: String, center: Vector3) -> void:
	# Add a usable TV and compact kitchen to every owned home without replacing
	# the existing property-specific furniture or changing any saved layout.
	var tv_console := _home_box(self, Vector3(2.5, 0.48, 0.55), center + Vector3(0.0, 0.28, -4.15), Color(0.28, 0.20, 0.15))
	tv_console.name = "home_furniture_table_tv"
	var tv_screen := _home_box(self, Vector3(1.9, 1.12, 0.12), center + Vector3(0.0, 1.22, -4.35), Color(0.035, 0.055, 0.065))
	tv_screen.name = "home_furniture_tv_screen"
	var kitchen_counter := _home_box(self, Vector3(2.5, 0.95, 0.8), center + Vector3(-4.55, 0.48, 2.8), Color(0.42, 0.31, 0.22))
	kitchen_counter.name = "home_furniture_kitchen_counter"
	var kitchen_top := _home_box(self, Vector3(2.6, 0.12, 0.86), center + Vector3(-4.55, 1.0, 2.8), Color(0.72, 0.70, 0.64))
	kitchen_top.name = "home_furniture_kitchen_top"
	var fridge := _home_box(self, Vector3(0.9, 1.85, 0.8), center + Vector3(-4.85, 0.93, 0.7), Color(0.78, 0.80, 0.78))
	fridge.name = "home_furniture_fridge"
	_home_box(self, Vector3(1.7, 0.12, 1.7), center + Vector3(-5.0, 0.08, -4.0), Color(0.68, 0.72, 0.74))
	_home_box(self, Vector3(0.08, 2.2, 1.7), center + Vector3(-5.8, 1.1, -4.0), Color(0.65, 0.82, 0.86, 0.45))
	_home_box(self, Vector3(1.7, 2.2, 0.08), center + Vector3(-5.0, 1.1, -4.8), Color(0.65, 0.82, 0.86, 0.45))
	var interaction_specs: Array[Dictionary] = [
		{"id":"sofa", "name":"Living room sofa", "offset":Vector3(2.8, 0.0, 1.8)},
		{"id":"dining", "name":"Dining table", "offset":Vector3(0.2, 0.0, 2.0)},
		{"id":"television", "name":"Television", "offset":Vector3(0.0, 0.0, -3.45)},
		{"id":"wardrobe", "name":"Wardrobe", "offset":Vector3(4.5, 0.0, -2.4)},
		{"id":"kitchen", "name":"Kitchen counter", "offset":Vector3(-4.35, 0.0, 2.8)},
		{"id":"shower", "name":"Bathroom shower", "offset":Vector3(-5.0, 0.0, -4.0)}
	]
	for spec in interaction_specs:
		var interaction := Node3D.new()
		interaction.name = property_id + "_" + str(spec.id).capitalize() + "Interaction"
		interaction.set_script(load("res://scripts/home_furniture_interactable.gd"))
		interaction.set("property_id", property_id)
		interaction.set("furniture_id", str(spec.id))
		interaction.set("display_name", str(spec.name))
		interaction.position = center + spec.offset
		add_child(interaction)

func _spawn_additional_owned_homes() -> void:
	_spawn_property_room("East Harbour Waterfront Flat", "east_harbour_flat", Vector3(318.0, 0.0, 116.0), Vector3(76.0, 0.0, 40.0), Vector3(76.0, 0.95, 44.0), Color(0.20, 0.43, 0.52), true)
	_spawn_property_room("Old Town Family House", "old_town_house", Vector3(350.0, 0.0, 116.0), Vector3(94.0, 0.0, 40.0), Vector3(94.0, 0.95, 44.0), Color(0.58, 0.30, 0.18), false)

func _spawn_property_room(display_name: String, property_id: String, anchor: Vector3, street_door: Vector3, street_return: Vector3, accent: Color, waterfront_style: bool) -> void:
	_spawn_home_customizer(property_id, display_name, anchor)
	var floor_color := Color(0.30, 0.34, 0.35) if waterfront_style else Color(0.40, 0.32, 0.25)
	var wall_color := Color(0.65, 0.73, 0.74) if waterfront_style else Color(0.78, 0.66, 0.51)
	_home_box(self, Vector3(14.0, 0.25, 12.0), anchor + Vector3(0.0, -0.16, 0.0), floor_color)
	_home_box(self, Vector3(14.0, 3.8, 0.3), anchor + Vector3(0.0, 1.9, -6.0), wall_color)
	_home_box(self, Vector3(0.3, 3.8, 12.0), anchor + Vector3(-7.0, 1.9, 0.0), wall_color)
	_home_box(self, Vector3(0.3, 3.8, 12.0), anchor + Vector3(7.0, 1.9, 0.0), wall_color)
	_home_box(self, Vector3(14.0, 0.25, 0.3), anchor + Vector3(0.0, 3.8, -6.0), Color(0.12, 0.16, 0.18))
	_add_collision_box(Vector3(14.0,0.3,12.0), anchor + Vector3(0.0,-0.16,0.0))
	_add_collision_box(Vector3(14.0,3.8,0.3), anchor + Vector3(0.0,1.9,-6.0))
	_add_collision_box(Vector3(0.3,3.8,12.0), anchor + Vector3(-7.0,1.9,0.0))
	_add_collision_box(Vector3(0.3,3.8,12.0), anchor + Vector3(7.0,1.9,0.0))
	# Each home gets a distinct layout rather than a cloned empty shell.
	_home_box(self, Vector3(3.0, 0.48, 2.0), anchor + Vector3(-3.8, 0.42, -1.8), accent)
	_home_box(self, Vector3(2.8, 0.18, 1.9), anchor + Vector3(-3.8, 0.76, -1.8), Color(0.82,0.79,0.69))
	_home_box(self, Vector3(1.2, 2.3, 0.8), anchor + Vector3(5.3, 1.15, -2.5), Color(0.34,0.24,0.17))
	_home_box(self, Vector3(3.2, 0.5, 1.1), anchor + Vector3(3.5, 0.45, 2.0), accent.darkened(0.25))
	_home_box(self, Vector3(1.8, 0.18, 1.8), anchor + Vector3(0.0, 0.9, 1.0), Color(0.42,0.28,0.17))
	for chair_x in [-1.1, 1.1]:
		_home_box(self, Vector3(0.55,0.75,0.55), anchor + Vector3(chair_x,0.38,2.2), accent.darkened(0.15))
	var sign := Label3D.new()
	sign.text = display_name.to_upper()
	sign.position = anchor + Vector3(0.0, 2.95, -5.72)
	sign.font_size = 22
	sign.outline_size = 6
	sign.modulate = Color(1.0,0.94,0.78)
	add_child(sign)
	var entrance := Node3D.new()
	entrance.name = property_id + "_Entrance"
	entrance.set_script(load("res://scripts/owned_property_entry.gd"))
	entrance.set("property_id", property_id)
	entrance.set("display_name", display_name)
	entrance.set("destination_position", anchor + Vector3(0.0,0.2,3.7))
	entrance.set("return_position", street_return)
	entrance.position = street_door
	add_child(entrance)
	var street_sign := Label3D.new()
	street_sign.text = display_name.to_upper() + "\\nPRIVATE RESIDENCE"
	street_sign.position = street_door + Vector3(0.0,2.4,-1.4)
	street_sign.font_size = 17
	street_sign.outline_size = 5
	street_sign.modulate = Color(0.94,0.83,0.58)
	add_child(street_sign)
	var exit_point := Node3D.new()
	exit_point.name = property_id + "_Exit"
	exit_point.set_script(load("res://scripts/owned_property_entry.gd"))
	exit_point.set("property_id", property_id)
	exit_point.set("display_name", display_name)
	exit_point.set("is_exit", true)
	exit_point.set("destination_position", anchor + Vector3(0.0,0.2,3.7))
	exit_point.set("return_position", street_return)
	exit_point.position = anchor + Vector3(0.0,0.0,3.7)
	add_child(exit_point)

func _spawn_harbour_ferry_terminals() -> void:
	# Two walk-up piers provide a paid passenger connection across the harbour.
	var terminal_specs: Array[Dictionary] = [
		{"node_name":"MarinaFerryTerminal", "terminal_name":"Marina Beach Ferry Pier", "destination":"East Harbour Ferry Pier", "position":Vector3(-82.0, 0.0, -80.0), "destination_position":Vector3(105.0, 0.0, 74.0), "deck":Color(0.42, 0.29, 0.18), "roof":Color(0.12, 0.34, 0.42)},
		{"node_name":"EastHarbourFerryTerminal", "terminal_name":"East Harbour Ferry Pier", "destination":"Marina Beach Ferry Pier", "position":Vector3(105.0, 0.0, 74.0), "destination_position":Vector3(-82.0, 0.0, -80.0), "deck":Color(0.42, 0.29, 0.18), "roof":Color(0.12, 0.34, 0.42)}
	]
	for spec in terminal_specs:
		var pier := Node3D.new()
		pier.name = str(spec["node_name"])
		pier.position = spec["position"]
		pier.set_script(HARBOUR_FERRY_SCRIPT)
		pier.set("terminal_name", str(spec["terminal_name"]))
		pier.set("destination_name", str(spec["destination"]))
		pier.set("destination_position", spec["destination_position"])
		pier.set("one_way_fare", 40)
		add_child(pier)
		_box(pier, Vector3(8.0, 0.28, 5.0), Vector3(0.0, 0.0, 0.0), spec["deck"])
		for post_x in [-3.5, 3.5]:
			for post_z in [-1.9, 1.9]:
				_box(pier, Vector3(0.22, 1.7, 0.22), Vector3(post_x, 0.85, post_z), Color(0.28, 0.2, 0.14))
		_box(pier, Vector3(8.4, 0.2, 5.4), Vector3(0.0, 2.0, 0.0), spec["roof"])
		_box(pier, Vector3(5.2, 0.42, 0.7), Vector3(0.0, 0.48, 1.1), Color(0.28, 0.2, 0.14))
		var sign := Label3D.new()
		sign.text = "%s\\nFERRY · ₹40 ONE WAY" % str(spec["terminal_name"]).to_upper()
		sign.position = Vector3(0.0, 1.55, -2.48)
		sign.font_size = 22
		sign.outline_size = 6
		sign.modulate = Color(1.0, 0.94, 0.78)
		pier.add_child(sign)
		# A compact moored passenger launch makes the terminal readable from the shore.
		var boat := Node3D.new()
		boat.name = "HarbourPassengerLaunch"
		boat.position = Vector3(5.8, 0.15, 0.2)
		pier.add_child(boat)
		_box(boat, Vector3(2.2, 0.42, 5.2), Vector3(0.0, 0.0, 0.0), Color(0.12, 0.22, 0.28))
		_box(boat, Vector3(1.5, 0.75, 1.8), Vector3(0.0, 0.55, -0.25), Color(0.82, 0.82, 0.72))
		_box(boat, Vector3(1.7, 0.12, 1.95), Vector3(0.0, 0.98, -0.25), Color(0.72, 0.16, 0.1))

func _spawn_harbour_fish_auction() -> void:
	# A small working auction counter extends the existing Marina fish-market lane.
	var auction := Node3D.new()
	auction.name = "HarbourFishAuction"
	auction.set_script(HARBOUR_FISH_AUCTION_SCRIPT)
	auction.set("catch_price", 85)
	auction.set("resale_price", 110)
	auction.position = Vector3(70.0, 0.0, 18.0)
	add_child(auction)
	# A simple weighing scale and ice boxes make the auction counter recognisable.
	_box(auction, Vector3(0.85, 0.12, 0.85), Vector3(2.1, 1.72, -0.35), Color(0.62, 0.65, 0.62))
	_box(auction, Vector3(0.12, 0.48, 0.12), Vector3(2.1, 1.42, -0.35), Color(0.42, 0.45, 0.44))
	_box(auction, Vector3(1.35, 0.72, 1.0), Vector3(-2.25, 0.38, 1.85), Color(0.72, 0.78, 0.76))
	_box(auction, Vector3(1.35, 0.16, 1.0), Vector3(-2.25, 0.82, 1.85), Color(0.12, 0.32, 0.38))

func _spawn_harbour_fishing_spot() -> void:
	# A walk-up fishing jetty on the Marina shoreline, close to the harbour market.
	var fishing_spot := Node3D.new()
	fishing_spot.name = "MarinaHarbourFishingJetty"
	fishing_spot.set_script(HARBOUR_FISHING_SPOT_SCRIPT)
	fishing_spot.set("catch_cooldown_seconds", 12.0)
	fishing_spot.set("stamina_cost", 8.0)
	fishing_spot.position = Vector3(-58.0, 0.0, -83.0)
	add_child(fishing_spot)

func _spawn_harbour_seafood_delivery() -> void:
	# Bulk seafood counter beside the existing Marina fish-market and auction lane.
	var depot := Node3D.new()
	depot.name = "HarbourSeafoodSupplyDepot"
	depot.set_script(HARBOUR_SEAFOOD_DELIVERY_SCRIPT)
	depot.set("required_fish", 3)
	depot.set("delivery_reward", 390)
	depot.position = Vector3(88.0, 0.0, 18.0)
	add_child(depot)

func _spawn_coastal_seafood_restaurant() -> void:
	# A small local seafood restaurant extends the working Marina market strip.
	var restaurant := Node3D.new()
	restaurant.name = "AnithasCoastalKitchen"
	restaurant.set_script(COASTAL_SEAFOOD_RESTAURANT_SCRIPT)
	restaurant.set("serving_reward", 175)
	restaurant.position = Vector3(100.0, 0.0, 18.0)
	add_child(restaurant)

func _spawn_city_entertainment_stage() -> void:
	var venue := Node3D.new()
	venue.name = "MarinaOpenAirAmphitheatre"
	venue.set_script(load("res://scripts/city_entertainment_stage.gd"))
	venue.position = Vector3(132.0, 0.0, -52.0)
	add_child(venue)


func _build_old_town_public_realm() -> void:
	# A compact neighbourhood square gives the Old Town ferry approach a
	# recognisable civic meeting point without adding expensive scene systems.
	var square := Node3D.new()
	square.name = "OldTownFerrySquare"
	square.position = Vector3(137.0, 0.0, 108.0)
	add_child(square)
	_box(square, Vector3(20.0, 0.12, 14.0), Vector3.ZERO, Color(0.43, 0.40, 0.34))
	_box(square, Vector3(18.8, 0.05, 12.8), Vector3(0.0, 0.09, 0.0), Color(0.55, 0.50, 0.41))
	# Perimeter kerbs and a clear pedestrian approach.
	for side in [-1.0, 1.0]:
		_box(square, Vector3(20.0, 0.22, 0.32), Vector3(0.0, 0.14, side * 7.0), Color(0.68, 0.64, 0.54))
		_box(square, Vector3(0.32, 0.22, 14.0), Vector3(side * 10.0, 0.14, 0.0), Color(0.68, 0.64, 0.54))
	# Local wayfinding board facing the incoming road.
	var signpost := Node3D.new()
	signpost.name = "OldTownFerryWayfinding"
	signpost.position = Vector3(0.0, 0.0, -5.4)
	square.add_child(signpost)
	_box(signpost, Vector3(0.22, 2.8, 0.22), Vector3(0.0, 1.4, 0.0), Color(0.18, 0.22, 0.20))
	_box(signpost, Vector3(5.8, 1.35, 0.18), Vector3(0.0, 2.55, -0.05), Color(0.16, 0.29, 0.27))
	var heading := Label3D.new()
	heading.text = "OLD TOWN"
	heading.position = Vector3(0.0, 2.82, -0.16)
	heading.font_size = 30
	heading.outline_size = 7
	heading.modulate = Color(1.0, 0.91, 0.69)
	signpost.add_child(heading)
	var destinations := Label3D.new()
	destinations.text = "FERRY DEPOT  •  CAFE  •  EAST HARBOUR"
	destinations.position = Vector3(0.0, 2.25, -0.16)
	destinations.font_size = 13
	destinations.outline_size = 4
	destinations.modulate = Color(0.92, 0.88, 0.75)
	signpost.add_child(destinations)
	# Two shaded seating bays and planted edges create a useful waiting area.
	for bench_x in [-6.2, 6.2]:
		_box(square, Vector3(3.4, 0.18, 0.72), Vector3(bench_x, 0.62, 2.4), Color(0.36, 0.23, 0.14))
		for leg_x in [-1.25, 1.25]:
			_box(square, Vector3(0.16, 0.58, 0.16), Vector3(bench_x + leg_x, 0.31, 2.4), Color(0.18, 0.20, 0.19))
		_box(square, Vector3(3.4, 0.72, 0.16), Vector3(bench_x, 1.02, 2.72), Color(0.30, 0.20, 0.13))
	for planter_x in [-8.5, 8.5]:
		_box(square, Vector3(1.8, 0.48, 1.8), Vector3(planter_x, 0.24, -2.2), Color(0.37, 0.29, 0.22))
		var shrub := MeshInstance3D.new()
		var shrub_mesh := SphereMesh.new()
		shrub_mesh.radius = 0.72
		shrub_mesh.height = 1.05
		shrub.mesh = shrub_mesh
		shrub.position = Vector3(planter_x, 1.05, -2.2)
		shrub.material_override = _material(Color(0.16, 0.36, 0.20))
		square.add_child(shrub)
	# A small Old Town chaya stall gives the new square a usable local stop.
	var tea_stall := Node3D.new()
	tea_stall.name = "OldTownChayaStall"
	tea_stall.position = Vector3(0.0, 0.0, 4.6)
	square.add_child(tea_stall)
	_box(tea_stall, Vector3(5.0, 0.18, 2.0), Vector3(0.0, 0.1, 0.0), Color(0.34, 0.24, 0.16))
	_box(tea_stall, Vector3(5.2, 0.18, 2.2), Vector3(0.0, 2.65, 0.0), Color(0.66, 0.19, 0.12))
	for post_x in [-2.35, 2.35]:
		_box(tea_stall, Vector3(0.14, 2.55, 0.14), Vector3(post_x, 1.32, 0.0), Color(0.22, 0.22, 0.19))
	var tea_sign := Label3D.new()
	tea_sign.text = "OLD TOWN CHAYA"
	tea_sign.position = Vector3(0.0, 2.12, -1.12)
	tea_sign.font_size = 23
	tea_sign.outline_size = 6
	tea_sign.modulate = Color(1.0, 0.91, 0.72)
	tea_stall.add_child(tea_sign)
	var vendor := Node3D.new()
	vendor.name = "OldTownSquareTeaVendor"
	vendor.set_script(MARKET_VENDOR_SCRIPT)
	vendor.set("vendor_name", "Salim · Chaya Kada")
	vendor.set("greeting", "Welcome to Old Town! Fresh chaya, pazham pori and a quiet seat while you wait for the ferry.")
	vendor.set("follow_up", "The ferry crew says a new passenger service may soon connect the outer coast.")
	vendor.set("shop_category", "food")
	vendor.set("market_label", "OLD TOWN CHAYA KADA")
	vendor.position = Vector3(0.0, 0.0, -0.65)
	tea_stall.add_child(vendor)
	# A staffed auto-rickshaw point gives the square a practical link back to Marina.
	var auto_stand := Node3D.new()
	auto_stand.name = "OldTownAutoRickshawStand"
	auto_stand.position = Vector3(6.8, 0.0, 1.0)
	auto_stand.set_script(AUTO_RICKSHAW_STAND_SCRIPT)
	auto_stand.set("stand_name", "Old Town Auto Stand")
	auto_stand.set("destination_name", "Marina Central")
	auto_stand.set("destination_position", Vector3(36.0, 0.0, 10.0))
	auto_stand.set("fare", 45)
	square.add_child(auto_stand)
	_box(auto_stand, Vector3(3.8, 0.16, 2.4), Vector3(0.0, 2.45, 0.0), Color(0.12, 0.34, 0.27))
	for post_x in [-1.65, 1.65]:
		_box(auto_stand, Vector3(0.12, 2.35, 0.12), Vector3(post_x, 1.18, 0.0), Color(0.20, 0.22, 0.19))
	var auto_sign := Label3D.new()
	auto_sign.text = "OLD TOWN AUTO STAND\\nMARINA ₹45"
	auto_sign.position = Vector3(0.0, 2.0, -1.25)
	auto_sign.font_size = 18
	auto_sign.outline_size = 5
	auto_sign.modulate = Color(1.0, 0.91, 0.72)
	auto_stand.add_child(auto_sign)
	# Parked three-wheeler prop beside the stand.
	var parked_auto := Node3D.new()
	parked_auto.name = "OldTownParkedAutoRickshaw"
	parked_auto.position = Vector3(-2.7, 0.0, 1.5)
	square.add_child(parked_auto)
	_box(parked_auto, Vector3(1.55, 0.82, 2.25), Vector3(0.0, 0.72, 0.0), Color(0.10, 0.38, 0.22))
	_box(parked_auto, Vector3(1.48, 0.62, 1.45), Vector3(0.0, 1.42, 0.12), Color(0.08, 0.13, 0.14))
	_box(parked_auto, Vector3(1.62, 0.18, 2.35), Vector3(0.0, 1.08, 0.0), Color(0.82, 0.68, 0.12))
	# Warm, low-energy lamps keep the square readable after sunset.
	for lamp_x in [-8.0, 8.0]:
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.07
		pole_mesh.bottom_radius = 0.11
		pole_mesh.height = 4.6
		pole.mesh = pole_mesh
		pole.position = Vector3(lamp_x, 2.3, 5.0)
		pole.material_override = _material(Color(0.18, 0.20, 0.19))
		square.add_child(pole)
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(lamp_x, 4.5, 5.0)
		lamp.light_color = Color(1.0, 0.72, 0.44)
		lamp.light_energy = 0.48
		lamp.omni_range = 8.0
		square.add_child(lamp)
		world_street_lights.append(lamp)


func _spawn_old_town_pedestrians() -> void:
	# Lightly populated walking loops keep the new square lively without
	# crowding its narrow seating and shop-front areas.
	var routes: Array[Array] = [
		[Vector3(129.0, 0.0, 105.0), Vector3(133.0, 0.0, 102.5), Vector3(137.0, 0.0, 102.5), Vector3(141.0, 0.0, 105.0), Vector3(129.0, 0.0, 105.0)],
		[Vector3(145.0, 0.0, 110.0), Vector3(142.0, 0.0, 114.0), Vector3(135.0, 0.0, 114.0), Vector3(130.0, 0.0, 111.0), Vector3(145.0, 0.0, 110.0)],
		[Vector3(131.0, 0.0, 99.5), Vector3(136.0, 0.0, 99.5), Vector3(143.0, 0.0, 100.0), Vector3(131.0, 0.0, 99.5)]
	]
	var colors: Array[Color] = [
		Color(0.18, 0.38, 0.56),
		Color(0.62, 0.28, 0.16),
		Color(0.24, 0.43, 0.30)
	]
	for i in range(routes.size()):
		var pedestrian := Node3D.new()
		pedestrian.name = "OldTownSquarePedestrian_%02d" % (i + 1)
		pedestrian.set_script(PEDESTRIAN_SCRIPT)
		pedestrian.set("route", routes[i])
		pedestrian.set("walk_speed", 0.72 + float(i) * 0.09)
		pedestrian.set("routine_profile", "market")
		pedestrian.set("shirt_color", colors[i])
		add_child(pedestrian)

	# A local shopper pauses near Salim's counter before continuing around the square.
	var shopper := Node3D.new()
	shopper.name = "OldTownChayaShopper"
	shopper.set_script(PEDESTRIAN_SCRIPT)
	shopper.set("route", [
		Vector3(132.5, 0.0, 109.0),
		Vector3(135.0, 0.0, 109.0),
		Vector3(139.0, 0.0, 109.0),
		Vector3(132.5, 0.0, 109.0)
	])
	shopper.set("walk_speed", 0.68)
	shopper.set("routine_profile", "market")
	shopper.set("shirt_color", Color(0.62, 0.46, 0.20))
	shopper.set("market_browse_waypoint_indices", [1, 2])
	shopper.set("market_browse_look_target", Vector3(137.0, 1.0, 112.0))
	shopper.set("market_browse_duration", 4.5)
	add_child(shopper)


func _spawn_old_town_bus_stop() -> void:
	# A compact feeder service connects the ferry square to East Harbour.
	var bus := Node3D.new()
	bus.name = "OldTownFeederBus"
	bus.set_script(CITY_BUS_SCRIPT)
	bus.set("route", [
		Vector3(108.0, 0.12, 91.0),
		Vector3(119.0, 0.12, 91.0),
		Vector3(137.0, 0.12, 91.0),
		Vector3(153.0, 0.12, 91.0),
		Vector3(137.0, 0.12, 91.0),
		Vector3(119.0, 0.12, 91.0)
	])
	bus.set("cruise_speed", 4.2)
	bus.set("paint_color", Color(0.12, 0.34, 0.52))
	bus.set("destination", "OLD TOWN - EAST HARBOUR")
	bus.set("route_start_progress", 0.18)
	add_child(bus)

	var shelter := Node3D.new()
	shelter.name = "OldTownFeederBusShelter"
	shelter.position = Vector3(137.0, 0.0, 99.0)
	add_child(shelter)
	for post_x in [-1.8, 1.8]:
		_box(shelter, Vector3(0.12, 2.15, 0.12), Vector3(post_x, 1.08, 0.0), Color(0.12, 0.22, 0.24))
		_box(shelter, Vector3(0.07, 1.55, 2.0), Vector3(post_x, 0.95, 0.0), Color(0.22, 0.38, 0.40))
	_box(shelter, Vector3(4.2, 0.18, 2.5), Vector3(0.0, 2.18, 0.0), Color(0.18, 0.27, 0.28))
	_box(shelter, Vector3(2.6, 0.38, 0.55), Vector3(0.0, 0.48, 0.62), Color(0.36, 0.25, 0.16))
	var board := Label3D.new()
	board.name = "OldTownFeederArrivalBoard"
	board.text = "ROUTE 02  ·  OLD TOWN\nEAST HARBOUR FEEDER"
	board.position = Vector3(0.0, 1.68, -1.22)
	board.font_size = 16
	board.outline_size = 5
	board.modulate = Color(0.76, 0.94, 0.82)
	shelter.add_child(board)

	var stop := Node3D.new()
	stop.name = "OldTownFeederBusStopInteraction"
	stop.set_script(BUS_STOP_SCRIPT)
	stop.set("route_name", "ROUTE 02")
	stop.set("destination", "OLD TOWN")
	stop.set("route_stops", "Old Town Ferry Square → East Harbour → Old Town Ferry Square")
	stop.set("bus_node_name", "OldTownFeederBus")
	stop.set("service_note", "Route 02 · Old Town Ferry Square to East Harbour.")
	stop.set("arrival_board_name", "OldTownFeederArrivalBoard")
	stop.position = Vector3(137.0, 0.0, 99.0)
	add_child(stop)

	var commuter := Node3D.new()
	commuter.name = "OldTownFeederCommuter"
	commuter.set_script(PEDESTRIAN_SCRIPT)
	commuter.set("route", [Vector3(135.5, 0.0, 100.8), Vector3(135.8, 0.0, 100.8), Vector3(135.5, 0.0, 100.8)])
	commuter.set("walk_speed", 0.82)
	commuter.set("shirt_color", Color(0.62, 0.28, 0.14))
	commuter.set("bus_stop_commuter", true)
	commuter.set("routine_profile", "commuter")
	commuter.set("bus_node_name", "OldTownFeederBus")
	commuter.set("bus_stop_position", Vector3(137.0, 0.0, 99.0))
	commuter.set("queue_slot_position", Vector3(135.5, 0.0, 100.8))
	commuter.set("curb_wait_position", Vector3(135.5, 0.0, 96.8))
	add_child(commuter)

	# A second local passenger gives Route 02 a small, orderly queue at the square.
	var second_commuter := Node3D.new()
	second_commuter.name = "OldTownFeederCommuter_02"
	second_commuter.set_script(PEDESTRIAN_SCRIPT)
	second_commuter.set("route", [Vector3(138.5, 0.0, 101.2), Vector3(138.8, 0.0, 101.2), Vector3(138.5, 0.0, 101.2)])
	second_commuter.set("walk_speed", 0.76)
	second_commuter.set("shirt_color", Color(0.22, 0.42, 0.36))
	second_commuter.set("bus_stop_commuter", true)
	second_commuter.set("routine_profile", "commuter")
	second_commuter.set("bus_node_name", "OldTownFeederBus")
	second_commuter.set("bus_stop_position", Vector3(137.0, 0.0, 99.0))
	second_commuter.set("queue_slot_position", Vector3(138.5, 0.0, 101.2))
	second_commuter.set("curb_wait_position", Vector3(138.5, 0.0, 96.8))
	add_child(second_commuter)

