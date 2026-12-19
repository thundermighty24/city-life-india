extends Node3D
class_name ApprovalLedgerClue

func _ready() -> void:
	add_to_group("story_interactable")
	var ledger := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.9, 0.08, 0.58)
	ledger.mesh = mesh
	ledger.position = Vector3(0.0, 1.0, 0.0)
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.78, 0.72, 0.56)
	ledger.material_override = paper
	add_child(ledger)
	var label := Label3D.new()
	label.text = "APPROVAL LEDGER  •  G03-SV-118"
	label.position = Vector3(0.0, 1.65, 0.0)
	label.font_size = 18
	label.outline_size = 5
	label.modulate = Color(0.78, 1.0, 0.88)
	add_child(label)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and manager.has_method("interact_with_approval_ledger"):
		manager.interact_with_approval_ledger()
