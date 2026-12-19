extends Node3D
class_name StoryFinalClue

@export_enum("warehouse_ledger", "fathers_radio") var clue_type := "warehouse_ledger"
@export var display_label := "STORY EVIDENCE"

func _ready() -> void:
	add_to_group("story_interactable")
	_build_evidence_prop()

func _build_evidence_prop() -> void:
	var evidence := MeshInstance3D.new()
	var folder := BoxMesh.new()
	folder.size = Vector3(0.78, 0.12, 0.58)
	evidence.mesh = folder
	evidence.position.y = 0.58
	var paper := StandardMaterial3D.new()
	paper.albedo_color = Color(0.86, 0.79, 0.62) if clue_type == "warehouse_ledger" else Color(0.24, 0.34, 0.36)
	paper.roughness = 0.9
	evidence.material_override = paper
	add_child(evidence)
	var label := Label3D.new()
	label.text = display_label.to_upper()
	label.position = Vector3(0.0, 1.18, 0.0)
	label.font_size = 16
	label.outline_size = 5
	label.modulate = Color(1.0, 0.88, 0.62)
	add_child(label)
	var glow := OmniLight3D.new()
	glow.position.y = 1.0
	glow.light_color = Color(0.96, 0.69, 0.3)
	glow.light_energy = 0.38
	glow.omni_range = 2.6
	add_child(glow)

func interact() -> void:
	var manager := get_tree().get_first_node_in_group("story_manager")
	if not is_instance_valid(manager):
		return
	if clue_type == "warehouse_ledger":
		manager.call("interact_with_storehouse_ledger")
	else:
		manager.call("interact_with_fathers_radio_message")
