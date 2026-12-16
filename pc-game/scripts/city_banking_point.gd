extends Node3D
class_name CityBankingPoint

@export_enum("branch", "deposit_atm", "withdraw_atm", "savings_desk") var point_role: String = "branch"
@export var display_name: String = "State Bank of India · Marina Branch"
const TRANSACTION_AMOUNT := 100

func _ready() -> void:
	add_to_group("story_interactable")
	_build_visuals()

func _mat(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.albedo_color = color
	material.roughness = 0.86
	return material

func _box(size: Vector3, at: Vector3, color: Color) -> void:
	var node := MeshInstance3D.new()
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	node.position = at
	node.material_override = _mat(color)
	add_child(node)

func _build_visuals() -> void:
	if point_role == "branch":
		_box(Vector3(9,3.2,6), Vector3(0,1.6,0), Color(0.78,0.78,0.7))
		_box(Vector3(9.3,0.25,6.3), Vector3(0,3.3,0), Color(0.12,0.3,0.48))
		_box(Vector3(4.2,1.0,0.18), Vector3(0,2.6,-3.08), Color(0.1,0.34,0.58))
		var sign := Label3D.new()
		sign.text = "STATE BANK OF INDIA"
		sign.position = Vector3(0,3.7,-3.15)
		sign.font_size = 24
		sign.outline_size = 6
		sign.modulate = Color(1,0.94,0.75)
		add_child(sign)
		_box(Vector3(3.4,0.9,0.8), Vector3(0,0.48,-1.4), Color(0.38,0.27,0.18))
		_box(Vector3(3.0,0.12,0.7), Vector3(0,0.98,-1.4), Color(0.2,0.4,0.58))
	else:
		_box(Vector3(1.6,2.2,0.8), Vector3(0,1.1,0), Color(0.16,0.3,0.46))
		_box(Vector3(1.2,0.7,0.12), Vector3(0,1.55,-0.46), Color(0.08,0.12,0.16))
		_box(Vector3(0.5,0.12,0.12), Vector3(0,0.75,-0.46), Color(0.7,0.75,0.78))
		var sign := Label3D.new()
		match point_role:
			"deposit_atm": sign.text = "CASH DEPOSIT"
			"withdraw_atm": sign.text = "CASH WITHDRAWAL"
			"savings_desk": sign.text = "SAVINGS DESK"
		sign.position = Vector3(0,2.45,0)
		sign.font_size = 16
		sign.outline_size = 5
		sign.modulate = Color(1,0.94,0.75)
		add_child(sign)

func interact() -> void:
	var hud := get_tree().get_first_node_in_group("game_hud")
	var player := get_tree().get_first_node_in_group("city_player")
	var progression := get_tree().get_first_node_in_group("world_progression")
	if not is_instance_valid(hud) or not is_instance_valid(player) or not is_instance_valid(progression):
		return
	var account_open := bool(player.get("bank_account_open"))
	var bank_balance := int(player.get("bank_balance"))
	var cash := int(player.get("cash_balance"))
	match point_role:
		"branch":
			if not account_open:
				player.set("bank_account_open", true)
				if player.has_method("save_now"):
					player.call("save_now")
				progression.call("add_reputation", 2)
				hud.show_dialogue(display_name, "Welcome! Your in-game savings account is now open with ₹0. You can use the deposit and withdrawal machines nearby. This is a fictional game wallet, not a real bank account.")
			else:
				hud.show_dialogue(display_name, "Your account is active. Available bank balance: ₹%d. Cash carried: ₹%d. Use the nearby machines for ₹100 deposits and withdrawals." % [bank_balance,cash])
		"deposit_atm":
			if not account_open:
				hud.show_message("Open your in-game account at the bank branch first.")
				return
			if cash < TRANSACTION_AMOUNT:
				hud.show_message("You need ₹100 cash to make this deposit. Current cash: ₹%d." % cash)
				return
			player.set("cash_balance", cash - TRANSACTION_AMOUNT)
			player.set("bank_balance", bank_balance + TRANSACTION_AMOUNT)
			if player.has_method("save_now"):
				player.call("save_now")
			hud.show_dialogue("Cash Deposit", "₹100 deposited successfully. Bank balance: ₹%d. Cash remaining: ₹%d." % [bank_balance + TRANSACTION_AMOUNT,cash - TRANSACTION_AMOUNT])
		"withdraw_atm":
			if not account_open:
				hud.show_message("Open your in-game account at the bank branch first.")
				return
			if bank_balance < TRANSACTION_AMOUNT:
				hud.show_message("Insufficient bank balance. Available: ₹%d. A withdrawal requires ₹100." % bank_balance)
				return
			player.set("cash_balance", cash + TRANSACTION_AMOUNT)
			player.set("bank_balance", bank_balance - TRANSACTION_AMOUNT)
			if player.has_method("save_now"):
				player.call("save_now")
			hud.show_dialogue("Cash Withdrawal", "₹100 withdrawn successfully. Bank balance: ₹%d. Cash carried: ₹%d." % [bank_balance - TRANSACTION_AMOUNT,cash + TRANSACTION_AMOUNT])
		"savings_desk":
			if not account_open:
				hud.show_message("Open your in-game account at the bank branch first.")
				return
			hud.show_dialogue("Savings Desk", "Your in-game savings balance is ₹%d. Deposits and withdrawals are available in ₹100 amounts. There are no fees or real-money transactions." % bank_balance)
