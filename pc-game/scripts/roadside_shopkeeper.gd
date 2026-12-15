extends Node3D
class_name RoadsideShopkeeper

@export var shop_name := "Tea Kada"
@export_multiline var greeting := "Welcome! Fresh tea and snacks are ready. The Marina road gets busy around sunset."
var elapsed := 0.0
var arm: Node3D
var greeting_time := 0.0
var greeting_cooldown := 0.0
var greeting_figure: Node3D
var head_visual: Node3D

func _ready() -> void:
	add_to_group("story_interactable")
	_build_person()

func _process(delta: float) -> void:
	elapsed += delta
	greeting_cooldown = maxf(0.0, greeting_cooldown - delta)
	var shopper := _find_nearby_shopper()
	if is_instance_valid(shopper):
		var direction := shopper.global_position - global_position
		direction.y = 0.0
		if direction.length_squared() > 0.01:
			greeting_figure.rotation.y = lerp_angle(greeting_figure.rotation.y, atan2(direction.x, direction.z), minf(delta * 2.0, 1.0))
		if greeting_cooldown <= 0.0 and greeting_time <= 0.0:
			greeting_time = 1.0
			greeting_cooldown = 6.0
	greeting_time = maxf(0.0, greeting_time - delta)
	if is_instance_valid(arm):
		var wave := sin((1.0 - greeting_time) * 9.0) * 0.62 if greeting_time > 0.0 else 0.0
		arm.rotation.x = -0.18 + sin(elapsed * 1.4) * 0.16 - (0.78 if greeting_time > 0.0 else 0.0) + wave
	if is_instance_valid(head_visual):
		var greeting_progress := 1.0 - greeting_time
		var nod := -0.12 * sin(greeting_progress * PI) if greeting_time > 0.0 else 0.0
		head_visual.rotation.x = lerpf(head_visual.rotation.x, nod, minf(delta * 5.0, 1.0))
	if not is_instance_valid(shopper) and is_instance_valid(greeting_figure):
		greeting_figure.rotation.y = lerp_angle(greeting_figure.rotation.y, 0.0, minf(delta * 0.8, 1.0))

func _find_nearby_shopper() -> Node3D:
	var closest: Node3D
	var closest_distance := 6.0
	for pedestrian in get_tree().get_nodes_in_group("ambient_pedestrians"):
		if not is_instance_valid(pedestrian) or pedestrian.get("is_bus_passenger") == true:
			continue
		var distance := global_position.distance_to(pedestrian.global_position)
		if distance < closest_distance:
			closest_distance = distance
			closest = pedestrian as Node3D
	return closest

func _build_person() -> void:
	greeting_figure = Node3D.new()
	greeting_figure.name = "ShopkeeperFigure"
	add_child(greeting_figure)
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
	greeting_figure.add_child(torso)
	head_visual = Node3D.new()
	head_visual.position.y = 1.48
	greeting_figure.add_child(head_visual)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	head.mesh = head_mesh
	head.material_override = skin
	head_visual.add_child(head)
	arm = Node3D.new()
	arm.position = Vector3(0.3, 1.0, 0)
	greeting_figure.add_child(arm)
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
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	var price := 20
	var recovery := 35.0
	if int(player.cash_balance) < price:
		hud.show_dialogue(shop_name, "A cup of tea costs ₹20. Come back when you have enough cash.")
		return
	if float(player.sprint_stamina) >= 99.5:
		hud.show_dialogue(shop_name, greeting + "\nYou look rested already. Stop by when you need a break.")
		return
	player.cash_balance -= price
	player.sprint_stamina = minf(100.0, float(player.sprint_stamina) + recovery)
	if player.has_method("save_now"):
		player.save_now()
	hud.show_dialogue(shop_name, "Tea and a hot snack · ₹20\nYour stamina is refreshed. Thanks for supporting the local shop!")
