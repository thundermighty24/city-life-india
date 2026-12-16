extends Node3D
class_name CityBusCareerPoint

@export_enum("dispatcher", "stop") var point_role: String = "dispatcher"
@export var stop_index: int = 0
@export var point_title: String = "Route 01 Bus Dispatch"

func _ready() -> void:
	add_to_group("story_interactable")
	_build_marker()

func _build_marker() -> void:
	var marker := MeshInstance3D.new()
	var mesh := CylinderMesh.new()
	mesh.top_radius = 0.62
	mesh.bottom_radius = 0.78
	mesh.height = 0.16
	marker.mesh = mesh
	marker.position.y = 0.08
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.12, 0.42, 0.48) if point_role == "dispatcher" else Color(0.82, 0.58, 0.16)
	material.emission_enabled = true
	material.emission = material.albedo_color * 0.22
	marker.material_override = material
	add_child(marker)
	var sign := Label3D.new()
	sign.text = point_title.to_upper()
	sign.position = Vector3(0.0, 1.65, 0.0)
	sign.font_size = 20
	sign.outline_size = 5
	sign.modulate = Color(1.0, 0.91, 0.68)
	add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(progression) or not is_instance_valid(player):
		return
	var style: Dictionary = progression.get("player_style")
	if point_role == "dispatcher":
		_issue_shift(hud, progression, style)
	else:
		_service_route_stop(hud, progression, style)

func _issue_shift(hud: Node, progression: Node, style: Dictionary) -> void:
	if bool(style.get("active_bus_career", false)):
		hud.show_dialogue("City Bus Dispatch", "Your Route 01 shift is already active. Drive the bus to East Harbour, then return to Marina Central.")
		return
	var completed := int(style.get("bus_shifts_completed", 0))
	progression.call("set_player_style", "active_bus_career", true)
	progression.call("set_player_style", "bus_route_stage", 0)
	hud.show_dialogue("City Bus Dispatch", "ROUTE 01 · MARINA CENTRAL ↔ EAST HARBOUR\nYour shift is ready. Approach the red city bus and press E while it is stopped to take the driver's seat. Complete both marked passenger stops in order. Shift pay: ₹420 plus career reputation.")

func _service_route_stop(hud: Node, progression: Node, style: Dictionary) -> void:
	if not bool(style.get("active_bus_career", false)):
		hud.show_message("No active bus shift. Visit City Bus Dispatch first.")
		return
	var stage := int(style.get("bus_route_stage", 0))
	if stop_index != stage:
		var next_stop := "East Harbour" if stage == 0 else "Marina Central"
		hud.show_message("Route objective: drive to %s first." % next_stop)
		return
	var bus := get_tree().current_scene.find_child("MarinaCityBus", true, false) as Node3D
	if not is_instance_valid(bus) or not is_instance_valid(bus.get("career_driver")):
		hud.show_message("Take the driver's seat on the stopped Route 01 bus before servicing this stop.")
		return
	var distance := Vector2(bus.global_position.x - global_position.x, bus.global_position.z - global_position.z).length()
	if distance > 18.0:
		hud.show_message("Bring the bus to the marked %s stop. Current distance: %dm." % [point_title, roundi(distance)])
		return
	if stage == 0:
		progression.call("set_player_style", "bus_route_stage", 1)
		hud.show_dialogue(point_title, "Passenger stop serviced. Doors open, passengers have boarded. Next: return to Marina Central.")
		return
	var player := get_tree().get_first_node_in_group("city_player")
	if is_instance_valid(player):
		player.set("cash_balance", int(player.get("cash_balance")) + 420)
		if player.has_method("save_now"):
			player.call("save_now")
	var completed := int(style.get("bus_shifts_completed", 0)) + 1
	progression.call("set_player_style", "active_bus_career", false)
	progression.call("set_player_style", "bus_route_stage", 0)
	progression.call("set_player_style", "bus_shifts_completed", completed)
	progression.call("add_reputation", 7)
	progression.call("remember_npc", "route_01_bus_supervisor", 2)
	if completed == 5:
		progression.call("set_world_flag", "bus_driver_regular", true)
	elif completed == 10:
		progression.call("set_world_flag", "bus_driver_veteran", true)
	hud.show_dialogue("Route 01 Shift Complete", "Both passenger stops serviced. Your driver pay is ₹420. Total completed shifts: %d. Reputation +7." % completed)
