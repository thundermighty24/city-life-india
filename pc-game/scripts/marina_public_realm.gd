extends Node3D

# Lightweight waterfront furniture for the Marina promenade.
# Visual-only props keep the existing pedestrian and vehicle collision layout unchanged.
var promenade_lights: Array[OmniLight3D] = []

func _ready() -> void:
	_build_promenade_furniture()
	_build_promenade_lamps()
	_build_promenade_wayfinding()

func _make_material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _add_box(parent: Node3D, size: Vector3, at: Vector3, material: Material) -> void:
	var mesh_instance := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	mesh_instance.mesh = mesh
	mesh_instance.position = at
	mesh_instance.material_override = material
	parent.add_child(mesh_instance)

func _build_promenade_furniture() -> void:
	var timber := _make_material(Color(0.34, 0.22, 0.14))
	var timber_light := _make_material(Color(0.52, 0.36, 0.23))
	var iron := _make_material(Color(0.12, 0.16, 0.17))
	var planter_stone := _make_material(Color(0.58, 0.52, 0.42))
	var foliage := _make_material(Color(0.16, 0.34, 0.18))
	var bin_body := _make_material(Color(0.18, 0.28, 0.27))
	var bin_lid := _make_material(Color(0.10, 0.15, 0.15))

	# Four shaded-looking timber benches face the Arabian Sea promenade.
	for x in [-54.0, -18.0, 18.0, 54.0]:
		var bench := Node3D.new()
		bench.name = "MarinaPromenadeBench_%02d" % int(x + 72.0)
		bench.position = Vector3(x, 0.0, -98.0)
		add_child(bench)
		_add_box(bench, Vector3(2.25, 0.16, 0.62), Vector3(0.0, 0.58, 0.0), timber_light)
		for slat in range(4):
			_add_box(bench, Vector3(2.2, 0.045, 0.12), Vector3(0.0, 0.69, -0.22 + float(slat) * 0.14), timber)
		_add_box(bench, Vector3(2.25, 0.72, 0.14), Vector3(0.0, 1.02, -0.27), timber_light)
		for leg_x in [-0.88, 0.88]:
			_add_box(bench, Vector3(0.13, 0.56, 0.48), Vector3(leg_x, 0.3, 0.0), iron)
			_add_box(bench, Vector3(0.12, 0.12, 0.72), Vector3(leg_x, 0.12, 0.0), iron)

	# Low planters frame the seating without narrowing the promenade.
	for x in [-76.0, -36.0, 36.0, 76.0]:
		var planter := Node3D.new()
		planter.name = "MarinaPromenadePlanter_%02d" % int(x + 80.0)
		planter.position = Vector3(x, 0.0, -101.0)
		add_child(planter)
		_add_box(planter, Vector3(2.8, 0.48, 1.45), Vector3(0.0, 0.24, 0.0), planter_stone)
		_add_box(planter, Vector3(2.45, 0.18, 1.12), Vector3(0.0, 0.52, 0.0), timber)
		for leaf in range(5):
			var shrub := MeshInstance3D.new()
			var sphere := SphereMesh.new()
			shrub.mesh = sphere
			shrub.scale = Vector3(0.48, 0.42, 0.48)
			shrub.position = Vector3(-0.82 + float(leaf) * 0.41, 0.88, 0.0)
			shrub.material_override = foliage
			planter.add_child(shrub)

	# Clearly visible public bins encourage a lived-in, cared-for waterfront.
	for x in [-68.0, -4.0, 68.0]:
		var bin := Node3D.new()
		bin.name = "MarinaPromenadeWasteBin_%02d" % int(x + 72.0)
		bin.position = Vector3(x, 0.0, -95.0)
		add_child(bin)
		_add_box(bin, Vector3(0.72, 1.05, 0.72), Vector3(0.0, 0.53, 0.0), bin_body)
		_add_box(bin, Vector3(0.82, 0.12, 0.82), Vector3(0.0, 1.1, 0.0), bin_lid)
		_add_box(bin, Vector3(0.28, 0.08, 0.035), Vector3(0.0, 0.72, -0.37), timber_light)


# Warm promenade lamps switch on gradually at dusk and fade out after sunrise.
func _process(_delta: float) -> void:
	var world := get_parent()
	if not is_instance_valid(world) or not world.has_method("get_world_clock_hours"):
		return
	var hour: float = world.get_world_clock_hours()
	var daylight := clampf(sin((hour - 6.0) / 12.0 * PI), 0.0, 1.0)
	var night_factor := 1.0 - smoothstep(0.08, 0.48, daylight)
	for lamp in promenade_lights:
		if is_instance_valid(lamp):
			lamp.light_energy = night_factor * 0.9

func _build_promenade_lamps() -> void:
	var iron := _make_material(Color(0.12, 0.15, 0.16))
	var fixture_material := StandardMaterial3D.new()
	fixture_material.albedo_color = Color(0.92, 0.72, 0.42)
	fixture_material.emission_enabled = true
	fixture_material.emission = Color(1.0, 0.62, 0.28)
	fixture_material.emission_energy_multiplier = 0.35
	for x in [-84.0, -28.0, 28.0, 84.0]:
		var post := Node3D.new()
		post.name = "MarinaPromenadeLamp_%02d" % int(x + 88.0)
		post.position = Vector3(x, 0.0, -96.0)
		add_child(post)
		var pole := MeshInstance3D.new()
		var pole_mesh := CylinderMesh.new()
		pole_mesh.top_radius = 0.07
		pole_mesh.bottom_radius = 0.11
		pole_mesh.height = 3.65
		pole.mesh = pole_mesh
		pole.position.y = 1.82
		pole.material_override = iron
		post.add_child(pole)
		var cap := MeshInstance3D.new()
		var cap_mesh := SphereMesh.new()
		cap_mesh.radius = 0.24
		cap_mesh.height = 0.34
		cap.mesh = cap_mesh
		cap.position.y = 3.72
		cap.material_override = fixture_material
		post.add_child(cap)
		var light := OmniLight3D.new()
		light.name = "PromenadeWarmLight"
		light.position.y = 3.65
		light.light_color = Color(1.0, 0.72, 0.46)
		light.light_energy = 0.0
		light.omni_range = 12.0
		light.shadow_enabled = false
		post.add_child(light)
		promenade_lights.append(light)


# Simple bilingual-style district wayfinding boards at the two promenade entrances.
func _build_promenade_wayfinding() -> void:
	var frame_material := _make_material(Color(0.12, 0.19, 0.19))
	var board_material := _make_material(Color(0.78, 0.69, 0.51))
	var accent_material := _make_material(Color(0.12, 0.34, 0.34))
	for x in [-91.0, 91.0]:
		var signpost := Node3D.new()
		signpost.name = "MarinaPromenadeWayfinding_%s" % ("West" if x < 0.0 else "East")
		signpost.position = Vector3(x, 0.0, -93.0)
		add_child(signpost)
		for post_x in [-1.35, 1.35]:
			var post := MeshInstance3D.new()
			var post_mesh := BoxMesh.new()
			post_mesh.size = Vector3(0.14, 2.8, 0.16)
			post.mesh = post_mesh
			post.position = Vector3(post_x, 1.4, 0.0)
			post.material_override = frame_material
			signpost.add_child(post)
		_add_box(signpost, Vector3(3.0, 1.85, 0.18), Vector3(0.0, 2.05, 0.0), board_material)
		_add_box(signpost, Vector3(2.72, 0.16, 0.21), Vector3(0.0, 2.88, -0.015), accent_material)
		var heading := Label3D.new()
		heading.text = "MARINA PROMENADE"
		heading.font_size = 32
		heading.outline_size = 8
		heading.modulate = Color(0.08, 0.16, 0.16)
		heading.position = Vector3(0.0, 2.52, -0.12)
		heading.rotation_degrees.y = 0.0
		signpost.add_child(heading)
		var destinations := Label3D.new()
		destinations.text = "WATERFRONT  •  FERRY  •  MARKET"
		destinations.font_size = 19
		destinations.outline_size = 5
		destinations.modulate = Color(0.12, 0.19, 0.18)
		destinations.position = Vector3(0.0, 1.86, -0.12)
		signpost.add_child(destinations)
		var local_heading := Label3D.new()
		local_heading.text = "MARINA PROMENADE"
		local_heading.font_size = 32
		local_heading.outline_size = 8
		local_heading.modulate = Color(0.08, 0.16, 0.16)
		local_heading.position = Vector3(0.0, 2.52, 0.12)
		local_heading.rotation_degrees.y = 180.0
		signpost.add_child(local_heading)
		var local_destinations := Label3D.new()
		local_destinations.text = "WATERFRONT  •  FERRY  •  MARKET"
		local_destinations.font_size = 19
		local_destinations.outline_size = 5
		local_destinations.modulate = Color(0.12, 0.19, 0.18)
		local_destinations.position = Vector3(0.0, 1.86, 0.12)
		local_destinations.rotation_degrees.y = 180.0
		signpost.add_child(local_destinations)
