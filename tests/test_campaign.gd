extends SceneTree

const Campaign = preload("res://scripts/campaign_catalog.gd")
const Weapon = preload("res://scripts/weapon_controller.gd")
const Lives = preload("res://scripts/level_lives.gd")
const Wallet = preload("res://scripts/infinite_wallet.gd")
const AmmoCatalog = preload("res://scripts/ammo_catalog.gd")
const ComboCodes = preload("res://scripts/combo_codes.gd")
const LocalMultiplayer = preload("res://scripts/local_multiplayer.gd")

func _initialize() -> void:
	call_deferred("_run_tests")

func _run_tests() -> void:
	var catalog := Campaign.new()
	assert(catalog.levels.size() == 20, "A campanha deve conter 20 níveis.")
	assert(catalog.section_for(1) == 1)
	assert(catalog.section_for(8) == 2)
	assert(catalog.section_for(15) == 3)
	assert(catalog.is_boss_level(7))
	assert(catalog.is_boss_level(14))
	assert(catalog.is_boss_level(20))
	assert(catalog.get_level(1).name == "Despertar na Cidade")
	assert(catalog.get_level(20).name == "O Último Inimigo")

	var arsenal := Weapon.new()
	assert(arsenal.get_ammo_count() == 20)
	assert(arsenal.all_ammo_unlocked(1).size() == 20)
	arsenal.select_ammo(19)
	assert(arsenal.get_selected_ammo().id == "supreme")
	arsenal.select_ammo(9)
	assert(arsenal.fire(Vector2.ZERO, Vector2.RIGHT).size() == 3)

	var ammo_catalog := AmmoCatalog.new()
	assert(ammo_catalog.unlocked_for_level(1).size() == 20)
	assert(ammo_catalog.unlocked_for_level(20).size() == 20)

	var life_system := Lives.new()
	life_system.start_level()
	assert(life_system.get_lives_display() == "3/3")
	assert(life_system.lose_life())
	assert(life_system.lose_life())
	assert(not life_system.lose_life())
	life_system.start_level()
	assert(life_system.get_lives_display() == "3/3", "As vidas devem reiniciar em cada nível.")

	var money := Wallet.new()
	assert(money.has_enough(999999999))
	assert(money.spend(999999999))
	money.add_coins(500)
	assert(money.get_balance_display() == "∞")

	var combo_system := ComboCodes.new()
	var activated_codes: Array[String] = []
	combo_system.code_activated.connect(func(code_id: String, _display_name: String): activated_codes.append(code_id))
	for code_id in ComboCodes.CODES:
		var sequence: Array = ComboCodes.CODES[code_id]["sequence"]
		for button_name in sequence:
			combo_system.register_input(str(button_name))
		assert(activated_codes.has(str(code_id)), "O código secreto não foi ativado: " + str(code_id))
		activated_codes.clear()

	var multiplayer_system := LocalMultiplayer.new()
	root.add_child(multiplayer_system)
	assert(multiplayer_system.join_wifi_room("not-an-ip") == ERR_INVALID_PARAMETER, "O sistema deve rejeitar endereços inválidos.")
	assert(multiplayer_system.join_from_invite("convite-inválido") == ERR_INVALID_DATA, "O sistema deve rejeitar convites inválidos.")
	multiplayer_system.disconnect_session()
	multiplayer_system.queue_free()

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	assert(main_scene != null, "A cena principal tem de carregar.")
	var instance := main_scene.instantiate()
	root.add_child(instance)
	await process_frame
	assert(instance.level_number >= 1 and instance.level_number <= 20, "A cena principal deve iniciar num nível válido.")
	instance.queue_free()
	print("WYZEN KILLER: testes de campanha, armas, munições, vidas, carteira, códigos secretos, rede local e cena principal passaram.")
	quit(0)
