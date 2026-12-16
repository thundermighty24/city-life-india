extends Node3D
class_name CityWasteManagementPoint

@export_enum("depot", "collection") var role := "depot"
@export var collection_id := 1
@export var location_name := "Marina Market Recycling Point"

const ROUTE_REWARD := 260
const ROUTE_REPUTATION := 5
const REQUIRED_STOPS := 3

func _ready() -> void:
	add_to_group("story_interactable")
	if role == "depot":
		_build_depot()
	else:
		_build_collection_point()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.92
	return material

func _build_depot() -> void:
	var counter := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(3.8, 1.1, 1.4)
	counter.mesh = mesh
	counter.position.y = 0.55
	counter.material_override = _material(Color(0.23, 0.34, 0.28))
	add_child(counter)
	var roof := MeshInstance3D.new()
	var roof_mesh := BoxMesh.new()
	roof_mesh.size = Vector3(4.5, 0.16, 2.0)
	roof.mesh = roof_mesh
	roof.position.y = 2.3
	roof.material_override = _material(Color(0.18, 0.28, 0.22))
	add_child(roof)
	var sign := Label3D.new()
	sign.text = "CITY CLEAN TEAM\nWASTE & RECYCLING DEPOT"
	sign.position = Vector3(0.0, 2.9, -0.8)
	sign.font_size = 21
	sign.outline_size = 7
	sign.modulate = Color(0.83, 0.96, 0.78)
	add_child(sign)

func _build_collection_point() -> void:
	var bin_colors: Array[Color] = [Color(0.12,0.42,0.25), Color(0.16,0.34,0.58), Color(0.72,0.58,0.18)]
	var labels: Array[String] = ["ORGANIC", "RECYCLABLE", "GENERAL"]
	for i in range(3):
		var bin := MeshInstance3D.new()
		var bin_mesh := CylinderMesh.new()
		bin_mesh.top_radius = 0.42
		bin_mesh.bottom_radius = 0.36
		bin_mesh.height = 1.05
		bin.mesh = bin_mesh
		bin.position = Vector3((float(i)-1.0)*0.95, 0.53, 0.0)
		bin.material_override = _material(bin_colors[i])
		add_child(bin)
		var lid := MeshInstance3D.new()
		var lid_mesh := CylinderMesh.new()
		lid_mesh.top_radius = 0.45
		lid_mesh.bottom_radius = 0.45
		lid_mesh.height = 0.09
		lid.mesh = lid_mesh
		lid.position = Vector3((float(i)-1.0)*0.95, 1.1, 0.0)
		lid.material_override = _material(Color(0.12,0.15,0.14))
		add_child(lid)
	var sign := Label3D.new()
	sign.text = "SORT YOUR WASTE\n%s" % location_name.to_upper()
	sign.position = Vector3(0.0, 2.0, -0.65)
	sign.font_size = 18
	sign.outline_size = 6
	sign.modulate = Color(0.88, 0.96, 0.82)
	add_child(sign)

func interact() -> void:
	if role == "depot":
		_interact_depot()
	else:
		_interact_collection()

func _interact_depot() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(hud):
		return
	var style: Dictionary = progression.get("player_style")
	var active := bool(style.get("active_waste_route", false))
	var stage := int(style.get("waste_route_stage", 0))
	if active and stage < REQUIRED_STOPS:
		hud.call("show_dialogue", "CITY CLEAN TEAM", "Your route is in progress. Complete collection points %d of %d before returning here." % [stage + 1, REQUIRED_STOPS])
		return
	if active and stage >= REQUIRED_STOPS:
		var player := get_tree().get_first_node_in_group("city_player")
		if not is_instance_valid(player):
			return
		player.set("cash_balance", int(player.get("cash_balance")) + ROUTE_REWARD)
		if player.has_method("save_now"):
			player.call("save_now")
		progression.call("set_player_style", "active_waste_route", false)
		progression.call("set_player_style", "waste_route_stage", 0)
		var completed := int(style.get("waste_routes_completed", 0)) + 1
		progression.call("set_player_style", "waste_routes_completed", completed)
		progression.call("add_reputation", ROUTE_REPUTATION)
		progression.call("remember_npc", "city_clean_team_supervisor", 2)
		hud.call("show_dialogue", "CITY CLEAN TEAM", "Route complete! You helped keep three neighbourhoods clean. Payment: ₹%d. Completed routes: %d." % [ROUTE_REWARD, completed])
		return
	progression.call("set_player_style", "active_waste_route", true)
	progression.call("set_player_style", "waste_route_stage", 0)
	hud.call("show_dialogue", "CITY CLEAN TEAM", "Your recycling route is assigned. Visit the three marked collection points in order, then return here for ₹%d." % ROUTE_REWARD)

func _interact_collection() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(progression) or not is_instance_valid(hud):
		return
	var style: Dictionary = progression.get("player_style")
	if not bool(style.get("active_waste_route", false)):
		hud.call("show_message", "Visit the City Clean Team depot to accept a recycling route.")
		return
	var stage := int(style.get("waste_route_stage", 0))
	if collection_id != stage + 1:
		if collection_id <= stage:
			hud.call("show_message", "This collection point has already been serviced on your current route.")
		else:
			hud.call("show_message", "Follow your route in order. Complete collection point %d first." % (stage + 1))
		return
	progression.call("set_player_style", "waste_route_stage", stage + 1)
	progression.call("add_reputation", 1)
	hud.call("show_dialogue", "RECYCLING COLLECTION", "%s serviced. Organic waste, recyclables and general waste have been sorted. Route progress: %d/%d." % [location_name, stage + 1, REQUIRED_STOPS])
