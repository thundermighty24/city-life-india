extends Node3D
class_name ResidentialAmenity

@export_enum("bed", "kitchen", "dining", "shower", "wardrobe", "sofa", "television") var amenity_type := "bed"
@export var display_name := "Home amenity"
@export var home_id := "residential_home"

func _ready() -> void:
	add_to_group("story_interactable")
	add_to_group("residential_amenities")

func interact() -> void:
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		return
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	var progression := get_tree().get_first_node_in_group("world_progression")
	var hud := get_tree().get_first_node_in_group("game_hud")
	match amenity_type:
		"bed":
			player.set("sprint_stamina", 100.0)
			player.set("health", minf(float(player.get("max_health")), float(player.get("health")) + 20.0))
			var world := get_tree().current_scene
			if is_instance_valid(world) and world.has_method("sleep_until_morning"):
				world.call("sleep_until_morning")
			_show(hud, "You rested at home. Health and stamina restored.")
		"kitchen", "dining":
			if not is_instance_valid(inventory):
				_show(hud, "Kitchen inventory is unavailable.")
				return
			var used_item := ""
			for item_id in ["meal_fish_roast", "meal_coconut_rice", "meal_fish_curry", "snack_tea", "snack_banana"]:
				if int(inventory.call("get_quantity", item_id)) > 0 and bool(inventory.call("use_item", item_id)):
					used_item = item_id
					break
			if used_item.is_empty():
				_show(hud, "No food at home. Visit Marina Market or Old Town Chaya.")
			else:
				_show(hud, "Enjoyed %s at home." % used_item.replace("_", " "))
		"shower":
			player.set("hygiene", 100.0)
			if player.has_method("save_now"):
				player.call("save_now")
			if is_instance_valid(hud) and hud.has_method("set_hygiene"):
				hud.call("set_hygiene", 100.0)
			_show(hud, "Fresh shower · hygiene fully restored.")
		"wardrobe":
			if is_instance_valid(hud) and hud.has_method("toggle_inventory"):
				hud.call("toggle_inventory")
			_show(hud, "Wardrobe opened. Choose an owned outfit from your inventory.")
		"sofa":
			player.set("sprint_stamina", minf(100.0, float(player.get("sprint_stamina")) + 28.0))
			_show(hud, "You relaxed on the sofa. Stamina restored.")
		"television":
			var flag := "residence_tv_watched_" + home_id
			if is_instance_valid(progression) and not bool(progression.call("has_world_flag", flag)):
				progression.call("set_world_flag", flag, true)
				progression.call("add_reputation", 1)
				_show(hud, "Local news watched · your neighbourhood reputation improved.")
			else:
				_show(hud, "You catch up on local news from the city.")
	if player.has_method("save_now"):
		player.call("save_now")

func _show(hud: Node, message: String) -> void:
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", message)
