extends Node3D
class_name EastHarbourRouteNote

func _ready() -> void:
	add_to_group("story_interactable")
	var folder := MeshInstance3D.new()
	var folder_mesh := BoxMesh.new()
	folder_mesh.size = Vector3(0.7, 0.09, 0.48)
	folder.mesh = folder_mesh
	folder.position.y = 0.56
	var folder_material := StandardMaterial3D.new()
	folder_material.albedo_color = Color(0.2, 0.29, 0.25)
	folder.material_override = folder_material
	add_child(folder)
	var paper := MeshInstance3D.new()
	var paper_mesh := BoxMesh.new()
	paper_mesh.size = Vector3(0.56, 0.025, 0.36)
	paper.mesh = paper_mesh
	paper.position.y = 0.62
	var paper_material := StandardMaterial3D.new()
	paper_material.albedo_color = Color(0.9, 0.83, 0.65)
	paper.material_override = paper_material
	add_child(paper)
	var title := Label3D.new()
	title.text = "DELIVERY ROUTE SLIP"
	title.position = Vector3(0, 1.12, 0)
	title.font_size = 23
	title.outline_size = 7
	title.modulate = Color(1.0, 0.86, 0.58)
	add_child(title)
	var glow := OmniLight3D.new()
	glow.position.y = 0.95
	glow.light_color = Color(0.45, 0.78, 1.0)
	glow.light_energy = 0.48
	glow.omni_range = 3.2
	add_child(glow)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager:
		manager.interact_with_route_note()
