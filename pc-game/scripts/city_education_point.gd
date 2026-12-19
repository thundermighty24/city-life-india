extends Node3D
class_name CityEducationPoint

@export_enum("campus", "assignment", "study") var point_role: String = "campus"
@export var assignment_id: String = "library_research"
@export var point_title: String = "City Education Campus"
@export_multiline var assignment_brief: String = "Complete the student support task and return to campus."

var study_cooldown: float = 0.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_visuals()

func _process(delta: float) -> void:
	if study_cooldown > 0.0:
		study_cooldown = maxf(0.0, study_cooldown - delta)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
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
	if point_role == "campus":
		_box(Vector3(13,3.6,8), Vector3(0,1.8,0), Color(0.78,0.72,0.58))
		_box(Vector3(13.4,0.28,8.4), Vector3(0,3.75,0), Color(0.16,0.29,0.32))
		_box(Vector3(3.8,2.5,0.18), Vector3(0,1.45,-4.08), Color(0.2,0.39,0.48))
		for window_x in [-4.0,4.0]:
			_box(Vector3(1.4,1.2,0.12), Vector3(window_x,2.0,-4.1), Color(0.24,0.48,0.55))
		var sign := Label3D.new()
		sign.text = "CITY SCHOOL & COLLEGE"
		sign.position = Vector3(0,4.55,-4.2)
		sign.font_size = 24
		sign.outline_size = 6
		sign.modulate = Color(1,0.95,0.78)
		add_child(sign)
		_box(Vector3(5,0.2,2.4), Vector3(0,0.12,5.0), Color(0.38,0.29,0.18))
		_box(Vector3(5,0.15,2.4), Vector3(0,1.05,5.0), Color(0.22,0.38,0.32))
	elif point_role == "assignment":
		_box(Vector3(1.7,0.18,1.7), Vector3(0,0.09,0), Color(0.16,0.4,0.62))
		var sign := Label3D.new()
		sign.text = point_title.to_upper()
		sign.position = Vector3(0,1.6,0)
		sign.font_size = 16
		sign.outline_size = 5
		sign.modulate = Color(1,0.95,0.78)
		add_child(sign)
	else:
		_box(Vector3(2.8,0.7,1.4), Vector3(0,0.4,0), Color(0.42,0.28,0.17))
		_box(Vector3(1.0,0.1,0.6), Vector3(0,0.8,0), Color(0.72,0.66,0.48))
		var sign := Label3D.new()
		sign.text = "STUDENT STUDY CORNER"
		sign.position = Vector3(0,1.55,0)
		sign.font_size = 16
		sign.outline_size = 5
		sign.modulate = Color(1,0.95,0.78)
		add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(hud) or not is_instance_valid(progression) or not is_instance_valid(player):
		return
	var style: Dictionary = progression.get("player_style")
	match point_role:
		"campus": _campus_interaction(hud, progression, player, style)
		"assignment": _assignment_interaction(hud, progression, style)
		"study": _study_interaction(hud, progression, player)

func _campus_interaction(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	if bool(style.get("active_education_assignment", false)):
		var active_id := str(style.get("active_education_assignment_id", ""))
		if bool(style.get("education_checked_" + active_id, false)):
			_complete_assignment(hud, progression, player, style)
		else:
			hud.show_dialogue("Student Services", "Your current assignment is still active. Visit %s and complete the task before returning." % _assignment_name(active_id))
		return
	var completed := int(style.get("education_assignments_completed", 0))
	var assignments: Array[String] = ["market_supplies", "library_research", "community_tutoring"]
	var next_id := assignments[completed % assignments.size()]
	progression.call("set_player_style", "active_education_assignment", true)
	progression.call("set_player_style", "active_education_assignment_id", next_id)
	hud.show_dialogue("City School & College", "STUDENT COMMUNITY ASSIGNMENT\n%s\n%s\nVisit the marked location, complete the student support activity and return to campus. Reward: ₹200." % [_assignment_name(next_id), _assignment_brief(next_id)])

func _assignment_interaction(hud: Node, progression: Node, style: Dictionary) -> void:
	if not bool(style.get("active_education_assignment", false)):
		hud.show_message("No active education assignment. Visit City School & College to receive one.")
		return
	if str(style.get("active_education_assignment_id", "")) != assignment_id:
		hud.show_message("This is not the location for your current student assignment.")
		return
	if bool(style.get("education_checked_" + assignment_id, false)):
		hud.show_message("This task is already complete. Return to campus.")
		return
	progression.call("set_player_style", "education_checked_" + assignment_id, true)
	hud.show_dialogue(point_title, assignment_brief + "\nThe student support task is complete. Return to City School & College to submit your assignment.")

func _complete_assignment(hud: Node, progression: Node, player: Node, style: Dictionary) -> void:
	player.set("cash_balance", int(player.get("cash_balance")) + 200)
	if player.has_method("save_now"):
		player.call("save_now")
	var completed := int(style.get("education_assignments_completed", 0)) + 1
	progression.call("set_player_style", "active_education_assignment", false)
	progression.call("set_player_style", "active_education_assignment_id", "")
	progression.call("set_player_style", "education_assignments_completed", completed)
	progression.call("add_reputation", 5)
	progression.call("remember_npc", "city_education_coordinator", 2)
	if completed == 5:
		progression.call("set_world_flag", "trusted_student_mentor", true)
	elif completed == 10:
		progression.call("set_world_flag", "senior_student_mentor", true)
	hud.show_dialogue("City School & College", "Assignment submitted successfully. You earned ₹200 and +5 reputation. Completed assignments: %d. Keep learning and helping your community!" % completed)

func _study_interaction(hud: Node, progression: Node, player: Node) -> void:
	if study_cooldown > 0.0:
		hud.show_message("Take a short break. The study corner will be ready again soon.")
		return
	var stamina := float(player.get("sprint_stamina"))
	player.set("sprint_stamina", minf(100.0, stamina + 10.0))
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", float(player.get("sprint_stamina")))
	progression.call("add_reputation", 1)
	study_cooldown = 180.0
	hud.show_dialogue("Student Study Corner", "You spent some focused time studying. Stamina restored and +1 reputation earned. Come back after a while for another study session.")

func _assignment_name(id: String) -> String:
	match id:
		"market_supplies": return "MARINA MARKET · SCHOOL SUPPLY DRIVE"
		"library_research": return "EAST HARBOUR LIBRARY · RESEARCH TASK"
		"community_tutoring": return "OLD TOWN · COMMUNITY TUTORING"
	return "STUDENT COMMUNITY ASSIGNMENT"

func _assignment_brief(id: String) -> String:
	match id:
		"market_supplies": return "Help organise donated notebooks and stationery for local school students. Sort the supplies and confirm the collection is ready."
		"library_research": return "Help the library team organise reference books for a student research session. Complete the reading-room support task."
		"community_tutoring": return "Meet the community learning volunteer and help prepare a small group study session for younger students."
	return "Complete the student support task."
