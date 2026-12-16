extends Node3D
class_name MarketVendor

@export var vendor_name: String = "Suresh"
@export_multiline var greeting: String = "Fresh catch from the coast this morning. The harbour has been unusually busy after dark."
@export_multiline var follow_up: String = "A sealed truck came through before dawn. No market delivery is supposed to arrive from the old warehouse."
@export var shop_category: String = "food"
@export var market_label: String = "MARINA MARKET · SHOP"

var idle_time := 0.0
var figure: Node3D
var left_arm: Node3D
var right_arm: Node3D
var head_visual: Node3D
var greeting_time := 0.0
var greeting_cooldown := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_vendor()

func _process(delta: float) -> void:
	idle_time += delta
	greeting_cooldown = maxf(0.0, greeting_cooldown - delta)
	var shopper := _find_nearby_shopper()
	if is_instance_valid(shopper):
		var toward_shopper := shopper.global_position - global_position
		toward_shopper.y = 0.0
		if toward_shopper.length_squared() > 0.01:
			figure.rotation.y = lerp_angle(figure.rotation.y, atan2(toward_shopper.x, toward_shopper.z), minf(delta * 2.0, 1.0))
		if greeting_cooldown <= 0.0 and greeting_time <= 0.0:
			greeting_time = 1.25
			greeting_cooldown = 5.5
	if greeting_time > 0.0:
		greeting_time = maxf(0.0, greeting_time - delta)
	if is_instance_valid(figure) and not is_instance_valid(shopper):
		figure.rotation.y = lerp_angle(figure.rotation.y, sin(idle_time * 0.7) * 0.08, minf(delta * 1.2, 1.0))
	if is_instance_valid(left_arm):
		left_arm.rotation.x = sin(idle_time * 1.1) * 0.045
	if is_instance_valid(right_arm):
		var wave := sin((1.25 - greeting_time) * 10.0) * 0.72 if greeting_time > 0.0 else 0.0
		right_arm.rotation.x = -0.12 + sin(idle_time * 1.35) * 0.12 - (1.05 if greeting_time > 0.0 else 0.0) + wave
	if is_instance_valid(head_visual):
		var greeting_progress := 1.0 - greeting_time / 1.25
		var nod := -0.13 * sin(greeting_progress * PI) if greeting_time > 0.0 else 0.0
		head_visual.rotation.x = lerpf(head_visual.rotation.x, nod, minf(delta * 5.0, 1.0))


func _find_nearby_shopper() -> Node3D:
	var closest: Node3D
	var closest_distance := 7.0
	for pedestrian in get_tree().get_nodes_in_group("ambient_pedestrians"):
		if not is_instance_valid(pedestrian) or pedestrian.get("is_bus_passenger") == true:
			continue
		var distance := global_position.distance_to(pedestrian.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = pedestrian as Node3D
	return closest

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
	head_visual = Node3D.new()
	head_visual.position.y = 1.62
	figure.add_child(head_visual)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.2
	head_mesh.height = 0.4
	head.mesh = head_mesh
	head.material_override = skin
	head_visual.add_child(head)
	left_arm = _make_vendor_arm(Vector3(-0.36, 1.05, 0.0), shirt)
	right_arm = _make_vendor_arm(Vector3(0.36, 1.05, 0.0), shirt)
	var counter := MeshInstance3D.new()
	var counter_mesh := BoxMesh.new()
	counter_mesh.size = Vector3(0.5, 0.12, 0.35)
	counter.mesh = counter_mesh
	counter.position = Vector3(0, 1.05, -0.32)
	counter.material_override = shirt
	figure.add_child(counter)

func _make_vendor_arm(at: Vector3, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	figure.add_child(pivot)
	var arm := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.105
	capsule.height = 0.72
	arm.mesh = capsule
	arm.position.y = -0.31
	arm.material_override = material
	pivot.add_child(arm)
	return pivot

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(hud):
		return
	if hud.has_method("open_shop"):
		hud.open_shop(shop_category, market_label)
	hud.show_message("%s: %s" % [vendor_name, greeting])
