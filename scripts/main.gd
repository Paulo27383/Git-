extends Node2D

const WORLD_WIDTH := 2400.0
const FLOOR_Y := 610.0
const GRAVITY := 1500.0
const WeaponScript = preload("res://scripts/weapon_controller.gd")
const LivesScript = preload("res://scripts/level_lives.gd")
const ComboScript = preload("res://scripts/combo_codes.gd")
const WalletScript = preload("res://scripts/infinite_wallet.gd")

var weapons: Node
var lives_system: Node
var combos: Node
var wallet: Node
var player_pos := Vector2(140, FLOOR_Y - 48)
var player_vel := Vector2.ZERO
var checkpoint_x := 140.0
var facing := 1.0
var on_floor := true
var health := 100
var armor := 0
var level_number := 1
var score := 0
var camera_x := 0.0
var enemies: Array[Dictionary] = []
var bullets: Array[Dictionary] = []
var hazards: Array[Rect2] = []
var touch_left := false
var touch_right := false
var touch_jump := false
var touch_fire := false
var touch_prev := false
var touch_next := false
var touch_dodge := false
var game_over := false
var level_complete := false
var fire_cooldown := 0.0
var invulnerability := 0.0
var power_timer := 0.0
var speed_timer := 0.0
var finisher_flash := 0.0
var boss_spawned := false

func _ready() -> void:
 weapons = WeaponScript.new()
 add_child(weapons)
 lives_system = LivesScript.new()
 add_child(lives_system)
 combos = ComboScript.new()
 add_child(combos)
 wallet = WalletScript.new()
 add_child(wallet)
 lives_system.start_level()
 combos.code_activated.connect(_on_code_activated)
 _start_level()

func _start_level() -> void:
 health = 100
 armor = 0
 player_pos = Vector2(140, FLOOR_Y - 48)
 checkpoint_x = 140.0
 player_vel = Vector2.ZERO
 invulnerability = 0.0
 enemies.clear()
 bullets.clear()
 hazards.clear()
 boss_spawned = false
 game_over = false
 level_complete = false
 lives_system.start_level()
 for i in range(3 + int(level_number / 2)):
  _spawn_enemy(570.0 + i * 260.0)
 for x in range(800, 2200, 520):
  hazards.append(Rect2(x, FLOOR_Y - 18, 74, 18))

func _process(delta: float) -> void:
 if game_over or level_complete:
  queue_redraw()
  return
 invulnerability = maxf(0.0, invulnerability - delta)
 power_timer = maxf(0.0, power_timer - delta)
 speed_timer = maxf(0.0, speed_timer - delta)
 finisher_flash = maxf(0.0, finisher_flash - delta)
 var move_dir := 0.0
 if Input.is_key_pressed(KEY_A) or Input.is_key_pressed(KEY_LEFT) or touch_left: move_dir -= 1.0
 if Input.is_key_pressed(KEY_D) or Input.is_key_pressed(KEY_RIGHT) or touch_right: move_dir += 1.0
 if move_dir != 0.0:
  facing = signf(move_dir)
  _combo_input("LEFT" if move_dir < 0 else "RIGHT")
 var move_speed := 360.0 * (1.65 if speed_timer > 0.0 else 1.0)
 player_vel.x = move_dir * move_speed
 if (Input.is_key_pressed(KEY_SPACE) or Input.is_key_pressed(KEY_W) or touch_jump) and on_floor:
  player_vel.y = -620.0
  on_floor = false
  _combo_input("JUMP")
 player_vel.y += GRAVITY * delta
 player_pos += player_vel * delta
 player_pos.x = clampf(player_pos.x, 40.0, WORLD_WIDTH - 40.0)
 if player_pos.y >= FLOOR_Y - 48:
  player_pos.y = FLOOR_Y - 48
  player_vel.y = 0.0
  on_floor = true
 if player_pos.x > checkpoint_x + 420.0:
  checkpoint_x = floorf(player_pos.x / 420.0) * 420.0
 fire_cooldown = maxf(0.0, fire_cooldown - delta)
 if Input.is_key_pressed(KEY_Q) or touch_prev:
  weapons.previous_ammo()
  touch_prev = false
 if Input.is_key_pressed(KEY_E) or touch_next:
  weapons.next_ammo()
  touch_next = false
 if (Input.is_key_pressed(KEY_J) or touch_fire) and fire_cooldown <= 0.0:
  _fire()
  fire_cooldown = 0.22
 if Input.is_key_pressed(KEY_SHIFT) or touch_dodge:
  _dodge()
  touch_dodge = false
 _update_bullets(delta)
 _update_enemies(delta)
 _update_hazards()
 if _is_boss_level() and not boss_spawned and player_pos.x > 1500.0:
  _spawn_boss()
 camera_x = clampf(player_pos.x - 400.0, 0.0, WORLD_WIDTH - 1280.0)
 if player_pos.x >= WORLD_WIDTH - 100.0 and enemies.is_empty():
  level_complete = true
 queue_redraw()

func _is_boss_level() -> bool:
 return level_number == 7 or level_number == 14 or level_number == 20

func _spawn_boss() -> void:
 boss_spawned = true
 var hp := 500 + level_number * 65
 enemies.append({"pos":Vector2(1950,FLOOR_Y-75),"hp":hp,"max_hp":hp,"speed":75.0 + level_number * 2.0,"facing":-1.0,"attack_timer":0.8,"boss":true,"name":"GUARDIÃO %02d" % level_number})

func _spawn_enemy(x: float) -> void:
 var hp := 45 + level_number * 9
 enemies.append({"pos":Vector2(x,FLOOR_Y-42),"hp":hp,"max_hp":hp,"speed":randf_range(65.0,105.0)+level_number*3.0,"facing":-1.0,"attack_timer":maxf(0.35,1.0-level_number*0.025),"boss":false})

func _fire() -> void:
 _combo_input("FIRE")
 var shots: Array = weapons.fire(player_pos + Vector2(facing * 38.0,-10.0),Vector2(facing,0))
 for shot in shots:
  bullets.append(shot)

func _update_bullets(delta: float) -> void:
 for i in range(bullets.size()-1,-1,-1):
  var b: Dictionary = bullets[i]
  b.lifetime = float(b.lifetime) - delta
  var target: Dictionary = {}
  var nearest := INF
  if str(b.effect) == "homing" and not enemies.is_empty():
   for e in enemies:
    var dist: float = Vector2(b.position).distance_to(e.pos)
    if dist < nearest:
     nearest = dist
     target = e
   if not target.is_empty():
    var desired: Vector2 = (target.pos - Vector2(b.position)).normalized() * Vector2(b.velocity).length()
    b.velocity = Vector2(b.velocity).lerp(desired,0.06)
  b.position = Vector2(b.position) + Vector2(b.velocity) * delta
  var hit_index := -1
  for j in range(enemies.size()-1,-1,-1):
   var e: Dictionary = enemies[j]
   if Vector2(b.position).distance_to(e.pos) < (42.0 if e.get("boss",false) else 35.0) + float(b.radius):
    hit_index = j
    break
  if hit_index >= 0:
   var e: Dictionary = enemies[hit_index]
   e.hp -= int(b.damage) * (2 if power_timer > 0.0 else 1)
   var effect := str(b.effect)
   if effect == "slow" or effect == "ice": e.speed = maxf(20.0,float(e.speed)*0.55)
   if effect == "burn" or effect == "poison": e.hp -= 8
   if float(b.splash_radius) > 0.0:
    for other in enemies:
     if other != e and other.pos.distance_to(e.pos) < float(b.splash_radius):
      other.hp -= int(b.damage * 0.4)
   if e.hp <= 0:
    score += 500 if e.get("boss",false) else 100
    enemies.remove_at(hit_index)
   if int(b.pierce_left) > 0:
    b.pierce_left = int(b.pierce_left) - 1
   else:
    bullets.remove_at(i)
  elif float(b.lifetime) <= 0.0 or absf(Vector2(b.position).x-player_pos.x)>1100.0:
   bullets.remove_at(i)

func _update_enemies(delta: float) -> void:
 for e in enemies:
  var direction := signf(player_pos.x - e.pos.x)
  if absf(player_pos.x-e.pos.x)> (85.0 if e.get("boss",false) else 65.0):
   e.pos.x += direction * float(e.speed) * delta
   e.facing = direction
  else:
   e.attack_timer = float(e.attack_timer) - delta
   if e.attack_timer <= 0.0:
    _take_damage(18 if e.get("boss",false) else 8)
    e.attack_timer = 0.75 if e.get("boss",false) else 1.0

func _update_hazards() -> void:
 var player_rect := Rect2(player_pos + Vector2(-20,-42),Vector2(40,44))
 for h in hazards:
  if player_rect.intersects(h):
   _take_damage(18)

func _take_damage(amount: int) -> void:
 if invulnerability > 0.0 or game_over: return
 var absorbed := mini(armor,amount)
 armor -= absorbed
 health -= amount-absorbed
 invulnerability = 0.85
 if health <= 0:
  health = 100
  var survived: bool = lives_system.lose_life()
  if survived:
   player_pos = Vector2(maxf(140.0,checkpoint_x),FLOOR_Y-48)
   player_vel = Vector2.ZERO
   invulnerability = 2.0
  else:
   game_over = true

func _dodge() -> void:
 player_pos.x = clampf(player_pos.x + facing * 145.0,40.0,WORLD_WIDTH-40.0)
 invulnerability = maxf(invulnerability,0.55)
 _combo_input("DODGE")

func _combo_input(action: String) -> void:
 combos.register_input(action)

func _on_code_activated(code_id: String, _display_name: String) -> void:
 match code_id:
  "wyzen_power":
   power_timer = 12.0
  "full_health":
   health = 100
   armor = 100
  "super_speed":
   speed_timer = 10.0
  "ammo_master":
   power_timer = 20.0
  "finisher":
   finisher_flash = 2.0
   for e in enemies:
    e.hp -= 250
   for i in range(enemies.size()-1,-1,-1):
    if enemies[i].hp <= 0:
     score += 500 if enemies[i].get("boss",false) else 100
     enemies.remove_at(i)

func _input(event: InputEvent) -> void:
 if event is InputEventScreenTouch:
  _set_touch(event.position,event.pressed)
 elif event is InputEventKey and event.pressed:
  if event.keycode == KEY_R and (game_over or level_complete):
   if level_complete: level_number = mini(level_number+1,20)
   _start_level()
  elif event.keycode == KEY_UP: _combo_input("UP")
  elif event.keycode == KEY_DOWN: _combo_input("DOWN")
  elif event.keycode == KEY_J: _combo_input("FIRE")

func _set_touch(p: Vector2, pressed: bool) -> void:
 if p.y < 500: return
 if p.x < 170: touch_left = pressed
 elif p.x < 330: touch_right = pressed
 elif p.x > 1080: touch_fire = pressed
 elif p.x > 900: touch_jump = pressed
 elif p.x > 690 and p.x < 850 and pressed: touch_next = true
 elif p.x > 500 and p.x < 680 and pressed: touch_prev = true
 elif p.x > 350 and p.x < 490 and pressed: touch_dodge = true

func _draw() -> void:
 var offset := Vector2(camera_x,0)
 draw_rect(Rect2(Vector2.ZERO,Vector2(1280,720)),Color("#17243a"))
 for i in range(16):
  var x := float(i*180)-fmod(camera_x,180.0)
  draw_circle(Vector2(x+50,130+(i%3)*42),34,Color("#263b57"))
 draw_rect(Rect2(Vector2(-camera_x,FLOOR_Y),Vector2(WORLD_WIDTH,110)),Color("#394b3d"))
 draw_rect(Rect2(Vector2(-camera_x,FLOOR_Y),Vector2(WORLD_WIDTH,8)),Color("#91a56a"))
 for h in hazards:
  draw_rect(Rect2(h.position-offset,h.size),Color("#ff554f"))
 for e in enemies:
  var p: Vector2 = e.pos-offset
  var boss: bool = e.get("boss",false)
  draw_circle(p,42 if boss else 27,Color("#9d3bd1") if boss else Color("#c4514b"))
  draw_rect(Rect2(p+Vector2(-35 if boss else -25,-52 if boss else -42),Vector2(70 if boss else 50,7)),Color("#301f28"))
  draw_rect(Rect2(p+Vector2(-35 if boss else -25,-52 if boss else -42),Vector2((70 if boss else 50)*float(e.hp)/float(e.max_hp),7)),Color("#f4cf54"))
 for b in bullets:
  draw_circle(Vector2(b.position)-offset,float(b.radius),Color("#ffd166"))
 var pp := player_pos-offset
 draw_circle(pp,29,Color("#42a5d9") if invulnerability <= 0.0 or int(Time.get_ticks_msec()/100)%2==0 else Color("#ffffff"))
 draw_rect(Rect2(pp+Vector2(-17,-10),Vector2(34,25)),Color("#d5e8f2"))
 draw_line(pp+Vector2(facing*8,-12),pp+Vector2(facing*38,-12),Color("#f4d35e"),8)
 draw_rect(Rect2(25,22,220,18),Color("#492f38"))
 draw_rect(Rect2(25,22,220*float(health)/100.0,18),Color("#58c77b"))
 draw_string(ThemeDB.fallback_font,Vector2(25,65),"WYZEN KILLER | NÍVEL %02d/20" % level_number,HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color.WHITE)
 draw_string(ThemeDB.fallback_font,Vector2(25,95),"SECÇÃO %d/3  VIDA %d  VIDAS %s  MOEDAS ∞" % [int(ceil(float(level_number)/7.0)),health,lives_system.get_lives_display()],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#f5f5f5"))
 var ammo: Dictionary = weapons.get_selected_ammo()
 draw_string(ThemeDB.fallback_font,Vector2(25,125),"MUNIÇÃO %02d/20: %s" % [weapons.selected_index+1,ammo.name],HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#ffd166"))
 _draw_button(Vector2(75,640),"◀")
 _draw_button(Vector2(255,640),"▶")
 _draw_button(Vector2(420,640),"ESQ")
 _draw_button(Vector2(590,640),"MUNI -")
 _draw_button(Vector2(760,640),"MUNI +")
 _draw_button(Vector2(950,640),"SALTO")
 _draw_button(Vector2(1140,640),"FOGO")
 if finisher_flash > 0.0:
  draw_rect(Rect2(0,0,1280,720),Color(0.65,0.1,0.25,0.22))
 if game_over or level_complete:
  draw_rect(Rect2(0,0,1280,720),Color(0,0,0,0.72))
  var message := "NÍVEL CONCLUÍDO!" if level_complete else "FIM DE JOGO — SEM VIDAS"
  draw_string(ThemeDB.fallback_font,Vector2(370,320),message,HORIZONTAL_ALIGNMENT_LEFT,-1,44,Color.WHITE)
  draw_string(ThemeDB.fallback_font,Vector2(390,375),"Pressiona R para continuar" if level_complete else "Pressiona R para repetir",HORIZONTAL_ALIGNMENT_LEFT,-1,24,Color("#f5d76e"))

func _draw_button(center: Vector2,label: String) -> void:
 draw_circle(center,54,Color(0.08,0.12,0.18,0.78))
 draw_arc(center,54,0,TAU,48,Color("#d7e5ef"),3)
 draw_string(ThemeDB.fallback_font,center+Vector2(-45,8),label,HORIZONTAL_ALIGNMENT_CENTER,90,19,Color.WHITE)
