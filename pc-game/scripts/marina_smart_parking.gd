extends Node3D
class_name MarinaSmartParking

const PERMIT_FEE := 20
const PERMIT_SECONDS := 180.0
const OVERSTAY_FINE := 50
const PARKING_RADIUS := 10.0
var permit_time_left := 0.0
var fine_issued := false
var meter_label: Label3D
var status_timer := 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	set_process(true)
	_build_parking_area()

func _process(delta: float) -> void:
	status_timer = maxf(0.0, status_timer - delta)
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	if not is_instance_valid(vehicle):
		return
	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	var is_parked := distance <= PARKING_RADIUS and absf(float(vehicle.get("speed"))) < 0.35
	if not is_parked:
		if permit_time_left > 0.0:
			permit_time_left = 0.0
			fine_issued = false
			_update_meter("PARKING AVAILABLE")
		return
	if permit_time_left > 0.0:
		permit_time_left = maxf(0.0, permit_time_left - delta)
		if permit_time_left <= 0.0:
			_issue_overstay_fine()
		elif status_timer <= 0.0:
			_update_meter("PERMIT · %02d:%02d" % [int(permit_time_left) / 60, int(permit_time_left) % 60])
			status_timer = 5.0
	elif not fine_issued and status_timer <= 0.0:
		_update_meter("PAY AT METER · ₹20")
		status_timer = 5.0

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(vehicle) or not is_instance_valid(hud):
		return
	if is_instance_valid(vehicle.get("driver")):
		hud.call("show_message", "Exit your vehicle and use the parking meter.")
		return
	var distance := Vector2(vehicle.global_position.x - global_position.x, vehicle.global_position.z - global_position.z).length()
	if distance > PARKING_RADIUS or absf(float(vehicle.get("speed"))) >= 0.35:
		hud.call("show_message", "Park your vehicle in the marked Marina bay first.")
		return
	if permit_time_left > 0.0:
		hud.call("show_message", "Parking permit active · %d seconds remaining." % int(permit_time_left))
		return
	if int(player.get("cash_balance")) < PERMIT_FEE:
		hud.call("show_message", "A parking permit costs ₹20.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) - PERMIT_FEE)
	if player.has_method("save_now"):
		player.call("save_now")
	permit_time_left = PERMIT_SECONDS
	fine_issued = false
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		var style: Dictionary = progression.get("player_style")
		progression.call("set_player_style", "parking_permits_purchased", int(style.get("parking_permits_purchased", 0)) + 1)
	_update_meter("PERMIT ACTIVE · 03:00")
	hud.call("show_dialogue", "Marina Smart Parking", "Parking permit purchased for ₹20. You have three minutes. Leaving the marked bay ends the permit.")

func _issue_overstay_fine() -> void:
	if fine_issued:
		return
	fine_issued = true
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(player):
		player.set("cash_balance", maxi(0, int(player.get("cash_balance")) - OVERSTAY_FINE))
		if player.has_method("save_now"):
			player.call("save_now")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		var style: Dictionary = progression.get("player_style")
		progression.call("set_player_style", "parking_overstay_fines", int(style.get("parking_overstay_fines", 0)) + 1)
	if is_instance_valid(hud):
		hud.call("show_message", "Parking permit expired · ₹50 overstay fine issued.")
	_update_meter("OVERSTAY FINE · ₹50")

func _update_meter(message: String) -> void:
	if is_instance_valid(meter_label):
		meter_label.text = message

func _build_parking_area() -> void:
	var bay := MeshInstance3D.new()
	var bay_mesh := BoxMesh.new()
	bay_mesh.size = Vector3(13.0, 0.12, 9.0)
	bay.mesh = bay_mesh
	bay.position.y = 0.08
	bay.material_override = _material(Color(0.18, 0.22, 0.22))
	add_child(bay)
	for x in [-5.8, 5.8]:
		var line := MeshInstance3D.new()
		var line_mesh := BoxMesh.new()
		line_mesh.size = Vector3(0.12, 0.04, 8.4)
		line.mesh = line_mesh
		line.position = Vector3(x, 0.17, 0.0)
		line.material_override = _material(Color(0.92, 0.83, 0.55))
		add_child(line)
	for z in [-3.9, 3.9]:
		var line := MeshInstance3D.new()
		var line_mesh := BoxMesh.new()
		line_mesh.size = Vector3(12.0, 0.04, 0.12)
		line.mesh = line_mesh
		line.position = Vector3(0.0, 0.17, z)
		line.material_override = _material(Color(0.92, 0.83, 0.55))
		add_child(line)
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.12
	post_mesh.bottom_radius = 0.16
	post_mesh.height = 1.7
	post.mesh = post_mesh
	post.position = Vector3(-8.0, 0.85, -2.0)
	post.material_override = _material(Color(0.12, 0.34, 0.39))
	add_child(post)
	meter_label = Label3D.new()
	meter_label.text = "MARINA SMART PARKING\n₹20 · 3 MINUTES"
	meter_label.position = Vector3(-8.0, 2.0, -2.0)
	meter_label.font_size = 18
	meter_label.outline_size = 6
	meter_label.modulate = Color(1.0, 0.93, 0.72)
	add_child(meter_label)

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material
