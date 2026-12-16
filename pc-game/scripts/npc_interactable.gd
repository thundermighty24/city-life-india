extends Node3D
class_name StoryNPC

@export var character_name: String = "Maya"
@export_multiline var opening_line: String = "You made it. We need to talk about what happened at the harbour."

var body_visual: MeshInstance3D
var head_pivot: Node3D
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D
var idle_elapsed := 0.0
var rest_rotation := 0.0
var eye_visuals: Array[MeshInstance3D] = []
var blink_timer := 3.0
var blink_remaining := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	rest_rotation = rotation.y
	blink_timer = 2.6 + float(character_name.length() % 5) * 0.41
	_build_figure()

func _build_figure() -> void:
	# Original stylised human figure with a readable head, torso, limbs and clothing.
	var outfit_palette: Array[Color] = [
		Color(0.55, 0.19, 0.12), Color(0.13, 0.34, 0.48), Color(0.18, 0.42, 0.30),
		Color(0.62, 0.40, 0.14), Color(0.42, 0.25, 0.46), Color(0.63, 0.34, 0.22),
		Color(0.18, 0.39, 0.42), Color(0.50, 0.48, 0.32)
	]
	var outfit_index: int = posmod(character_name.length(), outfit_palette.size())
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = outfit_palette[outfit_index]
	cloth.roughness = 0.86
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.53, 0.33, 0.23) if outfit_index % 2 == 0 else Color(0.64, 0.42, 0.30)
	skin.roughness = 0.94
	var dark_material := StandardMaterial3D.new()
	dark_material.albedo_color = Color(0.065, 0.048, 0.038)
	dark_material.roughness = 0.96
	var trouser_material := StandardMaterial3D.new()
	trouser_material.albedo_color = Color(0.12, 0.16, 0.19) if outfit_index % 2 == 0 else Color(0.25, 0.22, 0.19)
	trouser_material.roughness = 0.93
	var shoe_material := StandardMaterial3D.new()
	shoe_material.albedo_color = Color(0.045, 0.05, 0.055)

	var torso := MeshInstance3D.new()
	torso.name = "NPCBody"
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.31
	torso_mesh.height = 1.22
	torso.mesh = torso_mesh
	torso.position.y = 0.91
	torso.material_override = cloth
	body_visual = torso
	add_child(torso)

	var neck := MeshInstance3D.new()
	neck.name = "NPCNeck"
	var neck_mesh := CylinderMesh.new()
	neck_mesh.top_radius = 0.095
	neck_mesh.bottom_radius = 0.11
	neck_mesh.height = 0.18
	neck.mesh = neck_mesh
	neck.position.y = 1.58
	neck.material_override = skin
	add_child(neck)

	head_pivot = Node3D.new()
	head_pivot.name = "NPCHeadPivot"
	head_pivot.position.y = 1.72
	add_child(head_pivot)
	var head := MeshInstance3D.new()
	head.name = "NPCHead"
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.205
	head_mesh.height = 0.41
	head.mesh = head_mesh
	head.material_override = skin
	head_pivot.add_child(head)

	var hair := MeshInstance3D.new()
	hair.name = "NPCHair"
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.214
	hair_mesh.height = 0.19
	hair.mesh = hair_mesh
	hair.scale = Vector3(1.0, 0.62, 1.0)
	hair.position = Vector3(0.0, 0.145, 0.015)
	hair.material_override = dark_material
	head_pivot.add_child(hair)

	var eye_material := StandardMaterial3D.new()
	eye_material.albedo_color = Color(0.025, 0.02, 0.018)
	for eye_x in [-0.072, 0.072]:
		var eye := MeshInstance3D.new()
		eye.name = "NPCEye"
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.018
		eye_mesh.height = 0.036
		eye.mesh = eye_mesh
		eye.position = Vector3(eye_x, 0.015, -0.192)
		eye.material_override = eye_material
		head_pivot.add_child(eye)
		eye_visuals.append(eye)
	var nose := MeshInstance3D.new()
	nose.name = "NPCNose"
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.027
	nose_mesh.height = 0.052
	nose.mesh = nose_mesh
	nose.position = Vector3(0.0, -0.035, -0.202)
	nose.scale = Vector3(0.7, 1.0, 0.65)
	nose.material_override = skin
	head_pivot.add_child(nose)
	for brow_x in [-0.072, 0.072]:
		var brow := MeshInstance3D.new()
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.065, 0.015, 0.025)
		brow.mesh = brow_mesh
		brow.position = Vector3(brow_x, 0.055, -0.19)
		brow.material_override = dark_material
		head_pivot.add_child(brow)

	left_arm = _make_npc_limb("NPCArmLeft", Vector3(-0.39, 1.30, 0.0), Vector3(0.17, 0.62, 0.17), cloth)
	right_arm = _make_npc_limb("NPCArmRight", Vector3(0.39, 1.30, 0.0), Vector3(0.17, 0.62, 0.17), cloth)
	for hand_data in [[left_arm, "NPCHandLeft"], [right_arm, "NPCHandRight"]]:
		var hand := MeshInstance3D.new()
		hand.name = str(hand_data[1])
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.085
		hand_mesh.height = 0.17
		hand.mesh = hand_mesh
		hand.position = Vector3(0.0, -0.48, -0.01)
		hand.material_override = skin
		(hand_data[0] as Node3D).add_child(hand)
	left_leg = _make_npc_limb("NPCLegLeft", Vector3(-0.16, 0.54, 0.0), Vector3(0.21, 0.76, 0.21), trouser_material)
	right_leg = _make_npc_limb("NPCLegRight", Vector3(0.16, 0.54, 0.0), Vector3(0.21, 0.76, 0.21), trouser_material)

	# A narrow shirt placket and two buttons give the torso a tailored front.
	var placket := MeshInstance3D.new()
	var placket_mesh := BoxMesh.new()
	placket_mesh.size = Vector3(0.045, 0.50, 0.025)
	placket.mesh = placket_mesh
	placket.position = Vector3(0.0, 1.08, -0.307)
	placket.material_override = dark_material
	add_child(placket)
	var button_material := StandardMaterial3D.new()
	button_material.albedo_color = Color(0.88, 0.76, 0.49)
	for button_y in [0.98, 1.15]:
		var button := MeshInstance3D.new()
		var button_mesh := SphereMesh.new()
		button_mesh.radius = 0.025
		button_mesh.height = 0.05
		button.mesh = button_mesh
		button.position = Vector3(0.0, button_y, -0.328)
		button.material_override = button_material
		add_child(button)
	for shoe_x in [-0.16, 0.16]:
		var shoe := MeshInstance3D.new()
		shoe.name = "NPCShoe"
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.27, 0.12, 0.36)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(shoe_x, 0.105, -0.055)
		shoe.material_override = shoe_material
		add_child(shoe)

	# Tailored accessories and layered fabric break up the flat capsule silhouette.
	var belt := MeshInstance3D.new()
	belt.name = "NPCBelt"
	var belt_mesh := CylinderMesh.new()
	belt_mesh.top_radius = 0.285
	belt_mesh.bottom_radius = 0.29
	belt_mesh.height = 0.085
	belt.mesh = belt_mesh
	belt.position.y = 0.48
	belt.material_override = dark_material
	add_child(belt)

	var collar := MeshInstance3D.new()
	collar.name = "NPCCollar"
	var collar_mesh := CylinderMesh.new()
	collar_mesh.top_radius = 0.095
	collar_mesh.bottom_radius = 0.165
	collar_mesh.height = 0.12
	collar.mesh = collar_mesh
	collar.position.y = 1.535
	collar.material_override = cloth
	add_child(collar)

	var pocket := MeshInstance3D.new()
	pocket.name = "NPCChestPocket"
	var pocket_mesh := BoxMesh.new()
	pocket_mesh.size = Vector3(0.13, 0.17, 0.028)
	pocket.mesh = pocket_mesh
	pocket.position = Vector3(0.205, 1.04, -0.302)
	pocket.material_override = dark_material
	add_child(pocket)

	for ear_data in [[-1.0, "NPCEarLeft"], [1.0, "NPCEarRight"]]:
		var ear := MeshInstance3D.new()
		ear.name = str(ear_data[1])
		var ear_mesh := SphereMesh.new()
		ear_mesh.radius = 0.062
		ear_mesh.height = 0.12
		ear.mesh = ear_mesh
		ear.scale = Vector3(0.72, 1.0, 0.72)
		ear.position = Vector3(float(ear_data[0]) * 0.195, 1.72, 0.0)
		ear.material_override = skin
		add_child(ear)

	for cuff_data in [[left_arm, "NPCSleeveCuffLeft"], [right_arm, "NPCSleeveCuffRight"]]:
		var cuff := MeshInstance3D.new()
		cuff.name = str(cuff_data[1])
		var cuff_mesh := CylinderMesh.new()
		cuff_mesh.top_radius = 0.085
		cuff_mesh.bottom_radius = 0.085
		cuff_mesh.height = 0.075
		cuff.mesh = cuff_mesh
		cuff.position.y = -0.455
		cuff.material_override = dark_material
		(cuff_data[0] as Node3D).add_child(cuff)

	# A slim shoulder drape gives several residents a distinct local silhouette.
	if outfit_index in [0, 2, 4, 6]:
		var drape := MeshInstance3D.new()
		drape.name = "NPCShoulderDrape"
		var drape_mesh := BoxMesh.new()
		drape_mesh.size = Vector3(0.16, 0.68, 0.045)
		drape.mesh = drape_mesh
		drape.position = Vector3(0.20, 1.18, -0.275)
		drape.rotation.z = -0.18
		var drape_material := StandardMaterial3D.new()
		drape_material.albedo_color = Color(0.88, 0.70, 0.38)
		drape_material.roughness = 0.88
		drape.material_override = drape_material
		add_child(drape)

func _make_npc_limb(node_name: String, at: Vector3, dimensions: Vector3, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.name = node_name
	pivot.position = at
	add_child(pivot)
	var limb := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = dimensions.x * 0.5
	capsule.height = dimensions.y
	limb.mesh = capsule
	limb.position.y = -dimensions.y * 0.36
	limb.material_override = material
	pivot.add_child(limb)
	return pivot

func _process(delta: float) -> void:
	idle_elapsed += delta
	# Staggered, short eyelid blinks keep story characters from holding a frozen stare.
	blink_timer -= delta
	if blink_timer <= 0.0 and blink_remaining <= 0.0:
		blink_remaining = 0.14
		blink_timer = 2.9 + float(character_name.length() % 4) * 0.53
	if blink_remaining > 0.0:
		blink_remaining = maxf(0.0, blink_remaining - delta)
	var eye_height := 0.12 if blink_remaining > 0.055 else 1.0
	for eye in eye_visuals:
		if is_instance_valid(eye):
			eye.scale.y = lerpf(eye.scale.y, eye_height, clampf(delta * 24.0, 0.0, 1.0))
	if is_instance_valid(body_visual):
		body_visual.position.y = 0.91 + sin(idle_elapsed * 2.0) * 0.012
	var idle_sway := sin(idle_elapsed * 1.4) * 0.025
	if is_instance_valid(left_arm):
		left_arm.rotation.x = lerpf(left_arm.rotation.x, idle_sway, clampf(delta * 5.0, 0.0, 1.0))
	if is_instance_valid(right_arm):
		right_arm.rotation.x = lerpf(right_arm.rotation.x, -idle_sway, clampf(delta * 5.0, 0.0, 1.0))
	if is_instance_valid(head_pivot):
		var player := get_tree().get_first_node_in_group("city_player")
		var target_yaw := 0.0
		if is_instance_valid(player):
			var direction: Vector3 = player.global_position - global_position
			direction.y = 0.0
			if direction.length_squared() < 100.0 and direction.length_squared() > 0.01:
				target_yaw = clampf(atan2(direction.x, direction.z) - rotation.y, -0.65, 0.65)
		head_pivot.rotation.y = lerp_angle(head_pivot.rotation.y, target_yaw, clampf(delta * 3.5, 0.0, 1.0))
		head_pivot.rotation.x = lerpf(head_pivot.rotation.x, sin(idle_elapsed * 0.82) * 0.014, clampf(delta * 2.2, 0.0, 1.0))
	rotation.y = lerp_angle(rotation.y, rest_rotation, clampf(delta * 0.45, 0.0, 1.0))

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and character_name == "Maya":
		manager.interact_with_maya()
	elif manager and character_name == "Ravi":
		manager.interact_with_ravi()
	elif manager and character_name == "Harbour Clerk":
		manager.interact_with_clerk()
	elif manager and character_name == "Port Inspector":
		manager.interact_with_inspector()
	elif manager and character_name == "Dr. Leela":
		manager.interact_with_leela()
	elif manager and character_name == "Rafiq the Mechanic":
		manager.interact_with_rafiq()
	elif manager and character_name == "Imran the Courier":
		manager.interact_with_old_town_courier()
	elif manager and character_name == "Officer Dev":
		manager.interact_with_gate_officer()
	elif manager and character_name == "Kavya Nair":
		manager.interact_with_approval_clerk()
	elif manager and character_name == "Nisha Thomas":
		manager.interact_with_senior_archivist()
	elif manager and character_name == "Joseph Mathew":
		manager.interact_with_archive_custodian()
	elif manager and character_name == "Secondary Harbour Storehouse Keeper":
		manager.interact_with_storehouse_keeper()
	elif manager and character_name == "Vikram Kurup":
		manager.interact_with_vikram()
	elif manager and character_name == "Harbour Rescue Officer":
		manager.interact_with_coast_guard()
	elif manager and character_name == "Raghavan Menon":
		manager.interact_with_father()
	else:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud):
			hud.show_dialogue(character_name, opening_line)
