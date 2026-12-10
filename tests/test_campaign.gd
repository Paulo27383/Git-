extends SceneTree

const Campaign = preload("res://scripts/campaign_catalog.gd")
const Weapon = preload("res://scripts/weapon_controller.gd")
const Lives = preload("res://scripts/level_lives.gd")
const Wallet = preload("res://scripts/infinite_wallet.gd")
const AmmoCatalog = preload("res://scripts/ammo_catalog.gd")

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

	var money := Wallet.new()
	assert(money.has_enough(999999999))
	assert(money.spend(999999999))
	assert(money.get_balance_display() == "∞")

	var main_scene: PackedScene = load("res://scenes/main.tscn")
	assert(main_scene != null, "A cena principal tem de carregar.")
	var instance := main_scene.instantiate()
	root.add_child(instance)
	await process_frame
	assert(instance.level_number == 1, "A cena principal deve iniciar no nível 1 ou progresso guardado.")
	instance.queue_free()
	print("WYZEN KILLER: testes de campanha, armas, munições, vidas, carteira e cena principal passaram.")
	quit(0)
