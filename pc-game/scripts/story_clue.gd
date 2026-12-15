extends Node3D
class_name StoryClue
var collected := false
func _ready() -> void:
	add_to_group("story_interactable")
	var paper := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = Vector3(0.7, 0.08, 0.45)
	paper.mesh = mesh
	paper.position.y = 0.55
	var material := StandardMaterial3D.new()
	material.albedo_color = Color(0.83, 0.77, 0.59)
	paper.material_override = material
	add_child(paper)
	var glow := OmniLight3D.new()
	glow.position.y = 1.0
	glow.light_color = Color(0.95, 0.72, 0.32)
	glow.light_energy = 0.7
	glow.omni_range = 3.5
	add_child(glow)
func interact() -> void:
	if collected:
		return
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager:
		manager.interact_with_logbook()
		if manager.stage == manager.MissionStage.RETURN_TO_MAYA:
			collected = true
			visible = false
