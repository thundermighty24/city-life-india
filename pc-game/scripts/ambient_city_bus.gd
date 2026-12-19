extends Node3D
class_name AmbientCityBus

const CAMERA_OCCLUDER_SCRIPT = preload("res://scripts/ambient_camera_occluder.gd")

@export var route: Array = []
@export var cruise_speed: float = 5.5
@export var paint_color: Color = Color(0.78, 0.18, 0.08)
@export var destination: String = "MARINA - CENTRAL"
@export_range(0.0, 0.95, 0.01) var route_start_progress: float = 0.0

var target_index := 1
var stop_dwell_remaining := 0.0
var stop_dwell_duration := 3.5
var brake_material: StandardMaterial3D
var passenger_doors: Array[MeshInstance3D] = []
var door_closed_positions: Array[Vector3] = []
var door_open_positions: Array[Vector3] = []
var wheels: Array[MeshInstance3D] = []
var lamps: Array[StandardMaterial3D] = []
var beams: Array[SpotLight3D] = []
var visual: Node3D
var passenger_player: Node3D
var career_driver: CharacterBody3D
var career_camera: Camera3D
var previous_career_camera: Camera3D
var career_speed := 0.0
var career_steering := 0.0
var current_traffic_speed := 0.0
var yield_refresh_timer := 0.0
var cached_player_yield_factor := 1.0
var cached_pedestrian_yield_factor := 1.0
var cached_following_yield_factor := 1.0
var cached_signal_yield_factor := 1.0
var cached_city_speed_factor := 1.0
var passenger_offset := Vector3(0, 1.05, 0.75)
var commuter_nodes: Array[Node3D] = []
var commuter_heads: Array[Node3D] = []
var commuter_base_positions: Array[Vector3] = []
var commuter_phases: Array[float] = []
var autonomous_passengers: Array[Dictionary] = []
var current_route_stop_index := -1
var was_stopped := false
var commuter_reaction_time := 0.0
var commuter_reaction_strength := 0.0
const PASSENGER_DOOR_POSITION := Vector3(1.42, 0.22, -0.92)
const PASSENGER_ANIMATION_DURATION := 0.75
var autonomous_seat_positions: Array[Vector3] = [
	Vector3(-0.38, 0.9, -2.25),
	Vector3(0.38, 0.9, -0.85),
	Vector3(-0.38, 0.9, 0.55),
	Vector3(0.38, 0.9, 1.95)
]
const AUTONOMOUS_PASSENGER_LIMIT := 4

func _ready() -> void:
	add_to_group("ambient_traffic")
	add_to_group("city_bus")
	add_to_group("story_interactable")
	_build_bus()
	_add_camera_occluder(Vector3(2.55, 3.35, 7.95), 1.72)
	if route.size() > 1:
		global_position = route[0].lerp(route[1], route_start_progress)
		target_index = 1

func _mat(color: Color, roughness: float = 0.72) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.roughness = roughness
	return m

func _box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = material
	parent.add_child(node)
	return node

func _add_camera_occluder(bounds_size: Vector3, center_height: float) -> void:
	var occluder := AnimatableBody3D.new()
	occluder.name = "CameraOccluder"
	occluder.set_script(CAMERA_OCCLUDER_SCRIPT)
	occluder.set("bounds_size", bounds_size)
	occluder.set("center_height", center_height)
	add_child(occluder)


func _build_bus() -> void:
	visual = Node3D.new()
	add_child(visual)
	var body := _mat(paint_color, 0.42)
	var cream := _mat(Color(0.92, 0.83, 0.61))
	var glass := _mat(Color(0.09, 0.2, 0.25), 0.22)
	var rubber := _mat(Color(0.025, 0.028, 0.03))
	var metal := _mat(Color(0.42, 0.45, 0.44), 0.3)
	# Long single-decker body, front cabin and contrasting lower skirt.
	_box(visual, Vector3(2.35, 2.55, 7.4), Vector3(0, 1.72, 0.05), body)
	_box(visual, Vector3(2.38, 0.38, 7.42), Vector3(0, 0.62, 0.05), cream)
	_box(visual, Vector3(2.34, 0.22, 7.42), Vector3(0, 2.96, 0.05), cream)
	# Passenger windows on both sides with visible pillars.
	for side in [-1.0, 1.0]:
		for z in [-2.65, -1.55, -0.45, 0.65, 1.75, 2.75]:
			_box(visual, Vector3(0.055, 0.88, 0.88), Vector3(side * 1.19, 2.12, z), glass)
			_box(visual, Vector3(0.07, 0.98, 0.08), Vector3(side * 1.22, 2.12, z - 0.5), metal)
		_box(visual, Vector3(0.07, 0.12, 6.8), Vector3(side * 1.22, 1.52, 0.05), cream)
	# Front windscreen, destination board and rear glass.
	_box(visual, Vector3(1.85, 1.02, 0.07), Vector3(0, 2.22, -3.68), glass)
	_box(visual, Vector3(1.45, 0.32, 0.08), Vector3(0, 2.94, -3.72), _mat(Color(0.025, 0.04, 0.035)))
	var board := Label3D.new()
	board.text = destination
	board.position = Vector3(0, 2.94, -3.79)
	board.font_size = 22
	board.outline_size = 5
	board.modulate = Color(1.0, 0.82, 0.28)
	visual.add_child(board)
	_box(visual, Vector3(1.85, 1.02, 0.07), Vector3(0, 2.22, 3.75), glass)
	# Bumpers, grille, mirrors and front lamps.
	_box(visual, Vector3(2.4, 0.2, 0.22), Vector3(0, 0.68, -3.82), metal)
	_box(visual, Vector3(1.0, 0.5, 0.08), Vector3(0, 1.18, -3.79), metal)
	for y in range(4):
		_box(visual, Vector3(0.9, 0.025, 0.04), Vector3(0, 1.02 + float(y) * 0.1, -3.85), rubber)
	for side in [-1.0, 1.0]:
		_box(visual, Vector3(0.22, 0.16, 0.1), Vector3(side * 0.92, 1.18, -3.84), cream)
		_box(visual, Vector3(0.12, 0.42, 0.12), Vector3(side * 1.28, 2.48, -3.05), metal)
		_box(visual, Vector3(0.24, 0.16, 0.12), Vector3(side * 1.37, 2.65, -3.05), glass)
	# Three axles / six wheels with metallic hubs.
	for z in [-2.45, 0.0, 2.55]:
		for side in [-1.0, 1.0]:
			var wheel := MeshInstance3D.new()
			var wm := CylinderMesh.new()
			wm.top_radius = 0.48
			wm.bottom_radius = 0.48
			wm.height = 0.22
			wheel.mesh = wm
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(side * 1.18, 0.48, z)
			wheel.material_override = rubber
			visual.add_child(wheel)
			wheels.append(wheel)
			var hub := MeshInstance3D.new()
			var hm := CylinderMesh.new()
			hm.top_radius = 0.2
			hm.bottom_radius = 0.2
			hm.height = 0.235
			hub.mesh = hm
			hub.rotation.z = PI * 0.5
			hub.position = Vector3(side * 1.18, 0.48, z)
			hub.material_override = metal
			visual.add_child(hub)
	# Right-side passenger entrance panels animate open while the bus waits.
	for panel_index in range(2):
		var door := MeshInstance3D.new()
		var door_mesh := BoxMesh.new()
		door_mesh.size = Vector3(0.065, 0.88, 0.38)
		door.mesh = door_mesh
		door.position = Vector3(1.205, 1.25, -0.92 + float(panel_index) * 0.4)
		door.material_override = glass
		visual.add_child(door)
		passenger_doors.append(door)
		door_closed_positions.append(door.position)
		door_open_positions.append(door.position + Vector3(0, 0, -0.2 if panel_index == 0 else 0.2))
	# Roof ventilation pods and route number panel.
	_box(visual, Vector3(0.9, 0.16, 1.3), Vector3(0, 3.1, 0.5), cream)
	var route_label := Label3D.new()
	route_label.text = "CITY SERVICE"
	route_label.position = Vector3(0, 3.25, 0.6)
	route_label.font_size = 14
	route_label.modulate = Color(0.95, 0.88, 0.7)
	visual.add_child(route_label)
	_build_passenger_visuals()
	var head_mat := _mat(Color(1.0, 0.86, 0.56))
	head_mat.emission_enabled = true
	head_mat.emission = Color(1.0, 0.7, 0.3)
	head_mat.emission_energy_multiplier = 0.0
	lamps.append(head_mat)
	for side in [-1.0, 1.0]:
		_box(visual, Vector3(0.28, 0.22, 0.08), Vector3(side * 0.82, 1.05, -3.86), head_mat)
		var beam := SpotLight3D.new()
		beam.position = Vector3(side * 0.82, 1.08, -3.9)
		beam.light_color = Color(1.0, 0.84, 0.58)
		beam.light_energy = 0.0
		beam.spot_range = 28.0
		beam.spot_angle = 34.0
		beam.shadow_enabled = false
		visual.add_child(beam)
		beams.append(beam)
	var tail_mat := _mat(Color(0.65, 0.025, 0.018))
	tail_mat.emission_enabled = true
	brake_material = tail_mat
	tail_mat.emission = Color(0.6, 0.01, 0.01)
	tail_mat.emission_energy_multiplier = 0.0
	lamps.append(tail_mat)
	for side in [-1.0, 1.0]:
		_box(visual, Vector3(0.28, 0.22, 0.08), Vector3(side * 0.82, 1.05, 3.84), tail_mat)

func _process(delta: float) -> void:
	# If the driver node is removed during play, release the temporary driver camera
	# and return the bus to ambient service instead of leaving a stale camera active.
	if not is_instance_valid(career_driver) and is_instance_valid(career_camera):
		career_camera.queue_free()
		career_camera = null
		if is_instance_valid(previous_career_camera):
			previous_career_camera.make_current()
		previous_career_camera = null
		career_speed = 0.0
	_update_autonomous_passenger_animations(delta)
	if is_instance_valid(career_driver):
		_process_career_driving(delta)
		return
	# Subtle idle motion keeps the seated commuters from looking like static props.
	var idle_time := float(Time.get_ticks_msec()) * 0.001
	for i in range(commuter_nodes.size()):
		var commuter := commuter_nodes[i]
		if is_instance_valid(commuter):
			var phase := idle_time * 1.35 + commuter_phases[i]
			commuter.position = commuter_base_positions[i] + Vector3(0.0, sin(phase) * 0.025, 0.0)
			commuter.rotation.y = sin(phase * 0.7) * 0.045
			var reaction_envelope := 0.0
			if commuter_reaction_time > 0.0:
				reaction_envelope = sin((1.0 - commuter_reaction_time / 0.6) * PI)
			commuter.rotation.x = commuter_reaction_strength * reaction_envelope
			# Seated riders occasionally glance toward the windows, then settle back.
			if i < commuter_heads.size() and is_instance_valid(commuter_heads[i]):
				var window_glance := sin(idle_time * 0.32 + commuter_phases[i] * 1.8)
				commuter_heads[i].rotation.y = window_glance * 0.22
				commuter_heads[i].rotation.x = sin(phase * 0.45) * 0.035
	if route.size() < 2:
		return
	var stopped := stop_dwell_remaining > 0.0
	if was_stopped and not stopped:
		# A gentle backward lean marks the bus pulling away from the stop.
		commuter_reaction_time = 0.6
		commuter_reaction_strength = -0.42
	was_stopped = stopped
	commuter_reaction_time = maxf(0.0, commuter_reaction_time - delta)
	if stopped:
		stop_dwell_remaining = maxf(0.0, stop_dwell_remaining - delta)
	if brake_material:
		brake_material.emission_energy_multiplier = 0.9 if stopped else 0.0
	for i in range(passenger_doors.size()):
		var door_target := door_open_positions[i] if stopped else door_closed_positions[i]
		passenger_doors[i].position = passenger_doors[i].position.lerp(door_target, minf(delta * 3.5, 1.0))
	if stopped:
		_update_passenger_position()
		return
	var target: Vector3 = route[target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 1.8:
		var reached_index := target_index
		target_index = (target_index + 1) % route.size()
		if _is_autonomous_passenger_stop(reached_index):
			current_route_stop_index = reached_index
			_service_autonomous_passengers(reached_index)
			stop_dwell_remaining = stop_dwell_duration
			# Seated riders brace subtly as the bus comes to a halt.
			commuter_reaction_time = 0.6
			commuter_reaction_strength = 0.58
		return
	var direction := offset.normalized()
	# Refresh safety checks at 8 Hz; bus movement remains frame-smooth.
	yield_refresh_timer -= delta
	if yield_refresh_timer <= 0.0:
		yield_refresh_timer = 0.12
		cached_pedestrian_yield_factor = _pedestrian_yield_factor()
		cached_player_yield_factor = _player_vehicle_yield_factor()
		cached_following_yield_factor = _traffic_following_yield_factor()
		var scene := get_tree().current_scene
		if is_instance_valid(scene) and scene.has_method("get_ambient_signal_speed_factor"):
			cached_signal_yield_factor = float(scene.call("get_ambient_signal_speed_factor", global_position, direction))
		else:
			cached_signal_yield_factor = 1.0
		if is_instance_valid(scene) and scene.has_method("get_ambient_traffic_speed_multiplier"):
			cached_city_speed_factor = clampf(float(scene.call("get_ambient_traffic_speed_multiplier")), 0.55, 1.0)
		else:
			cached_city_speed_factor = 1.0
	var traffic_speed := cruise_speed * minf(minf(minf(cached_pedestrian_yield_factor, cached_player_yield_factor), cached_following_yield_factor), cached_signal_yield_factor) * cached_city_speed_factor
	current_traffic_speed = traffic_speed
	global_position += direction * traffic_speed * delta
	var yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, yaw, minf(delta * 3.2, 1.0))
	for wheel in wheels:
		wheel.rotate_object_local(Vector3.UP, traffic_speed * delta / 0.48)
	visual.rotation.z = lerpf(visual.rotation.z, clampf(wrapf(yaw - rotation.y, -PI, PI) * -0.04, -0.025, 0.025), minf(delta * 2.0, 1.0))
	_update_passenger_position()


func _player_vehicle_yield_factor() -> float:
	# Give an actively driven player vehicle safe space around the city bus.
	var nearest_player_vehicle := INF
	for vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		if not is_instance_valid(vehicle):
			continue
		var active_driver: Variant = vehicle.get("driver")
		if not is_instance_valid(active_driver):
			continue
		var player_position: Vector3 = vehicle.global_position
		player_position.y = 0.0
		var bus_position := global_position
		bus_position.y = 0.0
		nearest_player_vehicle = minf(nearest_player_vehicle, bus_position.distance_to(player_position))
	if nearest_player_vehicle < 5.0:
		return 0.0
	if nearest_player_vehicle < 10.0:
		return 0.35
	return 1.0

func _pedestrian_yield_factor() -> float:
	# Stop the bus for pedestrians assigned to marked crossings.
	var closest_crossing_distance := INF
	for pedestrian in get_tree().get_nodes_in_group("ambient_pedestrians"):
		if not is_instance_valid(pedestrian):
			continue
		var crossing_targets: Array = pedestrian.get("traffic_crossing_target_indices")
		if crossing_targets.is_empty():
			continue
		var pedestrian_position: Vector3 = pedestrian.global_position
		pedestrian_position.y = 0.0
		var bus_position := global_position
		bus_position.y = 0.0
		closest_crossing_distance = minf(closest_crossing_distance, bus_position.distance_to(pedestrian_position))
	if closest_crossing_distance < 3.2:
		return 0.0
	if closest_crossing_distance < 7.0:
		return 0.3
	return 1.0


func begin_career_driving(player: CharacterBody3D) -> bool:
	if is_instance_valid(career_driver) or is_instance_valid(passenger_player) or not is_at_stop() or not is_instance_valid(player):
		return false
	# Do not let a player take a driver's seat while already riding another city bus.
	if player.get("is_on_city_bus") == true or is_instance_valid(player.get("riding_city_bus")):
		return false
	career_driver = player
	previous_career_camera = get_viewport().get_camera_3d()
	player.visible = false
	player.set_physics_process(false)
	player.set_process_unhandled_input(false)
	career_camera = Camera3D.new()
	career_camera.name = "BusDriverCamera"
	career_camera.position = Vector3(0.0, 5.2, 10.5)
	career_camera.rotation_degrees = Vector3(-18.0, 180.0, 0.0)
	career_camera.fov = 78.0
	add_child(career_camera)
	career_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("Route 01 driver: W accelerate · S reverse · A/D steer · Space brake · E exit")
	return true

func end_career_driving() -> void:
	if not is_instance_valid(career_driver):
		return
	var player := career_driver
	career_driver = null
	career_speed = 0.0
	if is_instance_valid(career_camera):
		career_camera.queue_free()
	career_camera = null
	if is_instance_valid(previous_career_camera):
		previous_career_camera.make_current()
	previous_career_camera = null
	player.global_position = global_position + global_basis.x * 2.6 + Vector3.UP * 0.15
	player.velocity = Vector3.ZERO
	player.visible = true
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	var player_camera := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if is_instance_valid(player_camera):
		player_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("You left the Route 01 driver's seat.")

func _unhandled_input(event: InputEvent) -> void:
	if not is_instance_valid(career_driver):
		return
	if event.is_action_pressed("interact"):
		end_career_driving()
	elif event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	elif event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED

func _process_career_driving(delta: float) -> void:
	var throttle := Input.get_action_strength("move_forward")
	var reverse := Input.get_action_strength("move_back")
	var braking := Input.is_action_pressed("jump")
	var target_speed := throttle * 13.0 - reverse * 5.0
	var response := 5.5
	if braking:
		target_speed = 0.0
		response = 10.0
	elif is_zero_approx(throttle) and is_zero_approx(reverse):
		target_speed = 0.0
		response = 2.0
	career_speed = move_toward(career_speed, target_speed, response * delta)
	var steer := Input.get_axis("move_left", "move_right")
	if absf(career_speed) > 0.15:
		rotate_y(-steer * 0.72 * signf(career_speed) * delta)
	var forward := -global_basis.z
	global_position += forward * career_speed * delta
	if stop_dwell_remaining > 0.0:
		stop_dwell_remaining = maxf(0.0, stop_dwell_remaining - delta)
	for i in range(passenger_doors.size()):
		var door_target := door_open_positions[i] if stop_dwell_remaining > 0.0 else door_closed_positions[i]
		passenger_doors[i].position = passenger_doors[i].position.lerp(door_target, minf(delta * 3.5, 1.0))
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("set_vehicle_speed"):
		hud.set_vehicle_speed(absf(career_speed) * 3.6)

func set_night_factor(night_factor: float) -> void:
	var brightness := clampf(night_factor, 0.0, 1.0)
	for beam in beams:
		if is_instance_valid(beam):
			beam.light_energy = brightness * 1.8
	for material in lamps:
		if is_instance_valid(material):
			material.emission_energy_multiplier = brightness * 1.4

func is_at_stop() -> bool:
	return stop_dwell_remaining > 0.15

func board_autonomous_commuter(commuter: Node3D) -> bool:
	if not is_at_stop() or not is_instance_valid(commuter):
		return false
	if autonomous_passengers.size() >= AUTONOMOUS_PASSENGER_LIMIT or not _is_autonomous_passenger_stop(current_route_stop_index):
		return false
	if autonomous_passengers.any(func(entry: Dictionary) -> bool: return entry.get("commuter") == commuter):
		return false
	if not commuter.has_method("begin_bus_trip"):
		return false
	var destination_stop := _get_autonomous_passenger_destination(current_route_stop_index)
	if destination_stop < 0:
		return false
	var seat_index := _find_available_autonomous_seat()
	if seat_index < 0:
		return false
	# Preserve the commuter's real curb position in bus-local space so the
	# boarding animation visibly crosses the gap instead of teleporting to the door.
	var curb_local_position := visual.to_local(commuter.global_position)
	commuter.call("begin_bus_trip")
	var old_parent := commuter.get_parent()
	if is_instance_valid(old_parent):
		old_parent.remove_child(commuter)
	visual.add_child(commuter)
	commuter.position = curb_local_position
	commuter.rotation = Vector3.ZERO
	autonomous_passengers.append({"commuter": commuter, "destination": destination_stop, "seat_index": seat_index, "phase": "boarding", "elapsed": 0.0, "from_position": curb_local_position, "to_position": PASSENGER_DOOR_POSITION})
	return true

func _is_autonomous_passenger_stop(stop_index: int) -> bool:
	# Only the three marked passenger stops on the feeder loop open the doors.
	# Validate the actual waypoint too: malformed route data must never become a boarding stop.
	if stop_index < 1 or stop_index > 3 or stop_index >= route.size():
		return false
	return route[stop_index] is Vector3

func _get_autonomous_passenger_destination(stop_index: int) -> int:
	# Route 02's three passenger stops form a loop: 1 → 2 → 3 → 1.
	match stop_index:
		1:
			return 2
		2:
			return 3
		3:
			return 1
		_:
			return -1

func _find_available_autonomous_seat() -> int:
	for seat_index in range(AUTONOMOUS_PASSENGER_LIMIT):
		var occupied := false
		for passenger in autonomous_passengers:
			if int(passenger.get("seat_index", -1)) == seat_index:
				occupied = true
				break
		if not occupied:
			return seat_index
	return -1

func _service_autonomous_passengers(stop_index: int) -> void:
	for i in range(autonomous_passengers.size() - 1, -1, -1):
		var passenger: Dictionary = autonomous_passengers[i]
		if int(passenger.get("destination", -1)) != stop_index or passenger.get("phase", "") == "exiting":
			continue
		var commuter := passenger.get("commuter") as Node3D
		if is_instance_valid(commuter):
			passenger["phase"] = "exiting"
			passenger["elapsed"] = 0.0
			passenger["from_position"] = commuter.position
			passenger["to_position"] = PASSENGER_DOOR_POSITION
			var exit_position: Vector3 = global_transform * Vector3(2.0, 0.0, -0.92)
			var sidewalk_outward := global_transform.basis.x
			sidewalk_outward.y = 0.0
			sidewalk_outward = sidewalk_outward.normalized()
			var route_forward := -global_transform.basis.z
			route_forward.y = 0.0
			route_forward = route_forward.normalized()
			passenger["exit_position"] = exit_position
			passenger["exit_route"] = [
				exit_position,
				exit_position + sidewalk_outward * 1.4,
				exit_position + sidewalk_outward * 1.4 + route_forward * 3.8
			]
			autonomous_passengers[i] = passenger
		else:
			autonomous_passengers.remove_at(i)

func _update_autonomous_passenger_animations(delta: float) -> void:
	for i in range(autonomous_passengers.size() - 1, -1, -1):
		var passenger: Dictionary = autonomous_passengers[i]
		var commuter := passenger.get("commuter") as Node3D
		if not is_instance_valid(commuter):
			autonomous_passengers.remove_at(i)
			continue
		var phase := String(passenger.get("phase", "seated"))
		if phase != "boarding" and phase != "exiting":
			continue
		var elapsed := float(passenger.get("elapsed", 0.0)) + delta
		var progress := clampf(elapsed / PASSENGER_ANIMATION_DURATION, 0.0, 1.0)
		var eased_progress := progress * progress * (3.0 - 2.0 * progress)
		var from_position: Vector3 = passenger.get("from_position", commuter.position)
		var to_position: Vector3 = passenger.get("to_position", commuter.position)
		commuter.position = from_position.lerp(to_position, eased_progress)
		passenger["elapsed"] = elapsed
		if progress >= 1.0:
			if phase == "boarding":
				passenger["phase"] = "seated"
				passenger.erase("from_position")
				passenger.erase("to_position")
				autonomous_passengers[i] = passenger
			else:
				visual.remove_child(commuter)
				# Reattach to the active world scene. Walking up from the bus also
				# supports headless integration tests where current_scene is unset.
				var world_scene: Node = self
				while is_instance_valid(world_scene.get_parent()) and world_scene.get_parent() != get_tree().root:
					world_scene = world_scene.get_parent()
				if world_scene.get_parent() == get_tree().root:
					world_scene.add_child(commuter)
					if commuter.has_method("finish_bus_trip"):
						commuter.call("finish_bus_trip", passenger.get("exit_position", global_position), passenger.get("exit_route", []))
				autonomous_passengers.remove_at(i)
		else:
			autonomous_passengers[i] = passenger

func board_player(player: Node3D) -> bool:
	if not is_at_stop() or is_instance_valid(passenger_player) or not is_instance_valid(player):
		return false
	# A player already riding another bus must never be charged for a second boarding attempt.
	if bool(player.get("is_on_city_bus")) or is_instance_valid(player.get("riding_city_bus")):
		return false
	if not player.has_method("board_city_bus") or not player.has_method("pay_bus_fare"):
		return false
	# Charge only after all boarding checks pass, so failed attempts never consume cash.
	if not bool(player.call("pay_bus_fare", 10)):
		return false
	passenger_player = player
	player.call("board_city_bus", self)
	_update_passenger_position()
	return true

func disembark_player() -> bool:
	if not is_at_stop() or not is_instance_valid(passenger_player):
		return false
	var player := passenger_player
	passenger_player = null
	player.global_position = global_transform * Vector3(2.7, 0.0, 0.0)
	player.call("leave_city_bus")
	return true

func _update_passenger_position() -> void:
	if not is_instance_valid(passenger_player):
		passenger_player = null
		return
	passenger_player.global_position = global_transform * passenger_offset
	passenger_player.global_rotation = global_rotation

func _build_passenger_visuals() -> void:
	# Lightweight decorative commuters sit beside the bus windows.
	# They are visual-only and do not affect collision or boarding capacity.
	var clothing: Array[Color] = [
		Color(0.18, 0.38, 0.32),
		Color(0.58, 0.25, 0.14),
		Color(0.18, 0.28, 0.48),
		Color(0.62, 0.48, 0.16)
	]
	var skin_tones: Array[Color] = [
		Color(0.55, 0.34, 0.23),
		Color(0.68, 0.45, 0.31),
		Color(0.42, 0.25, 0.17),
		Color(0.72, 0.51, 0.37)
	]
	for side in [-1.0, 1.0]:
		for i in range(4):
			var z := -2.55 + float(i) * 1.55
			var commuter := Node3D.new()
			commuter.name = "SeatedCommuter_%s_%d" % ["Left" if side < 0.0 else "Right", i + 1]
			commuter.position = Vector3.ZERO
			visual.add_child(commuter)
			commuter_nodes.append(commuter)
			commuter_base_positions.append(commuter.position)
			commuter_phases.append(float(i) * 0.9 + (0.0 if side < 0.0 else 1.7))
			var shirt := _mat(clothing[i])
			var skin := _mat(skin_tones[i])
			# Keep figures just inside the glazed side panels so they read as seated passengers.
			_box(commuter, Vector3(0.38, 0.62, 0.42), Vector3(side * 1.02, 1.62, z), shirt)
			var head := MeshInstance3D.new()
			var head_mesh := SphereMesh.new()
			head_mesh.radius = 0.19
			head_mesh.height = 0.38
			head.mesh = head_mesh
			head.position = Vector3(side * 1.02, 2.08, z - 0.03)
			head.material_override = skin
			commuter.add_child(head)
			commuter_heads.append(head)
			var seat := _box(commuter, Vector3(0.42, 0.12, 0.48), Vector3(side * 0.78, 1.27, z), _mat(Color(0.16, 0.19, 0.2)))
			seat.rotation.z = side * -0.08

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	if is_instance_valid(career_driver):
		hud.show_message("You're driving Route 01. Use E to leave the driver's seat.")
		return
	if is_instance_valid(progression) and bool(progression.get("player_style").get("active_bus_career", false)):
		if not is_at_stop():
			hud.show_dialogue("Route 01 City Bus", "Wait until the bus reaches a passenger stop and opens its doors before taking the driver's seat.")
			return
		if begin_career_driving(player):
			hud.show_message("Route 01 driver shift started. Follow the dispatch stop markers.")
		return
	if is_at_stop() and board_player(player):
		hud.show_message("Boarded Route 01 · ₹10 one-way fare. Press E at a stop to get off.")
	else:
		hud.show_dialogue("Route 01 City Bus", "Regular passenger service is operating. Wait for the bus to stop and open its doors.")


func _traffic_following_yield_factor() -> float:
	# Keep the bus from closing too quickly on another vehicle in its lane.
	var forward := -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.01:
		return 1.0
	forward = forward.normalized()
	var nearest_gap := INF
	for other in get_tree().get_nodes_in_group("ambient_traffic"):
		if other == self or not is_instance_valid(other):
			continue
		var offset: Vector3 = other.global_position - global_position
		offset.y = 0.0
		var ahead := offset.dot(forward)
		if ahead <= 0.0 or ahead > 16.0:
			continue
		var lateral := (offset - forward * ahead).length()
		if lateral > 2.8:
			continue
		var other_forward: Vector3 = -other.global_transform.basis.z
		other_forward.y = 0.0
		if other_forward.length_squared() < 0.01 or forward.dot(other_forward.normalized()) < 0.72:
			continue
		nearest_gap = minf(nearest_gap, ahead)
	if nearest_gap < 4.0:
		return 0.0
	if nearest_gap < 6.5:
		return 0.3
	if nearest_gap < 10.0:
		return 0.62
	return 1.0
