extends Node3D
class_name AmbientPedestrian

@export var walk_speed: float = 1.15
@export var route: Array = []
@export var shirt_color: Color = Color(0.18, 0.32, 0.58)
var target_index := 0
var body_visual: Node3D
var head_visual: Node3D
var idle_look_target := 0.0
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var gait_time := 0.0
var waypoint_pause := 0.0
var pause_rng := RandomNumberGenerator.new()

func _ready() -> void:
	add_to_group("ambient_pedestrians")
	pause_rng.randomize()
	_build_figure()
	if route.size() > 1:
		global_position = route[0]
		target_index = 1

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
	left_leg = _make_limb(Vector3(0.16, 0.48, 0.16), Vector3(-0.16, 0.25, 0.0), _make_material(Color(0.12, 0.14, 0.17)))
	right_leg = _make_limb(Vector3(0.16, 0.48, 0.16), Vector3(0.16, 0.25, 0.0), _make_material(Color(0.12, 0.14, 0.17)))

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

func _process(delta: float) -> void:
	if route.size() < 2:
		return
	if waypoint_pause > 0.0:
		waypoint_pause = maxf(0.0, waypoint_pause - delta)
		left_arm.rotation.x = lerpf(left_arm.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		right_arm.rotation.x = lerpf(right_arm.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		left_leg.rotation.x = lerpf(left_leg.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		right_leg.rotation.x = lerpf(right_leg.rotation.x, 0.0, minf(delta * 4.0, 1.0))
		body_visual.position.y = lerpf(body_visual.position.y, 0.0, minf(delta * 3.0, 1.0))
		if is_instance_valid(head_visual):
			head_visual.rotation.y = lerp_angle(head_visual.rotation.y, idle_look_target, minf(delta * 1.8, 1.0))
		return
	var target := route[target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 0.45:
		target_index = (target_index + 1) % route.size()
		waypoint_pause = pause_rng.randf_range(0.8, 2.4)
		idle_look_target = pause_rng.randf_range(-0.72, 0.72)
		return
	var direction := offset.normalized()
	global_position += direction * walk_speed * delta
	rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.0)
	if is_instance_valid(head_visual):
		head_visual.rotation.y = lerp_angle(head_visual.rotation.y, 0.0, minf(delta * 3.0, 1.0))
	gait_time += delta * walk_speed * 5.5
	var stride := sin(gait_time) * 0.48
	left_arm.rotation.x = stride
	right_arm.rotation.x = -stride
	left_leg.rotation.x = -stride * 0.85
	right_leg.rotation.x = stride * 0.85
	body_visual.position.y = absf(sin(gait_time * 2.0)) * 0.025
