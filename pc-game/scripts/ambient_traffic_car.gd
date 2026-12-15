extends Node3D
class_name AmbientTrafficCar

@export var route: Array = []
@export var cruise_speed: float = 7.0
@export var paint_color: Color = Color(0.72, 0.18, 0.12)

var target_index := 1
var body_visual: Node3D

func _ready() -> void:
	add_to_group("ambient_traffic")
	_build_car()
	if route.size() > 1:
		global_position = route[0]
		target_index = 1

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
	var lamp_material := StandardMaterial3D.new()
	lamp_material.albedo_color = Color(1.0, 0.84, 0.52)
	lamp_material.emission_enabled = true
	lamp_material.emission = Color(0.9, 0.62, 0.28)
	for x in [-0.58, 0.58]:
		var lamp := MeshInstance3D.new()
		var lamp_mesh := BoxMesh.new()
		lamp_mesh.size = Vector3(0.28, 0.12, 0.06)
		lamp.mesh = lamp_mesh
		lamp.position = Vector3(x, 0.56, -1.75)
		lamp.material_override = lamp_material
		body_visual.add_child(lamp)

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
	global_position += direction * cruise_speed * delta
	rotation.y = lerp_angle(rotation.y, atan2(-direction.x, -direction.z), delta * 4.0)
