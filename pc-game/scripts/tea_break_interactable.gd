extends Node3D

@export var stall_name: String = "Kadal Cafe"
@export var price: int = 25
@export var stamina_restore: float = 12.0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_tea_display()

func _build_tea_display() -> void:
	var table := MeshInstance3D.new()
	var table_mesh := BoxMesh.new()
	table_mesh.size = Vector3(1.4, 0.16, 0.9)
	table.mesh = table_mesh
	table.position.y = 0.78
	var wood := StandardMaterial3D.new()
	wood.albedo_color = Color(0.34, 0.21, 0.13)
	table.material_override = wood
	add_child(table)
	var cup := MeshInstance3D.new()
	var cup_mesh := CylinderMesh.new()
	cup_mesh.top_radius = 0.13
	cup_mesh.bottom_radius = 0.10
	cup_mesh.height = 0.2
	cup.mesh = cup_mesh
	cup.position = Vector3(0.0, 0.96, 0.0)
	var ceramic := StandardMaterial3D.new()
	ceramic.albedo_color = Color(0.88, 0.82, 0.68)
	cup.material_override = ceramic
	add_child(cup)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player):
		return
	var balance := int(player.get("cash_balance"))
	if balance < price:
		if is_instance_valid(hud):
			hud.call("show_message", "A cup of chaya costs ₹%d. You need a little more cash." % price)
		return
	player.set("cash_balance", balance - price)
	player.set("sprint_stamina", minf(100.0, float(player.get("sprint_stamina")) + stamina_restore))
	if player.has_method("save_now"):
		player.call("save_now")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		var before := int(progression.call("get_npc_relationship", "anitha_kadal_cafe"))
		var after := int(progression.call("remember_npc", "anitha_kadal_cafe", 1))
		if after > before:
			progression.call("add_reputation", 1)
	if is_instance_valid(hud):
		hud.call("set_stamina", float(player.get("sprint_stamina")), false)
		hud.call("show_message", "You enjoyed hot Kerala chaya at %s. ₹%d spent; stamina restored." % [stall_name, price])
