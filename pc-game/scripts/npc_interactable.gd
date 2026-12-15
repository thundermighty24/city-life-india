extends Node3D
class_name StoryNPC

@export var character_name: String = "Maya"
@export_multiline var opening_line: String = "You made it. We need to talk about what happened at the harbour."
var has_spoken := false

func _ready() -> void:
	add_to_group("story_interactable")
	_add_figure()

func _add_figure() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.55
	body.mesh = capsule
	body.position.y = 0.78
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = Color(0.55, 0.19, 0.12)
	body.material_override = cloth
	add_child(body)
	var head := MeshInstance3D.new()
	var sphere := SphereMesh.new()
	sphere.radius = 0.21
	sphere.height = 0.42
	head.mesh = sphere
	head.position.y = 1.68
	var skin := StandardMaterial3D.new()
	skin.albedo_color = Color(0.58, 0.37, 0.25)
	head.material_override = skin
	add_child(head)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not hud:
		return
	if not has_spoken:
		has_spoken = true
		hud.show_dialogue(character_name, opening_line)
		hud.set_objective("Explore the Marina Quarter and meet Maya at the harbour.")
	else:
		hud.show_dialogue(character_name, "Keep your head down. This city remembers everything.")
