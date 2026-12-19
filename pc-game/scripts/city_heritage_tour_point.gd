extends Node3D
class_name CityHeritageTourPoint

@export_enum("desk", "landmark") var role := "desk"
@export var landmark_id := 1
@export var landmark_name := "Marina Lighthouse Viewpoint"

const REQUIRED_STOPS := 3
const TOUR_REWARD := 340

func _ready() -> void:
	add_to_group("story_interactable")
	if role == "desk":
		_build_tour_desk()
	else:
		_build_landmark()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.9
	return material

func _build_tour_desk() -> void:
	var desk := MeshInstance3D.new()
	var desk_mesh := BoxMesh.new()
	desk_mesh.size = Vector3(3.4, 1.1, 1.3)
	desk.mesh = desk_mesh
	desk.position.y = 0.55
	desk.material_override = _material(Color(0.34, 0.24, 0.14))
	add_child(desk)
	var canopy := MeshInstance3D.new()
	var canopy_mesh := BoxMesh.new()
	canopy_mesh.size = Vector3(4.0, 0.15, 2.0)
	canopy.mesh = canopy_mesh
	canopy.position.y = 2.2
	canopy.material_override = _material(Color(0.12, 0.39, 0.38))
	add_child(canopy)
	var sign := Label3D.new()
	sign.text = "EXPLORE KERALA\nCITY HERITAGE TOURS"
	sign.position = Vector3(0.0, 2.8, -0.8)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(0.96, 0.91, 0.72)
	add_child(sign)

func _build_landmark() -> void:
	var plinth := MeshInstance3D.new()
	var plinth_mesh := CylinderMesh.new()
	plinth_mesh.top_radius = 0.85
	plinth_mesh.bottom_radius = 1.0
	plinth_mesh.height = 0.45
	plinth.mesh = plinth_mesh
	plinth.position.y = 0.23
	plinth.material_override = _material(Color(0.56, 0.43, 0.27))
	add_child(plinth)
	var marker := MeshInstance3D.new()
	var marker_mesh := SphereMesh.new()
	marker_mesh.radius = 0.28
	marker_mesh.height = 0.56
	marker.mesh = marker_mesh
	marker.position.y = 1.0
	marker.material_override = _material(Color(0.82, 0.67, 0.28))
	add_child(marker)
	var sign := Label3D.new()
	sign.text = "%s\nHERITAGE WALK STOP" % landmark_name.to_upper()
	sign.position = Vector3(0.0, 2.0, -0.8)
	sign.font_size = 18
	sign.outline_size = 6
	sign.modulate = Color(0.97, 0.91, 0.74)
	add_child(sign)

func interact() -> void:
	if role == "desk":
		_interact_desk()
	else:
		_interact_landmark()

func _interact_desk() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(hud):
		return
	var style: Dictionary = progression.get("player_style")
	var active := bool(style.get("active_heritage_tour", false))
	var stage := int(style.get("heritage_tour_stage", 0))
	if active and stage < REQUIRED_STOPS:
		hud.call("show_dialogue", "KERALA CITY TOURS", "Your guests are waiting at the next landmark. Complete stop %d of %d, then return here." % [stage + 1, REQUIRED_STOPS])
		return
	if active:
		var player := get_tree().get_first_node_in_group("city_player")
		if not is_instance_valid(player):
			return
		player.set("cash_balance", int(player.get("cash_balance")) + TOUR_REWARD)
		if player.has_method("save_now"):
			player.call("save_now")
		var completed := int(style.get("heritage_tours_completed", 0)) + 1
		progression.call("set_player_style", "active_heritage_tour", false)
		progression.call("set_player_style", "heritage_tour_stage", 0)
		progression.call("set_player_style", "heritage_tours_completed", completed)
		progression.call("add_reputation", 7)
		progression.call("remember_npc", "kerala_tourism_coordinator", 2)
		hud.call("show_dialogue", "KERALA CITY TOURS", "Tour completed! Your visitors enjoyed the city's coastal and cultural heritage. Earnings: ₹%d. Tours completed: %d." % [TOUR_REWARD, completed])
		return
	progression.call("set_player_style", "active_heritage_tour", true)
	progression.call("set_player_style", "heritage_tour_stage", 0)
	hud.call("show_dialogue", "KERALA CITY TOURS", "A new group is ready. Visit all three heritage stops in order and return here to earn ₹%d." % TOUR_REWARD)

func _interact_landmark() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(hud):
		return
	var style: Dictionary = progression.get("player_style")
	if not bool(style.get("active_heritage_tour", false)):
		hud.call("show_message", "Visit the Kerala City Tours desk to accept a guided tour.")
		return
	var stage := int(style.get("heritage_tour_stage", 0))
	if landmark_id != stage + 1:
		if landmark_id <= stage:
			hud.call("show_message", "Your group has already visited this landmark.")
		else:
			hud.call("show_message", "Continue the heritage walk in order. Stop %d comes next." % (stage + 1))
		return
	progression.call("set_player_style", "heritage_tour_stage", stage + 1)
	progression.call("add_reputation", 1)
	hud.call("show_dialogue", "HERITAGE WALK", "%s: Your visitors learn about the city's local history, coastal life and community traditions. Tour progress: %d/%d." % [landmark_name, stage + 1, REQUIRED_STOPS])
