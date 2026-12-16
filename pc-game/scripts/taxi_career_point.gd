extends Node3D
class_name TaxiCareerPoint

@export_enum("dispatcher", "pickup", "dropoff") var point_role := "dispatcher"
@export var point_label := "Marina Taxi Stand"

const FARES := [
	{"id":"marina_to_harbour","name":"East Harbour Passenger","pickup":"Marina Taxi Stand","dropoff":"East Harbour Clinic Junction","pickup_pos":Vector3(58.0,0.0,20.0),"dropoff_pos":Vector3(88.0,0.0,68.0),"reward":260},
	{"id":"harbour_to_oldtown","name":"Old Town Passenger","pickup":"East Harbour Clinic Junction","dropoff":"Old Town Provisions","pickup_pos":Vector3(88.0,0.0,68.0),"dropoff_pos":Vector3(88.0,0.0,105.0),"reward":220},
	{"id":"market_to_ferry","name":"Ferry Pier Passenger","pickup":"Marina Market Road","dropoff":"Marina Beach Ferry Pier","pickup_pos":Vector3(38.0,0.0,16.0),"dropoff_pos":Vector3(-82.0,0.0,-80.0),"reward":340}
]

func _ready() -> void:
	add_to_group("story_interactable")
	_build_marker()

func _build_marker() -> void:
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.92,0.68,0.16) if point_role == "dispatcher" else (Color(0.12,0.55,0.36) if point_role == "pickup" else Color(0.16,0.42,0.78))
	material.roughness = 0.8
	var post := MeshInstance3D.new()
	var post_mesh := CylinderMesh.new()
	post_mesh.top_radius = 0.09
	post_mesh.bottom_radius = 0.12
	post_mesh.height = 1.5
	post.mesh = post_mesh
	post.position.y = 0.75
	post.material_override = material
	add_child(post)
	var cap := MeshInstance3D.new()
	var cap_mesh := SphereMesh.new()
	cap_mesh.radius = 0.38
	cap_mesh.height = 0.65
	cap.mesh = cap_mesh
	cap.position.y = 1.65
	cap.material_override = material
	add_child(cap)
	var label := Label3D.new()
	label.text = ("CITY TAXI JOBS" if point_role == "dispatcher" else ("PASSENGER PICKUP" if point_role == "pickup" else "PASSENGER DROP-OFF")) + "\\n" + point_label.to_upper()
	label.position.y = 2.35
	label.font_size = 19
	label.outline_size = 6
	label.modulate = Color(1.0,0.93,0.72)
	add_child(label)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var vehicle := get_tree().get_first_node_in_group("city_vehicle")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(progression) or not is_instance_valid(vehicle):
		return
	var style: Dictionary = progression.get("player_style")
	var active_id := str(style.get("active_taxi_fare", ""))
	if point_role == "dispatcher":
		if not active_id.is_empty():
			hud.show_dialogue("City Taxi Dispatch", "You already have an active passenger fare. Complete it before accepting another.")
			return
		var completed := int(style.get("taxi_fares_completed", 0))
		var fare: Dictionary = FARES[posmod(completed, FARES.size())]
		progression.call("set_player_style", "active_taxi_fare", str(fare["id"]))
		progression.call("set_player_style", "taxi_passenger_picked_up", false)
		hud.call("set_objective", "TAXI JOB: Drive to " + str(fare["pickup"]) + " and collect the passenger.")
		hud.show_dialogue("City Taxi Dispatch", "New fare: %s. Pick up at %s, then drive to %s. Payment on safe arrival: ₹%d. Enter your sedan and drive to the pickup marker." % [str(fare["name"]),str(fare["pickup"]),str(fare["dropoff"]),int(fare["reward"])])
		return
	var fare_data := _fare_for(active_id)
	if fare_data.is_empty():
		hud.show_dialogue(point_label, "No passenger is assigned here right now. Visit City Taxi Dispatch to accept a fare.")
		return
	if vehicle.get("driver") == null:
		hud.show_dialogue(point_label, "You must be driving your sedan to complete this taxi stop. Enter your vehicle and return here.")
		return
	if vehicle.global_position.distance_to(global_position) > 14.0:
		hud.show_message("Bring your taxi close to the marked passenger stop before interacting.")
		return
	if point_role == "pickup":
		if str(fare_data["pickup"]) != point_label or bool(style.get("taxi_passenger_picked_up", false)):
			hud.show_dialogue(point_label, "This is not your active passenger pickup.")
			return
		progression.call("set_player_style", "taxi_passenger_picked_up", true)
		hud.call("set_objective", "TAXI JOB: Drive your passenger to " + str(fare_data["dropoff"]) + ".")
		hud.show_dialogue("Passenger", "Thank you! Please take me to %s. The agreed fare is ₹%d." % [str(fare_data["dropoff"]),int(fare_data["reward"])])
		return
	if str(fare_data["dropoff"]) != point_label or not bool(style.get("taxi_passenger_picked_up", false)):
		hud.show_dialogue(point_label, "Your passenger has not been picked up for this destination.")
		return
	var reward := int(fare_data["reward"])
	var balance := int(player.get("cash_balance")) + reward
	player.set("cash_balance", balance)
	if player.has_method("save_now"):
		player.call("save_now")
	var total := int(style.get("taxi_fares_completed", 0)) + 1
	progression.call("set_player_style", "active_taxi_fare", "")
	progression.call("set_player_style", "taxi_passenger_picked_up", false)
	progression.call("set_player_style", "taxi_fares_completed", total)
	progression.call("add_reputation", 5)
	progression.call("remember_npc", "city_taxi_dispatcher", 2)
	var milestone := ""
	if total == 5 or total == 10:
		progression.call("set_world_flag", "taxi_career_milestone_%d" % total, true)
		milestone = " Taxi career milestone reached: %d fares completed!" % total
	hud.call("set_objective", "Taxi fare completed. Return to City Taxi Dispatch for another passenger.")
	hud.show_dialogue("Passenger Drop-off", "Safe arrival! You earned ₹%d. Wallet: ₹%d. Completed fares: %d.%s" % [reward,balance,total,milestone])

func _fare_for(id: String) -> Dictionary:
	for fare in FARES:
		if str(fare["id"]) == id:
			return fare
	return {}
