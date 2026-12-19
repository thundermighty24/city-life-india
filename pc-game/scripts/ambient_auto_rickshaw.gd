extends Node3D
class_name AmbientAutoRickshaw

const CAMERA_OCCLUDER_SCRIPT = preload("res://scripts/ambient_camera_occluder.gd")

@export var route: Array = []
@export var cruise_speed: float = 4.8
@export var body_color: Color = Color(0.12, 0.42, 0.22)
@export_range(0.0, 0.95, 0.01) var route_start_progress: float = 0.0

var target_index := 1
var current_traffic_speed := 0.0
var body_visual: Node3D
var wheel_nodes: Array[MeshInstance3D] = []
var lamp_materials: Array[StandardMaterial3D] = []
var headlight_beams: Array[SpotLight3D] = []
var yield_refresh_timer := 0.0
var cached_player_yield_factor := 1.0
var cached_pedestrian_yield_factor := 1.0
var cached_following_yield_factor := 1.0
var cached_signal_yield_factor := 1.0
var cached_city_speed_factor := 1.0

func _ready() -> void:
	add_to_group("ambient_traffic")
	_build_rickshaw()
	_add_camera_occluder(Vector3(1.7, 2.05, 2.8), 1.0)
	if route.size() > 1:
		global_position = route[0].lerp(route[1], route_start_progress)
		target_index = 1

func _mat(color: Color, roughness: float = 0.72) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _part(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	mesh_node.material_override = material
	parent.add_child(mesh_node)
	return mesh_node

func _add_camera_occluder(bounds_size: Vector3, center_height: float) -> void:
	var occluder := AnimatableBody3D.new()
	occluder.name = "CameraOccluder"
	occluder.set_script(CAMERA_OCCLUDER_SCRIPT)
	occluder.set("bounds_size", bounds_size)
	occluder.set("center_height", center_height)
	add_child(occluder)


func _build_rickshaw() -> void:
	body_visual = Node3D.new()
	add_child(body_visual)
	var green := _mat(body_color)
	var yellow := _mat(Color(0.96, 0.68, 0.08))
	var dark := _mat(Color(0.055, 0.065, 0.06))
	var glass := _mat(Color(0.12, 0.22, 0.22), 0.28)
	var seat := _mat(Color(0.22, 0.12, 0.075))
	# Passenger cabin and open-sided lower body.
	_part(body_visual, Vector3(1.42, 0.55, 1.9), Vector3(0, 0.58, 0.28), green)
	_part(body_visual, Vector3(1.5, 0.17, 1.98), Vector3(0, 0.9, 0.28), yellow)
	_part(body_visual, Vector3(1.34, 0.12, 1.35), Vector3(0, 1.0, 0.35), seat)
	# Tall yellow canopy with dark window openings and thin pillars.
	_part(body_visual, Vector3(1.48, 0.14, 1.92), Vector3(0, 1.94, 0.32), yellow)
	for side in [-1.0, 1.0]:
		_part(body_visual, Vector3(0.09, 0.94, 0.1), Vector3(side * 0.68, 1.46, -0.28), dark)
		_part(body_visual, Vector3(0.09, 0.94, 0.1), Vector3(side * 0.68, 1.46, 0.94), dark)
		_part(body_visual, Vector3(0.06, 0.62, 0.92), Vector3(side * 0.7, 1.49, 0.32), glass)
	# Front windscreen, dashboard, mudguard and single front fork.
	_part(body_visual, Vector3(1.0, 0.64, 0.07), Vector3(0, 1.42, -0.72), glass)
	_part(body_visual, Vector3(1.1, 0.16, 0.48), Vector3(0, 0.95, -0.83), yellow)
	_part(body_visual, Vector3(0.16, 0.68, 0.16), Vector3(0, 0.72, -1.0), dark)
	_part(body_visual, Vector3(0.12, 0.5, 0.12), Vector3(0, 0.72, -1.12), dark)
	for side in [-1.0, 1.0]:
		_part(body_visual, Vector3(0.22, 0.16, 0.18), Vector3(side * 0.83, 1.1, -0.62), dark)
		var mirror := _part(body_visual, Vector3(0.12, 0.22, 0.1), Vector3(side * 0.84, 1.64, -0.68), glass)
	# Two rear wheels and one front wheel: unmistakably a three-wheeler.
	for wheel_data in [Vector3(-0.66, 0.34, 0.88), Vector3(0.66, 0.34, 0.88), Vector3(0, 0.34, -1.12)]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.34
		wheel_mesh.bottom_radius = 0.34
		wheel_mesh.height = 0.2
		wheel.mesh = wheel_mesh
		wheel.rotation.z = PI * 0.5
		wheel.position = wheel_data
		wheel.material_override = dark
		body_visual.add_child(wheel)
		wheel_nodes.append(wheel)
	var head_mat := _mat(Color(1.0, 0.86, 0.52))
	head_mat.emission_enabled = true
	head_mat.emission = Color(1.0, 0.7, 0.3)
	head_mat.emission_energy_multiplier = 0.0
	lamp_materials.append(head_mat)
	var head := _part(body_visual, Vector3(0.34, 0.22, 0.08), Vector3(0, 0.82, -1.08), head_mat)
	var tail_mat := _mat(Color(0.7, 0.035, 0.02))
	tail_mat.emission_enabled = true
	tail_mat.emission = Color(0.6, 0.02, 0.01)
	tail_mat.emission_energy_multiplier = 0.0
	lamp_materials.append(tail_mat)
	_part(body_visual, Vector3(0.28, 0.16, 0.07), Vector3(0, 0.62, 1.28), tail_mat)
	for side in [-1.0, 1.0]:
		var beam := SpotLight3D.new()
		beam.position = Vector3(side * 0.18, 0.82, -1.12)
		beam.light_color = Color(1.0, 0.84, 0.58)
		beam.light_energy = 0.0
		beam.spot_range = 15.0
		beam.spot_angle = 30.0
		beam.shadow_enabled = false
		body_visual.add_child(beam)
		headlight_beams.append(beam)
	_part(body_visual, Vector3(0.56, 0.08, 0.12), Vector3(0, 0.27, -1.28), dark)

func _process(delta: float) -> void:
	if route.size() < 2:
		return
	var target: Vector3 = route[target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 1.0:
		target_index = (target_index + 1) % route.size()
		return
	var direction := offset.normalized()
	# Refresh nearby-actor scans at 8 Hz while keeping movement smooth each frame.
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
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 4.5, 1.0))
	for wheel in wheel_nodes:
		wheel.rotate_object_local(Vector3.UP, traffic_speed * delta / 0.34)
	body_visual.rotation.z = lerpf(body_visual.rotation.z, clampf(wrapf(target_yaw - rotation.y, -PI, PI) * -0.1, -0.06, 0.06), minf(delta * 3.0, 1.0))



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
	for beam in headlight_beams:
		if is_instance_valid(beam):
			beam.light_energy = brightness * 1.1
	for material in lamp_materials:
		if is_instance_valid(material):
			material.emission_energy_multiplier = brightness * 1.35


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
