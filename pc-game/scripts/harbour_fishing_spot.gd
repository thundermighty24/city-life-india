extends Node3D
class_name HarbourFishingSpot

@export var fishing_spot_name: String = "Marina Harbour Fishing Jetty"
@export var fish_item_id: String = "ingredient_fish"
@export var catch_cooldown_seconds: float = 12.0
@export var stamina_cost: float = 8.0

var cooldown_remaining := 0.0
var catch_number := 0

func _ready() -> void:
	add_to_group("story_interactable")
	_build_fishing_spot()

func _process(delta: float) -> void:
	cooldown_remaining = maxf(0.0, cooldown_remaining - delta)

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.88
	return material

func _box(parent: Node3D, size: Vector3, at: Vector3, color: Color) -> void:
	var mesh := MeshInstance3D.new()
	var shape := BoxMesh.new()
	shape.size = size
	mesh.mesh = shape
	mesh.position = at
	mesh.material_override = _mat(color)
	parent.add_child(mesh)

func _build_fishing_spot() -> void:
	# Timber jetty, mooring posts, a small fishing boat and a visible casting rod.
	_box(self, Vector3(5.2, 0.28, 10.0), Vector3(0.0, 0.0, -1.0), Color(0.42, 0.29, 0.18))
	for x in [-2.35, 2.35]:
		for z in [-5.2, 3.2]:
			_box(self, Vector3(0.28, 1.6, 0.28), Vector3(x, 0.8, z), Color(0.27, 0.19, 0.13))
	_box(self, Vector3(0.16, 3.0, 0.16), Vector3(1.75, 1.5, -2.7), Color(0.3, 0.21, 0.14))
	_box(self, Vector3(2.0, 0.16, 0.16), Vector3(0.9, 2.9, -2.7), Color(0.22, 0.16, 0.12))
	var boat := Node3D.new()
	boat.name = "FishingBoat"
	boat.position = Vector3(4.0, -0.15, -3.2)
	add_child(boat)
	_box(boat, Vector3(2.1, 0.42, 4.8), Vector3(0.0, 0.0, 0.0), Color(0.1, 0.25, 0.31))
	_box(boat, Vector3(1.5, 0.68, 1.8), Vector3(0.0, 0.52, -0.35), Color(0.82, 0.78, 0.64))
	_box(boat, Vector3(1.65, 0.12, 1.95), Vector3(0.0, 0.9, -0.35), Color(0.72, 0.16, 0.12))
	var sign := Label3D.new()
	sign.text = "MARINA FISHING JETTY\\nCAST · WAIT · REEL IN"
	sign.position = Vector3(0.0, 2.2, 3.2)
	sign.font_size = 25
	sign.outline_size = 7
	sign.modulate = Color(1.0, 0.94, 0.78)
	add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(inventory):
		return
	if cooldown_remaining > 0.0:
		hud.show_message("The line is back in the water. Try fishing again in %d seconds." % ceili(cooldown_remaining))
		return
	var stamina := float(player.get("sprint_stamina"))
	if stamina < stamina_cost:
		hud.show_message("You are too tired to fish. Rest until your stamina recovers.")
		return
	# A short cast-and-reel activity. Every successful session adds a real inventory item.
	player.set("sprint_stamina", maxf(0.0, stamina - stamina_cost))
	if hud.has_method("set_stamina"):
		hud.call("set_stamina", float(player.get("sprint_stamina")), false)
	if not bool(inventory.call("add_item", fish_item_id, 1)):
		hud.show_message("There is no room for today's catch. Check your inventory.")
		return
	catch_number += 1
	cooldown_remaining = catch_cooldown_seconds
	if player.has_method("save_now"):
		player.call("save_now")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if is_instance_valid(progression):
		progression.call("add_reputation", 2)
		progression.call("remember_npc", "suresh_fish_seller", 1)
	var quantity := int(inventory.call("get_quantity", fish_item_id))
	hud.show_dialogue(fishing_spot_name, "You cast the line and reel in a fresh fish! Added to your inventory. Fresh fish owned: %d. Take it to the Harbour Fish Auction to sell for ₹110, or save it for cooking." % quantity)
