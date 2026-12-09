extends Node2D

const WORLD_WIDTH := 2400.0
const FLOOR_Y := 610.0
const GRAVITY := 1500.0
const BULLET_SPEED := 900.0

var player_pos := Vector2(140, FLOOR_Y - 48)
var player_vel := Vector2.ZERO
var facing := 1.0
var on_floor := true
var health := 100
var ammo_index := 0
var level_number := 1
var score := 0
var camera_x := 0.0
var enemies: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var touch_left := false
var touch_right := false
var touch_jump := false
var touch_fire := false
var game_over := false
var level_complete := false
var fire_cooldown := 0.0
var enemy_spawn_timer := 0.0

const AMMO_NAMES := ["Normal", "Rápida", "Pesada", "Perfurante", "Explosiva", "Incendiária", "Congelante", "Elétrica", "Ricochete", "Tripla", "Plasma", "Tóxica", "Fragmentação", "Laser", "Magnética", "Perseguidora", "Tempestade", "Nuclear", "Antimatéria", "Suprema"]

func _ready() -> void:
	for i in range(3 + level_number):
		_spawn_enemy(650.0 + i * 280.0)
	set_process(true)

func _process(delta: float) -> void:
	if game_over or level_complete:
		queue_redraw()
		return
	var move_dir := 0.0
	if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or touch_left:
		move_dir -= 1.0
	if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or touch_right:
		move_dir += 1.0
	if move_dir != 0:
		facing = sign(move_dir)
	player_vel.x = move_dir * 360.0
	if (Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W) or touch_jump) and on_floor:
		player_vel.y = -620.0
		on_floor = false
	player_vel.y += GRAVITY * delta
	player_pos += player_vel * delta
	player_pos.x = clamp(player_pos.x, 40.0, WORLD_WIDTH - 40.0)
	if player_pos.y >= FLOOR_Y - 48:
		player_pos.y = FLOOR_Y - 48
		player_vel.y = 0
		on_floor = true
	fire_cooldown = maxf(0.0, fire_cooldown - delta)
	if (Input.is_key_pressed(KEY_J) or touch_fire) and fire_cooldown <= 0:
		_fire()
		fire_cooldown = 0.22
	_update_bullets(delta)
	_update_enemies(delta)
	camera_x = clamp(player_pos.x - 400.0, 0.0, WORLD_WIDTH - 1280.0)
	if player_pos.x >= WORLD_WIDTH - 100.0 and enemies.is_empty():
		level_complete = true
		ammo_index = mini(level_number - 1, AMMO_NAMES.size() - 1)
	queue_redraw()

func _fire() -> void:
	bullets.append({"pos": player_pos + Vector2(facing * 38, -10), "dir": facing, "damage": 25 + ammo_index * 2})

func _update_bullets(delta: float) -> void:
	for i in range(bullets.size() - 1, -1, -1):
		var b: Dictionary = bullets[i]
		b.pos += Vector2(b.dir * BULLET_SPEED, 0) * delta
		var hit := false
		for j in range(enemies.size() - 1, -1, -1):
			var e: Dictionary = enemies[j]
			if b.pos.distance_to(e.pos) < 38:
				e.hp -= int(b.damage)
				hit = true
				if e.hp <= 0:
					enemies.remove_at(j)
					score += 100
				break
		if hit or absf(b.pos.x - player_pos.x) > 1100:
			bullets.remove_at(i)

func _update_enemies(delta: float) -> void:
	for e in enemies:
		var direction: float = sign(player_pos.x - e.pos.x)
		if absf(player_pos.x - e.pos.x) > 65:
			e.pos.x += direction * e.speed * delta
			e.facing = direction
		else:
			e.attack_timer -= delta
			if e.attack_timer <= 0:
				health -= 8
				e.attack_timer = 1.0
				if health <= 0:
					game_over = true
	enemy_spawn_timer += delta
	if enemies.size() < mini(3 + level_number, 8) and enemy_spawn_timer > maxf(1.5, 5.0 - level_number * 0.15) and player_pos.x < WORLD_WIDTH - 250:
		_spawn_enemy(minf(WORLD_WIDTH - 150, player_pos.x + 700))
		enemy_spawn_timer = 0

func _spawn_enemy(x: float) -> void:
	var hp := 45 + level_number * 9
	var speed := randf_range(65.0, 105.0) + level_number * 3.0
	enemies.append({"pos": Vector2(x, FLOOR_Y - 42), "hp": hp, "max_hp": hp, "speed": speed, "facing": -1.0, "attack_timer": maxf(0.35, 1.0 - level_number * 0.025)})

func _input(event: InputEvent) -> void:
	if event is InputEventScreenTouch:
		_set_touch(event.position, event.pressed)
	elif event is InputEventScreenDrag:
		_set_touch(event.position, true)
	elif event is InputEventKey and event.pressed and event.keycode == KEY_R and (game_over or level_complete):
		_restart()

func _set_touch(screen_pos: Vector2, pressed: bool) -> void:
	var p := screen_pos
	if p.y > 500:
		if p.x < 180: touch_left = pressed
		elif p.x < 360: touch_right = pressed
		elif p.x > 1080: touch_fire = pressed
		elif p.x > 850: touch_jump = pressed

func _restart() -> void:
	if level_complete:
		level_number = mini(level_number + 1, 20)
	player_pos = Vector2(140, FLOOR_Y - 48)
	player_vel = Vector2.ZERO
	health = 100
	score = 0
	game_over = false
	level_complete = false
	bullets.clear()
	enemies.clear()
	for i in range(3 + level_number): _spawn_enemy(650.0 + i * 280.0)

func _draw() -> void:
	var offset := Vector2(camera_x, 0)
	draw_rect(Rect2(Vector2.ZERO, Vector2(1280, 720)), Color("#17243a"))
	for i in range(16):
		var x := float(i * 180) - fmod(camera_x, 180.0)
		draw_circle(Vector2(x + 50, 130 + (i % 3) * 42), 34, Color("#263b57"))
	draw_rect(Rect2(Vector2(-camera_x, FLOOR_Y), Vector2(WORLD_WIDTH, 110)), Color("#394b3d"))
	draw_rect(Rect2(Vector2(-camera_x, FLOOR_Y), Vector2(WORLD_WIDTH, 8)), Color("#91a56a"))
	for x in range(0, int(WORLD_WIDTH), 160):
		draw_line(Vector2(x - camera_x, FLOOR_Y + 30), Vector2(x + 70 - camera_x, FLOOR_Y + 30), Color("#52634a"), 3)
	for e in enemies:
		var p: Vector2 = e.pos - offset
		draw_circle(p, 27, Color("#c4514b"))
		draw_rect(Rect2(p + Vector2(-25, -42), Vector2(50, 7)), Color("#301f28"))
		draw_rect(Rect2(p + Vector2(-25, -42), Vector2(50 * float(e.hp) / float(e.max_hp), 7)), Color("#ef7770"))
		draw_line(p + Vector2(-10, 0), p + Vector2(18 * e.facing, 0), Color.WHITE, 5)
	for b in bullets:
		draw_circle(b.pos - offset, 7, Color("#ffd166"))
	var pp := player_pos - offset
	draw_circle(pp, 29, Color("#42a5d9"))
	draw_rect(Rect2(pp + Vector2(-17, -10), Vector2(34, 25)), Color("#d5e8f2"))
	draw_line(pp + Vector2(facing * 8, -12), pp + Vector2(facing * 38, -12), Color("#f4d35e"), 8)
	draw_rect(Rect2(25, 22, 220, 18), Color("#492f38"))
	draw_rect(Rect2(25, 22, 220 * float(health) / 100.0, 18), Color("#58c77b"))
	draw_string(ThemeDB.fallback_font, Vector2(25, 65), "WYZEN KILLER  |  NÍVEL %02d/20" % level_number, HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color.WHITE)
	draw_string(ThemeDB.fallback_font, Vector2(25, 95), "SECÇÃO %d/3   VIDA %d   PONTOS %d   MUNIÇÃO: %s" % [int(ceil(float(level_number) / 7.0)), health, score, AMMO_NAMES[ammo_index]], HORIZONTAL_ALIGNMENT_LEFT, -1, 18, Color("#f5f5f5"))
	_draw_button(Vector2(75, 640), "◀")
	_draw_button(Vector2(255, 640), "▶")
	_draw_button(Vector2(930, 640), "SALTO")
	_draw_button(Vector2(1130, 640), "FOGO")
	if game_over or level_complete:
		draw_rect(Rect2(0, 0, 1280, 720), Color(0, 0, 0, 0.72))
		var message := "NÍVEL CONCLUÍDO!" if level_complete else "FIM DE JOGO"
		draw_string(ThemeDB.fallback_font, Vector2(400, 320), message, HORIZONTAL_ALIGNMENT_LEFT, -1, 48, Color.WHITE)
		draw_string(ThemeDB.fallback_font, Vector2(425, 375), "Pressiona R para recomeçar", HORIZONTAL_ALIGNMENT_LEFT, -1, 24, Color("#f5d76e"))

func _draw_button(center: Vector2, label: String) -> void:
	draw_circle(center, 58, Color(0.08, 0.12, 0.18, 0.78))
	draw_arc(center, 58, 0, TAU, 48, Color("#d7e5ef"), 3)
	draw_string(ThemeDB.fallback_font, center + Vector2(-42, 8), label, HORIZONTAL_ALIGNMENT_CENTER, 84, 22, Color.WHITE)
