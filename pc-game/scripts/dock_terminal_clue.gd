extends Node3D
class_name DockTerminalClue

func _ready() -> void:
	add_to_group("story_interactable")
	var pedestal := MeshInstance3D.new()
	var pedestal_mesh := BoxMesh.new()
	pedestal_mesh.size = Vector3(0.85, 1.15, 0.62)
	pedestal.mesh = pedestal_mesh
	pedestal.position.y = 0.58
	var body_material := StandardMaterial3D.new()
	body_material.albedo_color = Color(0.17, 0.22, 0.24)
	pedestal.material_override = body_material
	add_child(pedestal)
	var screen := MeshInstance3D.new()
	var screen_mesh := BoxMesh.new()
	screen_mesh.size = Vector3(0.72, 0.42, 0.08)
	screen.mesh = screen_mesh
	screen.position = Vector3(0.0, 1.05, -0.34)
	var screen_material := StandardMaterial3D.new()
	screen_material.albedo_color = Color(0.12, 0.65, 0.58)
	screen_material.emission_enabled = true
	screen_material.emission = Color(0.05, 0.35, 0.28)
	screen_material.emission_energy_multiplier = 0.7
	screen.material_override = screen_material
	add_child(screen)
	var marker := Label3D.new()
	marker.text = "GATE 03 TERMINAL  •  E"
	marker.position.y = 1.65
	marker.font_size = 20
	marker.outline_size = 5
	marker.modulate = Color(0.72, 1.0, 0.88)
	add_child(marker)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and manager.has_method("interact_with_gate_terminal"):
		manager.interact_with_gate_terminal()
