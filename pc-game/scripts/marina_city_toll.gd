extends Node3D
class_name MarinaCityToll

const TOLL_FEE := 25
const SENSOR_RADIUS := 7.5
const GATE_OPEN_SECONDS := 4.0
var gate_timer := 0.0
var vehicle_inside := false
var gate_arm: MeshInstance3D
var status_sign: Label3D
var tolls_collected := 0

func _ready() -> void:
	add_to_group("city_toll")
	set_process(true)
	_build_toll_plaza()

func _process(delta: float) -> void:
	gate_timer = maxf(0.0, gate_timer - delta)
	if is_instance_valid(gate_arm):
		var target_angle := -0.95 if gate_timer > 0.0 else 0.0
		gate_arm.rotation.z = move_toward(gate_arm.rotation.z, target_angle, delta * 1.8)
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(vehicle):
		vehicle_inside = false
		return
	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	if distance > SENSOR_RADIUS:
		vehicle_inside = false
		return
	if vehicle_inside or absf(float(vehicle.get("speed"))) < 0.8:
		return
	vehicle_inside = true
	var driver: Variant = vehicle.get("driver")
	if not is_instance_valid(driver):
		return
	var player: Variant = driver
	if int(player.get("cash_balance")) < TOLL_FEE:
		if is_instance_valid(hud):
			hud.call("show_message", "Marina City Toll: ₹25 required. Stop and arrange payment.")
		if is_instance_valid(status_sign):
			status_sign.text = "TOLL DUE · ₹25"
		return
	player.set("cash_balance", int(player.get("cash_balance")) - TOLL_FEE)
	if player.has_method("save_now"):
		player.call("save_now")
	gate_timer = GATE_OPEN_SECONDS
	tolls_collected += 1
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		progression.call("set_player_style", "city_tolls_paid", int(progression.get("player_style").get("city_tolls_paid", 0)) + 1)
	if is_instance_valid(hud):
		hud.call("show_message", "Marina City Toll paid · ₹25. Gate opening.")
	if is_instance_valid(status_sign):
		status_sign.text = "PAID · DRIVE SAFE"
	
func _build_toll_plaza() -> void:
	var road := MeshInstance3D.new()
	var road_mesh := BoxMesh.new()
	road_mesh.size = Vector3(24.0, 0.22, 13.0)
	road.mesh = road_mesh
	road.position.y = 0.05
	var road_mat := StandardMaterial3D.new()
	road_mat.albedo_color = Color(0.16, 0.19, 0.2)
	road_mat.roughness = 0.96
	road.material_override = road_mat
	add_child(road)
	for lane_x in [-5.0, 5.0]:
		var booth := MeshInstance3D.new()
		var booth_mesh := BoxMesh.new()
		booth_mesh.size = Vector3(3.2, 2.8, 2.6)
		booth.mesh = booth_mesh
		booth.position = Vector3(lane_x, 1.4, -4.0)
		var booth_mat := StandardMaterial3D.new()
		booth_mat.albedo_color = Color(0.82, 0.77, 0.62)
		booth.material_override = booth_mat
		add_child(booth)
		var window := MeshInstance3D.new()
		var window_mesh := BoxMesh.new()
		window_mesh.size = Vector3(2.4, 0.9, 0.08)
		window.mesh = window_mesh
		window.position = Vector3(lane_x, 1.75, -2.66)
		var glass := StandardMaterial3D.new()
		glass.albedo_color = Color(0.12, 0.38, 0.46)
		glass.metallic = 0.2
		window.material_override = glass
		add_child(window)
		var arm_pivot := Node3D.new()
		arm_pivot.position = Vector3(lane_x, 1.2, 0.0)
		add_child(arm_pivot)
		if lane_x < 0.0:
			gate_arm = MeshInstance3D.new()
			var arm_mesh := BoxMesh.new()
			arm_mesh.size = Vector3(0.22, 0.18, 5.2)
			gate_arm.mesh = arm_mesh
			gate_arm.position = Vector3(0.0, 0.0, 2.6)
			var arm_mat := StandardMaterial3D.new()
			arm_mat.albedo_color = Color(0.9, 0.16, 0.08)
			gate_arm.material_override = arm_mat
			arm_pivot.add_child(gate_arm)
	var divider := MeshInstance3D.new()
	var divider_mesh := BoxMesh.new()
	divider_mesh.size = Vector3(0.22, 0.18, 13.0)
	divider.mesh = divider_mesh
	divider.position = Vector3(0.0, 0.35, 0.0)
	divider.material_override = road_mat
	add_child(divider)
	var canopy := MeshInstance3D.new()
	var canopy_mesh := BoxMesh.new()
	canopy_mesh.size = Vector3(15.0, 0.35, 4.2)
	canopy.mesh = canopy_mesh
	canopy.position = Vector3(0.0, 3.25, -3.8)
	var canopy_mat := StandardMaterial3D.new()
	canopy_mat.albedo_color = Color(0.08, 0.31, 0.38)
	canopy.material_override = canopy_mat
	add_child(canopy)
	status_sign = Label3D.new()
	status_sign.text = "MARINA CITY TOLL · ₹25"
	status_sign.position = Vector3(0.0, 4.2, -3.5)
	status_sign.font_size = 28
	status_sign.outline_size = 8
	status_sign.modulate = Color(1.0, 0.94, 0.75)
	add_child(status_sign)
