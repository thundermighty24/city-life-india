extends Node3D
class_name PoliceServicePoint

@export_enum("station", "incident") var point_role: String = "station"
@export var incident_id: String = "market_assistance"
@export var point_title: String = "Marina Police Station"
@export_multiline var incident_brief: String = "A resident needs help. Check the location, speak with the people nearby and make sure everyone is safe."

func _ready() -> void:
	add_to_group("story_interactable")
	_build_scene_marker()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.84
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	mesh_node.material_override = _material(color)
	parent.add_child(mesh_node)

func _build_scene_marker() -> void:
	if point_role == "station":
		_box(self, Vector3(11.0, 4.0, 8.0), Vector3(0.0, 2.0, 0.0), Color(0.78, 0.79, 0.75))
		_box(self, Vector3(11.4, 0.25, 8.4), Vector3(0.0, 4.05, 0.0), Color(0.08, 0.18, 0.29))
		_box(self, Vector3(7.0, 0.9, 0.18), Vector3(0.0, 2.45, -4.08), Color(0.08, 0.2, 0.32))
		_box(self, Vector3(1.6, 1.8, 0.2), Vector3(0.0, 0.95, -4.18), Color(0.16, 0.27, 0.36))
		_box(self, Vector3(3.2, 0.18, 0.2), Vector3(0.0, 3.25, -4.2), Color(0.82, 0.7, 0.24))
		var sign := Label3D.new()
		sign.text = "MARINA POLICE STATION"
		sign.position = Vector3(0.0, 3.0, -4.3)
		sign.font_size = 22
		sign.outline_size = 6
		sign.modulate = Color(1.0, 0.94, 0.76)
		add_child(sign)
		# A uniformed desk officer makes the public counter recognisable.
		_box(self, Vector3(1.5, 0.9, 0.7), Vector3(0.0, 0.48, 1.5), Color(0.18, 0.24, 0.3))
		_box(self, Vector3(0.55, 1.25, 0.42), Vector3(0.0, 1.55, 2.15), Color(0.08, 0.17, 0.29))
		var head := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.22
		sphere.height = 0.44
		head.mesh = sphere
		head.position = Vector3(0.0, 2.32, 2.15)
		head.material_override = _material(Color(0.56, 0.36, 0.25))
		add_child(head)
	else:
		var pad := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.68
		cylinder.bottom_radius = 0.82
		cylinder.height = 0.16
		pad.mesh = cylinder
		pad.position.y = 0.08
		pad.material_override = _material(Color(0.12, 0.38, 0.48))
		add_child(pad)
		var beacon := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.34
		sphere.height = 0.68
		beacon.mesh = sphere
		beacon.position.y = 1.0
		beacon.material_override = _material(Color(0.82, 0.18, 0.12))
		add_child(beacon)
		var sign := Label3D.new()
		sign.text = point_title.to_upper()
		sign.position = Vector3(0.0, 1.85, 0.0)
		sign.font_size = 18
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
	if point_role == "station":
		_station_interaction(hud, progression, style)
	else:
		_incident_interaction(hud, progression, player, style)

func _station_interaction(hud: Node, progression: Node, style: Dictionary) -> void:
	if bool(style.get("active_police_call", false)):
		var active_id := str(style.get("active_police_incident", ""))
		if bool(style.get("police_scene_checked_" + active_id, false)):
			close_police_call(hud, progression, get_tree().get_first_node_in_group("city_player"), style)
		else:
			hud.show_dialogue("Marina Police Dispatch", "You already have an active community call. Respond to %s before returning here." % _incident_name(active_id))
		return
	var completed := int(style.get("police_calls_completed", 0))
	var calls: Array[String] = ["market_assistance", "clinic_welfare", "beach_safety"]
	var next_id := calls[completed % calls.size()]
	progression.call("set_player_style", "active_police_call", true)
	progression.call("set_player_style", "active_police_incident", next_id)
	hud.show_dialogue("Marina Police Dispatch", "COMMUNITY RESPONSE DUTY\n%s\n%s\nRespond to the matching marked location, check the scene and assist the residents. Return here after the call is closed. Community service reward: ₹240." % [_incident_name(next_id), _incident_brief(next_id)])

func _incident_interaction(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	if not bool(style.get("active_police_call", false)):
		hud.show_message("No active police call. Visit Marina Police Station to receive a community response assignment.")
		return
	var active_id := str(style.get("active_police_incident", ""))
	if active_id != incident_id:
		hud.show_message("This is not the location for your current dispatch. Check the call details.")
		return
	if bool(style.get("police_scene_checked_" + incident_id, false)):
		hud.show_message("This location has already been checked. Return to Marina Police Station to close the call.")
		return
	progression.call("set_player_style", "police_scene_checked_" + incident_id, true)
	hud.show_dialogue(point_title, incident_brief + "\nYou have checked the scene and helped the residents. Return to Marina Police Station to file the report and close the call.")

func close_police_call(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	var incident_id := str(style.get("active_police_incident", ""))
	if incident_id.is_empty() or not bool(style.get("police_scene_checked_" + incident_id, false)):
		hud.show_message("Complete the assigned community response before closing the report.")
		return
	player.set("cash_balance", int(player.get("cash_balance")) + 240)
	if player.has_method("save_now"):
		player.call("save_now")
	var completed := int(style.get("police_calls_completed", 0)) + 1
	progression.call("set_player_style", "active_police_call", false)
	progression.call("set_player_style", "active_police_incident", "")
	progression.call("set_player_style", "police_calls_completed", completed)
	progression.call("add_reputation", 6)
	progression.call("remember_npc", "marina_police_supervisor", 2)
	if completed == 5:
		progression.call("set_world_flag", "trusted_community_responder", true)
	elif completed == 10:
		progression.call("set_world_flag", "senior_community_responder", true)
	hud.show_dialogue("Marina Police Station", "Report filed. Community response complete. You earned ₹240 and +6 reputation. Completed calls: %d." % completed)

func _incident_name(id: String) -> String:
	match id:
		"market_assistance": return "MARINA MARKET · COMMUNITY ASSISTANCE"
		"clinic_welfare": return "EAST HARBOUR CLINIC · WELFARE CHECK"
		"beach_safety": return "MARINA BEACH · PUBLIC SAFETY CHECK"
	return "COMMUNITY RESPONSE"

func _incident_brief(id: String) -> String:
	match id:
		"market_assistance": return "A market trader has reported a lost child. Speak with the nearby family and help reunite them safely with their guardian."
		"clinic_welfare": return "The clinic has requested a welfare check for an elderly resident who needs help getting home. Confirm they are safe and direct them to the clinic team."
		"beach_safety": return "Beach visitors have reported litter and a blocked public walkway. Check the area and help keep the public space safe and accessible."
	return "Check the location and assist the community."
