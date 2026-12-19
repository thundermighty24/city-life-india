extends Node3D

@export var property_id: String = "marina_room"
@export var furniture_id: String = "sofa"
@export var display_name: String = "Living room sofa"

func _ready() -> void:
	add_to_group("story_interactable")

func interact() -> void:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(progression) or not progression.call("owns_property", property_id):
		_show_message("Purchase this home before using its furniture.")
		return
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player):
		return
	match furniture_id:
		"sofa":
			_restore_stamina(player, 28.0)
			_show_message("You relax on the sofa. Stamina restored.")
		"dining":
			_use_meal(player)
		"television":
			_watch_television(progression)
		"wardrobe":
			_open_wardrobe()
		"kitchen":
			_prepare_tea()
		"shower":
			_take_shower(player)
		_:
			_show_message("%s is ready to use." % display_name)

func _use_meal(player: Node) -> void:
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(inventory):
		_show_message("Your kitchen inventory is unavailable.")
		return
	var food_options: Array[Dictionary] = [
		{"id":"meal_fish_curry", "stamina":42.0, "name":"Coastal Fish Meal"},
		{"id":"snack_tea", "stamina":22.0, "name":"Chaya & Snack"},
		{"id":"snack_banana", "stamina":12.0, "name":"Banana"}
	]
	for food in food_options:
		var item_id := str(food.id)
		if int(inventory.call("get_quantity", item_id)) > 0 and inventory.call("consume", item_id, 1):
			_restore_stamina(player, float(food.stamina))
			_show_message("You enjoyed %s at home. Stamina restored." % str(food.name))
			return
	_show_message("No food available. Visit Marina Market to buy a meal or snack.")

func _prepare_tea() -> void:
	var inventory := get_tree().get_first_node_in_group("world_inventory")
	if not is_instance_valid(inventory):
		_show_message("Your kitchen inventory is unavailable.")
		return
	if inventory.has_method("craft_home_meal") and inventory.call("craft_home_meal"):
		return
	if int(inventory.call("get_quantity", "snack_tea")) > 0 and inventory.call("consume", "snack_tea", 1):
		var player := get_tree().get_first_node_in_group("city_player")
		if is_instance_valid(player):
			_restore_stamina(player, 16.0)
		_show_message("Fresh chaya prepared. Take a quiet break in your kitchen.")

func _watch_television(progression: Node) -> void:
	var flag := "home_tv_watched_" + property_id
	var first_visit: bool = not bool(progression.call("has_world_flag", flag))
	progression.call("set_world_flag", flag, true)
	if first_visit:
		_show_message("You switch on the television and unwind at home.")
	else:
		_show_message("You enjoy another quiet moment watching television.")

func _open_wardrobe() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("toggle_inventory"):
		hud.call("toggle_inventory")
		_show_message("Wardrobe opened. Equip an outfit from your inventory.")
	else:
		_show_message("Your wardrobe is unavailable right now.")

func _take_shower(player: Node) -> void:
	player.set("hygiene", 100.0)
	if player.has_method("save_now"):
		player.call("save_now")
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud):
		hud.call("set_hygiene", 100.0)
		_show_message("You took a refreshing shower. Hygiene fully restored.")

func _restore_stamina(player: Node, amount: float) -> void:
	player.set("sprint_stamina", minf(100.0, float(player.get("sprint_stamina")) + amount))
	if player.has_method("save_now"):
		player.call("save_now")

func _show_message(message: String) -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", message)
