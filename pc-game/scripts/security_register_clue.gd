extends Node3D
class_name SecurityRegisterClue

func _ready() -> void:
	add_to_group("story_interactable")
	var terminal := MeshInstance3D.new()
	var screen := BoxMesh.new()
	screen.size = Vector3(1.5, 0.9, 0.16)
	terminal.mesh = screen
	terminal.position = Vector3(0.0, 1.25, 0.0)
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.06, 0.22, 0.25)
	screen_material.emission_enabled = true
	screen_material.emission = Color(0.08, 0.55, 0.48)
	screen_material.emission_energy_multiplier = 0.7
	terminal.material_override = screen_material
	add_child(terminal)
	var label := Label3D.new()
	label.text = "PERSONNEL REGISTER  •  V.K. ACCESS LOG"
	label.position = Vector3(0.0, 2.0, 0.0)
	label.font_size = 18
	label.outline_size = 5
	label.modulate = Color(0.75, 1.0, 0.9)
	add_child(label)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and manager.has_method("interact_with_security_register"):
		manager.interact_with_security_register()
