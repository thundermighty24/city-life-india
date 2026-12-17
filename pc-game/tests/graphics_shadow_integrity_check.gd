extends SceneTree

func _initialize() -> void:
	call_deferred("_run_check")

func _run_check() -> void:
	var packed_scene := load("res://scenes/main.tscn") as PackedScene
	if packed_scene == null:
		_fail("Main scene could not be loaded.")
		return
	var game_scene := packed_scene.instantiate()
	root.add_child(game_scene)
	current_scene = game_scene
	await process_frame
	await process_frame

	var manager := game_scene.find_child("GraphicsUpgradeManager", true, false)
	if not is_instance_valid(manager) or manager.get("upgrade_applied") != true:
		_fail("Graphics upgrade did not finish before shadow-budget verification.", game_scene)
		return

	var detail_nodes := get_nodes_in_group("graphics_upgrade_detail")
	if detail_nodes.size() < 100:
		_fail("Expected the graphics detail layer to contain at least 100 nodes; found %d." % detail_nodes.size(), game_scene)
		return
	for node in detail_nodes:
		var detail := node as GeometryInstance3D
		if not is_instance_valid(detail):
			_fail("Graphics detail group contains a non-geometry node.", game_scene)
			return
		if detail.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			_fail("Graphics detail '%s' unexpectedly casts shadows." % detail.name, game_scene)
			return

	var surfaces := get_nodes_in_group("environment_surface_upgrade")
	if surfaces.size() != 8:
		_fail("Expected exactly eight road and pavement overlays across both districts; found %d." % surfaces.size(), game_scene)
		return
	var road_count := 0
	var pavement_count := 0
	var surface_names := {}
	for node in surfaces:
		var surface := node as MeshInstance3D
		if not is_instance_valid(surface) or surface.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			_fail("Procedural road/pavement overlay must be a mesh and must not add shadow-map cost.", game_scene)
			return
		if surface_names.has(surface.name):
			_fail("Procedural surface names must be unique: %s." % surface.name, game_scene)
			return
		surface_names[surface.name] = true
		var plane := surface.mesh as PlaneMesh
		if plane == null or plane.size.x <= 0.0 or plane.size.y <= 0.0:
			_fail("Procedural surface '%s' must use a non-zero PlaneMesh." % surface.name, game_scene)
			return
		var material := surface.material_override as ShaderMaterial
		if material == null or not is_instance_valid(material.shader):
			_fail("Procedural surface '%s' is missing its shader material." % surface.name, game_scene)
			return
		var shader_code := material.shader.code
		if not shader_code.contains("world_position") or not shader_code.contains("ROUGHNESS"):
			_fail("Procedural surface '%s' is missing world-space texture or roughness variation." % surface.name, game_scene)
			return
		if surface.name.contains("Road_Asphalt"):
			road_count += 1
		elif surface.name.begins_with("MarinaPavement_"):
			pavement_count += 1
		else:
			_fail("Unexpected procedural surface name: %s." % surface.name, game_scene)
			return
	if road_count != 4 or pavement_count != 4:
		_fail("Expected four asphalt road surfaces and four Marina pavement surfaces; found %d and %d." % [road_count, pavement_count], game_scene)
		return

	print("GRAPHICS SURFACE INTEGRITY CHECK PASSED: %d detail meshes, %d asphalt surfaces and %d pavement surfaces have valid textured geometry." % [detail_nodes.size(), road_count, pavement_count])
	game_scene.queue_free()
	quit(0)

func _fail(reason: String, game_scene: Node = null) -> void:
	push_error("GRAPHICS SHADOW INTEGRITY CHECK FAILED: " + reason)
	if is_instance_valid(game_scene):
		game_scene.queue_free()
	quit(1)
