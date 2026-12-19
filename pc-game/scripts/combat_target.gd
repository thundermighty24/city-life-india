extends StaticBody3D
class_name CombatTarget

@export var target_name := "Practice Target"
@export var max_health := 100.0
@export var respawn_delay := 5.0

var health := 100.0
var respawn_timer := 0.0
var is_destroyed := false
var target_material: StandardMaterial3D

func _ready() -> void:
	add_to_group("combat_targets")
	add_to_group("story_interactable")
	health = max_health
	_build_target()

func _build_target() -> void:
	var collision := CollisionShape3D.new()
	var capsule := CapsuleShape3D.new()
	capsule.radius = 0.48
	capsule.height = 1.9
	collision.shape = capsule
	collision.position.y = 1.0
	add_child(collision)
	var torso := MeshInstance3D.new()
	var torso_mesh := CapsuleMesh.new()
	torso_mesh.radius = 0.48
	torso_mesh.height = 1.9
	torso.mesh = torso_mesh
	torso.position.y = 1.0
	target_material = StandardMaterial3D.new()
	target_material.albedo_color = Color(0.24, 0.46, 0.38)
	target_material.roughness = 0.82
	torso.material_override = target_material
	add_child(torso)
	var centre_mark := MeshInstance3D.new()
	var centre_mesh := CylinderMesh.new()
	centre_mesh.top_radius = 0.19
	centre_mesh.bottom_radius = 0.19
	centre_mesh.height = 0.08
	centre_mark.mesh = centre_mesh
	centre_mark.rotation.x = PI * 0.5
	centre_mark.position = Vector3(0.0, 1.15, -0.475)
	var mark_material := StandardMaterial3D.new()
	mark_material.albedo_color = Color(0.86, 0.66, 0.24)
	mark_material.emission_enabled = true
	mark_material.emission = Color(0.45, 0.2, 0.025)
	centre_mark.material_override = mark_material
	add_child(centre_mark)
	var label := Label3D.new()
	label.text = target_name.to_upper()
	label.position = Vector3(0.0, 2.15, 0.0)
	label.font_size = 15
	label.outline_size = 5
	label.modulate = Color(0.92, 0.94, 0.82)
	add_child(label)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.call("show_message", "Practice target · Equip a firearm, buy light ammo, left-click to fire and press R to reload.")

func take_damage(amount: float, _source: Node = null) -> bool:
	if is_destroyed or amount <= 0.0:
		return false
	health = maxf(0.0, health - amount)
	if is_instance_valid(target_material):
		var damage_ratio := 1.0 - health / maxf(max_health, 1.0)
		target_material.albedo_color = Color(0.24, 0.46, 0.38).lerp(Color(0.68, 0.24, 0.14), damage_ratio)
	if health <= 0.0:
		is_destroyed = true
		visible = false
		collision_layer = 0
		collision_mask = 0
		respawn_timer = respawn_delay
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.call("show_message", "%s · %d%% integrity" % [target_name, roundi(health / maxf(max_health, 1.0) * 100.0)])
	return true

func _process(delta: float) -> void:
	if not is_destroyed:
		return
	respawn_timer = maxf(0.0, respawn_timer - delta)
	if respawn_timer <= 0.0:
		health = max_health
		is_destroyed = false
		visible = true
		collision_layer = 1
		collision_mask = 1
		if is_instance_valid(target_material):
			target_material.albedo_color = Color(0.24, 0.46, 0.38)
