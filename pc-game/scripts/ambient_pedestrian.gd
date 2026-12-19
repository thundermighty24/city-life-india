extends Node3D
class_name AmbientPedestrian

@export var walk_speed: float = 1.15
@export var routine_profile: String = "all_day"
@export var route: Array = []
@export var shirt_color: Color = Color(0.18, 0.32, 0.58)
@export var bus_stop_commuter: bool = false
@export var bus_node_name: String = "MarinaCityBus"
@export var bus_stop_position: Vector3 = Vector3.ZERO
@export var curb_wait_position: Vector3 = Vector3.ZERO
@export var queue_slot_position: Vector3 = Vector3.ZERO
@export var bus_notice_radius: float = 16.0
@export var traffic_crossing_target_indices: Array[int] = []
@export var crossing_clearance_radius: float = 8.5
@export var market_browse_waypoint_indices: Array[int] = []
@export var market_browse_look_target: Vector3 = Vector3.ZERO
@export var market_browse_duration: float = 3.8
var market_browse_time := 0.0
var market_gesture_time := 0.0
var idle_gesture_time := 0.0
var idle_gesture_cooldown := 0.0
var idle_gesture_kind := 0
var is_market_browsing := false
var crossing_wait_time := 0.0
var bus_commuter_home := Vector3.ZERO
var bus_commuter_approaching := false
var bus_notice_gesture_time := 0.0
var bus_notice_seen := false
var bus_commuter_bus: Node3D
var is_bus_passenger := false
var route_is_one_shot := false
var target_index := 0
var body_visual: Node3D
var head_visual: Node3D
var idle_look_target := 0.0
var left_arm: Node3D
var right_arm: Node3D
var phone_visual: MeshInstance3D
var left_leg: Node3D
var right_leg: Node3D
var gait_time := 0.0
var waypoint_pause := 0.0
var pause_rng := RandomNumberGenerator.new()
var personal_speed_multiplier := 1.0
var bus_wait_idle_timer := 0.0
var bus_wait_idle_sway := 0.0
var bus_wait_look_timer := 0.0
var bus_wait_phone_timer := 0.0
var bus_wait_phone_time := 0.0
var pedestrian_avoidance_refresh := 0.0
var cached_pedestrian_avoidance := Vector3.ZERO
var traffic_snapshot_refresh := 0.0
var cached_traffic_snapshot: Array[Dictionary] = []
var routine_refresh_timer := 0.0
var cached_routine_speed_multiplier := 1.0

func _ready() -> void:
	add_to_group("ambient_pedestrians")
	pause_rng.randomize()
	personal_speed_multiplier = pause_rng.randf_range(0.88, 1.12)
	# Desynchronize gait and add subtle per-person variation so crowds do not move in lockstep.
	gait_time = pause_rng.randf_range(0.0, TAU)
	_build_figure()
	if not route.is_empty():
		if _is_valid_route(route):
			global_position = route[0]
			target_index = 1
		else:
			_clear_invalid_route()
	bus_commuter_home = global_position
	bus_wait_idle_timer = pause_rng.randf_range(1.8, 3.6)
	bus_wait_look_timer = pause_rng.randf_range(2.5, 5.0)
	bus_wait_phone_timer = pause_rng.randf_range(7.0, 13.0)
	idle_gesture_cooldown = pause_rng.randf_range(2.0, 6.0)

func _is_valid_route(candidate_route: Array) -> bool:
	if candidate_route.size() < 2:
		return false
	for waypoint in candidate_route:
		if not waypoint is Vector3:
			return false
	return true

func _clear_invalid_route() -> void:
	route.clear()
	target_index = 0
	route_is_one_shot = false
	waypoint_pause = 0.0
	is_market_browsing = false
	market_browse_time = 0.0
	if is_instance_valid(body_visual):
		body_visual.position.y = 0.0
		body_visual.rotation = Vector3.ZERO
	for limb in [left_arm, right_arm, left_leg, right_leg]:
		if is_instance_valid(limb):
			limb.rotation = Vector3.ZERO

func _build_figure() -> void:
	body_visual = Node3D.new()
	add_child(body_visual)
	var torso := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.27
	capsule.height = 1.25
	torso.mesh = capsule
	torso.position.y = 0.72
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = shirt_color
	torso.material_override = shirt
	body_visual.add_child(torso)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.19
	sphere.height = 0.38
	head.mesh = sphere
	head_visual = head
	head.position.y = 1.48
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.48, 0.30, 0.21)
	head.material_override = skin
	body_visual.add_child(head)
	left_arm = _make_limb(Vector3(0.13, 0.42, 0.13), Vector3(-0.34, 0.95, 0.0), shirt)
	right_arm = _make_limb(Vector3(0.13, 0.42, 0.13), Vector3(0.34, 0.95, 0.0), shirt)
	var hand_material := _make_material(Color(0.50, 0.32, 0.23))
	for hand_data in [[left_arm, "PedestrianHandLeft"], [right_arm, "PedestrianHandRight"]]:
		var hand := MeshInstance3D.new()
		hand.name = str(hand_data[1])
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.075
		hand_mesh.height = 0.15
		hand.mesh = hand_mesh
		hand.position = Vector3(0.0, -0.38, 0.0)
		hand.material_override = hand_material
		(hand_data[0] as Node3D).add_child(hand)
	# A small dark phone is held low and only shown during the waiting gesture.
	phone_visual = MeshInstance3D.new()
	var phone_mesh := BoxMesh.new()
	phone_mesh.size = Vector3(0.105, 0.17, 0.025)
	phone_visual.mesh = phone_mesh
	phone_visual.position = Vector3(0.015, -0.39, -0.09)
	var phone_material := StandardMaterial3D.new()
	phone_material.albedo_color = Color(0.025, 0.03, 0.04)
	phone_material.metallic = 0.25
	phone_visual.material_override = phone_material
	phone_visual.visible = false
	right_arm.add_child(phone_visual)
	var trouser_material := _make_material(Color(0.12, 0.14, 0.17))
	left_leg = _make_limb(Vector3(0.16, 0.48, 0.16), Vector3(-0.16, 0.25, 0.0), trouser_material)
	right_leg = _make_limb(Vector3(0.16, 0.48, 0.16), Vector3(0.16, 0.25, 0.0), trouser_material)
	# Small character details make pedestrians readable at street level.
	var neck := MeshInstance3D.new()
	var neck_mesh := CylinderMesh.new()
	neck_mesh.top_radius = 0.085
	neck_mesh.bottom_radius = 0.1
	neck_mesh.height = 0.16
	neck.mesh = neck_mesh
	neck.position = Vector3(0, 1.34, 0)
	neck.material_override = skin
	body_visual.add_child(neck)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.195
	hair_mesh.height = 0.18
	hair.mesh = hair_mesh
	hair.scale = Vector3(1.0, 0.62, 1.0)
	hair.position = Vector3(0, 1.64, 0.012)
	hair.material_override = _make_material(Color(0.065, 0.045, 0.035))
	body_visual.add_child(hair)
	var eye_material := _make_material(Color(0.035, 0.025, 0.02))
	for eye_x in [-0.065, 0.065]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.019
		eye_mesh.height = 0.038
		eye.mesh = eye_mesh
		eye.position = Vector3(eye_x, 1.49, -0.17)
		eye.material_override = eye_material
		body_visual.add_child(eye)
	var shoe_material := _make_material(Color(0.045, 0.05, 0.055))
	for shoe_data in [[left_leg, "PedestrianShoeLeft"], [right_leg, "PedestrianShoeRight"]]:
		var shoe := MeshInstance3D.new()
		shoe.name = str(shoe_data[1])
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.25, 0.13, 0.36)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(0.0, -0.17, -0.075)
		shoe.material_override = shoe_material
		(shoe_data[0] as Node3D).add_child(shoe)

	# Street-level character pass: layered clothing, footwear attached to the gait pivots,
	# and readable facial features replace the old single-capsule crowd silhouette.
	var accent_material := _make_material(shirt_color.darkened(0.22))
	var collar := MeshInstance3D.new()
	collar.name = "PedestrianCollar"
	var collar_mesh := CylinderMesh.new()
	collar_mesh.top_radius = 0.105
	collar_mesh.bottom_radius = 0.17
	collar_mesh.height = 0.105
	collar.mesh = collar_mesh
	collar.position = Vector3(0.0, 1.315, 0.0)
	collar.material_override = accent_material
	body_visual.add_child(collar)

	var belt := MeshInstance3D.new()
	belt.name = "PedestrianBelt"
	var belt_mesh := CylinderMesh.new()
	belt_mesh.top_radius = 0.235
	belt_mesh.bottom_radius = 0.245
	belt_mesh.height = 0.075
	belt.mesh = belt_mesh
	belt.position.y = 0.445
	belt.material_override = _make_material(Color(0.075, 0.065, 0.055))
	body_visual.add_child(belt)

	var pocket := MeshInstance3D.new()
	pocket.name = "PedestrianShirtPocket"
	var pocket_mesh := BoxMesh.new()
	pocket_mesh.size = Vector3(0.115, 0.155, 0.028)
	pocket.mesh = pocket_mesh
	pocket.position = Vector3(0.145, 0.98, -0.247)
	pocket.material_override = accent_material
	body_visual.add_child(pocket)

	var pocket_stitch := MeshInstance3D.new()
	pocket_stitch.name = "PedestrianPocketStitch"
	var stitch_mesh := BoxMesh.new()
	stitch_mesh.size = Vector3(0.075, 0.012, 0.012)
	pocket_stitch.mesh = stitch_mesh
	pocket_stitch.position = Vector3(0.145, 1.025, -0.266)
	pocket_stitch.material_override = _make_material(Color(0.78, 0.69, 0.48))
	body_visual.add_child(pocket_stitch)

	var face_material := _make_material(Color(0.48, 0.30, 0.21))
	var feature_material := _make_material(Color(0.045, 0.03, 0.025))
	for ear_data in [[-1.0, "PedestrianEarLeft"], [1.0, "PedestrianEarRight"]]:
		var ear := MeshInstance3D.new()
		ear.name = str(ear_data[1])
		var ear_mesh := SphereMesh.new()
		ear_mesh.radius = 0.065
		ear_mesh.height = 0.12
		ear.mesh = ear_mesh
		ear.scale = Vector3(0.72, 1.0, 0.72)
		ear.position = Vector3(float(ear_data[0]) * 0.175, 1.48, 0.0)
		ear.material_override = face_material
		body_visual.add_child(ear)

	var nose := MeshInstance3D.new()
	nose.name = "PedestrianNose"
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.032
	nose_mesh.height = 0.065
	nose.mesh = nose_mesh
	nose.scale = Vector3(0.72, 1.0, 0.68)
	nose.position = Vector3(0.0, 1.455, -0.186)
	nose.material_override = face_material
	body_visual.add_child(nose)

	for brow_data in [[-0.065, "PedestrianBrowLeft"], [0.065, "PedestrianBrowRight"]]:
		var brow := MeshInstance3D.new()
		brow.name = str(brow_data[1])
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.06, 0.014, 0.024)
		brow.mesh = brow_mesh
		brow.position = Vector3(float(brow_data[0]), 1.535, -0.166)
		brow.material_override = feature_material
		body_visual.add_child(brow)

	# A small shirt cuff follows each arm so the hands and sleeves read as one rig.
	for cuff_data in [[left_arm, "PedestrianCuffLeft"], [right_arm, "PedestrianCuffRight"]]:
		var cuff := MeshInstance3D.new()
		cuff.name = str(cuff_data[1])
		var cuff_mesh := CylinderMesh.new()
		cuff_mesh.top_radius = 0.075
		cuff_mesh.bottom_radius = 0.075
		cuff_mesh.height = 0.07
		cuff.mesh = cuff_mesh
		cuff.position.y = -0.335
		cuff.material_override = accent_material
		(cuff_data[0] as Node3D).add_child(cuff)


func _is_front_bus_stop_commuter() -> bool:
	# The queue order is based on each commuter's assigned slot relative to the stop.
	# Once the front commuter boards, the next person naturally becomes first.
	var own_slot := queue_slot_position if queue_slot_position != Vector3.ZERO else bus_commuter_home
	var own_distance := own_slot.distance_squared_to(bus_stop_position)
	for other in get_tree().get_nodes_in_group("ambient_pedestrians"):
		if other == self or not is_instance_valid(other):
			continue
		if not bool(other.get("bus_stop_commuter")) or bool(other.get("is_bus_passenger")):
			continue
		if String(other.get("bus_node_name")) != bus_node_name:
			continue
		var other_slot: Vector3 = other.get("queue_slot_position")
		if other_slot == Vector3.ZERO:
			other_slot = other.global_position
		var other_distance := other_slot.distance_squared_to(bus_stop_position)
		if other_distance + 0.01 < own_distance:
			return false
	return true


func _process_bus_stop_commuter(delta: float, routine_speed_multiplier: float = 1.0) -> void:
	# Stop-side commuters react only to their assigned route bus and nearby stop.
	if not is_instance_valid(bus_commuter_bus):
		var scene := get_tree().current_scene
		if is_instance_valid(scene):
			bus_commuter_bus = scene.find_child(bus_node_name, true, false) as Node3D
	var bus_is_here := false
	if is_instance_valid(bus_commuter_bus) and bus_commuter_bus.has_method("is_at_stop"):
		bus_is_here = bool(bus_commuter_bus.call("is_at_stop")) and bus_commuter_bus.global_position.distance_to(bus_stop_position) <= bus_notice_radius
	bus_commuter_approaching = bus_is_here
	var bus_in_notice_range := is_instance_valid(bus_commuter_bus) and bus_commuter_bus.global_position.distance_to(bus_stop_position) <= bus_notice_radius
	if bus_in_notice_range and not bus_is_here and not bus_notice_seen:
		bus_notice_gesture_time = 0.85
		bus_notice_seen = true
	elif not bus_in_notice_range:
		bus_notice_seen = false
	var waiting_position := queue_slot_position if queue_slot_position != Vector3.ZERO else bus_commuter_home
	# Only the commuter at the front of this stop's queue steps forward to board.
	# Everyone else holds their own slot until the passenger ahead has boarded.
	var at_front_of_queue := _is_front_bus_stop_commuter()
	var target_position := curb_wait_position if bus_is_here and at_front_of_queue else waiting_position
	var offset := target_position - global_position
	offset.y = 0.0
	if offset.length() > 0.16:
		if is_instance_valid(phone_visual):
			phone_visual.visible = false
		var direction: Vector3 = offset.normalized()
		global_position += direction * minf(walk_speed * personal_speed_multiplier, 0.65) * routine_speed_multiplier * delta
		rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), minf(delta * 5.0, 1.0))
		gait_time += delta * maxf(walk_speed * personal_speed_multiplier * routine_speed_multiplier, 0.2) * 5.5
		var stride := sin(gait_time) * 0.3
		left_arm.rotation.x = stride
		right_arm.rotation.x = -stride
		left_leg.rotation.x = -stride * 0.75
		right_leg.rotation.x = stride * 0.75
		body_visual.position.y = absf(sin(gait_time * 2.0)) * 0.018
		return
	# Once at the curb, turn toward the bus; otherwise resume a relaxed waiting pose.
	if bus_is_here and at_front_of_queue and is_instance_valid(bus_commuter_bus):
		if global_position.distance_to(curb_wait_position) <= 0.35 and bus_commuter_bus.has_method("board_autonomous_commuter"):
			if bool(bus_commuter_bus.call("board_autonomous_commuter", self)):
				return
		var to_bus := bus_commuter_bus.global_position - global_position
		to_bus.y = 0.0
		if to_bus.length_squared() > 0.01:
			rotation.y = lerp_angle(rotation.y, atan2(to_bus.x, to_bus.z), minf(delta * 2.8, 1.0))
		if is_instance_valid(head_visual):
			head_visual.rotation.y = lerp_angle(head_visual.rotation.y, 0.0, minf(delta * 2.0, 1.0))
	else:
		if is_instance_valid(head_visual):
			var look_yaw := idle_look_target
			if is_instance_valid(bus_commuter_bus):
				var approaching_bus_direction := bus_commuter_bus.global_position - global_position
				approaching_bus_direction.y = 0.0
				if approaching_bus_direction.length() <= bus_notice_radius and approaching_bus_direction.length_squared() > 0.01:
					var bus_yaw := wrapf(atan2(approaching_bus_direction.x, approaching_bus_direction.z) - rotation.y, -PI, PI)
					look_yaw = clampf(bus_yaw, -0.9, 0.9)
			head_visual.rotation.y = lerp_angle(head_visual.rotation.y, look_yaw, minf(delta * 1.8, 1.0))
		left_arm.rotation.x = lerpf(left_arm.rotation.x, 0.0, minf(delta * 3.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, 0.0, minf(delta * 3.0, 1.0))
		# Waiting commuters occasionally look around, then settle their gaze again.
		bus_wait_look_timer -= delta
		if bus_wait_look_timer <= 0.0:
			bus_wait_look_timer = pause_rng.randf_range(2.5, 5.0)
			idle_look_target = pause_rng.randf_range(-0.62, 0.62)
		# A brief phone-check gesture adds a natural waiting activity without moving the commuter.
		bus_wait_phone_timer -= delta
		if bus_wait_phone_timer <= 0.0 and bus_wait_phone_time <= 0.0 and bus_notice_gesture_time <= 0.0:
			bus_wait_phone_time = pause_rng.randf_range(1.0, 1.45)
			bus_wait_phone_timer = pause_rng.randf_range(9.0, 16.0)
		bus_wait_phone_time = maxf(0.0, bus_wait_phone_time - delta)
		var checking_phone := bus_wait_phone_time > 0.0 and not bus_is_here
		if is_instance_valid(phone_visual):
			phone_visual.visible = checking_phone
		if checking_phone:
			right_arm.rotation.x = lerpf(right_arm.rotation.x, -0.58, minf(delta * 4.0, 1.0))
			if is_instance_valid(head_visual):
				head_visual.rotation.x = lerpf(head_visual.rotation.x, 0.2, minf(delta * 3.0, 1.0))
		else:
			if is_instance_valid(head_visual):
				head_visual.rotation.x = lerpf(head_visual.rotation.x, 0.0, minf(delta * 3.0, 1.0))
		# A tiny weight shift keeps people waiting at the stop from looking frozen.
		bus_wait_idle_timer -= delta
		if bus_wait_idle_timer <= 0.0:
			bus_wait_idle_timer = pause_rng.randf_range(1.8, 3.6)
			bus_wait_idle_sway = pause_rng.randf_range(-0.035, 0.035)
		body_visual.rotation.z = lerpf(body_visual.rotation.z, bus_wait_idle_sway, minf(delta * 1.4, 1.0))
		bus_notice_gesture_time = maxf(0.0, bus_notice_gesture_time - delta)
		if bus_notice_gesture_time > 0.0:
			var wave_progress := 1.0 - bus_notice_gesture_time / 0.85
			right_arm.rotation.x = -0.92 * sin(wave_progress * PI)
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, minf(delta * 3.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, minf(delta * 3.0, 1.0))
		body_visual.position.y = lerpf(body_visual.position.y, 0.0, minf(delta * 3.0, 1.0))


func _refresh_traffic_snapshot(delta: float) -> void:
	# Share one short-lived traffic snapshot between crossing checks and pedestrian look behaviour.
	traffic_snapshot_refresh -= delta
	if traffic_snapshot_refresh > 0.0:
		return
	traffic_snapshot_refresh = 0.12
	cached_traffic_snapshot.clear()
	for vehicle in get_tree().get_nodes_in_group("ambient_traffic"):
		if not is_instance_valid(vehicle):
			continue
		var vehicle_position: Vector3 = vehicle.global_position
		vehicle_position.y = 0.0
		var speed_value: Variant = vehicle.get("current_traffic_speed")
		var is_moving := speed_value == null or float(speed_value) > 0.1
		cached_traffic_snapshot.append({"position": vehicle_position, "moving": is_moving})


func _refresh_routine_speed_multiplier(delta: float) -> float:
	routine_refresh_timer -= delta
	if routine_refresh_timer > 0.0:
		return cached_routine_speed_multiplier
	routine_refresh_timer = 1.0
	var scene := get_tree().current_scene
	if is_instance_valid(scene) and scene.has_method("get_pedestrian_activity_multiplier"):
		cached_routine_speed_multiplier = clampf(float(scene.call("get_pedestrian_activity_multiplier", routine_profile)), 0.2, 1.0)
	else:
		cached_routine_speed_multiplier = 1.0
	return cached_routine_speed_multiplier


func _is_crossing_clear(start_position: Vector3, end_position: Vector3) -> bool:
	# Hold at a marked crossing while a moving traffic vehicle is close to the crossing segment.
	var segment := end_position - start_position
	segment.y = 0.0
	var segment_length_squared := segment.length_squared()
	for traffic_entry in cached_traffic_snapshot:
		if not bool(traffic_entry["moving"]):
			continue
		# A vehicle that has yielded is no longer a hazard; let the pedestrian proceed.
		var vehicle_position: Vector3 = traffic_entry["position"]
		var projection := 0.0
		if segment_length_squared > 0.001:
			projection = clampf((vehicle_position - Vector3(start_position.x, 0.0, start_position.z)).dot(segment) / segment_length_squared, 0.0, 1.0)
		var closest_point := Vector3(start_position.x, 0.0, start_position.z) + segment * projection
		if vehicle_position.distance_to(closest_point) < crossing_clearance_radius:
			return false
	return true

func _nearest_moving_traffic_direction() -> Vector3:
	var nearest_direction := Vector3.ZERO
	var nearest_distance := INF
	for traffic_entry in cached_traffic_snapshot:
		if not bool(traffic_entry["moving"]):
			continue
		var vehicle_position: Vector3 = traffic_entry["position"]
		var to_vehicle: Vector3 = vehicle_position - global_position
		to_vehicle.y = 0.0
		var distance := to_vehicle.length()
		if distance < nearest_distance and distance < crossing_clearance_radius + 4.0:
			nearest_distance = distance
			nearest_direction = to_vehicle.normalized()
	return nearest_direction

func _pedestrian_avoidance_direction() -> Vector3:
	# Refresh local crowd separation a few times per second instead of scanning the full crowd every frame.
	pedestrian_avoidance_refresh -= get_process_delta_time()
	if pedestrian_avoidance_refresh > 0.0:
		return cached_pedestrian_avoidance
	pedestrian_avoidance_refresh = 0.16
	var separation := Vector3.ZERO
	for other in get_tree().get_nodes_in_group("ambient_pedestrians"):
		if other == self or not is_instance_valid(other) or bool(other.get("is_bus_passenger")):
			continue
		var away: Vector3 = global_position - other.global_position
		away.y = 0.0
		var distance: float = away.length()
		if distance > 0.01 and distance < 1.15:
			var strength: float = (1.15 - distance) / 1.15
			separation += away.normalized() * strength
	if separation.length_squared() > 0.0001:
		cached_pedestrian_avoidance = separation.normalized()
	else:
		cached_pedestrian_avoidance = Vector3.ZERO
	return cached_pedestrian_avoidance

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	return material

func _make_limb(size: Vector3, pivot_position: Vector3, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = pivot_position
	body_visual.add_child(pivot)
	var mesh_instance := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = size.x * 0.5
	mesh.height = size.y
	mesh_instance.mesh = mesh
	mesh_instance.position.y = -size.y * 0.42
	mesh_instance.material_override = material
	pivot.add_child(mesh_instance)
	return pivot

func begin_bus_trip() -> void:
	is_bus_passenger = true
	bus_stop_commuter = false
	set_process(false)

func finish_bus_trip(exit_position: Vector3, exit_route: Array = []) -> void:
	global_position = exit_position
	is_bus_passenger = false
	# Never feed unchecked external route data into pedestrian movement.
	if _is_valid_route(exit_route):
		route = exit_route.duplicate()
	else:
		route = [exit_position, exit_position + Vector3(1.1, 0.0, 0.0)]
	route_is_one_shot = true
	target_index = 1
	waypoint_pause = 0.0
	set_process(true)

func _process(delta: float) -> void:
	if is_bus_passenger:
		return
	var routine_speed_multiplier := _refresh_routine_speed_multiplier(delta)
	if bus_stop_commuter:
		_process_bus_stop_commuter(delta, routine_speed_multiplier)
		return
	if not route.is_empty() and (not _is_valid_route(route) or target_index < 0 or target_index >= route.size()):
		_clear_invalid_route()
		return
	if route.size() < 2:
		return
	_refresh_traffic_snapshot(delta)
	if waypoint_pause > 0.0:
		waypoint_pause = maxf(0.0, waypoint_pause - delta)
		if is_market_browsing:
			# A slight forward lean makes the shopper look engaged with the counter display.
			body_visual.rotation.x = lerpf(body_visual.rotation.x, 0.055, minf(delta * 3.0, 1.0))
			var browse_direction := market_browse_look_target - global_position
			browse_direction.y = 0.0
			if browse_direction.length_squared() > 0.01:
				rotation.y = lerp_angle(rotation.y, atan2(browse_direction.x, browse_direction.z), minf(delta * 2.8, 1.0))
				if is_instance_valid(head_visual):
					head_visual.rotation.y = lerp_angle(head_visual.rotation.y, 0.0, minf(delta * 2.5, 1.0))
			market_browse_time = maxf(0.0, market_browse_time - delta)
			if market_browse_time <= 0.0:
				is_market_browsing = false
				body_visual.rotation.x = 0.0
		left_arm.rotation.x = lerpf(left_arm.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		# Give ordinary pedestrians occasional, varied idle gestures while they pause on a route.
		if not is_market_browsing:
			idle_gesture_cooldown -= delta
			if idle_gesture_cooldown <= 0.0 and idle_gesture_time <= 0.0:
				idle_gesture_kind = pause_rng.randi_range(0, 2)
				idle_gesture_time = pause_rng.randf_range(0.65, 1.15)
				idle_gesture_cooldown = pause_rng.randf_range(5.5, 11.0)
			idle_gesture_time = maxf(0.0, idle_gesture_time - delta)
			if idle_gesture_time > 0.0:
				var gesture_envelope := sin((1.0 - idle_gesture_time / 1.15) * PI)
				if idle_gesture_kind == 0:
					right_arm.rotation.x = -0.48 * gesture_envelope
				elif idle_gesture_kind == 1:
					left_arm.rotation.x = -0.42 * gesture_envelope
				else:
					if is_instance_valid(head_visual):
						head_visual.rotation.z = lerpf(head_visual.rotation.z, 0.12 * gesture_envelope, minf(delta * 4.0, 1.0))
			elif is_instance_valid(head_visual):
				head_visual.rotation.z = lerpf(head_visual.rotation.z, 0.0, minf(delta * 4.0, 1.0))
		market_gesture_time = maxf(0.0, market_gesture_time - delta)
		if is_market_browsing and market_gesture_time > 0.0:
			var gesture_progress := 1.0 - market_gesture_time / 0.9
			var gesture_envelope := sin(gesture_progress * PI)
			right_arm.rotation.x = -0.78 * gesture_envelope
			if is_instance_valid(head_visual):
				head_visual.rotation.x = lerpf(head_visual.rotation.x, -0.12 * gesture_envelope, minf(delta * 5.0, 1.0))
		else:
			if is_instance_valid(head_visual):
				head_visual.rotation.x = lerpf(head_visual.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		body_visual.position.y = lerpf(body_visual.position.y, 0.0, minf(delta * 3.0, 1.0))
		body_visual.rotation.z = lerpf(body_visual.rotation.z, 0.0, minf(delta * 3.0, 1.0))
		if is_instance_valid(head_visual):
			head_visual.position.y = lerpf(head_visual.position.y, 1.48, minf(delta * 3.0, 1.0))
			head_visual.rotation.y = lerp_angle(head_visual.rotation.y, idle_look_target, minf(delta * 1.8, 1.0))
		return
	var target: Vector3 = route[target_index]
	var offset: Vector3 = target - global_position
	offset.y = 0.0
	if offset.length() < 0.45:
		body_visual.rotation.x = 0.0
		var reached_waypoint_index := target_index
		if route_is_one_shot and reached_waypoint_index >= route.size() - 1:
			route.clear()
			target_index = 0
			route_is_one_shot = false
			waypoint_pause = 0.0
			is_market_browsing = false
			left_arm.rotation.x = 0.0
			right_arm.rotation.x = 0.0
			left_leg.rotation.x = 0.0
			right_leg.rotation.x = 0.0
			body_visual.position.y = 0.0
			body_visual.rotation = Vector3.ZERO
			return
		target_index = (target_index + 1) % route.size()
		is_market_browsing = market_browse_waypoint_indices.has(reached_waypoint_index)
		if route_is_one_shot:
			waypoint_pause = 0.0
		elif is_market_browsing:
			market_browse_time = market_browse_duration
			market_gesture_time = 0.9
			waypoint_pause = market_browse_duration
		else:
			market_browse_time = 0.0
			waypoint_pause = pause_rng.randf_range(0.8, 2.4)
		idle_look_target = pause_rng.randf_range(-0.72, 0.72)
		return
	var pedestrian_signal_allows_crossing := true
	if traffic_crossing_target_indices.has(target_index):
		var signal_scene := get_tree().current_scene
		if is_instance_valid(signal_scene) and signal_scene.has_method("is_junction_pedestrian_walk_phase"):
			pedestrian_signal_allows_crossing = bool(signal_scene.call("is_junction_pedestrian_walk_phase"))
	if traffic_crossing_target_indices.has(target_index) and (not pedestrian_signal_allows_crossing or not _is_crossing_clear(global_position, target)):
		crossing_wait_time = minf(crossing_wait_time + delta, 0.8)
		left_arm.rotation.x = lerpf(left_arm.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		body_visual.position.y = lerpf(body_visual.position.y, 0.0, minf(delta * 3.0, 1.0))
		# While waiting, glance toward the closest moving vehicle instead of staring ahead.
		var traffic_direction := _nearest_moving_traffic_direction()
		if traffic_direction.length_squared() > 0.001 and is_instance_valid(head_visual):
			var traffic_yaw := wrapf(atan2(traffic_direction.x, traffic_direction.z) - rotation.y, -PI, PI)
			head_visual.rotation.y = lerp_angle(head_visual.rotation.y, clampf(traffic_yaw, -0.85, 0.85), minf(delta * 3.2, 1.0))
		return
	crossing_wait_time = 0.0
	var direction := offset.normalized()
	var avoidance := _pedestrian_avoidance_direction()
	if avoidance.length_squared() > 0.001:
		# Blend rather than replace the route heading so avoidance remains subtle and temporary.
		direction = (direction + avoidance * 0.72).normalized()
	var step_distance := minf(walk_speed * personal_speed_multiplier * routine_speed_multiplier * delta, offset.length())
	global_position += direction * step_distance
	var target_yaw := atan2(direction.x, direction.z)
	var turn_amount := wrapf(target_yaw - rotation.y, -PI, PI)
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 5.0, 1.0))
	if is_instance_valid(head_visual):
		head_visual.rotation.y = lerp_angle(head_visual.rotation.y, 0.0, minf(delta * 3.0, 1.0))
	gait_time += delta * walk_speed * personal_speed_multiplier * routine_speed_multiplier * 5.5
	var gait := sin(gait_time)
	var counter_gait := sin(gait_time + PI)
	var stride_scale := clampf(walk_speed * personal_speed_multiplier * routine_speed_multiplier / 1.15, 0.55, 1.28)
	var animation_blend := minf(delta * 10.0, 1.0)
	# Ease limb targets to avoid abrupt pose changes when pedestrians restart after waiting.
	left_arm.rotation.x = lerpf(left_arm.rotation.x, gait * 0.52 * stride_scale, animation_blend)
	right_arm.rotation.x = lerpf(right_arm.rotation.x, counter_gait * 0.52 * stride_scale, animation_blend)
	left_leg.rotation.x = lerpf(left_leg.rotation.x, counter_gait * 0.74 * stride_scale, animation_blend)
	right_leg.rotation.x = lerpf(right_leg.rotation.x, gait * 0.74 * stride_scale, animation_blend)
	# Add a restrained counter-sway and lean into turns while keeping the head steady.
	body_visual.position.y = lerpf(body_visual.position.y, absf(sin(gait_time * 2.0)) * 0.028, animation_blend)
	var body_sway := sin(gait_time) * 0.025 - clampf(turn_amount * 0.10, -0.055, 0.055)
	body_visual.rotation.z = lerpf(body_visual.rotation.z, body_sway, minf(delta * 6.0, 1.0))
	if is_instance_valid(head_visual):
		head_visual.position.y = lerpf(head_visual.position.y, 1.48 + absf(sin(gait_time * 2.0)) * 0.012, animation_blend)
