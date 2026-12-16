extends Node3D
class_name CityEntertainmentStage

@export var venue_name := "Marina Open-Air Amphitheatre"
@export var cooldown_seconds := 240.0
@export var stamina_reward := 18.0
@export var reputation_reward := 3

var _available := true

func _ready() -> void:
	add_to_group("story_interactable")
	_build_venue()

func _material(color: Color, roughness := 0.9) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = roughness
	return material

func _box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = position
	part.material_override = _material(color)
	parent.add_child(part)

func _build_venue() -> void:
	# Low raised performance platform and a simple open-air canopy.
	_box(self, Vector3(12.0,0.45,6.0), Vector3(0.0,0.23,0.0), Color(0.38,0.25,0.17))
	_box(self, Vector3(12.5,0.18,6.5), Vector3(0.0,0.55,0.0), Color(0.63,0.48,0.30))
	for x in [-5.4,5.4]:
		for z in [-2.4,2.4]:
			_box(self, Vector3(0.22,3.0,0.22), Vector3(x,2.0,z), Color(0.28,0.31,0.29))
	_box(self, Vector3(11.2,0.2,5.8), Vector3(0.0,3.55,0.0), Color(0.13,0.34,0.34))
	# Three stepped audience benches facing the stage.
	for row in range(3):
		_box(self, Vector3(13.0,0.35,0.75), Vector3(0.0,0.28+float(row)*0.38,5.0+float(row)*1.45), Color(0.47,0.30,0.19))
	# Warm stage lights and a sign visible from the plaza.
	for x in [-4.5,0.0,4.5]:
		var lamp := OmniLight3D.new()
		lamp.position = Vector3(x,3.0,-2.0)
		lamp.light_color = Color(1.0,0.72,0.43)
		lamp.light_energy = 0.8
		lamp.omni_range = 8.0
		add_child(lamp)
	var sign := Label3D.new()
	sign.text = "MARINA OPEN-AIR AMPHITHEATRE\nCOMMUNITY MUSIC · DANCE · THEATRE"
	sign.position = Vector3(0.0,4.25,-3.1)
	sign.font_size = 22
	sign.outline_size = 7
	sign.modulate = Color(1.0,0.9,0.68)
	add_child(sign)

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if not is_instance_valid(player) or not is_instance_valid(hud):
		return
	if not _available:
		hud.call("show_message", "The next community performance begins in a few minutes. Take a seat and enjoy the venue.")
		return
	_available = false
	var stamina := minf(100.0, float(player.get("sprint_stamina")) + stamina_reward)
	player.set("sprint_stamina", stamina)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", stamina, false)
	if is_instance_valid(progression):
		progression.call("add_reputation", reputation_reward)
		progression.call("remember_npc", "asha_marina", 1)
		progression.call("remember_npc", "fathima_old_town", 1)
		var attended := int(progression.get("player_style").get("community_performances_attended", 0)) + 1
		progression.call("set_player_style", "community_performances_attended", attended)
		hud.call("show_dialogue", venue_name, "You enjoy a local community performance and spend a relaxing evening with the neighbourhood. Stamina +%d · Reputation +%d · Performances attended: %d." % [int(stamina_reward), reputation_reward, attended])
	else:
		hud.call("show_message", "You enjoy a community performance. Stamina restored.")
	await get_tree().create_timer(cooldown_seconds).timeout
	_available = true
