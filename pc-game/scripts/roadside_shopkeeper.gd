extends Node3D
class_name RoadsideShopkeeper

@export var shop_name := "Tea Kada"
@export_multiline var greeting := "Welcome! Fresh tea and snacks are ready. The Marina road gets busy around sunset."
var elapsed := 0.0
var arm: Node3D

func _ready() -> void:
	add_to_group("story_interactable")
	_build_person()

func _process(delta: float) -> void:
	elapsed += delta
	if is_instance_valid(arm):
		arm.rotation.x = -0.18 + sin(elapsed * 1.4) * 0.16

func _build_person() -> void:
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.55, 0.34, 0.23)
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = Color(0.78, 0.38, 0.12)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.27
	torso_mesh.height = 1.1
	torso.mesh = torso_mesh
	torso.position.y = 0.72
	torso.material_override = shirt
	add_child(torso)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	head.mesh = head_mesh
	head.position.y = 1.48
	head.material_override = skin
	add_child(head)
	arm = Node3D.new()
	arm.position = Vector3(0.3, 1.0, 0)
	add_child(arm)
	var arm_mesh := CapsuleMesh.new()
	arm_mesh.radius = 0.09
	arm_mesh.height = 0.58
	var arm_part := MeshInstance3D.new()
	arm_part.mesh = arm_mesh
	arm_part.position.y = -0.25
	arm_part.material_override = shirt
	arm.add_child(arm_part)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_dialogue(shop_name, greeting)
