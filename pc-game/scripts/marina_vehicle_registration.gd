extends Node3D
class_name MarinaVehicleRegistration

const REGISTRATION_FEE := 250
var sign_label: Label3D

func _ready() -> void:
	add_to_group("story_interactable")
	_build_registration_office()

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(vehicle) or not is_instance_valid(progression) or not is_instance_valid(hud):
		return

	var style: Dictionary = progression.get("player_style")
	var existing_plate := str(style.get("vehicle_registration_plate", ""))
	if not existing_plate.is_empty():
		hud.call("show_dialogue", "Marina RTO · Registration", "Your vehicle is already registered. Registration number: " + existing_plate + ". Your certificate is saved to your local game profile.")
		return

	if not progression.call("has_world_flag", "marina_vehicle_inspection_passed"):
		hud.call("show_dialogue", "Marina RTO · Registration", "A valid Marina vehicle safety inspection is required before registration. Complete the inspection bay check first.")
		return

	if is_instance_valid(vehicle.get("driver")) or absf(float(vehicle.get("speed")))> 0.35:
		hud.call("show_message", "Park your vehicle and exit before registration.")
		return

	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	if distance > 13.0:
		hud.call("show_message", "Bring your inspected vehicle to the RTO registration desk.")
		return

	if int(player.get("cash_balance")) < REGISTRATION_FEE:
		hud.call("show_message", "Vehicle registration costs ₹250. Please check your cash balance.")
		return

	player.set("cash_balance", int(player.get("cash_balance")) - REGISTRATION_FEE)
	if player.has_method("save_now"):
		player.call("save_now")

	var rng := RandomNumberGenerator.new()
	rng.randomize()
	var plate := "KL-07-CI-%04d" % rng.randi_range(1000, 9999)
	progression.call("set_player_style", "vehicle_registration_plate", plate)
	progression.call("set_player_style", "vehicle_registration_fee_paid", REGISTRATION_FEE)
	progression.call("set_world_flag", "marina_vehicle_registered", true)
	progression.call("add_reputation", 2)

	if is_instance_valid(sign_label):
		sign_label.text = "REGISTRATION COMPLETE\n" + plate
	hud.call("show_dialogue", "Marina RTO · Registration Complete", "Your vehicle registration certificate has been issued. Registration number: " + plate + ". Fee paid: ₹250. Two city reputation points awarded. This record is saved locally.")

func _build_registration_office() -> void:
	var floor := MeshInstance3D.new()
	var floor_mesh := BoxMesh.new()
	floor_mesh.size = Vector3(8.0, 0.16, 6.0)
	floor.mesh = floor_mesh
	floor.position.y = 0.08
	floor.material_override = _material(Color(0.25, 0.28, 0.29))
	add_child(floor)

	_box(Vector3(7.4, 0.28, 0.45), Vector3(0.0, 2.8, -2.25), Color(0.08, 0.30, 0.38))
	_box(Vector3(0.22, 2.9, 0.22), Vector3(-3.55, 1.45, -2.2), Color(0.82, 0.68, 0.46))
	_box(Vector3(0.22, 2.9, 0.22), Vector3(3.55, 1.45, -2.2), Color(0.82, 0.68, 0.46))
	_box(Vector3(2.8, 1.0, 0.8), Vector3(0.0, 0.55, 0.7), Color(0.48, 0.38, 0.27))

	sign_label = Label3D.new()
	sign_label.text = "MARINA RTO\nVEHICLE REGISTRATION"
	sign_label.position = Vector3(0.0, 3.55, -2.3)
	sign_label.font_size = 21
	sign_label.outline_size = 6
	sign_label.modulate = Color(1.0, 0.93, 0.72)
	add_child(sign_label)

	var light := OmniLight3D.new()
	light.position = Vector3(0.0, 3.0, 0.0)
	light.light_color = Color(0.78, 0.86, 1.0)
	light.light_energy = 1.0
	light.omni_range = 9.0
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
