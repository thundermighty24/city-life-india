extends Node3D

@export var npc_id: String = "marina_neighbour"
@export var character_name: String = "Asha"
@export_multiline var opening_line: String = "Good to see you! How is your day going?"
@export var shirt_color: Color = Color(0.28, 0.42, 0.62)
@export var morning_offset: Vector3 = Vector3(-3.0, 0.0, 0.0)
@export var afternoon_offset: Vector3 = Vector3(0.0, 0.0, 3.0)
@export var evening_offset: Vector3 = Vector3(3.0, 0.0, 1.5)
@export var night_offset: Vector3 = Vector3.ZERO

var chat_cooldown: Timer
var home_position: Vector3
var routine_target: Vector3
var routine_refresh := 0.0
var routine_label := ""

func _ready() -> void:
	add_to_group("story_interactable")
	home_position = position
	routine_target = position
	_build_figure()
	chat_cooldown = Timer.new()
	chat_cooldown.name = "ChatCooldown"
	chat_cooldown.one_shot = true
	chat_cooldown.wait_time = 45.0
	add_child(chat_cooldown)
	_update_daily_routine(true)

func _process(delta: float) -> void:
	routine_refresh += delta
	if routine_refresh >= 5.0:
		routine_refresh = 0.0
		_update_daily_routine(false)
	var previous_position := position
	position = position.move_toward(routine_target, delta * 1.8)
	var movement := position - previous_position
	if movement.length_squared() > 0.0005:
		rotation.y = lerp_angle(rotation.y, atan2(-movement.x, -movement.z), delta * 4.0)

func _update_daily_routine(force: bool) -> void:
	var world := get_parent()
	if not is_instance_valid(world) or not world.has_method("get_world_clock_hours"):
		return
	var hour := float(world.call("get_world_clock_hours"))
	var next_target := home_position
	var next_label := "at home"
	if hour >= 6.0 and hour < 11.0:
		next_target = home_position + morning_offset
		next_label = "out for a morning walk"
	elif hour >= 11.0 and hour < 16.0:
		next_target = home_position + afternoon_offset
		next_label = "around the neighbourhood"
	elif hour >= 16.0 and hour < 21.0:
		next_target = home_position + evening_offset
		next_label = "enjoying the evening"
	if force or next_label != routine_label:
		routine_target = next_target
		routine_label = next_label

func _build_figure() -> void:
	var body := MeshInstance3D.new()
	var capsule := CapsuleMesh.new()
	capsule.radius = 0.32
	capsule.height = 1.55
	body.mesh = capsule
	body.position.y = 0.78
	var cloth := StandardMaterial3D.new()
	cloth.albedo_color = shirt_color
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
	if chat_cooldown.time_left > 0.0:
		if is_instance_valid(hud):
			hud.call("show_message", "%s is %s. Say hello again in a moment." % [character_name, routine_label])
		return
	var progression := get_tree().get_first_node_in_group("world_progression")
	var relationship := 0
	if is_instance_valid(progression):
		relationship = int(progression.call("get_npc_relationship", npc_id))
		var updated_relationship := int(progression.call("remember_npc", npc_id, 3))
		if updated_relationship > relationship:
			progression.call("add_reputation", 1)
		relationship = updated_relationship
	chat_cooldown.start()
	var reply := opening_line
	if relationship >= 25:
		reply = "Lovely to see you again, Arjun. You're becoming part of the neighbourhood. " + opening_line
	elif relationship >= 10:
		reply = "It's nice to see a familiar face around here. " + opening_line
	if is_instance_valid(hud):
		hud.call("show_dialogue", character_name, "%s\n\n%s\nNeighbour friendship: %d / 100" % [reply, "I'm %s." % routine_label.capitalize(), relationship])
