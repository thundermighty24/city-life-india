extends Node3D
class_name AmbientMotorcycle

const CAMERA_OCCLUDER_SCRIPT = preload("res://scripts/ambient_camera_occluder.gd")

@export var route: Array = []
@export var cruise_speed: float = 8.0
@export var bike_color: Color = Color(0.72, 0.12, 0.08)
@export_range(0.0, 0.95, 0.01) var route_start_progress: float = 0.0

var target_index := 1
var current_traffic_speed := 0.0
var bike_visual: Node3D
var wheels: Array[MeshInstance3D] = []
var lamp_material: StandardMaterial3D
var headlight: SpotLight3D
var yield_refresh_timer := 0.0
var cached_player_yield_factor := 1.0
var cached_pedestrian_yield_factor := 1.0
var cached_following_yield_factor := 1.0
var cached_signal_yield_factor := 1.0
var cached_city_speed_factor := 1.0

func _ready() -> void:
	add_to_group("ambient_traffic")
	_build_motorcycle()
	_add_camera_occluder(Vector3(1.0, 1.95, 2.55), 0.96)
	if route.size() > 1:
		global_position = route[0].lerp(route[1], route_start_progress)
		target_index = 1

func _mat(color: Color, roughness: float = 0.68) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = at
	item.material_override = material
	parent.add_child(item)
	return item

func _rod(parent: Node3D, radius: float, length: float, at: Vector3, material: Material, along: Vector3 = Vector3.UP) -> MeshInstance3D:
	var item := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.height = length
	item.mesh = mesh
	item.position = at
	item.quaternion = Quaternion(Vector3.UP, along.normalized())
	item.material_override = material
	parent.add_child(item)
	return item

func _add_camera_occluder(bounds_size: Vector3, center_height: float) -> void:
	var occluder := AnimatableBody3D.new()
	occluder.name = "CameraOccluder"
	occluder.set_script(CAMERA_OCCLUDER_SCRIPT)
	occluder.set("bounds_size", bounds_size)
	occluder.set("center_height", center_height)
	add_child(occluder)


func _build_motorcycle() -> void:
	bike_visual = Node3D.new()
	add_child(bike_visual)
	var frame := _mat(Color(0.12, 0.13, 0.13))
	var paint := _mat(bike_color, 0.34)
	var chrome := _mat(Color(0.55, 0.58, 0.56), 0.24)
	var rubber := _mat(Color(0.018, 0.02, 0.021))
	var seat := _mat(Color(0.055, 0.045, 0.04))
	var shirt := _mat(Color(0.18, 0.28, 0.48))
	var trousers := _mat(Color(0.12, 0.13, 0.15))
	var helmet := _mat(Color(0.88, 0.7, 0.12), 0.25)
	# Two narrow wheels, connected by a visible motorcycle frame.
	for z in [-0.92, 0.92]:
		var wheel := MeshInstance3D.new()
		var wheel_mesh := CylinderMesh.new()
		wheel_mesh.top_radius = 0.34
		wheel_mesh.bottom_radius = 0.34
		wheel_mesh.height = 0.14
		wheel.mesh = wheel_mesh
		wheel.rotation.z = PI * 0.5
		wheel.position = Vector3(0, 0.36, z)
		wheel.material_override = rubber
		bike_visual.add_child(wheel)
		wheels.append(wheel)
		_rod(bike_visual, 0.075, 0.18, Vector3(0, 0.36, z), chrome, Vector3.RIGHT)
	_rod(bike_visual, 0.055, 1.05, Vector3(0, 0.66, 0), frame, Vector3(0.0, 0.42, -0.91))
	_rod(bike_visual, 0.06, 0.92, Vector3(0, 0.63, 0.05), frame, Vector3(0.0, 0.42, 0.91))
	_box(bike_visual, Vector3(0.48, 0.22, 0.62), Vector3(0, 0.78, 0.12), paint)
	_box(bike_visual, Vector3(0.42, 0.13, 0.82), Vector3(0, 0.91, 0.62), seat)
	_box(bike_visual, Vector3(0.28, 0.12, 0.42), Vector3(0, 0.98, -0.42), paint)
	# Front fork and handlebars.
	_rod(bike_visual, 0.045, 0.84, Vector3(0, 0.78, -0.82), chrome, Vector3(0, 0.48, -0.88))
	_rod(bike_visual, 0.035, 0.76, Vector3(0, 1.13, -0.88), frame, Vector3.RIGHT)
	_box(bike_visual, Vector3(0.12, 0.2, 0.1), Vector3(0, 1.08, -0.88), chrome)
	# Rear mudguard, exhaust, mirrors and rear lamp.
	_rod(bike_visual, 0.055, 1.12, Vector3(0.24, 0.38, 0.62), chrome, Vector3(0, 0.06, 1))
	for side in [-1.0, 1.0]:
		_rod(bike_visual, 0.025, 0.42, Vector3(side * 0.3, 1.34, -0.78), frame, Vector3(side * 0.45, 0.35, -0.82))
		_box(bike_visual, Vector3(0.16, 0.09, 0.12), Vector3(side * 0.3, 1.52, -0.98), chrome)
	var rear_light := _mat(Color(0.72, 0.025, 0.018))
	rear_light.emission_enabled = true
	rear_light.emission = Color(0.65, 0.015, 0.01)
	rear_light.emission_energy_multiplier = 0.0
	_box(bike_visual, Vector3(0.22, 0.13, 0.08), Vector3(0, 0.76, 1.04), rear_light)
	lamp_material = _mat(Color(1.0, 0.86, 0.55))
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(1.0, 0.7, 0.3)
	lamp_material.emission_energy_multiplier = 0.0
	_box(bike_visual, Vector3(0.28, 0.22, 0.1), Vector3(0, 1.0, -0.96), lamp_material)
	headlight = SpotLight3D.new()
	headlight.position = Vector3(0, 1.0, -1.02)
	headlight.light_color = Color(1.0, 0.84, 0.6)
	headlight.light_energy = 0.0
	headlight.spot_range = 21.0
	headlight.spot_angle = 28.0
	headlight.shadow_enabled = false
	bike_visual.add_child(headlight)
	# Simple helmeted rider silhouette, seated astride the bike.
	_rod(bike_visual, 0.19, 0.52, Vector3(0, 1.32, 0.32), shirt, Vector3(0.0, 0.22, -0.98))
	var rider_head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	rider_head.mesh = head_mesh
	rider_head.position = Vector3(0, 1.68, -0.12)
	rider_head.material_override = helmet
	bike_visual.add_child(rider_head)
	_rod(bike_visual, 0.07, 0.48, Vector3(-0.14, 1.2, -0.48), shirt, Vector3(-0.25, -0.1, -0.96))
	_rod(bike_visual, 0.07, 0.48, Vector3(0.14, 1.2, -0.48), shirt, Vector3(0.25, -0.1, -0.96))
	_rod(bike_visual, 0.075, 0.48, Vector3(-0.13, 0.82, 0.62), trousers, Vector3(-0.25, -0.2, 0.94))
	_rod(bike_visual, 0.075, 0.48, Vector3(0.13, 0.82, 0.62), trousers, Vector3(0.25, -0.2, 0.94))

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
	rotation.y = lerp_angle(rotation.y, target_yaw, minf(delta * 5.0, 1.0))
	for wheel in wheels:
		wheel.rotate_object_local(Vector3.UP, traffic_speed * delta / 0.34)
	bike_visual.rotation.z = lerpf(bike_visual.rotation.z, clampf(wrapf(target_yaw - rotation.y, -PI, PI) * -0.14, -0.09, 0.09), minf(delta * 4.0, 1.0))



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
	if is_instance_valid(headlight):
		headlight.light_energy = brightness * 1.0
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
