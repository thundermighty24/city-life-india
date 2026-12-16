extends Node
class_name WorldInventoryManager

signal inventory_changed(item_id: String, quantity: int)
signal purchase_completed(item_id: String, quantity: int, total_cost: int)
signal purchase_failed(reason: String)

const SAVE_PATH := "user://city_life_india_inventory.cfg"
const SAVE_VERSION := 1

# Original fictional game catalogue. Item IDs are stable save identifiers.
const CATALOG := {
	"snack_banana": {"name": "Banana", "category": "food", "price": 15, "stack": true, "unlock": ""},
	"snack_tea": {"name": "Chaya & Snack", "category": "food", "price": 35, "stack": true, "unlock": ""},
	"meal_fish_curry": {"name": "Coastal Fish Meal", "category": "food", "price": 120, "stack": true, "unlock": ""},
	"meal_fish_roast": {"name": "Kerala Fish Roast", "category": "food", "price": 135, "stack": true, "unlock": ""},
	"meal_coconut_rice": {"name": "Thenga Choru", "category": "food", "price": 95, "stack": true, "unlock": ""},
	"ingredient_rice": {"name": "Rice Pack", "category": "food", "price": 45, "stack": true, "unlock": ""},
	"ingredient_fish": {"name": "Fresh Fish", "category": "food", "price": 85, "stack": true, "unlock": ""},
	"ingredient_spices": {"name": "Kerala Curry Spices", "category": "food", "price": 25, "stack": true, "unlock": ""},
	"ingredient_coconut": {"name": "Coconut Milk", "category": "food", "price": 30, "stack": true, "unlock": ""},
	"water_bottle": {"name": "Water Bottle", "category": "supplies", "price": 20, "stack": true, "unlock": ""},
	"first_aid_kit": {"name": "First Aid Kit", "category": "equipment", "price": 150, "stack": true, "unlock": "clinic_access"},
	"armor_coastal_vest": {"name": "Coastal Protective Vest", "category": "armor", "price": 2400, "stack": false, "unlock": ""},
	"toolkit_basic": {"name": "Basic Toolkit", "category": "equipment", "price": 250, "stack": false, "unlock": "garage_access"},
	"ammo_light": {"name": "Light Ammo Pack", "category": "ammunition", "price": 80, "stack": true, "unlock": "licensed_armoury_access"},
	"weapon_coastline_9": {"name": "Coastline-9", "category": "weapon", "price": 1800, "stack": false, "unlock": "licensed_armoury_access"},
	"weapon_monsoon_sg": {"name": "Monsoon SG", "category": "weapon", "price": 3200, "stack": false, "unlock": "licensed_armoury_access"},
	"weapon_harbour_carbine": {"name": "Harbour Carbine", "category": "weapon", "price": 5200, "stack": false, "unlock": "advanced_armoury_access"},
	"outfit_market_day": {"name": "Market Day Outfit", "category": "clothing", "price": 450, "stack": false, "unlock": ""},
	"outfit_coastal_formal": {"name": "Coastal Formal Outfit", "category": "clothing", "price": 1250, "stack": false, "unlock": "city_reputation_known"},
	"vehicle_paint_token": {"name": "Custom Paint Voucher", "category": "vehicle_upgrade", "price": 600, "stack": true, "unlock": "garage_access"}
}

var inventory: Dictionary = {}
var purchased_once: Dictionary = {}
var cheat_update_enabled: bool = false
var redeemed_cheats: Dictionary = {}
var equipped_items: Dictionary = {"weapon": "", "clothing": "", "equipment": ""}

func _ready() -> void:
	add_to_group("world_inventory")
	_load_inventory()

func get_catalog(category: String = "") -> Array[Dictionary]:
	var result: Array[Dictionary] = []
	for item_id in CATALOG:
		var item: Dictionary = CATALOG[item_id]
		if category.is_empty() or str(item.get("category", "")) == category:
			var row := item.duplicate(true)
			row["id"] = item_id
			row["owned"] = get_quantity(item_id)
			result.append(row)
	return result

func get_quantity(item_id: String) -> int:
	return int(inventory.get(item_id, 0))

func add_item(item_id: String, quantity: int = 1) -> bool:
	# Reward path for earned items such as fish caught in the harbour.
	if not CATALOG.has(item_id) or quantity < 1 or quantity > 99:
		return false
	var item: Dictionary = CATALOG[item_id]
	if not bool(item.get("stack", true)) and (quantity != 1 or get_quantity(item_id) > 0):
		return false
	inventory[item_id] = get_quantity(item_id) + quantity
	_save_inventory()
	inventory_changed.emit(item_id, get_quantity(item_id))
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "Collected %s × %d" % [str(item.get("name", item_id)), quantity])
	return true

func purchase(item_id: String, quantity: int = 1) -> bool:
	if not CATALOG.has(item_id):
		return _fail("This item is not available in the catalogue.")
	if quantity < 1 or quantity > 99:
		return _fail("Choose a quantity between 1 and 99.")
	var item: Dictionary = CATALOG[item_id]
	if not bool(item.get("stack", true)) and quantity != 1:
		return _fail("This item can only be purchased one at a time.")
	var unlock_id := str(item.get("unlock", ""))
	if not unlock_id.is_empty() and not _is_unlocked(unlock_id):
		return _fail("This item is locked. Progress through the story to unlock it.")
	if not bool(item.get("stack", true)) and get_quantity(item_id) > 0:
		return _fail("You already own this item.")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player) or player.get("cash_balance") == null:
		return _fail("Player wallet is unavailable.")
	var total_cost := int(item.get("price", 0)) * quantity
	if int(player.cash_balance) < total_cost:
		return _fail("Not enough money. You need ₹%d." % total_cost)
	player.set("cash_balance", int(player.get("cash_balance")) - total_cost)
	inventory[item_id] = get_quantity(item_id) + quantity
	purchased_once[item_id] = true
	if player.has_method("save_now"):
		player.call("save_now")
	_save_inventory()
	inventory_changed.emit(item_id, get_quantity(item_id))
	purchase_completed.emit(item_id, quantity, total_cost)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "Purchased %s × %d · ₹%d" % [str(item.get("name", item_id)), quantity, total_cost])
	return true

func craft_home_meal() -> bool:
	return craft_restaurant_dish("meal_fish_curry")

func craft_restaurant_dish(dish_id: String) -> bool:
	var recipes := {
		"meal_fish_curry": {"ingredients": {"ingredient_rice": 1, "ingredient_fish": 1, "ingredient_spices": 1, "ingredient_coconut": 1}, "name": "Kerala Fish Curry Meal"},
		"meal_fish_roast": {"ingredients": {"ingredient_fish": 1, "ingredient_spices": 2, "ingredient_coconut": 1}, "name": "Kerala Fish Roast"},
		"meal_coconut_rice": {"ingredients": {"ingredient_rice": 1, "ingredient_spices": 1, "ingredient_coconut": 2}, "name": "Thenga Choru"}
	}
	if not recipes.has(dish_id) or not CATALOG.has(dish_id):
		return _fail("That dish is not on the kitchen menu.")
	var recipe: Dictionary = recipes[dish_id]
	var ingredients: Dictionary = recipe["ingredients"]
	for ingredient_id in ingredients:
		if get_quantity(str(ingredient_id)) < int(ingredients[ingredient_id]):
			return _fail("Missing ingredients for %s. Check the recipe and shop at Marina Market." % str(recipe["name"]))
	for ingredient_id in ingredients:
		consume(str(ingredient_id), int(ingredients[ingredient_id]))
	inventory[dish_id] = get_quantity(dish_id) + 1
	_save_inventory()
	inventory_changed.emit(dish_id, get_quantity(dish_id))
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "%s prepared and added to your inventory." % str(recipe["name"]))
	return true

func equip_item(item_id: String) -> bool:
	if not CATALOG.has(item_id):
		return _fail("That item cannot be equipped.")
	if get_quantity(item_id) <= 0:
		return _fail("You do not own that item.")
	var item: Dictionary = CATALOG[item_id]
	var category := str(item.get("category", ""))
	if category not in ["weapon", "clothing", "equipment", "armor"]:
		return _fail("This item is used directly and cannot be equipped.")
	var unlock_id := str(item.get("unlock", ""))
	if not unlock_id.is_empty() and not _is_unlocked(unlock_id):
		return _fail("This item is still locked.")
	equipped_items[category] = item_id
	_save_inventory()
	var player := get_tree().get_first_node_in_group("city_player")
	if is_instance_valid(player) and player.has_method("apply_equipped_item"):
		player.call("apply_equipped_item", category, item_id)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", "%s equipped." % str(item.get("name", item_id)))
	inventory_changed.emit(item_id, get_quantity(item_id))
	return true

func get_equipped_item(category: String) -> String:
	return str(equipped_items.get(category, ""))

func use_item(item_id: String) -> bool:
	if not CATALOG.has(item_id) or get_quantity(item_id) <= 0:
		return _fail("You do not have that item.")
	var player := get_tree().get_first_node_in_group("city_player")
	if not is_instance_valid(player) or not player.has_method("apply_consumable"):
		return _fail("The item cannot be used right now.")
	if not bool(player.call("apply_consumable", item_id)):
		return _fail("This item cannot be used in the current condition.")
	if not consume(item_id, 1):
		return false
	return true

func consume(item_id: String, quantity: int = 1) -> bool:
	if quantity < 1 or get_quantity(item_id) < quantity:
		return false
	inventory[item_id] = get_quantity(item_id) - quantity
	if int(inventory[item_id]) <= 0:
		inventory.erase(item_id)
	_save_inventory()
	inventory_changed.emit(item_id, get_quantity(item_id))
	return true

func set_cheat_update_enabled(enabled: bool) -> void:
	# Keep false in the launch build. A later, deliberate post-launch update can enable it.
	cheat_update_enabled = enabled
	_save_inventory()

func redeem_cheat(cheat_id: String) -> bool:
	if not cheat_update_enabled:
		return _fail("Secret codes are not available in this edition yet.")
	if cheat_id.is_empty() or redeemed_cheats.has(cheat_id):
		return false
	# Cheat effects are intentionally registered in a later post-launch update.
	return _fail("This secret code is not recognised.")

func _is_unlocked(unlock_id: String) -> bool:
	var progression := get_tree().get_first_node_in_group("world_progression")
	if unlock_id == "city_reputation_known":
		return is_instance_valid(progression) and int(progression.reputation) >= 50
	return is_instance_valid(progression) and progression.has_method("has_world_flag") and progression.call("has_world_flag", unlock_id)

func _fail(reason: String) -> bool:
	purchase_failed.emit(reason)
	var hud := get_tree().get_first_node_in_group("game_hud")
	if is_instance_valid(hud) and hud.has_method("show_message"):
		hud.call("show_message", reason)
	return false

func _load_inventory() -> void:
	var config := ConfigFile.new()
	if config.load(SAVE_PATH) != OK:
		return
	var version := int(config.get_value("meta", "version", 0))
	if version > SAVE_VERSION:
		push_warning("Inventory save is from a newer build; using an empty inventory.")
		return
	var saved_inventory: Variant = config.get_value("inventory", "items", {})
	var saved_purchased_once: Variant = config.get_value("inventory", "purchased_once", {})
	var saved_redeemed_cheats: Variant = config.get_value("secrets", "redeemed", {})
	var saved_equipped: Variant = config.get_value("inventory", "equipped", equipped_items)
	inventory = saved_inventory if saved_inventory is Dictionary else {}
	purchased_once = saved_purchased_once if saved_purchased_once is Dictionary else {}
	redeemed_cheats = saved_redeemed_cheats if saved_redeemed_cheats is Dictionary else {}
	equipped_items = saved_equipped if saved_equipped is Dictionary else {"weapon": "", "clothing": "", "equipment": ""}
	_sanitize_inventory_state()
	# Never enable secret codes from a save file; release builds control this gate.

func _sanitize_inventory_state() -> void:
	# Ignore unknown, negative and malformed entries in older or damaged save data.
	var cleaned_inventory: Dictionary = {}
	for saved_item_id in inventory:
		var item_id := str(saved_item_id)
		if not CATALOG.has(item_id):
			continue
		var quantity := int(inventory[saved_item_id])
		if quantity <= 0:
			continue
		var item: Dictionary = CATALOG[item_id]
		if not bool(item.get("stack", true)):
			quantity = 1
		else:
			quantity = mini(quantity, 999)
		cleaned_inventory[item_id] = quantity
	inventory = cleaned_inventory

	var cleaned_equipped := {"weapon": "", "clothing": "", "equipment": "", "armor": ""}
	for category in cleaned_equipped:
		var item_id := str(equipped_items.get(category, ""))
		if not CATALOG.has(item_id):
			continue
		var item: Dictionary = CATALOG[item_id]
		if str(item.get("category", "")) == category and int(inventory.get(item_id, 0)) > 0:
			cleaned_equipped[category] = item_id
	equipped_items = cleaned_equipped

func _save_inventory() -> void:
	var config := ConfigFile.new()
	config.set_value("meta", "version", SAVE_VERSION)
	config.set_value("inventory", "items", inventory)
	config.set_value("inventory", "purchased_once", purchased_once)
	config.set_value("inventory", "equipped", equipped_items)
	config.set_value("secrets", "redeemed", redeemed_cheats)
	var error := config.save(SAVE_PATH)
	if error != OK:
		push_error("Could not save City Life India inventory: %s" % error)
