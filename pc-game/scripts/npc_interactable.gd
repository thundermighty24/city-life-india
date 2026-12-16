extends Node3D
class_name StoryNPC
@export var character_name: String = "Maya"
@export_multiline var opening_line: String = "You made it. We need to talk about what happened at the harbour."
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
	var manager := get_tree().get_first_node_in_group("story_manager")
	if manager and character_name == "Maya":
		manager.interact_with_maya()
	elif manager and character_name == "Ravi":
		manager.interact_with_ravi()
	elif manager and character_name == "Harbour Clerk":
		manager.interact_with_clerk()
	elif manager and character_name == "Port Inspector":
		manager.interact_with_inspector()
	elif manager and character_name == "Dr. Leela":
		manager.interact_with_leela()
	elif manager and character_name == "Rafiq the Mechanic":
		manager.interact_with_rafiq()
	elif manager and character_name == "Imran the Courier":
		manager.interact_with_old_town_courier()
	elif manager and character_name == "Officer Dev":
		manager.interact_with_gate_officer()
	elif manager and character_name == "Kavya Nair":
		manager.interact_with_approval_clerk()
	elif manager and character_name == "Nisha Thomas":
		manager.interact_with_senior_archivist()
	elif manager and character_name == "Joseph Mathew":
		manager.interact_with_archive_custodian()
	elif manager and character_name == "Secondary Harbour Storehouse Keeper":
		manager.interact_with_storehouse_keeper()
	elif manager and character_name == "Vikram Kurup":
		manager.interact_with_vikram()
	elif manager and character_name == "Harbour Rescue Officer":
		manager.interact_with_coast_guard()
	elif manager and character_name == "Raghavan Menon":
		manager.interact_with_father()
	else:
		var hud := get_tree().get_first_node_in_group("game_hud")
		if hud:
			hud.show_dialogue(character_name, opening_line)
