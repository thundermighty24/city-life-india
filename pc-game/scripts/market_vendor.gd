extends Node3D
class_name MarketVendor

@export var vendor_name: String = "Suresh"
@export_multiline var greeting: String = "Fresh catch from the coast this morning. The harbour has been unusually busy after dark."
@export_multiline var follow_up: String = "A sealed truck came through before dawn. No market delivery is supposed to arrive from the old warehouse."

var idle_time := 0.0
var figure: Node3D

func _ready() -> void:
	add_to_group("story_interactable")
	_build_vendor()

func _process(delta: float) -> void:
	idle_time += delta
	if is_instance_valid(figure):
		figure.rotation.y = sin(idle_time * 0.7) * 0.08

func _build_vendor() -> void:
	figure = Node3D.new()
	figure.name = "VendorFigure"
	add_child(figure)
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = Color(0.12, 0.34, 0.29)
	var body := MeshInstance3D.new()
	var torso := CapsuleMesh.new()
	torso.radius = 0.3
	torso.height = 1.35
	body.mesh = torso
	body.position.y = 0.78
	body.material_override = shirt
	figure.add_child(body)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.56, 0.36, 0.24)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.2
	head_mesh.height = 0.4
	head.mesh = head_mesh
	head.position.y = 1.62
	head.material_override = skin
	figure.add_child(head)
	var counter := MeshInstance3D.new()
	var counter_mesh := BoxMesh.new()
	counter_mesh.size = Vector3(0.5, 0.12, 0.35)
	counter.mesh = counter_mesh
	counter.position = Vector3(0, 1.05, -0.32)
	counter.material_override = shirt
	figure.add_child(counter)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not hud:
		return
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and int(manager.stage) >= 3:
		hud.show_dialogue(vendor_name, follow_up)
	else:
		hud.show_dialogue(vendor_name, greeting)
