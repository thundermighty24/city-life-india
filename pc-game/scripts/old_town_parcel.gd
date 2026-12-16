extends Node3D
class_name OldTownParcelClue

func _ready() -> void:
	add_to_group("story_interactable")
	var parcel := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.85, 0.5, 0.62)
	parcel.mesh = mesh
	parcel.position.y = 0.38
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.62, 0.43, 0.22)
	material.roughness = 0.78
	parcel.material_override = material
	add_child(parcel)
	var seal := MeshInstance3D.new()
	var seal_mesh := BoxMesh.new()
	seal_mesh.size = Vector3(0.16, 0.52, 0.68)
	seal.mesh = seal_mesh
	seal.position.y = 0.39
	var seal_material := StandardMaterial3D.new()
	seal_material.albedo_color = Color(0.68, 0.12, 0.09)
	seal.material_override = seal_material
	add_child(seal)
	var marker := Label3D.new()
	marker.text = "SEALED PARCEL  •  E"
	marker.position.y = 1.35
	marker.font_size = 22
	marker.outline_size = 5
	marker.modulate = Color(1.0, 0.84, 0.48)
	add_child(marker)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and manager.has_method("interact_with_sealed_parcel"):
		manager.interact_with_sealed_parcel()
