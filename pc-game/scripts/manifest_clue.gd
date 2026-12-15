extends Node3D
class_name ManifestClue

var collected := false

func _ready() -> void:
	add_to_group("story_interactable")
	var folder := MeshInstance3D.new()
	var folder_mesh := BoxMesh.new()
	folder_mesh.size = Vector3(0.72, 0.1, 0.52)
	folder.mesh = folder_mesh
	folder.position.y = 0.58
	var folder_material := StandardMaterial3D.new()
	folder_material.albedo_color = Color(0.24, 0.32, 0.28)
	folder.material_override = folder_material
	add_child(folder)
	var paper := MeshInstance3D.new()
	var paper_mesh := BoxMesh.new()
	paper_mesh.size = Vector3(0.48, 0.025, 0.34)
	paper.mesh = paper_mesh
	paper.position = Vector3(0, 0.65, 0)
	var paper_material := StandardMaterial3D.new()
	paper_material.albedo_color = Color(0.88, 0.82, 0.65)
	paper.material_override = paper_material
	add_child(paper)
	var glow := OmniLight3D.new()
	glow.position.y = 1.0
	glow.light_color = Color(0.5, 0.78, 0.95)
	glow.light_energy = 0.55
	glow.omni_range = 3.0
	add_child(glow)

func interact() -> void:
	if collected:
		return
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager:
		manager.interact_with_manifest()
		if manager.stage == 6:
			collected = true
			visible = false
