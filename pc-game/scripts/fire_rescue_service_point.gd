extends Node3D
class_name FireRescueServicePoint

@export_enum("station", "incident") var point_role: String = "station"
@export var incident_id: String = "market_smoke"
@export var point_title: String = "Marina Fire & Rescue Station"
@export_multiline var incident_brief: String = "A resident has requested assistance. Secure the area, help the people nearby and report back to the fire station."

func _ready() -> void:
	add_to_group("story_interactable")
	_build_marker()

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh_node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_node.mesh = mesh
	mesh_node.position = at
	mesh_node.material_override = _mat(color)
	parent.add_child(mesh_node)

func _build_marker() -> void:
	if point_role == "station":
		# Firehouse facade, wide vehicle bay, red lintel and station signage.
		_box(self, Vector3(14.0, 4.6, 10.0), Vector3(0.0, 2.3, 0.0), Color(0.76, 0.73, 0.66))
		_box(self, Vector3(14.4, 0.28, 10.4), Vector3(0.0, 4.68, 0.0), Color(0.12, 0.16, 0.2))
		_box(self, Vector3(5.4, 2.7, 0.22), Vector3(-3.3, 1.35, -5.12), Color(0.16, 0.2, 0.24))
		_box(self, Vector3(4.4, 2.2, 0.24), Vector3(-3.3, 1.1, -5.28), Color(0.65, 0.12, 0.09))
		_box(self, Vector3(5.4, 0.28, 0.3), Vector3(-3.3, 2.65, -5.25), Color(0.9, 0.82, 0.66))
		_box(self, Vector3(5.4, 0.28, 0.3), Vector3(-3.3, 0.15, -5.25), Color(0.9, 0.82, 0.66))
		_box(self, Vector3(3.2, 0.85, 0.18), Vector3(3.0, 2.5, -5.12), Color(0.72, 0.12, 0.08))
		var sign := Label3D.new()
		sign.text = "MARINA FIRE & RESCUE"
		sign.position = Vector3(0.0, 3.55, -5.25)
		sign.font_size = 22
		sign.outline_size = 6
		sign.modulate = Color(1.0, 0.94, 0.78)
		add_child(sign)
		# Simple fire engine parked in the station bay.
		var engine := Node3D.new()
		engine.name = "FireEngineDisplay"
		engine.position = Vector3(2.2, 0.0, 1.9)
		add_child(engine)
		_box(engine, Vector3(2.0, 1.25, 3.6), Vector3(0.0, 0.85, 0.0), Color(0.72, 0.1, 0.07))
		_box(engine, Vector3(1.8, 0.8, 1.2), Vector3(0.0, 1.75, -0.85), Color(0.16, 0.24, 0.29))
		_box(engine, Vector3(2.1, 0.16, 1.0), Vector3(0.0, 1.48, 0.85), Color(0.9, 0.82, 0.18))
		for wheel_x in [-1.05, 1.05]:
			for wheel_z in [-1.05, 1.05]:
				var wheel := MeshInstance3D.new()
				var cylinder := CylinderMesh.new()
				cylinder.top_radius = 0.38
				cylinder.bottom_radius = 0.38
				cylinder.height = 0.22
				wheel.mesh = cylinder
				wheel.rotation.z = PI * 0.5
				wheel.position = Vector3(wheel_x, 0.42, wheel_z)
				wheel.material_override = _mat(Color(0.035, 0.04, 0.045))
				engine.add_child(wheel)
	else:
		var marker := MeshInstance3D.new()
		var cylinder := CylinderMesh.new()
		cylinder.top_radius = 0.72
		cylinder.bottom_radius = 0.9
		cylinder.height = 0.18
		marker.mesh = cylinder
		marker.position.y = 0.09
		marker.material_override = _mat(Color(0.78, 0.15, 0.08))
		add_child(marker)
		var beacon := MeshInstance3D.new()
		var sphere := SphereMesh.new()
		sphere.radius = 0.32
		sphere.height = 0.64
		beacon.mesh = sphere
		beacon.position.y = 1.0
		beacon.material_override = _mat(Color(1.0, 0.52, 0.08))
		add_child(beacon)
		var sign := Label3D.new()
		sign.text = point_title.to_upper()
		sign.position = Vector3(0.0, 1.8, 0.0)
		sign.font_size = 17
		sign.outline_size = 5
		sign.modulate = Color(1.0, 0.92, 0.7)
		add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(progression) or not is_instance_valid(player):
		return
	var style: Dictionary = progression.get("player_style")
	if point_role == "station":
		_station_interaction(hud, progression, player, style)
	else:
		_incident_interaction(hud, progression, style)

func _station_interaction(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	if bool(style.get("active_fire_rescue_call", false)):
		var active_id := str(style.get("active_fire_rescue_incident", ""))
		if bool(style.get("fire_rescue_checked_" + active_id, false)):
			_close_call(hud, progression, player, style, active_id)
		else:
			hud.show_dialogue("Fire & Rescue Control", "Your active emergency call is still open. Respond to %s and complete the safety check before returning." % _incident_name(active_id))
		return
	var completed := int(style.get("fire_rescue_calls_completed", 0))
	var calls: Array[String] = ["market_smoke", "clinic_assistance", "beach_rescue"]
	var next_id := calls[completed % calls.size()]
	progression.call("set_player_style", "active_fire_rescue_call", true)
	progression.call("set_player_style", "active_fire_rescue_incident", next_id)
	hud.show_dialogue("Fire & Rescue Control", "EMERGENCY RESPONSE ASSIGNMENT\n%s\n%s\nProceed to the marked location, assist safely and return here to file your report. Completion reward: ₹320." % [_incident_name(next_id), _incident_brief(next_id)])

func _incident_interaction(hud: Node, progression: Node, style: Dictionary) -> void:
	if not bool(style.get("active_fire_rescue_call", false)):
		hud.show_message("No active emergency assignment. Visit Marina Fire & Rescue Station for a call.")
		return
	var active_id := str(style.get("active_fire_rescue_incident", ""))
	if active_id != incident_id:
		hud.show_message("This is not the location for your current emergency assignment. Check the dispatch details.")
		return
	if bool(style.get("fire_rescue_checked_" + incident_id, false)):
		hud.show_message("Safety check already completed. Return to the fire station to close the call.")
		return
	progression.call("set_player_style", "fire_rescue_checked_" + incident_id, true)
	hud.show_dialogue(point_title, incident_brief + "\nThe immediate situation is now safe and the people have been assisted. Return to Marina Fire & Rescue Station to file the report.")

func _close_call(hud: Node, progression: Node, player: Node, style: Dictionary, id: String) -> void:
	player.set("cash_balance", int(player.get("cash_balance")) + 320)
	if player.has_method("save_now"):
		player.call("save_now")
	var completed := int(style.get("fire_rescue_calls_completed", 0)) + 1
	progression.call("set_player_style", "active_fire_rescue_call", false)
	progression.call("set_player_style", "active_fire_rescue_incident", "")
	progression.call("set_player_style", "fire_rescue_calls_completed", completed)
	progression.call("add_reputation", 8)
	progression.call("remember_npc", "marina_fire_rescue_chief", 2)
	if completed == 5:
		progression.call("set_world_flag", "trusted_fire_rescue_volunteer", true)
	elif completed == 10:
		progression.call("set_world_flag", "senior_fire_rescue_volunteer", true)
	hud.show_dialogue("Marina Fire & Rescue Station", "Emergency call closed. You earned ₹320 and +8 reputation. Calls completed: %d. Thank you for helping keep the city safe." % completed)

func _incident_name(id: String) -> String:
	match id:
		"market_smoke": return "MARINA MARKET · SMOKE ALERT"
		"clinic_assistance": return "EAST HARBOUR CLINIC · RESCUE ASSISTANCE"
		"beach_rescue": return "MARINA BEACH · WATERFRONT RESCUE"
	return "EMERGENCY RESPONSE"

func _incident_brief(id: String) -> String:
	match id:
		"market_smoke": return "A food stall has reported smoke from its cooking area. Help the vendor move visitors to a safe distance and alert the nearby shopkeepers."
		"clinic_assistance": return "The clinic team needs help moving a mobility-impaired resident safely to the clinic entrance. Coordinate with the staff and clear the walkway."
		"beach_rescue": return "A beach visitor needs assistance near the waterfront. Reach the marked public-safety point and help guide them back to the designated safe area."
	return "Assist the residents and make sure the public area is safe."
