extends Node3D
class_name LedgerClue

func _ready() -> void:
	add_to_group("story_interactable")
	var ledger := MeshInstance3D.new()
	var cover := BoxMesh.new()
	cover.size = Vector3(0.72, 0.12, 0.5)
	ledger.mesh = cover
	ledger.position.y = 0.62
	var cover_material := StandardMaterial3D.new()
	cover_material.albedo_color = Color(0.24, 0.16, 0.1)
	ledger.material_override = cover_material
	add_child(ledger)
	var pages := MeshInstance3D.new()
	var page_mesh := BoxMesh.new()
	page_mesh.size = Vector3(0.66, 0.035, 0.44)
	pages.mesh = page_mesh
	pages.position.y = 0.7
	var page_material := StandardMaterial3D.new()
	page_material.albedo_color = Color(0.82, 0.75, 0.58)
	pages.material_override = page_material
	add_child(pages)
	var label := Label3D.new()
	label.text = "PORT ACCOUNTS · 09"
	label.position = Vector3(0, 1.15, 0)
	label.font_size = 28
	label.outline_size = 7
	label.modulate = Color(1.0, 0.88, 0.58)
	add_child(label)
	var glow := OmniLight3D.new()
	glow.position.y = 1.0
	glow.light_color = Color(1.0, 0.72, 0.38)
	glow.light_energy = 0.45
	glow.omni_range = 3.2
	add_child(glow)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager:
		manager.interact_with_ledger()
