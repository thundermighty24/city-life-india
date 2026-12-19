extends SceneTree


func _initialize() -> void:
	call_deferred("_run_check")


func _run_check() -> void:
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		_fail("The main scene could not be loaded.")
		return
	var game_scene := packed_scene.instantiate()
	root.add_child(game_scene)
	current_scene = game_scene
	await process_frame
	await process_frame

	var player := game_scene.find_child("Arjun", true, false) as CharacterBody3D
	if not is_instance_valid(player):
		_fail("The player was not created.", game_scene)
		return

	if not bool(player.call("is_safe_saved_position", Vector3(386.0, 1.0, 193.0))):
		_fail("A valid residential-district save position was rejected.", game_scene)
		return
	if bool(player.call("is_safe_saved_position", Vector3(1200.0, 1.0, 1200.0))):
		_fail("An out-of-world save position was accepted.", game_scene)
		return
	if bool(player.call("is_safe_saved_position", Vector3(0.0, -5.0, 0.0))):
		_fail("A below-ground save position was accepted.", game_scene)
		return
	if bool(player.call("is_safe_saved_position", Vector3(0.0, 100.0, 0.0))):
		_fail("An implausibly high save position was accepted.", game_scene)
		return

	var expected_recovery := Vector3(-4.0, 0.95, 3.0)
	player.set("last_safe_position", expected_recovery)
	player.global_position = Vector3(720.0, -24.0, 720.0)
	player.velocity = Vector3(12.0, -8.0, -6.0)
	player.call("_recover_from_world_bounds")

	if player.global_position.distance_to(expected_recovery) > 0.02:
		_fail("The player did not return to the last known safe position.", game_scene)
		return
	if player.velocity.length_squared() > 0.0001:
		_fail("Player velocity was not cleared during recovery.", game_scene)
		return

	print("WORLD RECOVERY CHECK PASSED: saved coordinates are bounded and the player returns to the last safe position.")
	game_scene.queue_free()
	quit(0)


func _fail(reason: String, game_scene: Node = null) -> void:
	push_error("WORLD RECOVERY CHECK FAILED: " + reason)
	if is_instance_valid(game_scene):
		game_scene.queue_free()
	quit(1)
