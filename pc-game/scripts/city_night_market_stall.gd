extends Node3D
class_name CityNightMarketStall

@export var stall_name := "Kochi Street Food"
@export var item_id := "meal_coconut_rice"
@export var item_name := "Thenga Choru"
@export var item_price := 95
@export var stamina_recovery := 12.0
@export var stall_color := Color(0.72,0.34,0.16)

func _ready() -> void:
	add_to_group("story_interactable")
	_build_stall()

func _material(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _box(parent: Node3D, size: Vector3, position: Vector3, color: Color) -> void:
	var part := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	part.mesh = mesh
	part.position = position
	part.material_override = _material(color)
	parent.add_child(part)

func _build_stall() -> void:
	_box(self,Vector3(3.8,0.95,1.5),Vector3(0.0,0.48,0.0),Color(0.38,0.24,0.15))
	_box(self,Vector3(4.2,0.16,2.0),Vector3(0.0,1.1,0.0),Color(0.82,0.72,0.53))
	_box(self,Vector3(4.5,0.18,2.3),Vector3(0.0,2.15,0.0),stall_color)
	for x in [-1.9,1.9]:
		_box(self,Vector3(0.14,2.2,0.14),Vector3(x,1.1,0.0),Color(0.27,0.25,0.21))
	var sign := Label3D.new()
	sign.text = "%s\n%s · ₹%d" % [stall_name.to_upper(),item_name.to_upper(),item_price]
	sign.position = Vector3(0.0,2.85,-0.9)
	sign.font_size = 17
	sign.outline_size = 6
	sign.modulate = Color(1.0,0.91,0.72)
	add_child(sign)
	var light := OmniLight3D.new()
	light.position = Vector3(0.0,2.0,1.0)
	light.light_color = Color(1.0,0.67,0.36)
	light.light_energy = 0.8
	light.omni_range = 7.0
	add_child(light)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(inventory):
		return
	if not inventory.call("purchase",item_id,1):
		return
	var stamina := minf(100.0,float(player.get("sprint_stamina"))+stamina_recovery)
	player.set("sprint_stamina",stamina)
	if player.has_method("save_now"):
		player.call("save_now")
	if hud.has_method("set_stamina"):
		hud.call("set_stamina",stamina,false)
	hud.call("show_dialogue",stall_name,"Enjoy your %s! Paid ₹%d. Stamina restored by %d." % [item_name,item_price,int(stamina_recovery)])
