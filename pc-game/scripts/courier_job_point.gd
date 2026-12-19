extends Node3D
class_name CourierJobPoint

@export_enum("dispatcher", "parcel") var point_role := "dispatcher"
var active_job := false
var parcel_collected := false
var completed_deliveries := 0
var dispatcher: Node3D
const SAVE_PATH := "user://city_life_india_save.cfg"
const BASE_REWARD := 150
const MILESTONE_BONUS := 50
const MILESTONE_INTERVAL := 3

func _ready() -> void:
	add_to_group("story_interactable")
	if point_role == "dispatcher":
		add_to_group("courier_dispatcher")
		dispatcher = self
		_load_progress()
		_build_dispatcher()
	else:
		add_to_group("courier_parcel")
		_build_parcel()

func _build_dispatcher() -> void:
	var shirt := StandardMaterial3D.new()
	shirt.albedo_color = Color(0.16, 0.3, 0.48)
	var body := MeshInstance3D.new()
	var torso := CapsuleMesh.new()
	torso.radius = 0.27
	torso.height = 1.05
	body.mesh = torso
	body.position.y = 0.72
	body.material_override = shirt
	add_child(body)
	var head := MeshInstance3D.new()
	var head_mesh := SphereMesh.new()
	head_mesh.radius = 0.19
	head_mesh.height = 0.38
	head.mesh = head_mesh
	head.position.y = 1.48
	head.material_override = _mat(Color(0.55, 0.34, 0.23))
	add_child(head)
	var sign := Label3D.new()
	sign.text = "COURIER JOBS"
	sign.position = Vector3(0, 2.15, 0)
	sign.font_size = 26
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.84, 0.42)
	add_child(sign)

func _build_parcel() -> void:
	var crate := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.9, 0.72, 0.72)
	crate.mesh = mesh
	crate.position.y = 0.38
	crate.material_override = _mat(Color(0.55, 0.32, 0.16))
	add_child(crate)
	for z_offset in [-0.37, 0.37]:
		var strap := MeshInstance3D.new()
		var strap_mesh := BoxMesh.new()
		strap_mesh.size = Vector3(0.12, 0.76, 0.75)
		strap.mesh = strap_mesh
		strap.position.y = 0.38
		strap.position.z = z_offset * 0.1
		strap.material_override = _mat(Color(0.82, 0.68, 0.4))
		add_child(strap)
	var label := Label3D.new()
	label.text = "DELIVERY"
	label.position = Vector3(0, 1.05, 0)
	label.font_size = 22
	label.outline_size = 6
	label.modulate = Color(1.0, 0.9, 0.65)
	add_child(label)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(player):
		return
	var manager := get_tree().get_first_node_in_group("courier_dispatcher")
	if not is_instance_valid(manager):
		return
	if point_role == "dispatcher":
		manager.call("_interact_dispatcher", hud, player)
	else:
		manager.call("_interact_parcel", hud)

func _interact_dispatcher(hud: Node, player: Node) -> void:
	if not active_job:
		active_job = true
		parcel_collected = false
		hud.call("set_objective", "SIDE JOB: Collect the parcel at the marked delivery point")
		hud.call("show_dialogue", "Courier Dispatcher", "One quick delivery across Marina Quarter. Pick up the parcel near the west-side stores and return here. Payment: ₹%d. Every third completed delivery earns an extra ₹%d." % [BASE_REWARD, MILESTONE_BONUS])
	elif parcel_collected:
		var next_delivery := completed_deliveries + 1
		var bonus := MILESTONE_BONUS if next_delivery % MILESTONE_INTERVAL == 0 else 0
		var reward := BASE_REWARD + bonus
		player.set("cash_balance", int(player.get("cash_balance")) + reward)
		completed_deliveries = next_delivery
		_save_progress()
		if player.has_method("save_now"):
			player.save_now()
		active_job = false
		parcel_collected = false
		hud.call("set_objective", "Explore Marina Quarter")
		var reward_line := "Delivery complete! You earned ₹%d." % reward
		if bonus > 0:
			reward_line += " Milestone bonus: ₹%d!" % bonus
		reward_line += " Total deliveries completed: %d." % completed_deliveries
		hud.call("show_dialogue", "Courier Dispatcher", reward_line)
	else:
		hud.call("show_dialogue", "Courier Dispatcher", "The parcel is still waiting at the west-side delivery point. Bring it back here for ₹%d." % BASE_REWARD)

func _interact_parcel(hud: Node) -> void:
	if not active_job:
		hud.call("show_dialogue", "Delivery Parcel", "This package is waiting for a courier. Find the dispatcher to accept the job.")
	elif parcel_collected:
		hud.call("show_dialogue", "Delivery Parcel", "You've already collected this parcel. Return it to the courier dispatcher.")
	else:
		parcel_collected = true
		hud.call("set_objective", "SIDE JOB: Return to the courier dispatcher")
		hud.call("show_dialogue", "Delivery Parcel", "Parcel collected! Take it back to the dispatcher at the market road.")

func get_side_job_target() -> Node3D:
	if not active_job:
		return null
	if parcel_collected:
		return self
	var parcel := get_tree().get_first_node_in_group("courier_parcel")
	return parcel as Node3D

func _load_progress() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) == OK:
		completed_deliveries = maxi(0, int(config.get_value("courier", "completed_deliveries", 0)))

func _save_progress() -> void:
	var config := ConfigFile.new()
	config.load(SAVE_PATH)
	config.set_value("courier", "completed_deliveries", completed_deliveries)
	config.save(SAVE_PATH)
