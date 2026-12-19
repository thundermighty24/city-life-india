extends SceneTree



func _initialize() -> void:
	call_deferred("_run_check")


func _run_check() -> void:
	# Load after the project tree has registered autoloads such as AudioManager.
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		push_error("CAMERA COLLISION CHECK FAILED: the main scene could not be loaded.")
		quit(1)
		return
	var game_scene := packed_scene.instantiate()
	root.add_child(game_scene)
	current_scene = game_scene
	await process_frame
	await process_frame

	var player := game_scene.find_child("Arjun", true, false) as CharacterBody3D
	if not is_instance_valid(player):
		push_error("CAMERA COLLISION CHECK FAILED: the player was not created.")
		game_scene.queue_free()
		quit(1)
		return
	var spring_arm := player.find_child("SpringArm3D", true, false) as SpringArm3D
	if not is_instance_valid(spring_arm):
		push_error("CAMERA COLLISION CHECK FAILED: the player follow camera has no SpringArm3D.")
		game_scene.queue_free()
		quit(1)
		return
	if (player.collision_mask & 8) == 0 or (spring_arm.collision_mask & 8) == 0:
		push_error("CAMERA COLLISION CHECK FAILED: the player and chase camera must detect ambient-vehicle layer 4.")
		game_scene.queue_free()
		quit(1)
		return

	var vehicles := game_scene.get_tree().get_nodes_in_group("ambient_traffic")
	var occluders := game_scene.get_tree().get_nodes_in_group("ambient_vehicle_camera_occluders")
	if vehicles.size() < 8 or occluders.size() != vehicles.size():
		push_error("CAMERA COLLISION CHECK FAILED: expected one moving camera-occlusion proxy per ambient vehicle. Vehicles=%d, proxies=%d." % [vehicles.size(), occluders.size()])
		game_scene.queue_free()
		quit(1)
		return

	for candidate in occluders:
		var proxy := candidate as AnimatableBody3D
		if not is_instance_valid(proxy):
			push_error("CAMERA COLLISION CHECK FAILED: every camera proxy must be an AnimatableBody3D.")
			game_scene.queue_free()
			quit(1)
			return
		if proxy.collision_layer != 8 or proxy.collision_mask != 0 or not proxy.sync_to_physics:
			push_error("CAMERA COLLISION CHECK FAILED: vehicle camera proxies must use layer 4, no body mask, and physics-synchronised transforms.")
			game_scene.queue_free()
			quit(1)
			return
		var shape := proxy.get_node_or_null("CameraOccluderShape") as CollisionShape3D
		if not is_instance_valid(shape) or not is_instance_valid(shape.shape):
			push_error("CAMERA COLLISION CHECK FAILED: a vehicle proxy has no usable camera collision shape.")
			game_scene.queue_free()
			quit(1)
			return
		var vehicle := proxy.get_parent()
		if not is_instance_valid(vehicle) or not vehicle.is_in_group("ambient_traffic"):
			push_error("CAMERA COLLISION CHECK FAILED: a camera proxy is not attached to an ambient vehicle.")
			game_scene.queue_free()
			quit(1)
			return

	print("CAMERA COLLISION CHECK PASSED: player spring-arm and all %d ambient vehicles share the moving-occlusion collision layer." % occluders.size())
	game_scene.queue_free()
	quit(0)
