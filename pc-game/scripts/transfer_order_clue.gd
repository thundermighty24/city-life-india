extends Node3D
class_name TransferOrderClue

func _ready() -> void:
	add_to_group("story_interactable")
	var board := MeshInstance3D.new()
	var board_mesh := BoxMesh.new()
	board_mesh.size = Vector3(0.78, 0.1, 0.56)
	board.mesh = board_mesh
	board.position.y = 0.64
	var board_material := StandardMaterial3D.new()
	board_material.albedo_color = Color(0.18, 0.22, 0.24)
	board.material_override = board_material
	add_child(board)
	var paper := MeshInstance3D.new()
	var paper_mesh := BoxMesh.new()
	paper_mesh.size = Vector3(0.62, 0.025, 0.42)
	paper.mesh = paper_mesh
	paper.position.y = 0.71
	var paper_material := StandardMaterial3D.new()
	paper_material.albedo_color = Color(0.9, 0.84, 0.68)
	paper.material_override = paper_material
	add_child(paper)
	var title := Label3D.new()
	title.text = "PRIVATE TRANSFER ORDER"
	title.position = Vector3(0, 1.18, 0)
	title.font_size = 24
	title.outline_size = 7
	title.modulate = Color(1.0, 0.86, 0.58)
	add_child(title)
	var glow := OmniLight3D.new()
	glow.position.y = 1.0
	glow.light_color = Color(0.85, 0.72, 0.42)
	glow.light_energy = 0.5
	glow.omni_range = 3.4
	add_child(glow)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager:
		manager.interact_with_transfer_order()
