extends Node3D
class_name MarinaRoadsideAssistance

const SERVICE_FEE := 120
const FUEL_DELIVERY := 35.0
const VEHICLE_RADIUS := 16.0
var cooldown := 0.0
var sign_label: Label3D

func _ready() -> void:
	add_to_group("story_interactable")
	set_process(true)
	_build_station()

func _process(delta: float) -> void:
	cooldown = maxf(0.0, cooldown - delta)
	if is_instance_valid(sign_label) and cooldown <= 0.0:
		sign_label.text = "24/7 ROADSIDE HELP\nFUEL DELIVERY · ₹120"

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(vehicle) or not is_instance_valid(hud):
		return
	if cooldown > 0.0:
		hud.call("show_message", "Roadside team is preparing another callout.")
		return
	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	if distance > VEHICLE_RADIUS:
		hud.call("show_message", "Bring your vehicle closer to the roadside assistance point.")
		return
	if is_instance_valid(vehicle.get("driver")):
		hud.call("show_message", "Exit your vehicle before requesting roadside assistance.")
		return
	if float(vehicle.get("fuel_level")) >= 99.0:
		hud.call("show_message", "Your vehicle has enough fuel. No delivery is needed.")
		return
	if int(player.get("cash_balance")) < SERVICE_FEE:
		hud.call("show_message", "Emergency fuel delivery costs ₹120.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - SERVICE_FEE)
	var delivered := float(vehicle.call("refuel", FUEL_DELIVERY))
	if player.has_method("save_now"):
		player.call("save_now")
	cooldown = 90.0
	if is_instance_valid(sign_label):
		sign_label.text = "CALL RECEIVED\nTEAM DISPATCHED"
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		var style: Dictionary = progression.get("player_style")
		progression.call("set_player_style", "roadside_fuel_deliveries", int(style.get("roadside_fuel_deliveries", 0)) + 1)
	if hud.has_method("show_dialogue"):
		hud.call("show_dialogue", "Marina 24/7 Roadside Assistance", "Emergency fuel delivered: %.0f units. ₹120 charged. You can get back on the road." % delivered)
	else:
		hud.call("show_message", "Emergency fuel delivered · ₹120.")

func _build_station() -> void:
	var base := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(5.0, 0.22, 3.4)
	base.mesh = mesh
	base.position.y = 0.12
	base.material_override = _material(Color(0.12, 0.17, 0.2))
	add_child(base)
	for x in [-2.1, 2.1]:
		var post := MeshInstance3D.new()
		var post_mesh := BoxMesh.new()
		post_mesh.size = Vector3(0.16, 2.4, 0.16)
		post.mesh = post_mesh
		post.position = Vector3(x, 1.2, -1.25)
		post.material_override = _material(Color(0.92, 0.55, 0.12))
		add_child(post)
	var canopy := MeshInstance3D.new()
	var canopy_mesh := BoxMesh.new()
	canopy_mesh.size = Vector3(5.3, 0.22, 3.7)
	canopy.mesh = canopy_mesh
	canopy.position = Vector3(0.0, 2.45, -1.25)
	canopy.material_override = _material(Color(0.08, 0.3, 0.37))
	add_child(canopy)
	sign_label = Label3D.new()
	sign_label.text = "24/7 ROADSIDE HELP\nFUEL DELIVERY · ₹120"
	sign_label.position = Vector3(0.0, 3.1, -1.3)
	sign_label.font_size = 20
	sign_label.outline_size = 6
	sign_label.modulate = Color(1.0, 0.9, 0.68)
	add_child(sign_label)
	var beacon := OmniLight3D.new()
	beacon.position = Vector3(0.0, 2.8, 0.0)
	beacon.light_color = Color(0.18, 0.72, 0.86)
	beacon.light_energy = 1.2
	beacon.omni_range = 7.0
	add_child(beacon)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.85
	return material
