extends CharacterBody3D
class_name CityPlayer

@export var walk_speed: float = 5.5
@export var sprint_speed: float = 8.5
@export var jump_velocity: float = 4.8
@export_range(0.0005, 0.01, 0.0001) var mouse_sensitivity: float = 0.0022
@export_range(1.0, 50.0, 0.5) var ground_acceleration: float = 24.0
@export_range(1.0, 60.0, 0.5) var ground_deceleration: float = 30.0
@export_range(1.0, 30.0, 0.5) var air_control: float = 9.0
@export_range(-1.2, -0.1, 0.01) var camera_pitch_min: float = -0.85
@export_range(0.1, 1.2, 0.01) var camera_pitch_max: float = 0.65

const SAVE_PATH := "user://city_life_india_save.cfg"
const SAVE_STORE = preload("res://scripts/save_game_store.gd")
const MAX_SAVED_WORLD_HORIZONTAL_COORDINATE := 600.0
const MIN_SAVED_WORLD_HEIGHT := -2.0
const MAX_SAVED_WORLD_HEIGHT := 80.0
const WORLD_RECOVERY_HORIZONTAL_LIMIT := 650.0
const WORLD_RECOVERY_FALL_HEIGHT := -18.0
const WORLD_RECOVERY_CEILING := 120.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var spring_arm: SpringArm3D
var save_elapsed := 0.0
var animation_time := 0.0
var use_parent_spawn_position := false
var last_safe_position := Vector3(-4.0, 0.95, 3.0)
var idle_time := 0.0
var footstep_timer := 0.0
var was_on_floor := true
var sprint_stamina := 100.0
var hygiene := 100.0
var hygiene_elapsed := 0.0
var cash_balance := 500
var bank_balance := 0
var bank_account_open := false
var riding_city_bus: Node3D
var is_on_city_bus := false
const MAX_SPRINT_STAMINA := 100.0
const SPRINT_DRAIN_PER_SECOND := 30.0
const STAMINA_RECOVERY_PER_SECOND := 22.0
var body_mesh: MeshInstance3D
var head_visual: MeshInstance3D
var outfit_material: StandardMaterial3D
var equipped_weapon_id := ""
var health := 100.0
var max_health := 100.0
var armour_rating := 0.0
var knockout_timer := 0.0
var loaded_ammo := 0
var reserve_ammo := 0
var weapon_fire_cooldown := 0.0
var weapon_visual: Node3D
var armour_visual: MeshInstance3D
const KNOCKOUT_RECOVERY_TIME := 2.5
const WEAPON_STATS := {
	"weapon_coastline_9": {"damage": 24.0, "range": 75.0, "cooldown": 0.38, "magazine": 12},
	"weapon_monsoon_sg": {"damage": 42.0, "range": 28.0, "cooldown": 0.82, "magazine": 6},
	"weapon_harbour_carbine": {"damage": 18.0, "range": 105.0, "cooldown": 0.16, "magazine": 20}
}
var left_arm: Node3D
var right_arm: Node3D
var left_leg: Node3D
var right_leg: Node3D

func _ready() -> void:
	add_to_group("city_player")
	# Layer 4 (value 8) is reserved for moving ambient-vehicle camera/collision proxies.
	collision_mask = collision_mask | 8
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_add_player_visuals()
	var inventory_manager := get_tree().get_first_node_in_group("world_inventory")
	if is_instance_valid(inventory_manager) and inventory_manager.has_method("get_equipped_item"):
		for slot in ["weapon", "clothing", "equipment", "armor"]:
			var equipped_id := str(inventory_manager.call("get_equipped_item", slot))
			if not equipped_id.is_empty():
				apply_equipped_item(slot, equipped_id)
	var saved_wallet := SAVE_STORE.load_config(SAVE_PATH)
	var saved_position: Variant = saved_wallet.get_value("player", "position", [])
	if saved_position is Array and saved_position.size() == 3 and not use_parent_spawn_position:
		var restored_position := Vector3(float(saved_position[0]), float(saved_position[1]), float(saved_position[2]))
		if is_safe_saved_position(restored_position):
			global_position = restored_position
	rotation.y = float(saved_wallet.get_value("player", "rotation_y", rotation.y))
	last_safe_position = global_position
	cash_balance = maxi(0, int(saved_wallet.get_value("player", "cash_balance", 500)))
	hygiene = clampf(float(saved_wallet.get_value("player", "hygiene", 100.0)), 0.0, 100.0)
	bank_balance = maxi(0, int(saved_wallet.get_value("player", "bank_balance", 0)))
	bank_account_open = bool(saved_wallet.get_value("player", "bank_account_open", false))
	health = clampf(float(saved_wallet.get_value("player", "health", max_health)), 0.0, max_health)
	reserve_ammo = clampi(int(saved_wallet.get_value("player", "reserve_ammo", 0)), 0, 999)
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.45, 0)
	add_child(camera_pivot)
	spring_arm = SpringArm3D.new()
	spring_arm.name = "SpringArm3D"
	spring_arm.spring_length = 5.0
	spring_arm.margin = 0.24
	spring_arm.collision_mask = 1 | 8
	camera_pivot.add_child(spring_arm)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	spring_arm.add_child(camera)
	# Ensure the follow camera becomes the active viewport camera after the player enters the scene tree.
	camera.call_deferred("make_current")

func _add_player_visuals() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	body_mesh = MeshInstance3D.new()
	body_mesh.name = "PlayerTorso"
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.34
	# Keep the torso above the waist so the separate trousers and moving legs remain visible.
	mesh.height = 1.28
	body_mesh.mesh = mesh
	body_mesh.position.y = 1.15
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.055, 0.36, 0.43)
	body_mesh.material_override = material
	outfit_material = material
	add_child(body_mesh)
	left_arm = _make_limb(Vector3(-0.48, 1.35, 0), Vector3(0.18, 0.72, 0.18), material)
	right_arm = _make_limb(Vector3(0.48, 1.35, 0), Vector3(0.18, 0.72, 0.18), material)
	# Skin-toned hands follow the arm pivots, so they remain aligned during movement.
	var hand_material := StandardMaterial3D.new()
	hand_material.albedo_color = Color(0.55, 0.34, 0.23)
	hand_material.roughness = 0.88
	for hand_data in [[left_arm, "PlayerHandLeft"], [right_arm, "PlayerHandRight"]]:
		var hand := MeshInstance3D.new()
		hand.name = str(hand_data[1])
		var hand_mesh := SphereMesh.new()
		hand_mesh.radius = 0.095
		hand_mesh.height = 0.19
		hand.mesh = hand_mesh
		hand.position = Vector3(0.0, -0.55, -0.015)
		hand.material_override = hand_material
		(hand_data[0] as Node3D).add_child(hand)
	var trouser_material := StandardMaterial3D.new()
	trouser_material.albedo_color = Color(0.12, 0.16, 0.2)
	trouser_material.roughness = 0.92
	left_leg = _make_limb(Vector3(-0.19, 0.48, 0), Vector3(0.22, 0.82, 0.22), trouser_material)
	right_leg = _make_limb(Vector3(0.19, 0.48, 0), Vector3(0.22, 0.82, 0.22), trouser_material)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position = Vector3(0, 1.98, 0)
	head_visual = head
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.55, 0.34, 0.23)
	skin.roughness = 0.88
	head.material_override = skin
	add_child(head)
	# Distinctive original character details: neck, hair, eyes, nose and shoes.
	var neck := MeshInstance3D.new()
	var neck_mesh := CylinderMesh.new()
	neck_mesh.top_radius = 0.105
	neck_mesh.bottom_radius = 0.12
	neck_mesh.height = 0.2
	neck.mesh = neck_mesh
	neck.position = Vector3(0, 1.77, 0)
	neck.material_override = skin
	add_child(neck)
	var hair := MeshInstance3D.new()
	var hair_mesh := SphereMesh.new()
	hair_mesh.radius = 0.235
	hair_mesh.height = 0.22
	hair.mesh = hair_mesh
	hair.scale = Vector3(1.02, 0.62, 1.02)
	hair.position = Vector3(0, 2.16, 0.015)
	var hair_material := StandardMaterial3D.new()
	hair_material.albedo_color = Color(0.075, 0.052, 0.04)
	hair_material.roughness = 0.96
	hair.material_override = hair_material
	add_child(hair)
	var eye_material := StandardMaterial3D.new()
	eye_material.albedo_color = Color(0.035, 0.025, 0.02)
	for eye_x in [-0.082, 0.082]:
		var eye := MeshInstance3D.new()
		var eye_mesh := SphereMesh.new()
		eye_mesh.radius = 0.025
		eye_mesh.height = 0.05
		eye.mesh = eye_mesh
		eye.position = Vector3(eye_x, 2.005, -0.211)
		eye.material_override = eye_material
		add_child(eye)
	var nose := MeshInstance3D.new()
	var nose_mesh := SphereMesh.new()
	nose_mesh.radius = 0.035
	nose_mesh.height = 0.07
	nose.mesh = nose_mesh
	nose.scale = Vector3(0.72, 1.0, 0.72)
	nose.position = Vector3(0, 1.955, -0.225)
	nose.material_override = skin
	add_child(nose)
	var shoe_material := StandardMaterial3D.new()
	shoe_material.albedo_color = Color(0.045, 0.05, 0.055)
	shoe_material.roughness = 0.82
	for shoe_data in [[left_leg, "PlayerShoeLeft"], [right_leg, "PlayerShoeRight"]]:
		var shoe := MeshInstance3D.new()
		shoe.name = str(shoe_data[1])
		var shoe_mesh := BoxMesh.new()
		shoe_mesh.size = Vector3(0.3, 0.16, 0.43)
		shoe.mesh = shoe_mesh
		shoe.position = Vector3(0.0, -0.405, -0.065)
		shoe.material_override = shoe_material
		(shoe_data[0] as Node3D).add_child(shoe)
	# Tailored jacket details add depth to the player silhouette without changing
	# the existing capsule collision or movement rig.
	var jacket_panel := MeshInstance3D.new()
	var jacket_panel_mesh := BoxMesh.new()
	jacket_panel_mesh.size = Vector3(0.22, 0.62, 0.035)
	jacket_panel.mesh = jacket_panel_mesh
	jacket_panel.position = Vector3(0.0, 1.12, -0.354)
	var jacket_trim := StandardMaterial3D.new()
	jacket_trim.albedo_color = Color(0.12, 0.48, 0.53)
	jacket_trim.roughness = 0.78
	jacket_panel.material_override = jacket_trim
	add_child(jacket_panel)
	var collar_material := StandardMaterial3D.new()
	collar_material.albedo_color = Color(0.82, 0.86, 0.82)
	collar_material.roughness = 0.88
	for collar_side in [-1.0, 1.0]:
		var collar := MeshInstance3D.new()
		var collar_mesh := BoxMesh.new()
		collar_mesh.size = Vector3(0.16, 0.22, 0.045)
		collar.mesh = collar_mesh
		collar.position = Vector3(collar_side * 0.105, 1.66, -0.285)
		collar.rotation.z = collar_side * -0.24
		collar.material_override = collar_material
		add_child(collar)
	# A dark belt and subtle metal buckle separate the jacket from the trousers.
	var belt := MeshInstance3D.new()
	var belt_mesh := CylinderMesh.new()
	belt_mesh.top_radius = 0.345
	belt_mesh.bottom_radius = 0.345
	belt_mesh.height = 0.095
	belt.mesh = belt_mesh
	belt.position = Vector3(0.0, 0.84, 0.0)
	var belt_material := StandardMaterial3D.new()
	belt_material.albedo_color = Color(0.055, 0.07, 0.075)
	belt_material.roughness = 0.7
	belt.material_override = belt_material
	add_child(belt)
	# Fine jacket features break up the large flat torso colour at gameplay distance.
	var pocket_material := StandardMaterial3D.new()
	pocket_material.albedo_color = Color(0.045, 0.27, 0.33)
	pocket_material.roughness = 0.84
	var chest_pocket := MeshInstance3D.new()
	var chest_pocket_mesh := BoxMesh.new()
	chest_pocket_mesh.size = Vector3(0.15, 0.19, 0.035)
	chest_pocket.mesh = chest_pocket_mesh
	chest_pocket.position = Vector3(-0.22, 1.18, -0.342)
	chest_pocket.material_override = pocket_material
	add_child(chest_pocket)
	var shoulder_badge := MeshInstance3D.new()
	var badge_mesh := BoxMesh.new()
	badge_mesh.size = Vector3(0.13, 0.10, 0.025)
	shoulder_badge.mesh = badge_mesh
	shoulder_badge.position = Vector3(0.25, 1.43, -0.29)
	var badge_material := StandardMaterial3D.new()
	badge_material.albedo_color = Color(0.78, 0.64, 0.34)
	badge_material.metallic = 0.35
	badge_material.roughness = 0.48
	shoulder_badge.material_override = badge_material
	add_child(shoulder_badge)
	# Compact fabric backpack gives Arjun a distinct adventurer silhouette.
	var backpack := MeshInstance3D.new()
	backpack.name = "PlayerCityBackpack"
	var backpack_mesh := BoxMesh.new()
	backpack_mesh.size = Vector3(0.46, 0.56, 0.16)
	backpack.mesh = backpack_mesh
	backpack.position = Vector3(0.0, 1.22, 0.32)
	var backpack_material := StandardMaterial3D.new()
	backpack_material.albedo_color = Color(0.075, 0.12, 0.15)
	backpack_material.roughness = 0.96
	backpack.material_override = backpack_material
	add_child(backpack)
	# Equipment meshes remain separate from the movement capsule and animation pivots.
	armour_visual = MeshInstance3D.new()
	armour_visual.name = "CoastalArmourVest"
	var armour_mesh := BoxMesh.new()
	armour_mesh.size = Vector3(0.78, 0.72, 0.43)
	armour_visual.mesh = armour_mesh
	armour_visual.position = Vector3(0.0, 1.16, 0.0)
	var armour_material := StandardMaterial3D.new()
	armour_material.albedo_color = Color(0.16, 0.22, 0.25)
	armour_material.metallic = 0.32
	armour_material.roughness = 0.58
	armour_visual.material_override = armour_material
	armour_visual.visible = false
	add_child(armour_visual)
	weapon_visual = Node3D.new()
	weapon_visual.name = "EquippedWeaponVisual"
	weapon_visual.position = Vector3(0.12, -0.34, -0.12)
	right_arm.add_child(weapon_visual)
	var weapon_body := MeshInstance3D.new()
	var weapon_body_mesh := BoxMesh.new()
	weapon_body_mesh.size = Vector3(0.15, 0.17, 0.42)
	weapon_body.mesh = weapon_body_mesh
	weapon_body.position = Vector3(0.0, -0.02, -0.06)
	var weapon_material := StandardMaterial3D.new()
	weapon_material.albedo_color = Color(0.055, 0.065, 0.075)
	weapon_material.metallic = 0.62
	weapon_material.roughness = 0.38
	weapon_body.material_override = weapon_material
	weapon_visual.add_child(weapon_body)
	var weapon_grip := MeshInstance3D.new()
	var weapon_grip_mesh := BoxMesh.new()
	weapon_grip_mesh.size = Vector3(0.12, 0.23, 0.13)
	weapon_grip.mesh = weapon_grip_mesh
	weapon_grip.position = Vector3(0.0, -0.18, 0.06)
	weapon_grip.material_override = weapon_material
	weapon_visual.add_child(weapon_grip)
	weapon_visual.visible = false
	var buckle := MeshInstance3D.new()
	var buckle_mesh := BoxMesh.new()
	buckle_mesh.size = Vector3(0.105, 0.075, 0.035)
	buckle.mesh = buckle_mesh
	buckle.position = Vector3(0.0, 0.84, -0.349)
	var buckle_material := StandardMaterial3D.new()
	buckle_material.albedo_color = Color(0.72, 0.62, 0.38)
	buckle_material.metallic = 0.72
	buckle_material.roughness = 0.34
	buckle.material_override = buckle_material
	add_child(buckle)
	# Small ears and brows help the face read clearly from the chase camera.
	for ear_side in [-1.0, 1.0]:
		var ear := MeshInstance3D.new()
		var ear_mesh := SphereMesh.new()
		ear_mesh.radius = 0.07
		ear_mesh.height = 0.14
		ear.mesh = ear_mesh
		ear.position = Vector3(ear_side * 0.225, 1.98, -0.005)
		ear.scale = Vector3(0.72, 1.0, 0.7)
		ear.material_override = skin
		add_child(ear)
		var brow := MeshInstance3D.new()
		var brow_mesh := BoxMesh.new()
		brow_mesh.size = Vector3(0.075, 0.018, 0.035)
		brow.mesh = brow_mesh
		brow.position = Vector3(ear_side * 0.082, 2.055, -0.218)
		brow.material_override = hair_material
		add_child(brow)

	# A premium streetwear finish: stitched jacket panels, a shaped collar,
	# articulated sleeve cuffs and backpack seam details.
	var seam_material := StandardMaterial3D.new()
	seam_material.albedo_color = Color(0.035, 0.22, 0.27)
	seam_material.roughness = 0.78
	for seam_data in [[-1.0, "PlayerJacketSeamLeft"], [1.0, "PlayerJacketSeamRight"]]:
		var seam := MeshInstance3D.new()
		seam.name = str(seam_data[1])
		var seam_mesh := BoxMesh.new()
		seam_mesh.size = Vector3(0.025, 0.58, 0.026)
		seam.mesh = seam_mesh
		seam.position = Vector3(float(seam_data[0]) * 0.275, 1.02, -0.264)
		seam.material_override = seam_material
		add_child(seam)

	var jacket_hem := MeshInstance3D.new()
	jacket_hem.name = "PlayerJacketHem"
	var hem_mesh := BoxMesh.new()
	hem_mesh.size = Vector3(0.56, 0.065, 0.035)
	jacket_hem.mesh = hem_mesh
	jacket_hem.position = Vector3(0.0, 0.555, -0.296)
	jacket_hem.material_override = seam_material
	add_child(jacket_hem)

	for collar_data in [[-1.0, "PlayerCollarLeft"], [1.0, "PlayerCollarRight"]]:
		var collar := MeshInstance3D.new()
		collar.name = str(collar_data[1])
		var collar_mesh := BoxMesh.new()
		collar_mesh.size = Vector3(0.14, 0.18, 0.045)
		collar.mesh = collar_mesh
		collar.position = Vector3(float(collar_data[0]) * 0.105, 1.635, -0.285)
		collar.rotation.z = float(collar_data[0]) * -0.28
		collar.material_override = collar_material
		add_child(collar)

	for cuff_data in [[left_arm, "PlayerSleeveCuffLeft"], [right_arm, "PlayerSleeveCuffRight"]]:
		var cuff := MeshInstance3D.new()
		cuff.name = str(cuff_data[1])
		var cuff_mesh := CylinderMesh.new()
		cuff_mesh.top_radius = 0.09
		cuff_mesh.bottom_radius = 0.09
		cuff_mesh.height = 0.075
		cuff.mesh = cuff_mesh
		cuff.position.y = -0.445
		cuff.material_override = seam_material
		(cuff_data[0] as Node3D).add_child(cuff)

	var backpack_seam := MeshInstance3D.new()
	backpack_seam.name = "PlayerBackpackSeam"
	var backpack_seam_mesh := BoxMesh.new()
	backpack_seam_mesh.size = Vector3(0.42, 0.025, 0.018)
	backpack_seam.mesh = backpack_seam_mesh
	backpack_seam.position = Vector3(0.0, 1.48, 0.247)
	backpack_seam.material_override = badge_material
	add_child(backpack_seam)

func _make_limb(at: Vector3, dimensions: Vector3, material: Material) -> Node3D:
	var pivot := Node3D.new()
	pivot.position = at
	add_child(pivot)
	var limb := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = dimensions.x * 0.5
	mesh.height = dimensions.y
	limb.mesh = mesh
	limb.position.y = -dimensions.y * 0.38
	limb.material_override = material
	pivot.add_child(limb)
	return pivot

func _unhandled_input(event: InputEvent) -> void:
	if is_on_city_bus:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		_apply_camera_mouse_look(event.relative)
	if event.is_action_pressed("ui_cancel"):
		var hud := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud) and hud.has_method("close_shop"):
			hud.close_shop()
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventKey and event.pressed and not event.echo and event.keycode == KEY_I:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud) and hud.has_method("toggle_inventory"):
			hud.toggle_inventory()
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		if Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
			fire_equipped_weapon()
		else:
			Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("reload_weapon"):
		reload_weapon()
	if event.is_action_pressed("interact"):
		_try_interact()

func _apply_camera_mouse_look(relative_motion: Vector2) -> void:
	if not is_instance_valid(camera_pivot):
		return
	rotate_y(-relative_motion.x * mouse_sensitivity)
	camera_pivot.rotation.x = clampf(
		camera_pivot.rotation.x - relative_motion.y * mouse_sensitivity,
		camera_pitch_min,
		camera_pitch_max
	)

static func is_safe_saved_position(candidate: Vector3) -> bool:
	return (
		is_finite(candidate.x)
		and is_finite(candidate.y)
		and is_finite(candidate.z)
		and absf(candidate.x) <= MAX_SAVED_WORLD_HORIZONTAL_COORDINATE
		and absf(candidate.z) <= MAX_SAVED_WORLD_HORIZONTAL_COORDINATE
		and candidate.y >= MIN_SAVED_WORLD_HEIGHT
		and candidate.y <= MAX_SAVED_WORLD_HEIGHT
	)

func _is_within_world_recovery_bounds(candidate: Vector3) -> bool:
	return (
		is_finite(candidate.x)
		and is_finite(candidate.y)
		and is_finite(candidate.z)
		and absf(candidate.x) <= WORLD_RECOVERY_HORIZONTAL_LIMIT
		and absf(candidate.z) <= WORLD_RECOVERY_HORIZONTAL_LIMIT
		and candidate.y >= WORLD_RECOVERY_FALL_HEIGHT
		and candidate.y <= WORLD_RECOVERY_CEILING
	)

func _recover_from_world_bounds() -> void:
	var recovery_position := last_safe_position
	if not _is_within_world_recovery_bounds(recovery_position):
		recovery_position = Vector3(-4.0, 0.95, 3.0)
	global_position = recovery_position
	velocity = Vector3.ZERO
	save_now()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "You were returned to your last safe location.")

func _update_horizontal_movement(direction: Vector3, target_speed: float, delta: float) -> void:
	var target_velocity := direction * target_speed
	var response := ground_acceleration if direction.length_squared() > 0.0001 else ground_deceleration
	if not is_on_floor():
		response = air_control
	velocity.x = move_toward(velocity.x, target_velocity.x, response * delta)
	velocity.z = move_toward(velocity.z, target_velocity.z, response * delta)

func _physics_process(delta: float) -> void:
	weapon_fire_cooldown = maxf(0.0, weapon_fire_cooldown - delta)
	if health <= 0.0:
		knockout_timer = maxf(0.0, knockout_timer - delta)
		velocity = Vector3.ZERO
		if knockout_timer <= 0.0:
			_recover_after_knockout()
		return
	hygiene_elapsed += delta
	if hygiene_elapsed >= 180.0:
		hygiene_elapsed = 0.0
		hygiene = maxf(0.0, hygiene - 1.0)
	var status_hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(status_hud) and status_hud.has_method("set_hygiene"):
		status_hud.call("set_hygiene", hygiene)
	if is_on_city_bus:
		velocity = Vector3.ZERO
		if Input.is_action_just_pressed("interact") and is_instance_valid(riding_city_bus) and riding_city_bus.has_method("disembark_player"):
			riding_city_bus.call("disembark_player")
		return
	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
		AudioManager.play_event("jump", global_position, true)
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	var wants_sprint := Input.is_action_pressed("sprint") and not is_zero_approx(input_vector.length())
	var sprinting := wants_sprint and sprint_stamina > 0.5
	if sprinting:
		sprint_stamina = maxf(0.0, sprint_stamina - SPRINT_DRAIN_PER_SECOND * delta)
	else:
		sprint_stamina = minf(MAX_SPRINT_STAMINA, sprint_stamina + STAMINA_RECOVERY_PER_SECOND * delta)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud and hud.has_method("set_stamina"):
		hud.set_stamina(sprint_stamina, sprinting)
	if is_instance_valid(hud) and hud.has_method("set_health"):
		hud.call("set_health", health, max_health)
	if is_instance_valid(hud) and hud.has_method("set_armour"):
		hud.call("set_armour", armour_rating)
	if is_instance_valid(hud) and hud.has_method("set_weapon_status"):
		hud.call("set_weapon_status", equipped_weapon_id, loaded_ammo, _get_weapon_magazine_size(), reserve_ammo)
	if direction:
		var speed := sprint_speed if sprinting else walk_speed
		_update_horizontal_movement(direction, speed, delta)
		# Keep the camera heading stable while strafing left/right.
		# Rotate the character toward travel only when the player presses
		# forward/back; pure A/D input should move sideways without turning
		# the character and swinging the follow camera around.
		if not is_zero_approx(input_vector.y) and is_zero_approx(input_vector.x):
			# Only turn the character during straight forward/back movement.
			# Turning during diagonal W+A/W+D also rotates the attached camera,
			# making the whole view swing unexpectedly. Diagonal input should strafe
			# relative to the current camera heading without rotating the view.
			var target_angle := atan2(-direction.x, -direction.z)
			rotation.y = lerp_angle(rotation.y, target_angle, delta * 10.0)
	else:
		_update_horizontal_movement(Vector3.ZERO, 0.0, delta)
	move_and_slide()
	if _is_within_world_recovery_bounds(global_position):
		if is_on_floor():
			last_safe_position = global_position
	else:
		_recover_from_world_bounds()
	AudioManager.update_market_ambience(global_position)
	AudioManager.update_waterfront_ambience(global_position)
	if not was_on_floor and is_on_floor():
		AudioManager.play_event("land", global_position, true)
	was_on_floor = is_on_floor()
	var moving_on_ground := is_on_floor() and Vector2(velocity.x, velocity.z).length() > 1.0
	if moving_on_ground:
		footstep_timer -= delta
		if footstep_timer <= 0.0:
			AudioManager.play_event("footstep", global_position, true)
			footstep_timer = 0.34 if sprinting else 0.46
	else:
		footstep_timer = minf(footstep_timer, 0.12)
	_update_character_animation(delta, input_vector)
	save_elapsed += delta
	if save_elapsed >= 5.0:
		save_elapsed = 0.0
		_save_player_position()

func _update_character_animation(delta: float, input_vector: Vector2) -> void:
	var horizontal_speed := Vector2(velocity.x, velocity.z).length()
	var moving := horizontal_speed > 0.25 and is_on_floor()
	var sprinting := Input.is_action_pressed("sprint") and moving and sprint_stamina > 0.5
	var frequency := 13.0 if sprinting else 8.5
	var amplitude := 0.78 if sprinting else 0.48
	if moving:
		animation_time += delta * frequency
		idle_time = 0.0
	else:
		idle_time += delta
		animation_time = move_toward(animation_time, 0.0, delta * 5.0)
	var swing := sin(animation_time) * amplitude if moving else 0.0
	var target_left_arm := swing
	var target_right_arm := -swing
	var target_left_leg := -swing * 0.85
	var target_right_leg := swing * 0.85
	var idle_weight_shift := sin(idle_time * 1.65) * 0.018 if not moving and is_on_floor() else 0.0
	var target_body_lean := clampf(-input_vector.x * 0.12, -0.12, 0.12) + idle_weight_shift
	var target_body_pitch := -0.055 if moving and input_vector.y < -0.1 else 0.018 if moving else 0.0
	if sprinting:
		target_body_pitch = -0.105
	if not is_on_floor():
		target_left_arm = -0.32
		target_right_arm = -0.32
		target_left_leg = 0.2
		target_right_leg = -0.2
		target_body_lean = 0.0
		target_body_pitch = 0.035
	var blend := clampf(delta * 12.0, 0.0, 1.0)
	left_arm.rotation.x = lerp_angle(left_arm.rotation.x, target_left_arm, blend)
	right_arm.rotation.x = lerp_angle(right_arm.rotation.x, target_right_arm, blend)
	left_leg.rotation.x = lerp_angle(left_leg.rotation.x, target_left_leg, blend)
	right_leg.rotation.x = lerp_angle(right_leg.rotation.x, target_right_leg, blend)
	# Shoulder roll and a gentle upper-body counter-swing add weight to each step.
	left_arm.rotation.z = lerp_angle(left_arm.rotation.z, -swing * 0.10, blend)
	right_arm.rotation.z = lerp_angle(right_arm.rotation.z, swing * 0.10, blend)
	left_leg.rotation.z = lerp_angle(left_leg.rotation.z, clampf(input_vector.x * 0.06, -0.06, 0.06), blend)
	right_leg.rotation.z = lerp_angle(right_leg.rotation.z, clampf(input_vector.x * 0.06, -0.06, 0.06), blend)
	body_mesh.rotation.z = lerp_angle(body_mesh.rotation.z, target_body_lean, blend)
	body_mesh.rotation.x = lerp_angle(body_mesh.rotation.x, target_body_pitch, blend)
	if is_instance_valid(head_visual):
		var head_pitch := -0.025 if moving else sin(idle_time * 1.1) * 0.012
		if not is_on_floor():
			head_pitch = 0.045
		head_visual.rotation.x = lerp_angle(head_visual.rotation.x, head_pitch, blend)
		head_visual.rotation.y = lerp_angle(head_visual.rotation.y, clampf(-input_vector.x * 0.075, -0.075, 0.075), blend)
	var walk_bob := absf(sin(animation_time * 2.0)) * 0.045 if moving else 0.0
	var idle_breath := sin(idle_time * 2.1) * 0.012 if is_on_floor() and not moving else 0.0
	body_mesh.position.y = lerpf(body_mesh.position.y, 1.15 + walk_bob + idle_breath, blend)

func _exit_tree() -> void:
	_save_player_position()

func save_now() -> void:
	_save_player_position()

func _save_player_position() -> void:
	var config := SAVE_STORE.load_config(SAVE_PATH)
	config.set_value("player", "position", [global_position.x, global_position.y, global_position.z])
	config.set_value("player", "rotation_y", rotation.y)
	config.set_value("player", "cash_balance", cash_balance)
	config.set_value("player", "hygiene", hygiene)
	config.set_value("player", "bank_balance", bank_balance)
	config.set_value("player", "bank_account_open", bank_account_open)
	config.set_value("player", "health", health)
	config.set_value("player", "reserve_ammo", reserve_ammo)
	SAVE_STORE.save_config(config, SAVE_PATH)

func _try_interact() -> void:
	var closest_vehicle: Node3D
	var vehicle_distance := 4.8
	for vehicle in get_tree().get_nodes_in_group("city_vehicle"):
		if vehicle is Node3D:
			var distance_to_vehicle := global_position.distance_to(vehicle.global_position)
			if distance_to_vehicle < vehicle_distance:
				closest_vehicle = vehicle
				vehicle_distance = distance_to_vehicle
	if closest_vehicle and closest_vehicle.has_method("enter_driver"):
		closest_vehicle.enter_driver(self)
		return
	var closest: Node3D
	var closest_distance := 3.2
	for candidate in get_tree().get_nodes_in_group("story_interactable"):
		if not candidate is Node3D:
			continue
		var distance := global_position.distance_to(candidate.global_position)
		if distance < closest_distance:
			closest = candidate
			closest_distance = distance
	if closest and closest.has_method("interact"):
		AudioManager.play_event("interaction", global_position, true)
		closest.interact()
	else:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if hud:
			hud.show_message("Nothing to interact with nearby.")

func pay_bus_fare(amount: int) -> bool:
	var fare := maxi(0, amount)
	if cash_balance < fare:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud):
			hud.show_message("Not enough cash for the ₹%d bus fare." % fare)
		return false
	cash_balance -= fare
	save_now()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("Bus ticket purchased · ₹%d · Balance ₹%d" % [fare, cash_balance])
	return true

func board_city_bus(bus: Node3D) -> void:
	if not is_instance_valid(bus) or is_on_city_bus:
		return
	riding_city_bus = bus
	is_on_city_bus = true
	velocity = Vector3.ZERO
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("Ticket checked · Enjoy your Marina bus journey. Press E at a stop to get off.")

func leave_city_bus() -> void:
	is_on_city_bus = false
	riding_city_bus = null
	velocity = Vector3.ZERO
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.show_message("You got off the city bus.")


func apply_equipped_item(category: String, item_id: String) -> void:
	if category == "clothing" and is_instance_valid(outfit_material):
		match item_id:
			"outfit_market_day":
				outfit_material.albedo_color = Color(0.68, 0.34, 0.16)
			"outfit_coastal_formal":
				outfit_material.albedo_color = Color(0.12, 0.20, 0.34)
			_:
				outfit_material.albedo_color = Color(0.055, 0.36, 0.43)
	elif category == "weapon":
		equipped_weapon_id = item_id if WEAPON_STATS.has(item_id) else ""
		if is_instance_valid(weapon_visual):
			weapon_visual.visible = not equipped_weapon_id.is_empty()
		loaded_ammo = 0
	elif category == "armor":
		armour_rating = 0.35 if item_id == "armor_coastal_vest" else 0.0
		if is_instance_valid(armour_visual):
			armour_visual.visible = armour_rating > 0.0
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		if category == "weapon":
			hud.call("show_message", "Equipped %s. Left-click to fire · R to reload." % item_id.replace("_", " ").capitalize())
		elif category == "armor":
			hud.call("show_message", "Protective vest equipped · %.0f%% damage reduction." % (armour_rating * 100.0))

func _get_weapon_magazine_size() -> int:
	if not WEAPON_STATS.has(equipped_weapon_id):
		return 0
	return int(WEAPON_STATS[equipped_weapon_id].get("magazine", 0))

func reload_weapon() -> bool:
	if not WEAPON_STATS.has(equipped_weapon_id):
		return false
	var capacity := _get_weapon_magazine_size()
	if loaded_ammo >= capacity:
		return false
	var inventory_manager := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(inventory_manager):
		return false
	while reserve_ammo < capacity - loaded_ammo and int(inventory_manager.call("get_quantity", "ammo_light")) > 0:
		if not bool(inventory_manager.call("consume", "ammo_light", 1)):
			break
		reserve_ammo += 24
	var needed := capacity - loaded_ammo
	var loaded := mini(needed, reserve_ammo)
	if loaded <= 0:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud):
			hud.call("show_message", "No light ammunition. Purchase an ammo pack from Marina Market.")
		return false
	loaded_ammo += loaded
	reserve_ammo -= loaded
	save_now()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.call("show_message", "Reloaded · %d rounds ready." % loaded_ammo)
	return true

func _apply_weapon_damage(target: Node, damage: float) -> bool:
	if not is_instance_valid(target) or not target.has_method("take_damage") or damage <= 0.0:
		return false
	return bool(target.call("take_damage", damage, self))

func fire_equipped_weapon() -> bool:
	if health <= 0.0 or not WEAPON_STATS.has(equipped_weapon_id):
		return false
	if weapon_fire_cooldown > 0.0:
		return false
	if loaded_ammo <= 0:
		var hud_empty := get_tree().get_first_node_in_group("game_hud")
		if is_instance_valid(hud_empty):
			hud_empty.call("show_message", "Magazine empty · Press R to reload.")
		return false
	var camera := get_viewport().get_camera_3d()
	if not is_instance_valid(camera):
		return false
	var weapon_stats: Dictionary = WEAPON_STATS[equipped_weapon_id]
	var ray_origin := camera.global_position
	var ray_end := ray_origin + (-camera.global_basis.z) * float(weapon_stats.get("range", 60.0))
	var query := PhysicsRayQueryParameters3D.create(ray_origin, ray_end)
	query.exclude = [get_rid()]
	query.collide_with_areas = true
	query.collide_with_bodies = true
	var hit := get_world_3d().direct_space_state.intersect_ray(query)
	loaded_ammo -= 1
	weapon_fire_cooldown = float(weapon_stats.get("cooldown", 0.4))
	if not hit.is_empty():
		var target := hit.get("collider") as Node
		if is_instance_valid(target):
			_apply_weapon_damage(target, float(weapon_stats.get("damage", 20.0)))
			if not target.has_method("take_damage") and is_instance_valid(target.get_parent()):
				_apply_weapon_damage(target.get_parent(), float(weapon_stats.get("damage", 20.0)))
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("set_weapon_status"):
		hud.call("set_weapon_status", equipped_weapon_id, loaded_ammo, _get_weapon_magazine_size(), reserve_ammo)
	save_now()
	return true

func take_damage(amount: float, _attacker: Node = null) -> float:
	if amount <= 0.0 or health <= 0.0:
		return 0.0
	var applied_damage := maxf(0.0, amount * (1.0 - clampf(armour_rating, 0.0, 0.7)))
	health = maxf(0.0, health - applied_damage)
	if health <= 0.0:
		knockout_timer = KNOCKOUT_RECOVERY_TIME
		velocity = Vector3.ZERO
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		if hud.has_method("set_health"):
			hud.call("set_health", health, max_health)
		hud.call("show_message", "You took %.0f damage%s." % [applied_damage, " · recovering" if health <= 0.0 else ""])
	return applied_damage

func restore_health(amount: float) -> float:
	if amount <= 0.0 or health <= 0.0:
		return 0.0
	var restored := minf(amount, max_health - health)
	health += restored
	return restored

func apply_consumable(item_id: String) -> bool:
	var restored := false
	match item_id:
		"snack_banana":
			sprint_stamina = minf(MAX_SPRINT_STAMINA, sprint_stamina + 18.0)
			restored = true
		"snack_tea":
			sprint_stamina = minf(MAX_SPRINT_STAMINA, sprint_stamina + 12.0)
			hygiene = minf(100.0, hygiene + 2.0)
			restored = true
		"meal_fish_curry":
			restore_health(18.0)
			sprint_stamina = minf(MAX_SPRINT_STAMINA, sprint_stamina + 24.0)
			restored = true
		"meal_fish_roast":
			restore_health(22.0)
			sprint_stamina = minf(MAX_SPRINT_STAMINA, sprint_stamina + 18.0)
			restored = true
		"meal_coconut_rice":
			restore_health(14.0)
			sprint_stamina = minf(MAX_SPRINT_STAMINA, sprint_stamina + 26.0)
			restored = true
		"water_bottle":
			hygiene = minf(100.0, hygiene + 18.0)
			restored = true
		"first_aid_kit":
			restored = restore_health(45.0) > 0.0
		_:
			return false
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		if hud.has_method("set_stamina"):
			hud.call("set_stamina", sprint_stamina, false)
		if hud.has_method("set_hygiene"):
			hud.call("set_hygiene", hygiene)
		if hud.has_method("set_health"):
			hud.call("set_health", health, max_health)
		hud.call("show_message", "%s used." % item_id.replace("_", " ").capitalize())
	return restored

func _recover_after_knockout() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var home_position := Vector3.ZERO
	if is_instance_valid(progression) and progression.has_method("get_current_home"):
		var home_id := str(progression.call("get_current_home"))
		if not home_id.is_empty():
			home_position = progression.call("get_home_spawn", home_id)
	if home_position != Vector3.ZERO:
		global_position = home_position
	else:
		global_position = Vector3(0.0, 1.0, 0.0)
	velocity = Vector3.ZERO
	health = 55.0
	cash_balance = maxi(0, cash_balance - 100)
	save_now()
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.call("show_message", "You recovered at the nearest safe point · ₹100 medical fee.")

