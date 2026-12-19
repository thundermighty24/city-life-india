extends Node3D
class_name AmbientTrafficCar

const CAMERA_OCCLUDER_SCRIPT = preload("res://scripts/ambient_camera_occluder.gd")

@export var route: Array = []
@export var cruise_speed: float = 7.0
@export var paint_color: Color = Color(0.72, 0.18, 0.12)
@export_range(0.0, 0.95, 0.01) var route_start_progress: float = 0.0

var target_index := 1
var current_traffic_speed := 0.0
var body_visual: Node3D
var wheel_nodes: Array[MeshInstance3D] = []
var traffic_headlights: Array[SpotLight3D] = []
var traffic_lamp_materials: Array[StandardMaterial3D] = []
var yield_refresh_timer := 0.0
var cached_player_yield_factor := 1.0
var cached_pedestrian_yield_factor := 1.0
var cached_following_yield_factor := 1.0
var cached_signal_yield_factor := 1.0
var cached_city_speed_factor := 1.0

func _ready() -> void:
	add_to_group("ambient_traffic")
	_build_car()
	_add_camera_occluder(Vector3(1.95, 1.55, 3.9), 0.82)
	if route.size() > 1:
		global_position = route[0].lerp(route[1], route_start_progress)
		target_index = 1

func _add_camera_occluder(bounds_size: Vector3, center_height: float) -> void:
	var occluder := AnimatableBody3D.new()
	occluder.name = "CameraOccluder"
	occluder.set_script(CAMERA_OCCLUDER_SCRIPT)
	occluder.set("bounds_size", bounds_size)
	occluder.set("center_height", center_height)
	add_child(occluder)


func _build_car() -> void:
	body_visual = Node3D.new()
	add_child(body_visual)
	var paint := StandardMaterial3D.new()
	paint.albedo_color = paint_color
	paint.roughness = 0.42
	var glass := StandardMaterial3D.new()
	glass.albedo_color = Color(0.08, 0.15, 0.18)
	glass.metallic = 0.15
	var rubber := StandardMaterial3D.new()
	rubber.albedo_color = Color(0.025, 0.028, 0.03)
	var chassis := MeshInstance3D.new()
	var chassis_mesh := BoxMesh.new()
	chassis_mesh.size = Vector3(1.75, 0.58, 3.45)
	chassis.mesh = chassis_mesh
	chassis.position.y = 0.48
	chassis.material_override = paint
	body_visual.add_child(chassis)
	var cabin := MeshInstance3D.new()
	var cabin_mesh := BoxMesh.new()
	cabin_mesh.size = Vector3(1.42, 0.72, 1.65)
	cabin.mesh = cabin_mesh
	cabin.position = Vector3(0, 1.08, 0.1)
	cabin.material_override = glass
	body_visual.add_child(cabin)
	for x in [-0.88, 0.88]:
		for z in [-1.12, 1.12]:
			var wheel := MeshInstance3D.new()
			var wheel_mesh := CylinderMesh.new()
			wheel_mesh.top_radius = 0.34
			wheel_mesh.bottom_radius = 0.34
			wheel_mesh.height = 0.22
			wheel.mesh = wheel_mesh
			wheel.rotation.z = PI * 0.5
			wheel.position = Vector3(x, 0.32, z)
			wheel.material_override = rubber
			body_visual.add_child(wheel)
			wheel_nodes.append(wheel)
	# Distinct glass panels, mirrors and bumpers help traffic read as cars at street level.
	var front_window := MeshInstance3D.new()
	var front_window_mesh := BoxMesh.new()
	front_window_mesh.size = Vector3(1.25, 0.48, 0.06)
	front_window.mesh = front_window_mesh
	front_window.position = Vector3(0, 1.12, -0.78)
	front_window.material_override = glass
	body_visual.add_child(front_window)
	var rear_window := MeshInstance3D.new()
	var rear_window_mesh := BoxMesh.new()
	rear_window_mesh.size = Vector3(1.25, 0.44, 0.06)
	rear_window.mesh = rear_window_mesh
	rear_window.position = Vector3(0, 1.12, 0.98)
	rear_window.material_override = glass
	body_visual.add_child(rear_window)
	for side in [-1.0, 1.0]:
		var side_window := MeshInstance3D.new()
		var side_window_mesh := BoxMesh.new()
		side_window_mesh.size = Vector3(0.06, 0.42, 1.25)
		side_window.mesh = side_window_mesh
		side_window.position = Vector3(side * 0.72, 1.1, 0.08)
		side_window.material_override = glass
		body_visual.add_child(side_window)
		var mirror := MeshInstance3D.new()
		var mirror_mesh := BoxMesh.new()
		mirror_mesh.size = Vector3(0.2, 0.13, 0.24)
		mirror.mesh = mirror_mesh
		mirror.position = Vector3(side * 0.94, 0.98, -0.58)
		mirror.material_override = rubber
		body_visual.add_child(mirror)
		var tail := MeshInstance3D.new()
		var tail_mesh := BoxMesh.new()
		tail_mesh.size = Vector3(0.3, 0.16, 0.06)
		tail.mesh = tail_mesh
		tail.position = Vector3(side * 0.58, 0.55, 1.74)
		var tail_material := StandardMaterial3D.new()
		tail_material.albedo_color = Color(0.72, 0.035, 0.025)
		tail_material.emission_enabled = true
		tail_material.emission = Color(0.38, 0.012, 0.008)
		tail_material.emission_energy_multiplier = 0.0
		traffic_lamp_materials.append(tail_material)
		tail.material_override = tail_material
		body_visual.add_child(tail)
	var bumper := MeshInstance3D.new()
	var bumper_mesh := BoxMesh.new()
	bumper_mesh.size = Vector3(1.62, 0.16, 0.12)
	bumper.mesh = bumper_mesh
	bumper.position = Vector3(0, 0.2, -1.76)
	bumper.material_override = rubber
	body_visual.add_child(bumper)
	var rear_bumper := MeshInstance3D.new()
	var rear_bumper_mesh := BoxMesh.new()
	rear_bumper_mesh.size = Vector3(1.62, 0.16, 0.12)
	rear_bumper.mesh = rear_bumper_mesh
	rear_bumper.position = Vector3(0, 0.2, 1.76)
	rear_bumper.material_override = rubber
	body_visual.add_child(rear_bumper)
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.84, 0.52)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(0.9, 0.62, 0.28)
	lamp_material.emission_energy_multiplier = 0.0
	traffic_lamp_materials.append(lamp_material)
	for x in [-0.58, 0.58]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.28, 0.12, 0.06)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(x, 0.56, -1.75)
		lamp.material_override = lamp_material
		body_visual.add_child(lamp)
		var beam := SpotLight3D.new()
		beam.position = Vector3(x, 0.54, -1.78)
		beam.light_color = Color(1.0, 0.86, 0.65)
		beam.light_energy = 0.0
		beam.spot_range = 18.0
		beam.spot_angle = 32.0
		beam.shadow_enabled = false
		body_visual.add_child(beam)
		traffic_headlights.append(beam)

func _process(delta: float) -> void:
	if route.size() < 2:
		return
	var target: Vector3 = route[target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 1.2:
		target_index = (target_index + 1) % route.size()
		return
	var direction := offset.normalized()
	# Nearby-actor scans are refreshed at 8 Hz; movement still updates every frame.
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
	var target_yaw := atan2(-direction.x, -direction.z)
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 4.0, 1.0))
	var wheel_spin := traffic_speed * delta / 0.34
	for wheel in wheel_nodes:
		wheel.rotate_object_local(Vector3.UP, wheel_spin)
	var steering_amount := wrapf(target_yaw - rotation.y, -PI, PI)
	body_visual.rotation.z = lerpf(body_visual.rotation.z, clampf(-steering_amount * 0.12, -0.07, 0.07), minf(delta * 3.0, 1.0))



func _player_vehicle_yield_factor() -> float:
	# Ambient traffic gives a little room to a player who is actively driving.
	var nearest_player_vehicle := INF
	for vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		if not is_instance_valid(vehicle):
			continue
		var active_driver: Variant = vehicle.get("driver")
		if not is_instance_valid(active_driver):
			continue
		var player_vehicle_position: Vector3 = vehicle.global_position
		player_vehicle_position.y = 0.0
		var traffic_position := global_position
		traffic_position.y = 0.0
		nearest_player_vehicle = minf(nearest_player_vehicle, traffic_position.distance_to(player_vehicle_position))
	if nearest_player_vehicle < 4.5:
		return 0.0
	if nearest_player_vehicle < 9.0:
		return 0.35
	return 1.0

func _pedestrian_yield_factor() -> float:
	# Only yield to pedestrians explicitly assigned to a marked traffic crossing.
	var closest_crossing_distance := INF
	for pedestrian in get_tree().get_nodes_in_group("ambient_pedestrians"):
		if not is_instance_valid(pedestrian):
			continue
		var crossing_targets: Array = pedestrian.get("traffic_crossing_target_indices")
		if crossing_targets.is_empty():
			continue
		var pedestrian_position: Vector3 = pedestrian.global_position
		pedestrian_position.y = 0.0
		var vehicle_position := global_position
		vehicle_position.y = 0.0
		closest_crossing_distance = minf(closest_crossing_distance, vehicle_position.distance_to(pedestrian_position))
	if closest_crossing_distance < 2.8:
		return 0.0
	if closest_crossing_distance < 6.5:
		return 0.28
	return 1.0

func set_night_factor(night_factor: float) -> void:
	var brightness := clampf(night_factor, 0.0, 1.0)
	for beam in traffic_headlights:
		if is_instance_valid(beam):
			beam.light_energy = brightness * 1.35
	for lamp_material in traffic_lamp_materials:
		if is_instance_valid(lamp_material):
			lamp_material.emission_energy_multiplier = brightness * 1.4


func _traffic_following_yield_factor() -> float:
	# Keep a safe gap from another ambient vehicle travelling in the same direction.
	var forward := -global_transform.basis.z
	forward.y = 0.0
	if forward.length_squared() < 0.01:
		return 1.0
	forward = forward.normalized()
	var nearest_gap := INF
	for other in get_tree().get_nodes_in_group("ambient_traffic"):
		if other == self or not is_instance_valid(other):
			continue
		var other_position: Vector3 = other.global_position
		var offset := other_position - global_position
		offset.y = 0.0
		var ahead := offset.dot(forward)
		if ahead <= 0.0 or ahead > 13.0:
			continue
		var lateral := (offset - forward * ahead).length()
		if lateral > 2.4:
			continue
		var other_forward: Vector3 = -other.global_transform.basis.z
		other_forward.y = 0.0
		if other_forward.length_squared() < 0.01 or forward.dot(other_forward.normalized()) < 0.72:
			continue
		nearest_gap = minf(nearest_gap, ahead)
	if nearest_gap < 3.2:
		return 0.0
	if nearest_gap < 5.0:
		return 0.3
	if nearest_gap < 8.0:
		return 0.62
	return 1.0
