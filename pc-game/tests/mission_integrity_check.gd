extends SceneTree

const REQUIRED_STORY_NODES: Array[String] = [
	"Maya",
	"TornHarbourLog",
	"Ravi",
	"WarehouseManifest",
	"HarbourRecordsClerk",
	"OldCompanyLedger",
	"PortInspector",
	"PrivateTransferOrder",
	"DrLeela",
	"EastHarbourRouteNote",
	"RafiqTheMechanic",
	"OldTownCourier",
	"OldTownSealedParcel",
	"HarbourSecurityOfficer",
	"RestrictedDockTerminal",
	"PortApprovalClerk",
	"PortApprovalLedger",
	"SeniorSecurityArchivist",
	"SeniorSecurityRegister",
	"RestrictedArchiveCustodian",
	"RestrictedTransferManifest",
	"OldTownFerrySquare",
	"OldTownChayaStall",
	"OldTownSquareTeaVendor",
	"OldTownSquarePedestrian_01",
	"OldTownSquarePedestrian_02",
	"OldTownSquarePedestrian_03",
	"OldTownChayaShopper",
	"OldTownAutoRickshawStand",
	"OldTownParkedAutoRickshaw",
	"OldTownFeederBus",
	"OldTownFeederBusShelter",
	"OldTownFeederBusStopInteraction",
	"OldTownFeederCommuter",
	"OldTownFeederCommuter_02",
	"ResidentialNeighbourAnjali",
	"ResidentialNeighbourAbdul",
	"ResidentialBuilding_01",
	"ResidentialBuilding_02",
	"ResidentialBuilding_03",
	"ResidentialBuilding_04",
	"ResidentialBuilding_05",
	"ResidentialBuilding_06",
	"ResidentialBuilding_07",
	"ResidentialBuilding_08",
	"ResidentialBuilding_09",
	"ResidentialBuilding_10",
	"ResidentialBuilding_01_Entrance",
	"ResidentialBuilding_01_Exit",
	"ResidentialBuilding_02_Entrance",
	"ResidentialBuilding_02_Exit",
	"ResidentialBuilding_03_Entrance",
	"ResidentialBuilding_03_Exit",
	"ResidentialBuilding_04_Entrance",
	"ResidentialBuilding_04_Exit",
	"ResidentialBuilding_05_Entrance",
	"ResidentialBuilding_05_Exit",
	"ResidentialBuilding_06_Entrance",
	"ResidentialBuilding_06_Exit",
	"ResidentialBuilding_07_Entrance",
	"ResidentialBuilding_07_Exit",
	"SecondaryHarbourStorehouse6",
	"SecondaryHarbourStorehouseKeeper",
	"VikramKurup",
	"SH06WarehouseLedger",
	"FathersRadioMessage",
	"HarbourRescueOfficer",
	"FatherRaghavan",
	"SecondaryHarbourStorehouse6Entrance",
	"SecondaryHarbourStorehouse6Exit",
	"OldTownCoastGuardShelter",
	"MarinaTrainingRangeFloor",
	"MarinaTrainingRangeSign",
	"MarinaTrainingTarget_01",
	"MarinaTrainingTarget_02",
	"MarinaTrainingTarget_03"
]

func _initialize() -> void:
	call_deferred("_run_check")

func _run_check() -> void:
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		push_error("MISSION CHECK FAILED: main scene could not be loaded.")
		quit(1)
		return
	var game_scene := packed_scene.instantiate()
	root.add_child(game_scene)
	current_scene = game_scene
	await process_frame
	await process_frame
	var graphics_manager := game_scene.find_child("GraphicsUpgradeManager", true, false)
	var player_visual := game_scene.find_child("Arjun", true, false)
	var story_visual := game_scene.find_child("Maya", true, false)
	if not is_instance_valid(graphics_manager) or graphics_manager.get("upgrade_applied") != true:
		push_error("MISSION CHECK FAILED: Graphics Upgrade 1.0 must install its environment, facade and street-detail layer.")
		game_scene.queue_free()
		quit(1)
		return
	var original_facade_count := int(graphics_manager.get("facade_detail_count"))
	var original_street_count := int(graphics_manager.get("street_detail_count"))
	var original_detail_nodes := game_scene.get_tree().get_nodes_in_group("graphics_upgrade_detail").size()
	var original_surface_nodes := game_scene.get_tree().get_nodes_in_group("environment_surface_upgrade").size()
	var original_environment_props := game_scene.get_tree().get_nodes_in_group("street_environment_prop_upgrade").size()
	if int(graphics_manager.get("greenery_count")) < 8 or int(graphics_manager.get("street_furniture_count")) < 8 or original_environment_props < 60:
		push_error("MISSION CHECK FAILED: tropical street trees and public street furniture must be installed.")
		game_scene.queue_free()
		quit(1)
		return
	for environment_prop in ["StreetTreePlanter_00", "StreetTreeTrunk_00", "StreetTreeCrown_00", "StreetBenchSeat_00", "StreetBinBody_00", "BusStopSafetyBollard_00"]:
		if not is_instance_valid(game_scene.find_child(environment_prop, true, false)):
			push_error("MISSION CHECK FAILED: environment prop is missing: " + environment_prop)
			game_scene.queue_free()
			quit(1)
			return
	if int(graphics_manager.get("building_trim_count")) < 100 or int(graphics_manager.get("road_surface_count")) < 4 or int(graphics_manager.get("pavement_surface_count")) < 4:
		push_error("MISSION CHECK FAILED: building facade trim, asphalt and concrete surface layers must all be installed.")
		game_scene.queue_free()
		quit(1)
		return
	if original_surface_nodes < 8:
		push_error("MISSION CHECK FAILED: the Marina Quarter and East Harbour road/pavement shader surfaces are missing.")
		game_scene.queue_free()
		quit(1)
		return
	var asphalt_surface := game_scene.find_child("MarinaRoad_Asphalt_EastWest", true, false) as MeshInstance3D
	var concrete_surface := game_scene.find_child("MarinaPavement_EastWest_1", true, false) as MeshInstance3D
	var harbour_surface := game_scene.find_child("EastHarbourRoad_Asphalt_EastWest", true, false) as MeshInstance3D
	if not is_instance_valid(asphalt_surface) or not is_instance_valid(concrete_surface) or not is_instance_valid(harbour_surface):
		push_error("MISSION CHECK FAILED: named procedural road and pavement surface layers must exist in both city districts.")
		game_scene.queue_free()
		quit(1)
		return
	for surface in [asphalt_surface, concrete_surface, harbour_surface]:
		if not surface.mesh is PlaneMesh or not surface.material_override is ShaderMaterial:
			push_error("MISSION CHECK FAILED: asphalt and concrete overlays must use procedural textured PlaneMesh surfaces.")
			game_scene.queue_free()
			quit(1)
			return
	var facade_sill := game_scene.find_child("WindowSill_Front_-72_-34_0", true, false)
	var facade_lintel := game_scene.find_child("WindowLintel_Front_-72_-34_0", true, false)
	if not is_instance_valid(facade_sill) or not is_instance_valid(facade_lintel):
		push_error("MISSION CHECK FAILED: main apartment facades must contain raised window sills and lintels.")
		game_scene.queue_free()
		quit(1)
		return
	var material_by_color: Dictionary = {}
	for detail_node in game_scene.get_tree().get_nodes_in_group("graphics_upgrade_detail"):
		var detail_mesh := detail_node as MeshInstance3D
		if not is_instance_valid(detail_mesh) or not is_instance_valid(detail_mesh.material_override):
			push_error("MISSION CHECK FAILED: every graphics detail must have a valid shared material.")
			game_scene.queue_free()
			quit(1)
			return
		var detail_material := detail_mesh.material_override as StandardMaterial3D
		var material_key := detail_material.albedo_color.to_html(true)
		if material_by_color.has(material_key) and material_by_color[material_key] != detail_material:
			push_error("MISSION CHECK FAILED: graphics details with matching colours must reuse a shared material.")
			game_scene.queue_free()
			quit(1)
			return
		material_by_color[material_key] = detail_material
	var cached_detail_materials: Dictionary = graphics_manager.get("_detail_materials")
	if cached_detail_materials.size() != material_by_color.size() or cached_detail_materials.size() >= original_detail_nodes:
		push_error("MISSION CHECK FAILED: Graphics Upgrade 1.0 must keep one cached material per unique detail colour and reduce material instances.")
		game_scene.queue_free()
		quit(1)
		return
	var original_material_cache_size := cached_detail_materials.size()
	graphics_manager.call("_apply_upgrade")
	if (graphics_manager.get("_detail_materials") as Dictionary).size() != original_material_cache_size:
		push_error("MISSION CHECK FAILED: reapplying Graphics Upgrade 1.0 must not allocate additional cached materials.")
		game_scene.queue_free()
		quit(1)
		return
	if int(graphics_manager.get("facade_detail_count")) != original_facade_count or int(graphics_manager.get("street_detail_count")) != original_street_count or game_scene.get_tree().get_nodes_in_group("graphics_upgrade_detail").size() != original_detail_nodes:
		push_error("MISSION CHECK FAILED: Graphics Upgrade 1.0 must not duplicate detail geometry when reapplied.")
		game_scene.queue_free()
		quit(1)
		return
	if game_scene.get_tree().get_nodes_in_group("environment_surface_upgrade").size() != original_surface_nodes:
		push_error("MISSION CHECK FAILED: reapplying the environment upgrade must not duplicate asphalt or pavement surfaces.")
		game_scene.queue_free()
		quit(1)
		return
	if game_scene.get_tree().get_nodes_in_group("street_environment_prop_upgrade").size() != original_environment_props:
		push_error("MISSION CHECK FAILED: reapplying the environment upgrade must not duplicate trees or street furniture.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_instance_valid(player_visual.find_child("PlayerHandLeft", true, false)) or not is_instance_valid(player_visual.find_child("PlayerCityBackpack", true, false)):
		push_error("MISSION CHECK FAILED: Arjun's upgraded visual rig must include hands and the city backpack.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_instance_valid(story_visual.find_child("NPCHandLeft", true, false)) or not is_instance_valid(story_visual.find_child("NPCHandRight", true, false)):
		push_error("MISSION CHECK FAILED: story NPC visual rigs must include articulated hands.")
		game_scene.queue_free()
		quit(1)
		return

	# Character Quality pass: assert the upgraded player, story and ambient rigs
	# retain their wearable details and animation-linked footwear.
	for player_detail in ["PlayerCollarLeft", "PlayerCollarRight", "PlayerJacketSeamLeft", "PlayerJacketSeamRight", "PlayerSleeveCuffLeft", "PlayerSleeveCuffRight", "PlayerShoeLeft", "PlayerShoeRight", "PlayerBackpackSeam"]:
		if not is_instance_valid(player_visual.find_child(player_detail, true, false)):
			push_error("MISSION CHECK FAILED: Arjun is missing upgraded character detail " + player_detail)
			game_scene.queue_free()
			quit(1)
			return
	if player_visual.find_child("PlayerShoeLeft", true, false).get_parent() != player_visual.get("left_leg") or player_visual.find_child("PlayerShoeRight", true, false).get_parent() != player_visual.get("right_leg"):
		push_error("MISSION CHECK FAILED: player footwear must follow the animated leg pivots.")
		game_scene.queue_free()
		quit(1)
		return
	for story_detail in ["NPCBelt", "NPCCollar", "NPCChestPocket", "NPCEarLeft", "NPCEarRight", "NPCSleeveCuffLeft", "NPCSleeveCuffRight"]:
		if not is_instance_valid(story_visual.find_child(story_detail, true, false)):
			push_error("MISSION CHECK FAILED: story character is missing upgraded visual detail " + story_detail)
			game_scene.queue_free()
			quit(1)
			return
	var maya_eye := story_visual.find_child("NPCEye", true, false) as MeshInstance3D
	if not is_instance_valid(maya_eye):
		push_error("MISSION CHECK FAILED: story characters must expose eye meshes for blink animation.")
		game_scene.queue_free()
		quit(1)
		return
	story_visual.set("blink_timer", 0.0)
	story_visual.call("_process", 0.08)
	if maya_eye.scale.y > 0.5:
		push_error("MISSION CHECK FAILED: story character blink animation did not close the eyelids.")
		game_scene.queue_free()
		quit(1)
		return
	story_visual.call("_process", 0.08)

	var ambient_visuals := game_scene.get_tree().get_nodes_in_group("ambient_pedestrians")
	if ambient_visuals.is_empty():
		push_error("MISSION CHECK FAILED: the city must contain ambient pedestrian character rigs.")
		game_scene.queue_free()
		quit(1)
		return
	var pedestrian_visual := ambient_visuals[0] as Node3D
	for pedestrian_detail in ["PedestrianCollar", "PedestrianBelt", "PedestrianShirtPocket", "PedestrianNose", "PedestrianEarLeft", "PedestrianEarRight", "PedestrianCuffLeft", "PedestrianCuffRight", "PedestrianShoeLeft", "PedestrianShoeRight"]:
		if not is_instance_valid(pedestrian_visual.find_child(pedestrian_detail, true, false)):
			push_error("MISSION CHECK FAILED: ambient pedestrian is missing upgraded visual detail " + pedestrian_detail)
			game_scene.queue_free()
			quit(1)
			return
	if pedestrian_visual.find_child("PedestrianShoeLeft", true, false).get_parent() != pedestrian_visual.get("left_leg") or pedestrian_visual.find_child("PedestrianShoeRight", true, false).get_parent() != pedestrian_visual.get("right_leg"):
		push_error("MISSION CHECK FAILED: pedestrian footwear must follow the animated leg pivots.")
		game_scene.queue_free()
		quit(1)
		return
	var missing: Array[String] = []
	for node_name in REQUIRED_STORY_NODES:
		var target := game_scene.find_child(node_name, true, false)
		if not is_instance_valid(target) or not target is Node3D:
			missing.append(node_name)
	if not missing.is_empty():
		push_error("MISSION CHECK FAILED: missing Node3D story targets: " + ", ".join(missing))
		game_scene.queue_free()
		quit(1)
		return
	var feeder_bus := game_scene.find_child("OldTownFeederBus", true, false)
	var feeder_stop := game_scene.find_child("OldTownFeederBusStopInteraction", true, false)
	var feeder_commuter := game_scene.find_child("OldTownFeederCommuter", true, false)
	var second_feeder_commuter := game_scene.find_child("OldTownFeederCommuter_02", true, false)
	# Route 02 passenger destinations must follow the complete three-stop loop.
	for stop_pair in [[1, 2], [2, 3], [3, 1]]:
		if int(feeder_bus.call("_get_autonomous_passenger_destination", stop_pair[0])) != stop_pair[1]:
			push_error("MISSION CHECK FAILED: Route 02 passenger destinations must follow the 1 → 2 → 3 → 1 stop loop.")
			game_scene.queue_free()
			quit(1)
			return
	for invalid_stop in [-1, 0, 4, 99]:
		if int(feeder_bus.call("_get_autonomous_passenger_destination", invalid_stop)) != -1:
			push_error("MISSION CHECK FAILED: invalid Route 02 stop indices must not produce a passenger destination.")
			game_scene.queue_free()
			quit(1)
			return
	if feeder_bus.get("route").size() != 6:
		push_error("MISSION CHECK FAILED: Route 02 must retain its six-point feeder loop.")
		game_scene.queue_free()
		quit(1)
		return
	if String(feeder_stop.get("bus_node_name")) != "OldTownFeederBus":
		push_error("MISSION CHECK FAILED: Route 02 stop is not connected to its own feeder bus.")
		game_scene.queue_free()
		quit(1)
		return
	if String(feeder_commuter.get("bus_node_name")) != "OldTownFeederBus":
		push_error("MISSION CHECK FAILED: Route 02 commuter is not assigned to its feeder bus.")
		game_scene.queue_free()
		quit(1)
		return
	var commuter_bus := game_scene.find_child(String(feeder_commuter.get("bus_node_name")), true, false)
	if String(second_feeder_commuter.get("bus_node_name")) != "OldTownFeederBus":
		push_error("MISSION CHECK FAILED: second Route 02 commuter is not assigned to its feeder bus.")
		game_scene.queue_free()
		quit(1)
		return
	var first_queue_slot: Vector3 = feeder_commuter.get("queue_slot_position")
	var second_queue_slot: Vector3 = second_feeder_commuter.get("queue_slot_position")
	var first_curb_position: Vector3 = feeder_commuter.get("curb_wait_position")
	var second_curb_position: Vector3 = second_feeder_commuter.get("curb_wait_position")
	if first_queue_slot.distance_to(second_queue_slot) < 0.8:
		push_error("MISSION CHECK FAILED: Route 02 commuters must have separate queue positions.")
		game_scene.queue_free()
		quit(1)
		return
	if first_curb_position.distance_to(second_curb_position) < 0.8:
		push_error("MISSION CHECK FAILED: Route 02 commuters must have separate curb boarding positions.")
		game_scene.queue_free()
		quit(1)
		return
	var second_commuter_bus := game_scene.find_child(String(second_feeder_commuter.get("bus_node_name")), true, false)
	if second_commuter_bus != feeder_bus:
		push_error("MISSION CHECK FAILED: second Route 02 commuter cannot resolve its assigned feeder bus.")
		game_scene.queue_free()
		quit(1)
		return
	if commuter_bus != feeder_bus:
		push_error("MISSION CHECK FAILED: Route 02 commuter cannot resolve its assigned feeder bus.")
		game_scene.queue_free()
		quit(1)
		return
	# Only marked passenger stops may trigger passenger service or boarding.
	for passenger_stop in [1, 2, 3]:
		if not bool(feeder_bus.call("_is_autonomous_passenger_stop", passenger_stop)):
			push_error("MISSION CHECK FAILED: each marked Route 02 stop must be recognized as a passenger stop.")
			game_scene.queue_free()
			quit(1)
			return
	for non_passenger_stop in [-1, 0, 4, 5, 6]:
		if bool(feeder_bus.call("_is_autonomous_passenger_stop", non_passenger_stop)):
			push_error("MISSION CHECK FAILED: unmarked Route 02 route indexes must not trigger passenger service.")
			game_scene.queue_free()
			quit(1)
			return
	# A marked index with malformed waypoint data must not be treated as a usable stop.
	var original_bus_route: Array = feeder_bus.get("route").duplicate()
	var malformed_bus_route: Array = original_bus_route.duplicate()
	malformed_bus_route[2] = "invalid waypoint"
	feeder_bus.set("route", malformed_bus_route)
	if bool(feeder_bus.call("_is_autonomous_passenger_stop", 2)):
		push_error("MISSION CHECK FAILED: a Route 02 passenger stop with malformed waypoint data must be rejected.")
		feeder_bus.set("route", original_bus_route)
		game_scene.queue_free()
		quit(1)
		return
	feeder_bus.set("route", original_bus_route)
	# Route 02 must assign the next stop consistently around its three-stop loop.
	var expected_destinations := {1: 2, 2: 3, 3: 1}
	for stop_index in expected_destinations:
		if int(feeder_bus.call("_get_autonomous_passenger_destination", stop_index)) != int(expected_destinations[stop_index]):
			push_error("MISSION CHECK FAILED: Route 02 passenger destination loop is incorrect.")
			game_scene.queue_free()
			quit(1)
			return
	if int(feeder_bus.call("_get_autonomous_passenger_destination", 0)) != -1 or int(feeder_bus.call("_get_autonomous_passenger_destination", 4)) != -1:
		push_error("MISSION CHECK FAILED: unsupported Route 02 stop indexes must not produce passenger destinations.")
		game_scene.queue_free()
		quit(1)
		return
	# Boarding must be rejected while the bus is not dwelling at a stop.
	feeder_bus.set("stop_dwell_remaining", 0.0)
	feeder_bus.set("current_route_stop_index", 1)
	if bool(feeder_bus.call("board_autonomous_commuter", feeder_commuter)):
		push_error("MISSION CHECK FAILED: Route 02 must reject boarding while the bus is between stops.")
		game_scene.queue_free()
		quit(1)
		return
	if bool(feeder_commuter.get("is_bus_passenger")) or feeder_commuter.get_parent() != game_scene:
		push_error("MISSION CHECK FAILED: rejected Route 02 boarding must leave the commuter in the pedestrian world.")
		game_scene.queue_free()
		quit(1)
		return
	# The nearest assigned queue slot must be first; the next commuter waits behind them.
	if not bool(feeder_commuter.call("_is_front_bus_stop_commuter")) or bool(second_feeder_commuter.call("_is_front_bus_stop_commuter")):
		push_error("MISSION CHECK FAILED: Route 02 commuters must preserve their assigned boarding queue order.")
		game_scene.queue_free()
		quit(1)
		return
	# An approaching bus should trigger one brief notice gesture before it reaches the stop.
	feeder_bus.set("stop_dwell_remaining", 0.0)
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position") + Vector3(0.0, 0.0, 10.0)
	feeder_commuter.set("bus_notice_seen", false)
	feeder_commuter.set("bus_notice_gesture_time", 0.0)
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	if float(feeder_commuter.get("bus_notice_gesture_time")) <= 0.0 or not bool(feeder_commuter.get("bus_notice_seen")):
		push_error("MISSION CHECK FAILED: a waiting Route 02 commuter must notice the assigned bus as it approaches.")
		game_scene.queue_free()
		quit(1)
		return
	# Repeated frames during one approach must count down the existing gesture, not restart it.
	var first_notice_time: float = float(feeder_commuter.get("bus_notice_gesture_time"))
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	var second_notice_time: float = float(feeder_commuter.get("bus_notice_gesture_time"))
	if second_notice_time >= first_notice_time - 0.01:
		push_error("MISSION CHECK FAILED: one bus approach must not continually restart the commuter notice gesture.")
		game_scene.queue_free()
		quit(1)
		return
	# The gesture must finish while the same bus remains nearby, without being replayed.
	for _gesture_step in range(4):
		feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	if float(feeder_commuter.get("bus_notice_gesture_time")) > 0.01:
		push_error("MISSION CHECK FAILED: the commuter notice gesture must finish after its short duration.")
		game_scene.queue_free()
		quit(1)
		return
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	if float(feeder_commuter.get("bus_notice_gesture_time")) > 0.01:
		push_error("MISSION CHECK FAILED: a bus remaining in notice range must not replay a completed notice gesture.")
		game_scene.queue_free()
		quit(1)
		return
	# Leaving the notice radius resets the cue so a later bus arrival can be noticed again.
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position") + Vector3(0.0, 0.0, 24.0)
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	if bool(feeder_commuter.get("bus_notice_seen")):
		push_error("MISSION CHECK FAILED: the Route 02 bus notice cue must reset after the bus leaves the notice radius.")
		game_scene.queue_free()
		quit(1)
		return
	# The same assigned bus entering the notice radius again should trigger a fresh cue.
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position") + Vector3(0.0, 0.0, 10.0)
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	if not bool(feeder_commuter.get("bus_notice_seen")) or float(feeder_commuter.get("bus_notice_gesture_time")) <= 0.0:
		push_error("MISSION CHECK FAILED: a second Route 02 arrival must trigger a fresh commuter notice gesture.")
		game_scene.queue_free()
		quit(1)
		return
	# A bus passing nearby on a different route must not trigger this commuter's assigned-bus cue.
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position") + Vector3(0.0, 0.0, 24.0)
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position") + Vector3(0.0, 0.0, 10.0)
	feeder_bus.set("stop_dwell_remaining", 0.0)
	feeder_commuter.set("bus_node_name", "UnrelatedPassingBus")
	feeder_commuter.set("bus_commuter_bus", null)
	feeder_commuter.set("bus_notice_seen", false)
	feeder_commuter.set("bus_notice_gesture_time", 0.0)
	feeder_commuter.call("_process_bus_stop_commuter", 0.2)
	if bool(feeder_commuter.get("bus_notice_seen")) or float(feeder_commuter.get("bus_notice_gesture_time")) > 0.0:
		push_error("MISSION CHECK FAILED: a commuter must ignore buses that are not assigned to their route.")
		game_scene.queue_free()
		quit(1)
		return
	# Restore the feeder assignment for the remaining Route 02 tests.
	feeder_commuter.set("bus_node_name", "OldTownFeederBus")
	feeder_commuter.set("bus_commuter_bus", feeder_bus)
	# Simulate the bus arriving: only the first commuter should leave their queue slot.
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position")
	feeder_bus.set("stop_dwell_remaining", 3.5)
	feeder_bus.set("current_route_stop_index", 1)
	var first_wait_position: Vector3 = feeder_commuter.global_position
	var second_wait_position: Vector3 = second_feeder_commuter.global_position
	var first_distance_before := first_wait_position.distance_to(first_curb_position)
	feeder_commuter.call("_process_bus_stop_commuter", 1.0)
	second_feeder_commuter.call("_process_bus_stop_commuter", 1.0)
	if feeder_commuter.global_position.distance_to(first_curb_position) >= first_distance_before - 0.1:
		push_error("MISSION CHECK FAILED: the front Route 02 commuter must approach the curb when the bus arrives.")
		game_scene.queue_free()
		quit(1)
		return
	if second_feeder_commuter.global_position.distance_to(second_wait_position) > 0.05:
		push_error("MISSION CHECK FAILED: the second Route 02 commuter must hold their queue slot while the first approaches.")
		game_scene.queue_free()
		quit(1)
		return
	# Exercise the real boarding entry point while the feeder bus is held at its stop.
	feeder_bus.set("stop_dwell_remaining", 3.5)
	feeder_bus.set("current_route_stop_index", 1)
	var first_boarded: bool = bool(feeder_bus.call("board_autonomous_commuter", feeder_commuter))
	if not first_boarded or not bool(second_feeder_commuter.call("_is_front_bus_stop_commuter")):
		push_error("MISSION CHECK FAILED: the next Route 02 commuter must move to the front after the first boards.")
		game_scene.queue_free()
		quit(1)
		return
	# Once promoted, the second commuter must physically leave their queue slot and approach the curb.
	var second_distance_to_curb_before: float = second_feeder_commuter.global_position.distance_to(second_curb_position)
	var second_queue_position_before: Vector3 = second_feeder_commuter.global_position
	second_feeder_commuter.call("_process_bus_stop_commuter", 1.0)
	if second_feeder_commuter.global_position.distance_to(second_curb_position) >= second_distance_to_curb_before - 0.1:
		push_error("MISSION CHECK FAILED: the second Route 02 commuter must approach the curb after the first commuter boards.")
		game_scene.queue_free()
		quit(1)
		return
	if second_feeder_commuter.global_position.distance_to(second_queue_position_before) < 0.1:
		push_error("MISSION CHECK FAILED: the promoted Route 02 commuter must leave their original queue slot.")
		game_scene.queue_free()
		quit(1)
		return
	# If the bus departs before the next commuter reaches the curb, they must return fully to their assigned queue slot.
	feeder_bus.set("stop_dwell_remaining", 0.0)
	var second_position_before_departure: Vector3 = second_feeder_commuter.global_position
	for _return_step in range(30):
		if second_feeder_commuter.global_position.distance_to(second_queue_slot) <= 0.12:
			break
		second_feeder_commuter.call("_process_bus_stop_commuter", 0.25)
	if second_feeder_commuter.global_position.distance_to(second_queue_slot) > 0.12:
		push_error("MISSION CHECK FAILED: a Route 02 commuter must fully return to their queue slot when the bus departs before boarding.")
		game_scene.queue_free()
		quit(1)
		return
	if second_position_before_departure.distance_to(second_queue_slot) < 0.1:
		push_error("MISSION CHECK FAILED: the departure test must begin with the promoted commuter away from their original queue slot.")
		game_scene.queue_free()
		quit(1)
		return
	if bool(second_feeder_commuter.get("is_bus_passenger")):
		push_error("MISSION CHECK FAILED: a commuter who missed the departing Route 02 bus must remain a pedestrian.")
		game_scene.queue_free()
		quit(1)
		return
	# Restore a fresh stop dwell for the independent two-passenger capacity/animation checks below.
	feeder_bus.set("stop_dwell_remaining", 3.5)
	# A later Route 02 arrival should invite the waiting commuter forward again.
	feeder_bus.global_position = feeder_commuter.get("bus_stop_position")
	var second_distance_on_return: float = second_feeder_commuter.global_position.distance_to(second_curb_position)
	second_feeder_commuter.call("_process_bus_stop_commuter", 1.0)
	if second_feeder_commuter.global_position.distance_to(second_curb_position) >= second_distance_on_return - 0.1:
		push_error("MISSION CHECK FAILED: a waiting Route 02 commuter must approach the curb when the bus returns.")
		game_scene.queue_free()
		quit(1)
		return
	if bool(second_feeder_commuter.get("is_bus_passenger")):
		push_error("MISSION CHECK FAILED: the returning bus must not teleport a waiting commuter aboard before they reach the curb.")
		game_scene.queue_free()
		quit(1)
		return
	var second_boarded: bool = bool(feeder_bus.call("board_autonomous_commuter", second_feeder_commuter))
	if not first_boarded or not second_boarded:
		push_error("MISSION CHECK FAILED: both Route 02 commuters must be able to board during a stop dwell.")
		game_scene.queue_free()
		quit(1)
		return
	if int(feeder_bus.get("autonomous_passengers").size()) != 2:
		push_error("MISSION CHECK FAILED: Route 02 must track both newly boarded commuters.")
		game_scene.queue_free()
		quit(1)
		return
	var passenger_count_before_duplicate_attempt: int = int(feeder_bus.get("autonomous_passengers").size())
	if bool(feeder_bus.call("board_autonomous_commuter", feeder_commuter)) or int(feeder_bus.get("autonomous_passengers").size()) != passenger_count_before_duplicate_attempt:
		push_error("MISSION CHECK FAILED: a Route 02 commuter must not board twice or duplicate their passenger roster entry.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(feeder_commuter.get("is_bus_passenger")) or not bool(second_feeder_commuter.get("is_bus_passenger")):
		push_error("MISSION CHECK FAILED: boarded Route 02 commuters must enter passenger state.")
		game_scene.queue_free()
		quit(1)
		return
	# Confirm both newly boarded commuters have valid downstream stops assigned.
	var passenger_entries: Array = feeder_bus.get("autonomous_passengers")
	for passenger_entry in passenger_entries:
		if int(passenger_entry.get("destination", -1)) != 2 or String(passenger_entry.get("phase", "")) != "boarding":
			push_error("MISSION CHECK FAILED: Route 02 boarding must assign the expected next stop and boarding phase.")
			game_scene.queue_free()
			quit(1)
			return
	var occupied_seats: Array[int] = []
	for passenger_entry in passenger_entries:
		var seat_index := int(passenger_entry.get("seat_index", -1))
		if seat_index < 0 or seat_index >= 4 or occupied_seats.has(seat_index):
			push_error("MISSION CHECK FAILED: Route 02 passengers must receive unique valid seats.")
			game_scene.queue_free()
			quit(1)
			return
		occupied_seats.append(seat_index)
	if occupied_seats.size() != 2:
		push_error("MISSION CHECK FAILED: both Route 02 passengers must have assigned seats.")
		game_scene.queue_free()
		quit(1)
		return
	# Advance the actual boarding animation before exercising the real stop-exit transition.
	feeder_bus.call("_update_autonomous_passenger_animations", 0.8)
	passenger_entries = feeder_bus.get("autonomous_passengers")
	for passenger_entry in passenger_entries:
		if String(passenger_entry.get("phase", "")) != "seated":
			push_error("MISSION CHECK FAILED: Route 02 commuters must finish boarding before reaching their destination.")
			game_scene.queue_free()
			quit(1)
			return
	# A passenger assigned to stop 2 must remain seated when another stop is serviced.
	feeder_bus.call("_service_autonomous_passengers", 3)
	for passenger_entry in passenger_entries:
		if String(passenger_entry.get("phase", "")) != "seated":
			push_error("MISSION CHECK FAILED: Route 02 passengers must not exit at a non-destination stop.")
			game_scene.queue_free()
			quit(1)
			return
	# At the assigned destination, both commuters must enter the real exit animation.
	feeder_bus.call("_service_autonomous_passengers", 2)
	passenger_entries = feeder_bus.get("autonomous_passengers")
	for passenger_entry in passenger_entries:
		if String(passenger_entry.get("phase", "")) != "exiting":
			push_error("MISSION CHECK FAILED: Route 02 passengers must begin exiting at their assigned destination.")
			game_scene.queue_free()
			quit(1)
			return
	# Repeated servicing at the same destination must not restart an exit already in progress.
	var exit_elapsed_before_repeat: Array[float] = []
	for passenger_entry in passenger_entries:
		exit_elapsed_before_repeat.append(float(passenger_entry.get("elapsed", -1.0)))
	feeder_bus.call("_service_autonomous_passengers", 2)
	passenger_entries = feeder_bus.get("autonomous_passengers")
	for passenger_index in range(passenger_entries.size()):
		if String(passenger_entries[passenger_index].get("phase", "")) != "exiting" or not is_equal_approx(float(passenger_entries[passenger_index].get("elapsed", -1.0)), exit_elapsed_before_repeat[passenger_index]):
			push_error("MISSION CHECK FAILED: repeated destination servicing must not restart an active passenger exit animation.")
			game_scene.queue_free()
			quit(1)
			return
	# The bus must preserve exit route geometry for every passenger, not only the final array entry.
	for passenger_entry in passenger_entries:
		var stored_exit_route: Array = passenger_entry.get("exit_route", [])
		if stored_exit_route.size() != 3 or not (passenger_entry.get("exit_position", null) is Vector3):
			push_error("MISSION CHECK FAILED: each exiting Route 02 passenger must have a complete three-waypoint exit route and curb position.")
			game_scene.queue_free()
			quit(1)
			return
		var stored_curb: Vector3 = stored_exit_route[0]
		var stored_sidewalk: Vector3 = stored_exit_route[1] - stored_exit_route[0]
		var stored_walk: Vector3 = stored_exit_route[2] - stored_exit_route[1]
		stored_sidewalk.y = 0.0
		stored_walk.y = 0.0
		if stored_curb.distance_to(passenger_entry.get("exit_position")) > 0.01 or stored_sidewalk.length() < 1.0 or stored_walk.length() < 2.0:
			push_error("MISSION CHECK FAILED: each Route 02 passenger exit route must start at the curb and continue along the sidewalk.")
			game_scene.queue_free()
			quit(1)
			return
	# Complete the pedestrian exit transition and verify world reparenting/state restoration.
	feeder_bus.call("_update_autonomous_passenger_animations", 0.8)
	if int(feeder_bus.get("autonomous_passengers").size()) != 0:
		push_error("MISSION CHECK FAILED: exited Route 02 passengers must be removed from the bus passenger roster.")
		game_scene.queue_free()
		quit(1)
		return
	for commuter in [feeder_commuter, second_feeder_commuter]:
		if bool(commuter.get("is_bus_passenger")):
			push_error("MISSION CHECK FAILED: exited Route 02 commuters must return to pedestrian state.")
			game_scene.queue_free()
			quit(1)
			return
		if commuter.get_parent() != game_scene:
			push_error("MISSION CHECK FAILED: exited Route 02 commuters must be reparented into the world scene.")
			game_scene.queue_free()
			quit(1)
			return
		if commuter.get("route").size() != 3 or not bool(commuter.get("route_is_one_shot")):
			push_error("MISSION CHECK FAILED: exited Route 02 commuters must receive a three-waypoint, one-shot sidewalk route.")
			game_scene.queue_free()
			quit(1)
			return
		var exit_route: Array = commuter.get("route")
		var curb_step: Vector3 = exit_route[1] - exit_route[0]
		var sidewalk_step: Vector3 = exit_route[2] - exit_route[1]
		curb_step.y = 0.0
		sidewalk_step.y = 0.0
		if curb_step.length() < 1.0 or sidewalk_step.length() < 2.0:
			push_error("MISSION CHECK FAILED: Route 02 exit waypoints must move commuters clear of the bus and along the sidewalk.")
			game_scene.queue_free()
			quit(1)
			return
		# Run the actual pedestrian update until the one-shot sidewalk route is completed.
		for _walk_step in range(120):
			if commuter.get("route").is_empty():
				break
			commuter.call("_process", 0.25)
		if not commuter.get("route").is_empty() or bool(commuter.get("route_is_one_shot")):
			push_error("MISSION CHECK FAILED: exited Route 02 commuters must finish their sidewalk route and stop without looping.")
			game_scene.queue_free()
			quit(1)
			return
			game_scene.queue_free()
			quit(1)
			return
	if int(feeder_bus.call("_find_available_autonomous_seat")) != 0:
		push_error("MISSION CHECK FAILED: Route 02 seats must be released after passengers exit.")
		game_scene.queue_free()
		quit(1)
		return
	# Batch 03: malformed pedestrian routes are rejected safely at setup and during live movement.
	var malformed_setup_pedestrian := AmbientPedestrian.new()
	malformed_setup_pedestrian.set("route", [Vector3.ZERO, "invalid waypoint"])
	game_scene.add_child(malformed_setup_pedestrian)
	if not malformed_setup_pedestrian.get("route").is_empty() or int(malformed_setup_pedestrian.get("target_index")) != 0:
		push_error("MISSION CHECK FAILED: a pedestrian must discard malformed route data during setup.")
		game_scene.queue_free()
		quit(1)
		return
	malformed_setup_pedestrian.set("route", [Vector3.ZERO, "invalid waypoint"])
	malformed_setup_pedestrian.set("target_index", 1)
	malformed_setup_pedestrian.set("route_is_one_shot", true)
	malformed_setup_pedestrian.call("_process", 0.1)
	if not malformed_setup_pedestrian.get("route").is_empty() or int(malformed_setup_pedestrian.get("target_index")) != 0 or bool(malformed_setup_pedestrian.get("route_is_one_shot")):
		push_error("MISSION CHECK FAILED: a pedestrian must safely clear malformed route data before reading a waypoint.")
		game_scene.queue_free()
		quit(1)
		return
	malformed_setup_pedestrian.queue_free()
	# A passenger given a malformed exit route must receive a safe two-point fallback and finish it.
	var fallback_exit_pedestrian := AmbientPedestrian.new()
	game_scene.add_child(fallback_exit_pedestrian)
	var fallback_exit_position := Vector3(12.0, 0.0, 8.0)
	fallback_exit_pedestrian.call("finish_bus_trip", fallback_exit_position, [fallback_exit_position, "bad exit waypoint"])
	var fallback_exit_route: Array = fallback_exit_pedestrian.get("route")
	if fallback_exit_route.size() != 2 or not (fallback_exit_route[0] is Vector3) or not (fallback_exit_route[1] is Vector3) or not bool(fallback_exit_pedestrian.get("route_is_one_shot")):
		push_error("MISSION CHECK FAILED: malformed bus exit routes must be replaced with a valid one-shot sidewalk fallback.")
		game_scene.queue_free()
		quit(1)
		return
	for _fallback_step in range(40):
		if fallback_exit_pedestrian.get("route").is_empty():
			break
		fallback_exit_pedestrian.call("_process", 0.25)
	if not fallback_exit_pedestrian.get("route").is_empty() or bool(fallback_exit_pedestrian.get("route_is_one_shot")):
		push_error("MISSION CHECK FAILED: a pedestrian on the safe fallback exit route must finish and stop without looping.")
		game_scene.queue_free()
		quit(1)
		return
	fallback_exit_pedestrian.queue_free()
	# A passenger removed from the world must not leave a ghost roster entry or lock its seat,
	# regardless of whether they were seated or midway through a boarding/exit animation.
	for removed_phase in ["seated", "boarding", "exiting"]:
		var removed_commuter := Node3D.new()
		feeder_bus.get("visual").add_child(removed_commuter)
		feeder_bus.set("autonomous_passengers", [{"commuter": removed_commuter, "seat_index": 0, "destination": 2, "phase": removed_phase, "elapsed": 0.2}])
		removed_commuter.free()
		feeder_bus.call("_update_autonomous_passenger_animations", 0.1)
		if int(feeder_bus.get("autonomous_passengers").size()) != 0 or int(feeder_bus.call("_find_available_autonomous_seat")) != 0:
			push_error("MISSION CHECK FAILED: a removed Route 02 commuter must be cleaned from the passenger roster and release their seat during the %s phase." % removed_phase)
			game_scene.queue_free()
			quit(1)
			return
	# A stopped bus without a valid route-stop index must not accept a commuter.
	feeder_bus.set("stop_dwell_remaining", 3.5)
	feeder_bus.set("current_route_stop_index", -1)
	if bool(feeder_bus.call("board_autonomous_commuter", feeder_commuter)) or int(feeder_bus.get("autonomous_passengers").size()) != 0 or bool(feeder_commuter.get("is_bus_passenger")):
		push_error("MISSION CHECK FAILED: a bus at an invalid route-stop index must reject boarding without changing commuter state.")
		game_scene.queue_free()
		quit(1)
		return
	feeder_bus.set("current_route_stop_index", 1)
	# Refill all four seats after the exit test to exercise capacity independently.
	passenger_entries.clear()
	for seat_index in range(4):
		passenger_entries.append({"seat_index": seat_index, "destination": 2, "phase": "seated"})
	feeder_bus.set("autonomous_passengers", passenger_entries)
	if int(feeder_bus.call("_find_available_autonomous_seat")) != -1:
		push_error("MISSION CHECK FAILED: a full Route 02 bus must not expose another available seat.")
		game_scene.queue_free()
		quit(1)
		return
	if bool(feeder_bus.call("board_autonomous_commuter", feeder_commuter)) or int(feeder_bus.get("autonomous_passengers").size()) != 4 or bool(feeder_commuter.get("is_bus_passenger")):
		push_error("MISSION CHECK FAILED: a full Route 02 bus must reject another commuter without changing its passenger roster.")
		game_scene.queue_free()
		quit(1)
		return
	passenger_entries.pop_back()
	feeder_bus.set("autonomous_passengers", passenger_entries)
	if int(feeder_bus.call("_find_available_autonomous_seat")) != 3:
		push_error("MISSION CHECK FAILED: a vacated Route 02 seat must become available again.")
		game_scene.queue_free()
		quit(1)
		return
	passenger_entries.pop_back()
	feeder_bus.set("autonomous_passengers", passenger_entries)
	# Exercise the player's real fare, boarding and disembarking methods on Route 02.
	var player := get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		push_error("MISSION CHECK FAILED: the player must be available for the Route 02 bus journey test.")
		game_scene.queue_free()
		quit(1)
		return
	# Batch 01 player controls: camera pitch must clamp at both configured limits.
	var player_camera_pivot := player.get("camera_pivot") as Node3D
	if not is_instance_valid(player_camera_pivot):
		push_error("MISSION CHECK FAILED: the player follow-camera pivot must be initialized.")
		game_scene.queue_free()
		quit(1)
		return
	var previous_camera_pitch := player_camera_pivot.rotation.x
	player_camera_pivot.rotation.x = 0.0
	player.call("_apply_camera_mouse_look", Vector2(0.0, 10000.0))
	if not is_equal_approx(player_camera_pivot.rotation.x, float(player.get("camera_pitch_min"))):
		push_error("MISSION CHECK FAILED: downward mouse-look must clamp at the configured minimum camera pitch.")
		game_scene.queue_free()
		quit(1)
		return
	player_camera_pivot.rotation.x = 0.0
	player.call("_apply_camera_mouse_look", Vector2(0.0, -10000.0))
	if not is_equal_approx(player_camera_pivot.rotation.x, float(player.get("camera_pitch_max"))):
		push_error("MISSION CHECK FAILED: upward mouse-look must clamp at the configured maximum camera pitch.")
		game_scene.queue_free()
		quit(1)
		return
	player_camera_pivot.rotation.x = previous_camera_pitch
	# Horizontal movement should accelerate and brake smoothly instead of snapping instantly.
	var saved_player_velocity: Vector3 = player.get("velocity")
	player.set("velocity", Vector3.ZERO)
	player.call("_update_horizontal_movement", Vector3.RIGHT, 5.5, 0.1)
	var accelerated_velocity: Vector3 = player.get("velocity")
	if accelerated_velocity.x <= 0.0 or accelerated_velocity.x >= 5.5:
		push_error("MISSION CHECK FAILED: player horizontal acceleration must ramp toward the requested walking speed.")
		game_scene.queue_free()
		quit(1)
		return
	player.call("_update_horizontal_movement", Vector3.ZERO, 0.0, 0.1)
	var decelerated_velocity: Vector3 = player.get("velocity")
	if decelerated_velocity.x < 0.0 or decelerated_velocity.x >= accelerated_velocity.x:
		push_error("MISSION CHECK FAILED: releasing movement input must smoothly decelerate the player.")
		game_scene.queue_free()
		quit(1)
		return
	player.set("velocity", saved_player_velocity)
	var original_cash := int(player.get("cash_balance"))
	player.set("cash_balance", maxi(original_cash, 20))
	var test_cash := int(player.get("cash_balance"))
	# Boarding must be rejected while the bus is travelling, without charging the player.
	feeder_bus.set("stop_dwell_remaining", 0.0)
	if bool(feeder_bus.call("board_player", player)) or int(player.get("cash_balance")) != test_cash or feeder_bus.get("passenger_player") != null:
		push_error("MISSION CHECK FAILED: Route 02 must reject boarding between stops without charging a fare.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	# Insufficient cash must also leave both player and bus passenger state unchanged.
	player.set("cash_balance", 0)
	feeder_bus.set("stop_dwell_remaining", 3.5)
	if bool(feeder_bus.call("board_player", player)) or int(player.get("cash_balance")) != 0 or bool(player.get("is_on_city_bus")) or feeder_bus.get("passenger_player") != null:
		push_error("MISSION CHECK FAILED: Route 02 must reject a player who cannot afford the ₹10 fare.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	player.set("cash_balance", test_cash)
	if not bool(feeder_bus.call("board_player", player)):
		push_error("MISSION CHECK FAILED: the player must be able to board Route 02 while the bus is stopped.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(player.get("is_on_city_bus")) or player.get("riding_city_bus") != feeder_bus or int(player.get("cash_balance")) != test_cash - 10:
		push_error("MISSION CHECK FAILED: player boarding must register the bus and deduct exactly one ₹10 fare.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	# A bus passenger must not be hidden inside a second vehicle or assigned a car driver seat.
	var bus_passenger_vehicle := CityVehicle.new()
	game_scene.add_child(bus_passenger_vehicle)
	if bool(bus_passenger_vehicle.call("enter_driver", player)) or bus_passenger_vehicle.get("driver") != null or bool(player.get("is_on_city_bus")) == false or player.get("riding_city_bus") != feeder_bus:
		push_error("MISSION CHECK FAILED: a player riding the bus must be rejected by vehicle entry without changing their bus ride.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	bus_passenger_vehicle.queue_free()
	# A player already riding Route 02 must not be allowed to take another bus's career driver's seat.
	var career_test_bus := AmbientCityBus.new()
	game_scene.add_child(career_test_bus)
	career_test_bus.set("stop_dwell_remaining", 3.5)
	if bool(career_test_bus.call("begin_career_driving", player)) or career_test_bus.get("career_driver") != null or bool(player.get("visible")) == false or not bool(player.is_physics_processing()):
		push_error("MISSION CHECK FAILED: career driving must reject a player already riding another bus without hiding or disabling the player.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	career_test_bus.queue_free()
	# Removing a driver mid-shift must release the temporary camera and reset the bus driving state.
	var abandoned_driver_bus := AmbientCityBus.new()
	game_scene.add_child(abandoned_driver_bus)
	abandoned_driver_bus.set("stop_dwell_remaining", 3.5)
	var temporary_driver := CharacterBody3D.new()
	game_scene.add_child(temporary_driver)
	var abandoned_driver_camera := Camera3D.new()
	game_scene.add_child(abandoned_driver_camera)
	abandoned_driver_camera.make_current()
	if not bool(abandoned_driver_bus.call("begin_career_driving", temporary_driver)):
		push_error("MISSION CHECK FAILED: a valid temporary driver must be able to start a stopped bus shift.")
		game_scene.queue_free()
		quit(1)
		return
	temporary_driver.free()
	abandoned_driver_bus.call("_process", 0.1)
	if abandoned_driver_bus.get("career_driver") != null or abandoned_driver_bus.get("career_camera") != null or not is_zero_approx(float(abandoned_driver_bus.get("career_speed"))) or game_scene.get_viewport().get_camera_3d() != abandoned_driver_camera:
		push_error("MISSION CHECK FAILED: a removed bus driver must not leave a stale driver camera or retained driving speed.")
		game_scene.queue_free()
		quit(1)
		return
	abandoned_driver_bus.queue_free()
	abandoned_driver_camera.queue_free()
	# A normal career shift must restore the driver's visibility and processing when they exit.
	var restored_driver_bus := AmbientCityBus.new()
	game_scene.add_child(restored_driver_bus)
	restored_driver_bus.set("stop_dwell_remaining", 3.5)
	var restored_driver := CharacterBody3D.new()
	game_scene.add_child(restored_driver)
	var previous_test_camera := Camera3D.new()
	game_scene.add_child(previous_test_camera)
	previous_test_camera.make_current()
	if not bool(restored_driver_bus.call("begin_career_driving", restored_driver)) or bool(restored_driver.visible) or restored_driver.is_physics_processing():
		push_error("MISSION CHECK FAILED: starting a bus career shift must hide and pause the player while driving.")
		game_scene.queue_free()
		quit(1)
		return
	restored_driver_bus.call("end_career_driving")
	if not bool(restored_driver.visible) or not restored_driver.is_physics_processing() or not restored_driver.is_processing_unhandled_input() or restored_driver_bus.get("career_driver") != null or restored_driver_bus.get("career_camera") != null or game_scene.get_viewport().get_camera_3d() != previous_test_camera:
		push_error("MISSION CHECK FAILED: leaving a bus career shift must restore player visibility, movement, input and clear the temporary camera.")
		game_scene.queue_free()
		quit(1)
		return
	restored_driver_bus.queue_free()
	restored_driver.queue_free()
	previous_test_camera.queue_free()
	# A different bus must reject a player who is already riding, without taking another fare.
	var second_test_bus := AmbientCityBus.new()
	game_scene.add_child(second_test_bus)
	second_test_bus.set("stop_dwell_remaining", 3.5)
	if bool(second_test_bus.call("board_player", player)) or int(player.get("cash_balance")) != test_cash - 10 or second_test_bus.get("passenger_player") != null or player.get("riding_city_bus") != feeder_bus:
		push_error("MISSION CHECK FAILED: a second city bus must reject an already-boarded player without charging another fare or changing the active ride.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	second_test_bus.queue_free()
	# A second boarding attempt must not charge twice while already aboard.
	if bool(feeder_bus.call("board_player", player)) or int(player.get("cash_balance")) != test_cash - 10:
		push_error("MISSION CHECK FAILED: an already-boarded player must not be charged a second bus fare.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	# Disembarking is only allowed at a stop; travelling must preserve the ride state.
	feeder_bus.set("stop_dwell_remaining", 0.0)
	if bool(feeder_bus.call("disembark_player")) or not bool(player.get("is_on_city_bus")) or feeder_bus.get("passenger_player") != player:
		push_error("MISSION CHECK FAILED: Route 02 must reject disembarking between stops without clearing passenger state.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	feeder_bus.set("stop_dwell_remaining", 3.5)
	if not bool(feeder_bus.call("disembark_player")):
		push_error("MISSION CHECK FAILED: the player must be able to disembark Route 02 while the bus is stopped.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	if bool(player.get("is_on_city_bus")) or player.get("riding_city_bus") != null or feeder_bus.get("passenger_player") != null:
		push_error("MISSION CHECK FAILED: disembarking must clear both player and bus passenger state.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	if int(player.get("cash_balance")) != test_cash - 10:
		push_error("MISSION CHECK FAILED: disembarking must not refund the already-used bus fare.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	# Batch 02: vehicle entry is exclusive, and exiting restores the original player state and camera.
	var original_world_camera := game_scene.get_viewport().get_camera_3d()
	var original_mouse_mode := Input.mouse_mode
	var first_vehicle := CityVehicle.new()
	if first_vehicle.get("front_headlights") == null:
		push_error("MISSION CHECK FAILED: player vehicles must expose front headlight beams.")
		game_scene.queue_free()
		quit(1)
		return
	var second_vehicle := CityVehicle.new()
	game_scene.add_child(first_vehicle)
	first_vehicle.call("set_night_factor", 1.0)
	var player_headlight_beams: Array = first_vehicle.get("front_headlights")
	if player_headlight_beams.size() != 2 or float((player_headlight_beams[0] as SpotLight3D).light_energy) < 1.9:
		push_error("MISSION CHECK FAILED: player vehicle headlights must illuminate at night.")
		game_scene.queue_free()
		quit(1)
		return
	var player_headlight_materials: Array = first_vehicle.get("headlight_materials")
	if player_headlight_beams.size() != 2 or player_headlight_materials.is_empty():
		push_error("MISSION CHECK FAILED: both player headlight beams and their emissive lamp material must be available.")
		game_scene.queue_free()
		quit(1)
		return
	for headlight_beam in player_headlight_beams:
		if not is_equal_approx(float((headlight_beam as SpotLight3D).light_energy), 2.0):
			push_error("MISSION CHECK FAILED: both front headlight beams must reach full night brightness.")
			game_scene.queue_free()
			quit(1)
			return
	if not is_equal_approx(float((player_headlight_materials[0] as StandardMaterial3D).emission_energy_multiplier), 1.6):
		push_error("MISSION CHECK FAILED: headlamp lenses must glow at full night brightness.")
		game_scene.queue_free()
		quit(1)
		return
	first_vehicle.call("set_night_factor", 0.0)
	if not is_zero_approx(float((player_headlight_beams[0] as SpotLight3D).light_energy)):
		push_error("MISSION CHECK FAILED: player vehicle headlights must switch off in daylight.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_zero_approx(float((player_headlight_materials[0] as StandardMaterial3D).emission_energy_multiplier)):
		push_error("MISSION CHECK FAILED: headlamp lens glow must switch off in daylight.")
		game_scene.queue_free()
		quit(1)
		return
	first_vehicle.call("set_night_factor", 1.5)
	for headlight_beam in player_headlight_beams:
		if not is_equal_approx(float((headlight_beam as SpotLight3D).light_energy), 2.0):
			push_error("MISSION CHECK FAILED: headlight brightness must clamp safely above full night intensity.")
			game_scene.queue_free()
			quit(1)
			return
	first_vehicle.call("set_night_factor", 1.0)
	game_scene.add_child(second_vehicle)
	if not bool(first_vehicle.call("enter_driver", player)) or bool(player.visible) or player.is_physics_processing():
		push_error("MISSION CHECK FAILED: a valid player must enter an available city vehicle and pause on-foot controls.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	if bool(second_vehicle.call("enter_driver", player)) or second_vehicle.get("driver") != null or first_vehicle.get("driver") != player:
		push_error("MISSION CHECK FAILED: a player must not occupy two city vehicle driver seats at once.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	first_vehicle.call("exit_driver")
	if not bool(player.visible) or not player.is_physics_processing() or not player.is_processing_unhandled_input() or first_vehicle.get("driver") != null or game_scene.get_viewport().get_camera_3d() != original_world_camera or Input.mouse_mode != original_mouse_mode:
		push_error("MISSION CHECK FAILED: exiting a city vehicle must restore player controls, the original camera and the previous mouse mode.")
		player.set("cash_balance", original_cash)
		player.call("save_now")
		game_scene.queue_free()
		quit(1)
		return
	first_vehicle.queue_free()
	second_vehicle.queue_free()
	# Removing a vehicle driver unexpectedly must also restore the previous camera and input state.
	var abandoned_vehicle := CityVehicle.new()
	game_scene.add_child(abandoned_vehicle)
	var abandoned_vehicle_driver := CharacterBody3D.new()
	game_scene.add_child(abandoned_vehicle_driver)
	var abandoned_vehicle_camera := Camera3D.new()
	game_scene.add_child(abandoned_vehicle_camera)
	abandoned_vehicle_camera.make_current()
	var mouse_mode_before_abandonment := Input.mouse_mode
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	if not bool(abandoned_vehicle.call("enter_driver", abandoned_vehicle_driver)):
		push_error("MISSION CHECK FAILED: a valid temporary driver must be able to enter an available city vehicle.")
		game_scene.queue_free()
		quit(1)
		return
	abandoned_vehicle_driver.free()
	abandoned_vehicle.call("_physics_process", 0.016)
	if abandoned_vehicle.get("driver") != null or bool(abandoned_vehicle.get("driver_session_active")) or game_scene.get_viewport().get_camera_3d() != abandoned_vehicle_camera or Input.mouse_mode != Input.MOUSE_MODE_VISIBLE or not is_zero_approx(float(abandoned_vehicle.get("speed"))):
		push_error("MISSION CHECK FAILED: a removed city vehicle driver must release the driver session, restore camera and mouse state, and stop the vehicle.")
		game_scene.queue_free()
		quit(1)
		return
	abandoned_vehicle.queue_free()
	abandoned_vehicle_camera.queue_free()
	Input.mouse_mode = mouse_mode_before_abandonment
	player.set("cash_balance", original_cash)
	player.call("save_now")
	# Batch 04: non-stackable equipment must stay single-count, and damaged inventory saves are sanitized.
	var inventory_manager := get_first_node_in_group("world_inventory")
	if not is_instance_valid(inventory_manager):
		push_error("MISSION CHECK FAILED: the world inventory manager must be available for economy integrity checks.")
		game_scene.queue_free()
		quit(1)
		return
	var original_inventory: Dictionary = inventory_manager.get("inventory").duplicate(true)
	var original_purchased_once: Dictionary = inventory_manager.get("purchased_once").duplicate(true)
	var original_redeemed_cheats: Dictionary = inventory_manager.get("redeemed_cheats").duplicate(true)
	var original_equipped_items: Dictionary = inventory_manager.get("equipped_items").duplicate(true)
	inventory_manager.set("inventory", {})
	if bool(inventory_manager.call("add_item", "toolkit_basic", 2)):
		push_error("MISSION CHECK FAILED: non-stackable equipment must reject multi-item reward quantities.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(inventory_manager.call("add_item", "toolkit_basic", 1)) or bool(inventory_manager.call("add_item", "toolkit_basic", 1)) or int(inventory_manager.call("get_quantity", "toolkit_basic")) != 1:
		push_error("MISSION CHECK FAILED: non-stackable equipment must allow only one owned copy.")
		game_scene.queue_free()
		quit(1)
		return
	if bool(inventory_manager.call("purchase", "toolkit_basic", 2)) or int(inventory_manager.call("get_quantity", "toolkit_basic")) != 1:
		push_error("MISSION CHECK FAILED: shop purchases must reject multi-quantity orders for non-stackable equipment.")
		game_scene.queue_free()
		quit(1)
		return
	inventory_manager.set("inventory", {
		"toolkit_basic": 6,
		"snack_banana": 7,
		"snack_tea": -3,
		"unknown_item_id": 4
	})
	inventory_manager.set("equipped_items", {
		"weapon": "snack_tea",
		"clothing": "outfit_market_day",
		"equipment": "toolkit_basic",
		"unexpected_slot": "weapon_coastline_9"
	})
	inventory_manager.call("_sanitize_inventory_state")
	var cleaned_inventory: Dictionary = inventory_manager.get("inventory")
	var cleaned_equipped: Dictionary = inventory_manager.get("equipped_items")
	if int(cleaned_inventory.get("toolkit_basic", 0)) != 1 or int(cleaned_inventory.get("snack_banana", 0)) != 7 or cleaned_inventory.has("snack_tea") or cleaned_inventory.has("unknown_item_id"):
		push_error("MISSION CHECK FAILED: inventory save sanitation must discard invalid entries and cap non-stackable quantities at one.")
		game_scene.queue_free()
		quit(1)
		return
	if str(cleaned_equipped.get("equipment", "")) != "toolkit_basic" or str(cleaned_equipped.get("weapon", "")) != "" or str(cleaned_equipped.get("clothing", "")) != "" or cleaned_equipped.has("unexpected_slot"):
		push_error("MISSION CHECK FAILED: saved equipment slots must only reference owned items in the matching category.")
		game_scene.queue_free()
		quit(1)
		return
	inventory_manager.set("inventory", original_inventory)
	inventory_manager.set("purchased_once", original_purchased_once)
	inventory_manager.set("redeemed_cheats", original_redeemed_cheats)
	inventory_manager.set("equipped_items", original_equipped_items)
	inventory_manager.call("_save_inventory")
	# Batch 05: the city clock preserves fractional time and junction lights update only at phase changes.
	var original_clock_hours := float(game_scene.get("world_clock_hours"))
	var original_clock_accumulator := float(game_scene.get("world_clock_accumulator"))
	var original_signal_elapsed := float(game_scene.get("junction_signal_elapsed"))
	var original_signal_phase := int(game_scene.get("junction_signal_phase"))
	var junction_lamps: Array = game_scene.get("junction_signal_lamps")
	if junction_lamps.is_empty():
		push_error("MISSION CHECK FAILED: the main junction must build its signal lamps.")
		game_scene.queue_free()
		quit(1)
		return
	game_scene.set("junction_signal_elapsed", 0.0)
	game_scene.set("junction_signal_phase", -1)
	game_scene.call("_update_junction_signal_lights", 0.1)
	var steady_signal_phase := int(game_scene.get("junction_signal_phase"))
	var first_signal_material := junction_lamps[0].get("material") as StandardMaterial3D
	var steady_signal_energy := first_signal_material.emission_energy_multiplier
	game_scene.call("_update_junction_signal_lights", 0.1)
	if int(game_scene.get("junction_signal_phase")) != steady_signal_phase or not is_equal_approx(first_signal_material.emission_energy_multiplier, steady_signal_energy):
		push_error("MISSION CHECK FAILED: junction signal lamps must remain stable while their phase is unchanged.")
		game_scene.queue_free()
		quit(1)
		return
	game_scene.set("junction_signal_elapsed", 8.9)
	game_scene.set("junction_signal_phase", 0)
	game_scene.call("_update_junction_signal_lights", 0.2)
	if int(game_scene.get("junction_signal_phase")) != 1:
		push_error("MISSION CHECK FAILED: junction signal lamps must advance when the eastbound phase changes to amber.")
		game_scene.queue_free()
		quit(1)
		return
	game_scene.set("world_clock_hours", 12.0)
	game_scene.set("world_clock_accumulator", 0.9)
	game_scene.call("_process", 2.2)
	if not is_equal_approx(float(game_scene.get("world_clock_hours")), 12.0 + 3.1 / 60.0) or not is_equal_approx(float(game_scene.get("world_clock_accumulator")), 0.1):
		push_error("MISSION CHECK FAILED: the in-game clock must preserve leftover fractional seconds after multi-second frames.")
		game_scene.queue_free()
		quit(1)
		return
	game_scene.set("world_clock_hours", original_clock_hours)
	game_scene.set("world_clock_accumulator", original_clock_accumulator)
	game_scene.set("junction_signal_elapsed", original_signal_elapsed)
	game_scene.set("junction_signal_phase", original_signal_phase)
	game_scene.call("_update_junction_signal_lights", 0.0)
	game_scene.call("_update_world_lighting", true)
	# Batch 06: malformed world progression data is sanitized before it can affect unlocks or home spawns.
	var progression_manager := get_first_node_in_group("world_progression")
	if not is_instance_valid(progression_manager):
		push_error("MISSION CHECK FAILED: world progression must be available for save integrity checks.")
		game_scene.queue_free()
		quit(1)
		return
	var saved_reputation_state := int(progression_manager.get("reputation"))
	var saved_relationship_state: Dictionary = progression_manager.get("npc_relationships").duplicate(true)
	var saved_flags_state: Dictionary = progression_manager.get("world_flags").duplicate(true)
	var saved_discoveries_state: Array = progression_manager.get("discovered_secrets").duplicate()
	var saved_properties_state: Array = progression_manager.get("owned_properties").duplicate()
	var saved_vehicles_state: Array = progression_manager.get("owned_vehicles").duplicate()
	var saved_events_state: Array = progression_manager.get("completed_city_events").duplicate()
	var saved_style_state: Dictionary = progression_manager.get("player_style").duplicate(true)
	var saved_current_home_state := str(progression_manager.get("current_home_id"))
	var saved_spawns_state: Dictionary = progression_manager.get("home_spawn_positions").duplicate(true)
	var saved_themes_state: Dictionary = progression_manager.get("home_themes").duplicate(true)
	progression_manager.set("reputation", 25000)
	progression_manager.set("npc_relationships", {"Maya": 250, "Ravi": -180, "BadValue": "not numeric", " ": 20})
	progression_manager.set("world_flags", {"harbour_unlocked": true, "invalid_flag": "yes", " ": false})
	var test_discoveries: Array[String] = ["harbour_log", "", "harbour_log"]
	var test_owned_properties: Array[String] = ["home_marina", "home_marina", ""]
	var test_owned_vehicles: Array[String] = ["marina_sedan", "marina_sedan", ""]
	var test_completed_events: Array[String] = ["onam_festival", "onam_festival", ""]
	progression_manager.set("discovered_secrets", test_discoveries)
	progression_manager.set("owned_properties", test_owned_properties)
	progression_manager.set("owned_vehicles", test_owned_vehicles)
	progression_manager.set("completed_city_events", test_completed_events)
	var unsupported_style_object := Node.new()
	progression_manager.set("player_style", {"active_bus_career": true, "": "invalid key", "unsupported_object": unsupported_style_object})
	progression_manager.set("current_home_id", "unowned_home")
	progression_manager.set("home_spawn_positions", {
		"home_marina": [10.0, 0.0, 25.0],
		"bad_shape": [1.0, 2.0],
		"bad_type": [1.0, "not a coordinate", 3.0],
		"bad_range": [2501.0, 0.0, 0.0]
	})
	progression_manager.set("home_themes", {"home_marina": 8, "bad_theme": "blue"})
	progression_manager.call("_sanitize_progression_state")
	unsupported_style_object.free()
	var clean_relationships: Dictionary = progression_manager.get("npc_relationships")
	var clean_flags: Dictionary = progression_manager.get("world_flags")
	var clean_spawns: Dictionary = progression_manager.get("home_spawn_positions")
	var clean_themes: Dictionary = progression_manager.get("home_themes")
	if int(progression_manager.get("reputation")) != 10000 or int(clean_relationships.get("Maya", 0)) != 100 or int(clean_relationships.get("Ravi", 0)) != -100 or clean_relationships.has("BadValue") or clean_relationships.has(" "):
		push_error("MISSION CHECK FAILED: world progression reputation and NPC relationship values must be range-checked and sanitized.")
		game_scene.queue_free()
		quit(1)
		return
	if clean_flags.size() != 1 or clean_flags.get("harbour_unlocked") != true:
		push_error("MISSION CHECK FAILED: saved world unlock flags must discard malformed keys and non-boolean values.")
		game_scene.queue_free()
		quit(1)
		return
	var clean_discoveries: Array = progression_manager.get("discovered_secrets")
	var clean_properties: Array = progression_manager.get("owned_properties")
	var clean_vehicles: Array = progression_manager.get("owned_vehicles")
	var clean_events: Array = progression_manager.get("completed_city_events")
	if clean_discoveries.size() != 1 or str(clean_discoveries[0]) != "harbour_log" or clean_properties.size() != 1 or str(clean_properties[0]) != "home_marina" or clean_vehicles.size() != 1 or str(clean_vehicles[0]) != "marina_sedan" or clean_events.size() != 1 or str(clean_events[0]) != "onam_festival":
		push_error("MISSION CHECK FAILED: discoveries, owned assets and completed events must remove empty and duplicate save entries. Got %s | %s | %s | %s" % [str(clean_discoveries), str(clean_properties), str(clean_vehicles), str(clean_events)])
		game_scene.queue_free()
		quit(1)
		return
	if progression_manager.get("current_home_id") != "" or not clean_spawns.has("home_marina") or clean_spawns.size() != 1 or int(clean_themes.get("home_marina", -1)) != 2 or clean_themes.size() != 1:
		push_error("MISSION CHECK FAILED: home save data must reject unowned homes, invalid spawn coordinates and malformed themes.")
		game_scene.queue_free()
		quit(1)
		return
	if progression_manager.get("player_style") != {"active_bus_career": true}:
		push_error("MISSION CHECK FAILED: player style saves must retain supported values and discard invalid keys or objects.")
		game_scene.queue_free()
		quit(1)
		return
	progression_manager.set("reputation", saved_reputation_state)
	progression_manager.set("npc_relationships", saved_relationship_state)
	progression_manager.set("world_flags", saved_flags_state)
	progression_manager.set("discovered_secrets", saved_discoveries_state)
	progression_manager.set("owned_properties", saved_properties_state)
	progression_manager.set("owned_vehicles", saved_vehicles_state)
	progression_manager.set("completed_city_events", saved_events_state)
	progression_manager.set("player_style", saved_style_state)
	progression_manager.set("current_home_id", saved_current_home_state)
	progression_manager.set("home_spawn_positions", saved_spawns_state)
	progression_manager.set("home_themes", saved_themes_state)
	# Batch 07: weapons, armour, player health, consumables and practice targets form a working gameplay loop.
	var combat_original_health := float(player.get("health"))
	var combat_original_stamina := float(player.get("sprint_stamina"))
	var combat_original_armour := float(player.get("armour_rating"))
	var combat_original_weapon := str(player.get("equipped_weapon_id"))
	var combat_original_loaded := int(player.get("loaded_ammo"))
	var combat_original_reserve := int(player.get("reserve_ammo"))
	var combat_original_inventory: Dictionary = inventory_manager.get("inventory").duplicate(true)
	var combat_original_equipped: Dictionary = inventory_manager.get("equipped_items").duplicate(true)

	player.set("health", 60.0)
	player.set("sprint_stamina", 40.0)
	if not bool(inventory_manager.call("add_item", "snack_banana", 1)) or not bool(inventory_manager.call("use_item", "snack_banana")):
		push_error("MISSION CHECK FAILED: food inventory items must be consumable through the inventory manager.")
		game_scene.queue_free()
		quit(1)
		return
	if float(player.get("sprint_stamina")) <= 40.0 or int(inventory_manager.call("get_quantity", "snack_banana")) != 0:
		push_error("MISSION CHECK FAILED: using a banana must restore stamina and consume exactly one item.")
		game_scene.queue_free()
		quit(1)
		return

	if not bool(inventory_manager.call("add_item", "armor_coastal_vest", 1)) or not bool(inventory_manager.call("equip_item", "armor_coastal_vest")):
		push_error("MISSION CHECK FAILED: the coastal protective vest must be purchasable, owned and equippable.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_equal_approx(float(player.get("armour_rating")), 0.35):
		push_error("MISSION CHECK FAILED: equipping the coastal vest must activate its configured protection.")
		game_scene.queue_free()
		quit(1)
		return
	player.call("take_damage", 40.0, null)
	if not is_equal_approx(float(player.get("health")), 34.0):
		push_error("MISSION CHECK FAILED: protective armour must reduce incoming damage by the configured amount.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(inventory_manager.call("add_item", "first_aid_kit", 1)) or not bool(inventory_manager.call("use_item", "first_aid_kit")):
		push_error("MISSION CHECK FAILED: first-aid kits must restore player health and be consumed.")
		game_scene.queue_free()
		quit(1)
		return
	if float(player.get("health")) <= 34.0:
		push_error("MISSION CHECK FAILED: a first-aid kit must restore lost player health.")
		game_scene.queue_free()
		quit(1)
		return

	if not bool(inventory_manager.call("add_item", "weapon_coastline_9", 1)) or not bool(inventory_manager.call("equip_item", "weapon_coastline_9")):
		push_error("MISSION CHECK FAILED: the Coastline-9 must be available through the equipment shop and equip correctly.")
		game_scene.queue_free()
		quit(1)
		return
	if int(player.call("_get_weapon_magazine_size")) != 12:
		push_error("MISSION CHECK FAILED: the Coastline-9 must load its configured magazine capacity.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(inventory_manager.call("add_item", "ammo_light", 1)) or not bool(player.call("reload_weapon")):
		push_error("MISSION CHECK FAILED: a light-ammo pack must reload the equipped firearm.")
		game_scene.queue_free()
		quit(1)
		return
	if int(player.get("loaded_ammo")) != 12:
		push_error("MISSION CHECK FAILED: reloading the Coastline-9 must fill its twelve-round magazine.")
		game_scene.queue_free()
		quit(1)
		return
	var combat_target := StaticBody3D.new()
	combat_target.set_script(load("res://scripts/combat_target.gd"))
	combat_target.set("target_name", "Mission Test Target")
	game_scene.add_child(combat_target)
	await process_frame
	if not bool(player.call("_apply_weapon_damage", combat_target, 24.0)) or not is_equal_approx(float(combat_target.get("health")), 76.0):
		push_error("MISSION CHECK FAILED: weapon damage must reach valid combat targets and reduce their health.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(combat_target.call("take_damage", 100.0, player)) or not bool(combat_target.get("is_destroyed")) or int(combat_target.get("collision_layer")) != 0:
		push_error("MISSION CHECK FAILED: a defeated combat target must enter its temporary disabled state.")
		game_scene.queue_free()
		quit(1)
		return
	combat_target.call("_process", float(combat_target.get("respawn_delay")) + 0.1)
	if bool(combat_target.get("is_destroyed")) or not bool(combat_target.visible) or not is_equal_approx(float(combat_target.get("health")), float(combat_target.get("max_health"))):
		push_error("MISSION CHECK FAILED: practice targets must respawn at full integrity after their cooldown.")
		game_scene.queue_free()
		quit(1)
		return
	combat_target.queue_free()
	player.set("health", combat_original_health)
	player.set("sprint_stamina", combat_original_stamina)
	player.set("armour_rating", combat_original_armour)
	player.set("equipped_weapon_id", combat_original_weapon)
	player.set("loaded_ammo", combat_original_loaded)
	player.set("reserve_ammo", combat_original_reserve)
	inventory_manager.set("inventory", combat_original_inventory)
	inventory_manager.set("equipped_items", combat_original_equipped)
	inventory_manager.call("_save_inventory")
	for saved_slot in ["weapon", "armor", "clothing", "equipment"]:
		var saved_item_id := str(combat_original_equipped.get(saved_slot, ""))
		if saved_item_id.is_empty():
			if saved_slot == "weapon":
				player.set("equipped_weapon_id", "")
				player.call("apply_equipped_item", "weapon", "")
			elif saved_slot == "armor":
				player.call("apply_equipped_item", "armor", "")
		else:
			player.call("apply_equipped_item", saved_slot, saved_item_id)
	player.call("save_now")
	# Batch 13: fire through the real camera ray, enforce the fire cooldown and refill a partially used magazine.
	var live_fire_original_inventory: Dictionary = inventory_manager.get("inventory").duplicate(true)
	var live_fire_original_equipped: Dictionary = inventory_manager.get("equipped_items").duplicate(true)
	var live_fire_original_weapon := str(player.get("equipped_weapon_id"))
	var live_fire_original_loaded := int(player.get("loaded_ammo"))
	var live_fire_original_reserve := int(player.get("reserve_ammo"))
	if int(inventory_manager.call("get_quantity", "weapon_coastline_9")) <= 0:
		if not bool(inventory_manager.call("add_item", "weapon_coastline_9", 1)):
			push_error("MISSION CHECK FAILED: live-fire setup must be able to prepare the starter Coastline-9.")
			game_scene.queue_free()
			quit(1)
			return
	if not bool(inventory_manager.call("equip_item", "weapon_coastline_9")):
		push_error("MISSION CHECK FAILED: live-fire setup must equip the starter Coastline-9.")
		game_scene.queue_free()
		quit(1)
		return
	player.set("loaded_ammo", 0)
	player.set("reserve_ammo", 0)
	if int(inventory_manager.call("get_quantity", "ammo_light")) <= 0:
		if not bool(inventory_manager.call("add_item", "ammo_light", 1)):
			push_error("MISSION CHECK FAILED: live-fire setup must stock a light-ammo pack.")
			game_scene.queue_free()
			quit(1)
			return
	if not bool(player.call("reload_weapon")) or int(player.get("loaded_ammo")) != 12:
		push_error("MISSION CHECK FAILED: live-fire setup must fill the Coastline-9 from a stocked light-ammo pack.")
		game_scene.queue_free()
		quit(1)
		return

	var live_fire_target := StaticBody3D.new()
	live_fire_target.name = "LiveFireRegressionTarget"
	live_fire_target.set_script(load("res://scripts/combat_target.gd"))
	live_fire_target.set("target_name", "Live Fire Regression Target")
	game_scene.add_child(live_fire_target)
	await physics_frame
	var shot_camera := game_scene.get_viewport().get_camera_3d()
	if not is_instance_valid(shot_camera):
		push_error("MISSION CHECK FAILED: real weapon firing requires an active third-person camera.")
		game_scene.queue_free()
		quit(1)
		return
	# Use an isolated active camera above the map; the player's spring arm remains untouched.
	var original_weapon_camera := game_scene.get_viewport().get_camera_3d()
	var isolated_weapon_camera := Camera3D.new()
	isolated_weapon_camera.name = "MissionWeaponTestCamera"
	game_scene.add_child(isolated_weapon_camera)
	isolated_weapon_camera.global_position = Vector3(1000.0, 30.0, 1000.0)
	isolated_weapon_camera.look_at(Vector3(1000.0, 30.0, 900.0), Vector3.UP)
	isolated_weapon_camera.make_current()
	await physics_frame
	var shot_direction: Vector3 = -isolated_weapon_camera.global_basis.z.normalized()
	live_fire_target.global_position = isolated_weapon_camera.global_position + shot_direction * 4.5 - Vector3(0.0, 1.0, 0.0)
	await physics_frame
	var verification_ray := PhysicsRayQueryParameters3D.create(
		isolated_weapon_camera.global_position,
		isolated_weapon_camera.global_position + shot_direction * 75.0
	)
	verification_ray.exclude = [player.get_rid()]
	var verification_hit: Dictionary = game_scene.get_world_3d().direct_space_state.intersect_ray(verification_ray)
	if verification_hit.is_empty() or verification_hit.get("collider") != live_fire_target:
		var blocker := "no collider" if verification_hit.is_empty() else str(verification_hit.get("collider"))
		push_error("MISSION CHECK FAILED: isolated weapon-test camera must have a clear ray to the live-fire target; first hit was %s." % blocker)
		game_scene.queue_free()
		quit(1)
		return
	player.set("weapon_fire_cooldown", 0.0)
	var ammo_before_live_shot := int(player.get("loaded_ammo"))
	if not bool(player.call("fire_equipped_weapon")) or int(player.get("loaded_ammo")) != ammo_before_live_shot - 1 or not is_equal_approx(float(live_fire_target.get("health")), 76.0):
		push_error("MISSION CHECK FAILED: firing the equipped Coastline-9 must raycast from the active camera, consume one round and damage the practice target. Ammo %d → %d; target health %.1f." % [ammo_before_live_shot, int(player.get("loaded_ammo")), float(live_fire_target.get("health"))])
		game_scene.queue_free()
		quit(1)
		return
	var ammo_after_live_shot := int(player.get("loaded_ammo"))
	if bool(player.call("fire_equipped_weapon")) or int(player.get("loaded_ammo")) != ammo_after_live_shot:
		push_error("MISSION CHECK FAILED: the weapon fire cooldown must prevent repeated shots in the same firing window.")
		game_scene.queue_free()
		quit(1)
		return
	player.set("weapon_fire_cooldown", 0.0)
	if not bool(player.call("fire_equipped_weapon")) or not is_equal_approx(float(live_fire_target.get("health")), 52.0):
		push_error("MISSION CHECK FAILED: the equipped firearm must fire again after its cooldown.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(player.call("reload_weapon")) or int(player.get("loaded_ammo")) != 12:
		push_error("MISSION CHECK FAILED: reloading a partially used magazine must restore the full Coastline-9 magazine from reserve rounds.")
		game_scene.queue_free()
		quit(1)
		return
	player.set("loaded_ammo", 0)
	player.set("reserve_ammo", 0)
	if bool(player.call("reload_weapon")):
		push_error("MISSION CHECK FAILED: reloading without reserve rounds or inventory ammunition must fail.")
		game_scene.queue_free()
		quit(1)
		return
	if is_instance_valid(original_weapon_camera):
		original_weapon_camera.make_current()
	isolated_weapon_camera.queue_free()
	live_fire_target.queue_free()
	player.set("equipped_weapon_id", live_fire_original_weapon)
	player.set("loaded_ammo", live_fire_original_loaded)
	player.set("reserve_ammo", live_fire_original_reserve)
	inventory_manager.set("inventory", live_fire_original_inventory)
	inventory_manager.set("equipped_items", live_fire_original_equipped)
	inventory_manager.call("_save_inventory")
	if live_fire_original_weapon.is_empty():
		player.call("apply_equipped_item", "weapon", "")
	else:
		player.call("apply_equipped_item", "weapon", live_fire_original_weapon)
	player.call("save_now")
	await physics_frame

	# Batch 09: seven of ten new residential buildings have working entrances and furnished, usable homes.
	var residential_buildings := get_nodes_in_group("residential_buildings")
	var residential_entries := get_nodes_in_group("residential_enterable")
	var residential_interiors := get_nodes_in_group("residential_interiors")
	var residential_amenities := get_nodes_in_group("residential_amenities")
	if residential_buildings.size() != 10 or residential_entries.size() != 7 or residential_interiors.size() != 7 or residential_amenities.size() != 49:
		push_error("MISSION CHECK FAILED: the residential quarter must contain ten homes, seven entrances, seven interiors and seven sets of seven amenities.")
		game_scene.queue_free()
		quit(1)
		return
	var residence_player_original_position: Vector3 = player.global_position
	var first_residence_door := game_scene.find_child("ResidentialBuilding_01_Entrance", true, false)
	var first_residence_exit := game_scene.find_child("ResidentialBuilding_01_Exit", true, false)
	var first_residence_door_target: Vector3 = first_residence_door.get("destination_position")
	var first_residence_exit_target: Vector3 = first_residence_exit.get("return_position")
	first_residence_door.call("interact")
	if player.global_position.distance_to(first_residence_door_target) > 0.5:
		push_error("MISSION CHECK FAILED: a residential entrance must place the player inside its own home.")
		game_scene.queue_free()
		quit(1)
		return
	first_residence_exit.call("interact")
	if player.global_position.distance_to(first_residence_exit_target) > 0.5:
		push_error("MISSION CHECK FAILED: the residential exit must return the player to the matching street entrance.")
		game_scene.queue_free()
		quit(1)
		return
	player.global_position = residence_player_original_position
	var first_kitchen := game_scene.find_child("ResidentialBuilding_01_Kitchen", true, false)
	var first_shower := game_scene.find_child("ResidentialBuilding_01_Shower", true, false)
	var home_test_inventory: Dictionary = inventory_manager.get("inventory").duplicate(true)
	var home_test_health := float(player.get("health"))
	var home_test_stamina := float(player.get("sprint_stamina"))
	var home_test_hygiene := float(player.get("hygiene"))
	inventory_manager.set("inventory", {})
	player.set("health", 60.0)
	player.set("sprint_stamina", 20.0)
	player.set("hygiene", 40.0)
	if not bool(inventory_manager.call("add_item", "meal_coconut_rice", 1)):
		push_error("MISSION CHECK FAILED: the residential kitchen test requires a stocked meal.")
		game_scene.queue_free()
		quit(1)
		return
	first_kitchen.call("interact")
	if float(player.get("health")) <= 60.0 or float(player.get("sprint_stamina")) <= 20.0 or int(inventory_manager.call("get_quantity", "meal_coconut_rice")) != 0:
		push_error("MISSION CHECK FAILED: residential kitchen use must consume a stocked meal and restore player needs.")
		game_scene.queue_free()
		quit(1)
		return
	first_shower.call("interact")
	if not is_equal_approx(float(player.get("hygiene")), 100.0):
		push_error("MISSION CHECK FAILED: residential shower use must restore hygiene.")
		game_scene.queue_free()
		quit(1)
		return
	player.set("health", home_test_health)
	player.set("sprint_stamina", home_test_stamina)
	player.set("hygiene", home_test_hygiene)
	inventory_manager.set("inventory", home_test_inventory)
	inventory_manager.call("_save_inventory")
	player.call("save_now")
	var manager := get_first_node_in_group("story_manager")
	if not is_instance_valid(manager):
		push_error("MISSION CHECK FAILED: StoryMissionManager did not register.")
		game_scene.queue_free()
		quit(1)
		return
	# Batch 10: dealership purchases create fully driveable owned vehicles and survive city re-entry.
	var vehicle_progression := get_first_node_in_group("world_progression")
	var old_test_cash := int(player.get("cash_balance"))
	var old_vehicle_ownership: Array = vehicle_progression.get("owned_vehicles").duplicate()
	var old_vehicle_position: Vector3 = player.global_position
	var old_vehicle_visible := bool(player.visible)
	var old_vehicle_physics := player.is_physics_processing()
	var old_vehicle_input := player.is_processing_unhandled_input()
	player.set("cash_balance", 30000)
	if not bool(vehicle_progression.call("purchase_vehicle", "east_harbour_hatch", 18000)) or int(player.get("cash_balance")) != 12000 or not bool(vehicle_progression.call("owns_vehicle", "east_harbour_hatch")):
		push_error("MISSION CHECK FAILED: buying the Harbour Hatch must deduct its price and save the vehicle ownership record.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(game_scene.call("spawn_owned_vehicle", "east_harbour_hatch")):
		push_error("MISSION CHECK FAILED: a purchased Harbour Hatch must spawn into the city.")
		game_scene.queue_free()
		quit(1)
		return
	var purchased_hatch := game_scene.find_child("OwnedVehicle_east_harbour_hatch", true, false) as CharacterBody3D
	if not is_instance_valid(purchased_hatch) or purchased_hatch.get("vehicle_id") != "east_harbour_hatch" or not purchased_hatch.is_in_group("city_vehicle") or not is_instance_valid(purchased_hatch.get_node_or_null("VehicleBody")):
		push_error("MISSION CHECK FAILED: a spawned owned vehicle must have the drive controller, unique save ID, city vehicle group and visible vehicle body.")
		game_scene.queue_free()
		quit(1)
		return
	var city_vehicle_count := get_nodes_in_group("city_vehicle").size()
	if not bool(game_scene.call("spawn_owned_vehicle", "east_harbour_hatch")) or get_nodes_in_group("city_vehicle").size() != city_vehicle_count:
		push_error("MISSION CHECK FAILED: requesting an owned vehicle already in the city must not create duplicate cars.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(purchased_hatch.call("enter_driver", player)) or bool(player.visible) or purchased_hatch.get("driver") != player:
		push_error("MISSION CHECK FAILED: the purchased Harbour Hatch must support normal player vehicle entry.")
		game_scene.queue_free()
		quit(1)
		return
	purchased_hatch.call("exit_driver")
	if not bool(player.visible) or not player.is_physics_processing() or not player.is_processing_unhandled_input() or purchased_hatch.get("driver") != null:
		push_error("MISSION CHECK FAILED: exiting a purchased vehicle must restore player visibility and controls.")
		game_scene.queue_free()
		quit(1)
		return
	player.set("cash_balance", old_test_cash)
	vehicle_progression.set("owned_vehicles", old_vehicle_ownership)
	vehicle_progression.call("_save_state")
	player.set("global_position", old_vehicle_position)
	player.set("visible", old_vehicle_visible)
	player.set_physics_process(old_vehicle_physics)
	player.set_process_unhandled_input(old_vehicle_input)
	purchased_hatch.free()
	# Batch 13: pause menu provides an accessible controls guide and saves the full game state.
	var pause_menu := game_scene.find_child("PauseMenu", true, false)
	if not is_instance_valid(pause_menu) or not pause_menu.has_method("_open_help") or not pause_menu.has_method("_close_help"):
		push_error("MISSION CHECK FAILED: the PC game must provide the pause menu and controls/help screen.")
		game_scene.queue_free()
		quit(1)
		return
	var original_pause_state: bool = paused
	pause_menu.call("_open_help")
	var help_panel := pause_menu.get("help_panel") as PanelContainer
	var help_content := pause_menu.get("help_content") as Label
	if not is_instance_valid(help_panel) or not help_panel.visible or not is_instance_valid(help_content) or not help_content.text.contains("Left-click") or not help_content.text.contains("DRIVING") or not paused:
		push_error("MISSION CHECK FAILED: the help screen must explain combat, driving and pause controls while safely pausing the game.")
		game_scene.queue_free()
		quit(1)
		return
	pause_menu.call("_close_help")
	if not bool(pause_menu.get("root_panel").visible) or not paused:
		push_error("MISSION CHECK FAILED: closing the help screen must return to the paused game menu.")
		game_scene.queue_free()
		quit(1)
		return
	pause_menu.call("_set_paused", original_pause_state)
	# Batch 12: clear, overcast and rain transitions update lighting, rain particles and reflective street puddles.
	var original_weather_state := str(game_scene.get("weather_state"))
	var weather_audio: Node = root.get_node_or_null("AudioManager")
	if not is_instance_valid(weather_audio) or not is_instance_valid(weather_audio.get("rain_ambience_player")):
		push_error("MISSION CHECK FAILED: the audio manager must provide a dedicated looping monsoon rain ambience player.")
		game_scene.queue_free()
		quit(1)
		return
	var rain_system := game_scene.get("rain_particles") as CPUParticles3D
	var puddles: Array = game_scene.get("weather_puddles")
	var weather_surfaces := game_scene.get_tree().get_nodes_in_group("weather_response_surface")
	var road_weather_material := asphalt_surface.material_override as ShaderMaterial
	if weather_surfaces.size() < 8 or not is_instance_valid(road_weather_material) or not road_weather_material.shader.code.contains("wetness_amount"):
		push_error("MISSION CHECK FAILED: city asphalt and pavement must expose weather-responsive wet-surface shaders.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_instance_valid(rain_system) or rain_system.amount < 300 or puddles.size() != 8:
		push_error("MISSION CHECK FAILED: the city weather system must create CPU rain particles and eight road/residential puddles.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(game_scene.call("set_weather_state", "overcast")) or str(game_scene.get("weather_state")) != "overcast" or bool(rain_system.emitting):
		push_error("MISSION CHECK FAILED: overcast weather must soften the sky without enabling rain particles.")
		game_scene.queue_free()
		quit(1)
		return
	var weather_test_vehicles := game_scene.get_tree().get_nodes_in_group("city_vehicle")
	if weather_test_vehicles.is_empty():
		push_error("MISSION CHECK FAILED: at least one player vehicle must be available for wet-road handling tests.")
		game_scene.queue_free()
		quit(1)
		return
	var weather_test_vehicle: Node = weather_test_vehicles[0]
	if not weather_test_vehicle.has_method("get_wet_road_factor") or not is_equal_approx(float(weather_test_vehicle.call("get_wet_road_factor")), 0.96):
		push_error("MISSION CHECK FAILED: overcast weather must apply the subtle damp-road handling factor to city vehicles.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_equal_approx(float(road_weather_material.get_shader_parameter("wetness_amount")), 0.18):
		push_error("MISSION CHECK FAILED: overcast weather must apply a subtle damp sheen to city road surfaces.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(game_scene.call("set_weather_state", "rain")) or str(game_scene.get("weather_state")) != "rain" or not bool(rain_system.emitting):
		push_error("MISSION CHECK FAILED: monsoon weather must enable rain particles.")
		game_scene.queue_free()
		quit(1)
		return
	if not weather_test_vehicle.has_method("get_effective_braking") or not weather_test_vehicle.has_method("get_effective_lateral_grip"):
		push_error("MISSION CHECK FAILED: vehicle handling must expose consistent braking and lateral grip calculations.")
		game_scene.queue_free()
		quit(1)
		return
	# Restore clear weather before capturing the dry-road baseline; the preceding checks left the world in rain.
	if not bool(game_scene.call("set_weather_state", "clear")) or not is_equal_approx(float(weather_test_vehicle.call("get_wet_road_factor")), 1.0):
		push_error("MISSION CHECK FAILED: clear weather must restore the dry-road vehicle handling baseline.")
		game_scene.queue_free()
		quit(1)
		return
	var dry_braking := float(weather_test_vehicle.get("braking"))
	var dry_grip := float(weather_test_vehicle.call("get_effective_lateral_grip", 0.5, false))
	if not is_equal_approx(float(weather_test_vehicle.call("get_effective_braking")), dry_braking) or dry_grip <= 0.0:
		push_error("MISSION CHECK FAILED: clear-weather vehicle braking and grip must retain their dry-road baseline.")
		game_scene.queue_free()
		quit(1)
		return
	if not bool(game_scene.call("set_weather_state", "rain")):
		push_error("MISSION CHECK FAILED: monsoon weather must remain selectable after the dry-road baseline check.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_equal_approx(float(weather_test_vehicle.call("get_wet_road_factor")), 0.84):
		push_error("MISSION CHECK FAILED: monsoon rain must reduce vehicle grip and braking response modestly.")
		game_scene.queue_free()
		quit(1)
		return
	var rain_braking := float(weather_test_vehicle.call("get_effective_braking"))
	var rain_grip := float(weather_test_vehicle.call("get_effective_lateral_grip", 0.5, false))
	if not is_equal_approx(rain_braking, dry_braking * 0.84) or not is_equal_approx(rain_grip, dry_grip * 0.84):
		push_error("MISSION CHECK FAILED: rain must apply the same controlled 16 percent reduction to braking response and lateral grip.")
		game_scene.queue_free()
		quit(1)
		return
	if float(weather_audio.get("weather_ambience_target_db")) > -30.0:
		push_error("MISSION CHECK FAILED: monsoon weather must fade in the dedicated rain ambience.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_equal_approx(float(road_weather_material.get_shader_parameter("wetness_amount")), 1.0):
		push_error("MISSION CHECK FAILED: monsoon rain must activate the full wet-asphalt reflection response.")
		game_scene.queue_free()
		quit(1)
		return
	var first_puddle_material := (puddles[0] as MeshInstance3D).material_override as ShaderMaterial
	if not is_instance_valid(first_puddle_material) or not is_equal_approx(float(first_puddle_material.get_shader_parameter("ripple_strength")), 1.0):
		push_error("MISSION CHECK FAILED: monsoon puddles must animate their water ripple shader.")
		game_scene.queue_free()
		quit(1)
		return
	for puddle in puddles:
		if not bool(puddle.visible):
			push_error("MISSION CHECK FAILED: monsoon rain must reveal the reflective puddle surfaces.")
			game_scene.queue_free()
			quit(1)
			return
	if not bool(game_scene.call("set_weather_state", "clear")) or bool(rain_system.emitting):
		push_error("MISSION CHECK FAILED: clearing weather must stop rain particles.")
		game_scene.queue_free()
		quit(1)
		return
	if float(weather_audio.get("weather_ambience_target_db")) != -80.0:
		push_error("MISSION CHECK FAILED: clear weather must fade out monsoon rain ambience.")
		game_scene.queue_free()
		quit(1)
		return
	if not is_equal_approx(float(road_weather_material.get_shader_parameter("wetness_amount")), 0.0) or not is_equal_approx(float(first_puddle_material.get_shader_parameter("ripple_strength")), 0.0):
		push_error("MISSION CHECK FAILED: clearing weather must restore dry-road roughness and stop puddle ripples.")
		game_scene.queue_free()
		quit(1)
		return
	for puddle in puddles:
		if bool(puddle.visible):
			push_error("MISSION CHECK FAILED: puddle accents must hide again when the weather clears.")
			game_scene.queue_free()
			quit(1)
			return
	if bool(game_scene.call("set_weather_state", "hail")):
		push_error("MISSION CHECK FAILED: unsupported weather states must be rejected.")
		game_scene.queue_free()
		quit(1)
		return
	game_scene.call("set_weather_state", original_weather_state)
	# Batch 11: story NPCs use complete original character visuals and idle/look-at-player animation.
	var story_maya_visual := game_scene.find_child("Maya", true, false)
	var required_npc_parts: Array[String] = ["NPCBody", "NPCHeadPivot", "NPCHair", "NPCArmLeft", "NPCArmRight", "NPCLegLeft", "NPCLegRight"]
	for part_name in required_npc_parts:
		if not is_instance_valid(story_maya_visual.find_child(part_name, true, false)):
			push_error("MISSION CHECK FAILED: story NPC Maya is missing required character body part " + part_name)
			game_scene.queue_free()
			quit(1)
			return
	var residential_crowd := get_nodes_in_group("residential_pedestrians")
	if residential_crowd.size() != 6:
		push_error("MISSION CHECK FAILED: the new residential quarter must have six active pedestrian walking routes.")
		game_scene.queue_free()
		quit(1)
		return
	for resident in residential_crowd:
		var route: Array = resident.get("route")
		if route.size() < 2:
			push_error("MISSION CHECK FAILED: every residential pedestrian needs a complete walking route.")
			game_scene.queue_free()
			quit(1)
			return
		for waypoint in route:
			if not waypoint is Vector3:
				push_error("MISSION CHECK FAILED: residential pedestrian routes must contain only Vector3 waypoints.")
				game_scene.queue_free()
				quit(1)
				return
	var neighbour_visual := game_scene.find_child("ResidentialNeighbourAnjali", true, false)
	if not is_instance_valid(neighbour_visual.find_child("NPCHead", true, false)) or not neighbour_visual.is_processing():
		push_error("MISSION CHECK FAILED: residential neighbours must have full NPC visuals and active idle behaviour.")
		game_scene.queue_free()
		quit(1)
		return
	# Batch 08: walk the final two-chapter story chain through SH-06 and reunite Arjun with his father.
	var saved_story_stage := int(manager.get("stage"))
	manager.set("stage", 39) # MISSION_TEN_COMPLETE; original saved stage values 0-39 remain stable.
	manager.call("interact_with_archive_custodian")
	if int(manager.get("stage")) != 40:
		push_error("MISSION CHECK FAILED: Joseph must advance the SH-06 lead to the storehouse keeper.")
		game_scene.queue_free()
		quit(1)
		return
	var story_keeper := game_scene.find_child("SecondaryHarbourStorehouseKeeper", true, false)
	var story_vikram := game_scene.find_child("VikramKurup", true, false)
	var story_guard := game_scene.find_child("HarbourRescueOfficer", true, false)
	var story_father := game_scene.find_child("FatherRaghavan", true, false)
	var story_ledger := game_scene.find_child("SH06WarehouseLedger", true, false)
	var story_radio := game_scene.find_child("FathersRadioMessage", true, false)
	story_keeper.call("interact")
	if int(manager.get("stage")) != 41:
		push_error("MISSION CHECK FAILED: the keeper must unlock the SH-06 ledger.")
		game_scene.queue_free()
		quit(1)
		return
	story_ledger.call("interact")
	if int(manager.get("stage")) != 42:
		push_error("MISSION CHECK FAILED: inspecting the ledger must advance to the keeper return.")
		game_scene.queue_free()
		quit(1)
		return
	story_keeper.call("interact")
	if int(manager.get("stage")) != 43:
		push_error("MISSION CHECK FAILED: authenticating the SH-06 ledger must unlock Vikram's lead.")
		game_scene.queue_free()
		quit(1)
		return
	story_vikram.call("interact")
	if int(manager.get("stage")) != 44:
		push_error("MISSION CHECK FAILED: Vikram must authorise the family radio recording.")
		game_scene.queue_free()
		quit(1)
		return
	story_radio.call("interact")
	if int(manager.get("stage")) != 45:
		push_error("MISSION CHECK FAILED: the radio recording must lead back to Vikram.")
		game_scene.queue_free()
		quit(1)
		return
	story_vikram.call("interact")
	if int(manager.get("stage")) != 46:
		push_error("MISSION CHECK FAILED: Vikram's signed statement must direct Arjun to the coast guard.")
		game_scene.queue_free()
		quit(1)
		return
	story_guard.call("interact")
	if int(manager.get("stage")) != 47:
		push_error("MISSION CHECK FAILED: the rescue officer must reveal the father's safe location.")
		game_scene.queue_free()
		quit(1)
		return
	var objective_label := game_scene.find_child("Objective", true, false) as Label
	var reunion_objective_text := objective_label.text if is_instance_valid(objective_label) else "<missing Objective label>"
	if not is_instance_valid(objective_label) or not objective_label.text.contains("Meet your father at the coast-guard shelter"):
		var manager_hud: Variant = manager.get("hud")
		push_error("MISSION CHECK FAILED: the final reunion objective must appear after the rescue officer explains the father's location. Observed HUD text: '%s'; manager HUD valid: %s." % [reunion_objective_text, is_instance_valid(manager_hud)])
		game_scene.queue_free()
		quit(1)
		return
	story_father.call("interact")
	var final_progression := get_first_node_in_group("world_progression")
	if int(manager.get("stage")) != 48 or not bool(final_progression.call("has_world_flag", "story_complete")) or not objective_label.text.contains("STORY COMPLETE · RETURN TO THE COAST"):
		push_error("MISSION CHECK FAILED: reuniting with Raghavan must complete the twelve-chapter story, update the final objective, and set its world flag.")
		game_scene.queue_free()
		quit(1)
		return
	manager.set("stage", saved_story_stage)
	manager.call("_save_progress")
	manager.call("_update_objective")
	final_progression.call("set_world_flag", "story_complete", false)
	print("MISSION CHECK PASSED: all %d story targets exist, Route 02 is wired to its own bus, and the twelve-chapter story chain resolves." % REQUIRED_STORY_NODES.size())
	game_scene.queue_free()
	quit(0)
