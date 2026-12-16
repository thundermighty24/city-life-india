extends Node3D

# Lightweight waterfront furniture for the Marina promenade.
# Visual-only props keep the existing pedestrian and vehicle collision layout unchanged.

func _ready() -> void:
	_build_promenade_furniture()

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
