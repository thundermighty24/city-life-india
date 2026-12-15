extends CharacterBody3D
class_name CityVehicle

@export var max_forward_speed: float = 29.0
@export var max_reverse_speed: float = 10.0
@export var acceleration: float = 15.0
@export var braking: float = 28.0
@export var coast_drag: float = 5.5
@export var steering_rate: float = 1.55

var driver: CharacterBody3D
var speed: float = 0.0
var gravity: float = ProjectSettings.get_setting("physics/3d/default_gravity")
var camera_pivot: Node3D
var vehicle_camera: Camera3D
var ignore_interact_until_release := false
var save_elapsed := 0.0
var lateral_velocity := 0.0
var suspension_bounce := 0.0
var suspension_velocity := 0.0
var mouse_sensitivity := 0.0022
const SUSPENSION_STIFFNESS := 34.0
const SUSPENSION_DAMPING := 8.5
const SAVE_PATH := "user://city_life_india_save.cfg"

func _ready() -> void:
	add_to_group("city_vehicle")
	_build_camera()

func _build_camera() -> void:
	camera_pivot = Node3D.new()
	camera_pivot.name = "VehicleCameraPivot"
	camera_pivot.position = Vector3(0, 2.4, 0.4)
	add_child(camera_pivot)
	var arm := SpringArm3D.new()
	arm.spring_length = 7.5
	arm.margin = 0.25
	camera_pivot.add_child(arm)
	vehicle_camera = Camera3D.new()
	vehicle_camera.fov = 78.0
	vehicle_camera.current = false
	arm.add_child(vehicle_camera)

func enter_driver(player: CharacterBody3D) -> void:
	if driver != null:
		return
	driver = player
	ignore_interact_until_release = true
	driver.visible = false
	driver.set_physics_process(false)
	driver.set_process_unhandled_input(false)
	var player_camera := driver.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if player_camera:
		player_camera.current = false
	vehicle_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud:
		hud.show_message("Driving: W accelerate · S reverse · A/D steer · Space brake · Shift handbrake · E exit")
		hud.set_vehicle_speed(0.0)

func exit_driver() -> void:
	if driver == null:
		return
	var player := driver
	driver = null
	speed = 0.0
	lateral_velocity = 0.0
	player.global_position = global_position + global_basis.x * 2.2 + Vector3.UP * 0.15
	player.velocity = Vector3.ZERO
	player.visible = true
	player.set_physics_process(true)
	player.set_process_unhandled_input(true)
	var player_camera := player.get_node_or_null("CameraPivot/SpringArm3D/Camera3D") as Camera3D
	if player_camera:
		player_camera.make_current()
	Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	var hud := get_tree().get_first_node_in_group("game_hud")
	if hud:
		hud.show_message("You exited the vehicle.")
		hud.set_vehicle_speed(-1.0)

func _unhandled_input(event: InputEvent) -> void:
	if driver == null:
		return
	if event is InputEventMouseMotion and Input.mouse_mode == Input.MOUSE_MODE_CAPTURED:
		rotate_y(-event.relative.x * mouse_sensitivity)
		camera_pivot.rotate_x(-event.relative.y * mouse_sensitivity * 0.82)
		camera_pivot.rotation.x = clamp(camera_pivot.rotation.x, -0.55, 0.25)
	if event.is_action_pressed("ui_cancel"):
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		Input.mouse_mode = Input.MOUSE_MODE_CAPTURED
	if event.is_action_released("interact"):
		ignore_interact_until_release = false
		return
	if event.is_action_pressed("interact"):
		if ignore_interact_until_release:
			return
		exit_driver()

func _physics_process(delta: float) -> void:
	if not is_on_floor():
		velocity.y -= gravity * delta
	else:
		velocity.y = minf(velocity.y, 0.0)

	if driver != null:
		var throttle := Input.get_action_strength("move_forward")
		var reverse := Input.get_action_strength("move_back")
		var brake_pressed := Input.is_action_pressed("jump")
		var handbrake := Input.is_action_pressed("sprint")
		var target_speed := throttle * max_forward_speed - reverse * max_reverse_speed
		if Input.is_action_just_pressed("horn"):
			AudioManager.play_event("horn", global_position, true)
		var rate := acceleration
		if brake_pressed or handbrake:
			target_speed = 0.0
			rate = braking if brake_pressed else braking * 0.72
		elif is_zero_approx(throttle) and is_zero_approx(reverse):
			target_speed = 0.0
			rate = coast_drag
		speed = move_toward(speed, target_speed, rate * delta)

		var steer := Input.get_axis("move_left", "move_right")
		var speed_factor := clampf(absf(speed) / 8.0, 0.0, 1.0)
		if speed_factor > 0.02:
			var steering_response := steering_rate * speed_factor * signf(speed)
			rotate_y(-steer * steering_response * delta)
			var drift_target := 0.0
			if handbrake:
				drift_target = -steer * minf(absf(speed) * 0.24, 5.5)
			lateral_velocity = move_toward(lateral_velocity, drift_target, (3.0 if handbrake else 10.0) * delta)
		else:
			lateral_velocity = move_toward(lateral_velocity, 0.0, 10.0 * delta)

		var forward := -global_basis.z
		var right := global_basis.x
		velocity.x = forward.x * speed + right.x * lateral_velocity
		velocity.z = forward.z * speed + right.z * lateral_velocity
		var bump_force := 0.0
		if is_on_floor() and absf(speed) > 4.0:
			bump_force = sin(Time.get_ticks_msec() * 0.001 * minf(absf(speed) * 0.65, 12.0)) * 0.18
		suspension_velocity += (-SUSPENSION_STIFFNESS * suspension_bounce - SUSPENSION_DAMPING * suspension_velocity + bump_force) * delta
		suspension_bounce += suspension_velocity * delta
		position.y = maxf(0.25, position.y + suspension_bounce * delta)
	else:
		speed = move_toward(speed, 0.0, coast_drag * delta)
		lateral_velocity = move_toward(lateral_velocity, 0.0, 10.0 * delta)
		velocity.x = move_toward(velocity.x, 0.0, coast_drag * delta)
		velocity.z = move_toward(velocity.z, 0.0, coast_drag * delta)

	move_and_slide()
	if driver != null:
		AudioManager.update_engine_loop(get_instance_id(), global_position, absf(speed) / max_forward_speed, true)
	else:
		AudioManager.update_engine_loop(get_instance_id(), global_position, 0.0, false)
	save_elapsed += delta
	if save_elapsed >= 5.0:
		save_elapsed = 0.0
		save_now()
	if driver != null:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if hud:
			hud.set_vehicle_speed(absf(speed) * 3.6)

func _exit_tree() -> void:
	save_now()

func save_now() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("vehicle", "position", [global_position.x, global_position.y, global_position.z])
	config.set_value("vehicle", "rotation_y", rotation.y)
	config.save(SAVE_PATH)
