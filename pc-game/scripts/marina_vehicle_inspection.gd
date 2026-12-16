extends Node3D
class_name MarinaVehicleInspection

const INSPECTION_FEE := 75
const COOLDOWN_SECONDS := 120.0
var cooldown := 0.0
var sign_label: Label3D
var last_result := ""

func _ready() -> void:
	add_to_group("story_interactable")
	set_process(true)
	_build_inspection_bay()

func _process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	if cooldown <= 0.0 and is_instance_valid(sign_label):
		sign_label.text = "VEHICLE INSPECTION\nSAFETY CHECK · ₹75"

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(vehicle) or not is_instance_valid(progression) or not is_instance_valid(hud):
		return
	if cooldown > 0.0:
		hud.call("show_message", "Inspection bay is temporarily closed. Please return shortly.")
		return
	if is_instance_valid(vehicle.get("driver")) or absf(float(vehicle.get("speed"))) > 0.35:
		hud.call("show_message", "Park your vehicle and exit before inspection.")
		return
	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	if distance > 13.0:
		hud.call("show_message", "Bring your vehicle into the inspection bay.")
		return
	var style: Dictionary = progression.get("player_style")
	var has_license: bool = bool(style.get("driving_license", false)) or bool(progression.call("has_world_flag", "driving_license"))
	if not has_license:
		hud.call("show_dialogue", "Marina Vehicle Inspection", "A valid driving licence is required before the vehicle safety inspection. Complete the Marina Driving School practical test first.")
		return
	if int(player.get("cash_balance")) < INSPECTION_FEE:
		hud.call("show_message", "Vehicle safety inspection costs ₹75.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - INSPECTION_FEE)
	if player.has_method("save_now"):
		player.call("save_now")
	var fuel := float(vehicle.get("fuel_level"))
	var dirt := float(vehicle.get("dirt_level"))
	var passed := fuel >= 10.0 and dirt <= 65.0
	cooldown = COOLDOWN_SECONDS
	if passed:
		last_result = "PASS"
		progression.call("add_reputation", 3)
		progression.call("set_world_flag", "marina_vehicle_inspection_passed", true)
		progression.call("set_player_style", "vehicle_inspections_passed", int(style.get("vehicle_inspections_passed", 0)) + 1)
		if is_instance_valid(sign_label):
			sign_label.text = "INSPECTION PASSED\nVALID · MARINA"
		hud.call("show_dialogue", "Vehicle Inspection · PASSED", "Your vehicle passed the Marina safety check. Fuel: %.0f%% · Exterior condition: %.0f%%. Three city reputation points awarded." % [fuel, 100.0 - dirt])
	else:
		last_result = "REQUIRES SERVICE"
		if is_instance_valid(sign_label):
			sign_label.text = "SERVICE REQUIRED\nRETEST LATER"
		var issues: Array[String] = []
		if fuel < 10.0:
			issues.append("fuel is critically low")
		if dirt > 65.0:
			issues.append("exterior condition needs cleaning")
		hud.call("show_dialogue", "Vehicle Inspection · SERVICE REQUIRED", "The inspection found that your " + " and ".join(issues) + ". Refuel or wash the vehicle, then return for another inspection.")

func _build_inspection_bay() -> void:
	var floor := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(10.0, 0.16, 8.0)
	floor.mesh = floor_mesh
	floor.position.y = 0.08
	floor.material_override = _material(Color(0.2, 0.23, 0.24))
	add_child(floor)
	for x in [-4.4, 4.4]:
		_box(Vector3(0.18, 3.0, 0.18), Vector3(x, 1.5, -3.1), Color(0.86, 0.55, 0.14))
		_box(Vector3(0.18, 3.0, 0.18), Vector3(x, 1.5, 3.1), Color(0.86, 0.55, 0.14))
	_box(Vector3(9.2, 0.25, 0.45), Vector3(0.0, 3.05, -3.1), Color(0.1, 0.34, 0.4))
	sign_label = Label3D.new()
	sign_label.text = "VEHICLE INSPECTION\nSAFETY CHECK · ₹75"
	sign_label.position = Vector3(0.0, 3.8, -3.1)
	sign_label.font_size = 20
	sign_label.outline_size = 6
	sign_label.modulate = Color(1.0, 0.92, 0.7)
	add_child(sign_label)
	_box(Vector3(0.35, 1.0, 0.35), Vector3(-5.2, 0.5, 0.0), Color(0.13, 0.35, 0.4))
	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 3.4, 0.0)
	light.light_color = Color(0.42, 0.78, 0.85)
	light.light_energy = 1.4
	light.omni_range = 10.0
	add_child(light)

func _box(size: Vector3, position: Vector3, color: Color) -> void:
	var item := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	item.mesh = mesh
	item.position = position
	item.material_override = _material(color)
	add_child(item)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material
