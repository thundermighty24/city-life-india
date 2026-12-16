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
	"OldTownFeederCommuter"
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
	await process_frame
	await process_frame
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
	var manager := get_first_node_in_group("story_manager")
	if not is_instance_valid(manager):
		push_error("MISSION CHECK FAILED: StoryMissionManager did not register.")
		game_scene.queue_free()
		quit(1)
		return
	print("MISSION CHECK PASSED: all %d story targets exist and the story manager is active." % REQUIRED_STORY_NODES.size())
	game_scene.queue_free()
	quit(0)
