extends CharacterBody3D
class_name CityPlayer

@export var walk_speed: float = 5.5
@export var sprint_speed: float = 8.5
@export var jump_velocity: float = 4.8
@export var mouse_sensitivity: float = 0.0022

const SAVE_PATH := "user://city_life_india_save.cfg"
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var spring_arm: SpringArm3D
var save_elapsed := 0.0

func _ready() -> void:
	add_to_group("city_player")
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	_add_player_visuals()
	camera_pivot = Node3D.new()
	camera_pivot.name = "CameraPivot"
	camera_pivot.position = Vector3(0, 1.45, 0)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 5.0
	arm.margin = 0.2
	camera_pivot.add_child(arm)
	var camera := Camera3D.new()
	camera.current = true
	camera.fov = 72.0
	arm.add_child(camera)

func _add_player_visuals() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.38
	capsule.height = 1.8
	collision.shape = capsule
	collision.position.y = 0.9
	add_child(collision)
	var body := MeshInstance3D.new()
	var mesh := CapsuleMesh.new()
	mesh.radius = 0.36
	mesh.height = 1.75
	body.mesh = mesh
	body.position.y = 0.9
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.055, 0.36, 0.43)
	body.material_override = material
	add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.23
	head_mesh.height = 0.46
	head.mesh = head_mesh
	head.position = Vector3(0, 1.98, 0)
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.55, 0.34, 0.23)
	head.material_override = skin
	add_child(head)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		$CameraPivot.rotate_x(-event.relative.y * mouse_sensitivity)
		$CameraPivot.rotation.x = clamp($CameraPivot.rotation.x, -0.85, 0.65)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_pressed("interact"):
		_try_interact()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	if Input.is_action_just_pressed("jump") and is_on_floor():
		velocity.y = jump_velocity
	var input_vector := Input.get_vector("move_left", "move_right", "move_forward", "move_back")
	var direction := (transform.basis * Vector3(input_vector.x, 0, input_vector.y)).normalized()
	if direction:
		var speed := sprint_speed if Input.is_action_pressed("sprint") else walk_speed
		velocity.x = direction.x * speed
		velocity.z = direction.z * speed
		var target_angle := atan2(direction.x, direction.z)
		rotation.y = lerp_angle(rotation.y, target_angle, delta * 10.0)
	else:
		velocity.x = move_toward(velocity.x, 0.0, walk_speed * 5.0 * delta)
		velocity.z = move_toward(velocity.z, 0.0, walk_speed * 5.0 * delta)
	move_and_slide()
	save_elapsed += delta
	if save_elapsed >= 5.0:
		save_elapsed = 0.0
		_save_player_position()

func _exit_tree() -> void:
	_save_player_position()

func save_now() -> void:
	_save_player_position()

func _save_player_position() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("player", "position", [global_position.x, global_position.y, global_position.z])
	config.set_value("player", "rotation_y", rotation.y)
	config.save(SAVE_PATH)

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
		closest.interact()
	else:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if hud:
			hud.show_message("Nothing to interact with nearby.")
