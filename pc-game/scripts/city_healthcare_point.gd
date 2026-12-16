extends Node3D
class_name CityHealthcarePoint

@export_enum("hospital", "incident") var point_role: String = "hospital"
@export var incident_id: String = "patient_support"
@export var point_title: String = "East Harbour General Hospital"
@export_multiline var incident_brief: String = "Assist the patient and coordinate with the healthcare team."

func _ready() -> void:
	add_to_group("story_interactable")
	_build_visuals()

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color)
	add_child(node)

func _build_visuals() -> void:
	if point_role == "hospital":
		_box(Vector3(7.0, 1.1, 2.4), Vector3(0,0.55,-1.8), Color(0.78,0.81,0.78))
		_box(Vector3(3.8,0.12,1.0), Vector3(0,1.15,-1.8), Color(0.15,0.46,0.39))
		_box(Vector3(0.22,1.0,0.22), Vector3(0,2.0,-1.8), Color(0.86,0.16,0.13))
		_box(Vector3(0.8,0.22,0.22), Vector3(0,2.0,-1.8), Color(0.86,0.16,0.13))
		var sign := Label3D.new()
		sign.text = "GENERAL HOSPITAL · CARE & EMERGENCY"
		sign.position = Vector3(0,2.8,-1.8)
		sign.font_size = 19
		sign.outline_size = 5
		sign.modulate = Color(1,0.96,0.82)
		add_child(sign)
	else:
		_box(Vector3(1.8,0.18,1.8), Vector3(0,0.09,0), Color(0.12,0.48,0.38))
		_box(Vector3(0.22,1.2,0.22), Vector3(0,0.75,0), Color(0.9,0.9,0.82))
		var sign := Label3D.new()
		sign.text = point_title.to_upper()
		sign.position = Vector3(0,1.7,0)
		sign.font_size = 17
		sign.outline_size = 5
		sign.modulate = Color(1,0.96,0.82)
		add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(progression) or not is_instance_valid(player):
		return
	var style: Dictionary = progression.get("player_style")
	if point_role == "hospital":
		_hospital_interaction(hud, progression, player, style)
	else:
		_incident_interaction(hud, progression, style)

func _hospital_interaction(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	if bool(style.get("active_healthcare_call", false)):
		var active_id := str(style.get("active_healthcare_incident", ""))
		if bool(style.get("healthcare_checked_" + active_id, false)):
			_complete_call(hud, progression, player, style)
		else:
			hud.show_dialogue("Hospital Coordination", "Your patient-assistance assignment is still active. Visit %s and complete the support check before returning." % _incident_name(active_id))
		return
	var completed := int(style.get("healthcare_calls_completed", 0))
	var calls: Array[String] = ["market_first_aid", "harbour_patient", "beach_wellbeing"]
	var next_id := calls[completed % calls.size()]
	progression.call("set_player_style", "active_healthcare_call", true)
	progression.call("set_player_style", "active_healthcare_incident", next_id)
	hud.show_dialogue("East Harbour General Hospital", "COMMUNITY HEALTH ASSIGNMENT\n%s\n%s\nVisit the marked location, assist the patient with the healthcare team and return here to complete your report. Reward: ₹280." % [_incident_name(next_id), _incident_brief(next_id)])

func _incident_interaction(hud: Node, progression: Node, style: Dictionary) -> void:
	if not bool(style.get("active_healthcare_call", false)):
		hud.show_message("No active patient-assistance assignment. Visit East Harbour General Hospital.")
		return
	if str(style.get("active_healthcare_incident", "")) != incident_id:
		hud.show_message("This is not the location for your current hospital assignment.")
		return
	if bool(style.get("healthcare_checked_" + incident_id, false)):
		hud.show_message("Patient support has already been recorded. Return to the hospital.")
		return
	progression.call("set_player_style", "healthcare_checked_" + incident_id, true)
	hud.show_dialogue(point_title, incident_brief + "\nThe patient has been supported and the healthcare team has taken over. Return to East Harbour General Hospital to complete the assignment.")

func _complete_call(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	player.set("cash_balance", int(player.get("cash_balance")) + 280)
	if player.has_method("save_now"):
		player.call("save_now")
	var completed := int(style.get("healthcare_calls_completed", 0)) + 1
	progression.call("set_player_style", "active_healthcare_call", false)
	progression.call("set_player_style", "active_healthcare_incident", "")
	progression.call("set_player_style", "healthcare_calls_completed", completed)
	progression.call("add_reputation", 7)
	progression.call("remember_npc", "east_harbour_hospital_coordinator", 2)
	if completed == 5:
		progression.call("set_world_flag", "trusted_community_health_volunteer", true)
	elif completed == 10:
		progression.call("set_world_flag", "senior_community_health_volunteer", true)
	hud.show_dialogue("East Harbour General Hospital", "Patient support assignment completed. You earned ₹280 and +7 reputation. Completed assignments: %d. Thank you for supporting community healthcare." % completed)

func _incident_name(id: String) -> String:
	match id:
		"market_first_aid": return "MARINA MARKET · FIRST-AID SUPPORT"
		"harbour_patient": return "EAST HARBOUR · PATIENT TRANSFER SUPPORT"
		"beach_wellbeing": return "MARINA BEACH · WELLBEING CHECK"
	return "COMMUNITY HEALTH ASSISTANCE"

func _incident_brief(id: String) -> String:
	match id:
		"market_first_aid": return "A market visitor is feeling unwell. Find the marked point, keep the area calm and alert the nearby first-aid volunteer."
		"harbour_patient": return "A patient needs help reaching the clinic transport pickup area. Coordinate with the hospital team and keep the access path clear."
		"beach_wellbeing": return "A beach visitor needs a wellbeing check. Meet the community health volunteer and help them reach the designated support point."
	return "Support the resident and coordinate with the hospital team."
