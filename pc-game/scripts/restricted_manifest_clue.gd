extends Node3D
class_name RestrictedManifestClue

func _ready() -> void:
	add_to_group("story_interactable")
	var terminal := MeshInstance3D.new()
	var screen := BoxMesh.new()
	screen.size = Vector3(1.8, 1.0, 0.16)
	terminal.mesh = screen
	terminal.position = Vector3(0.0, 1.25, 0.0)
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.08, 0.20, 0.25)
	material.emission_enabled = true
	material.emission = Color(0.10, 0.48, 0.58)
	material.emission_energy_multiplier = 0.8
	terminal.material_override = material
	add_child(terminal)
	var label := Label3D.new()
	label.text = "RESTRICTED TRANSFER MANIFEST  •  SH-06"
	label.position = Vector3(0.0, 2.0, 0.0)
	label.font_size = 17
	label.outline_size = 5
	label.modulate = Color(0.80, 0.94, 1.0)
	add_child(label)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and manager.has_method("interact_with_transfer_manifest"):
		manager.interact_with_transfer_manifest()
