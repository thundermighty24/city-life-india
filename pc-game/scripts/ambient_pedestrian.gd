extends Node3D
class_name AmbientPedestrian

@export var walk_speed: float = 1.15
@export var route: Array = []
@export var shirt_color: Color = Color(0.18, 0.32, 0.58)
var target_index := 0
var body_visual: Node3D

func _ready() -> void:
	add_to_group("ambient_pedestrians")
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
	head.position.y = 1.48
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.48, 0.30, 0.21)
	head.material_override = skin
	body_visual.add_child(head)

func _process(delta: float) -> void:
	if route.size() < 2:
		return
	var target := route[target_index]
	var offset := target - global_position
	offset.y = 0.0
	if offset.length() < 0.45:
		target_index = (target_index + 1) % route.size()
		return
	var direction := offset.normalized()
	global_position += direction * walk_speed * delta
	rotation.y = lerp_angle(rotation.y, atan2(direction.x, direction.z), delta * 5.0)
	body_visual.position.y = absf(sin(Time.get_ticks_msec() * 0.009)) * 0.035
