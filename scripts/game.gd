extends Node2D

const Regions = preload("res://scripts/regions.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Save = preload("res://scripts/save.gd")
const Companion = preload("res://scripts/companion.gd")
const WIDTH = 2060.0
var player: CharacterBody2D
var world: Node2D
var camera: Camera2D
var ui: CanvasLayer
var hud: Control
var overlay: Control
var health_bar: ProgressBar
var info: Label
var goal: Label
var hint: Label
var notice: Label
var notice_time = 0.0
var boss_label: Label
var boss_bar: ProgressBar
var region = 0
var coins = 0
var potions = 3
var power = 0
var rescued_total = 0
var fragments = 0
var rescued: Array[int] = []
var dead: Array[int] = []
var boss_dead = false
var enemies: Array = []
var shots: Array = []
var boss: CharacterBody2D
var mode = "menu"
var completed = false
var cages = [Vector2(310,310),Vector2(1080,230),Vector2(1450,420)]
var platforms: Array = []
var play_time = 0.0
var checkpoint_hp = 100

func _ready():
	setup_input()
	build_ui()
	load_region(0)
	show_menu()

func setup_input():
	var bindings = {
		"left":[[KEY_A,KEY_LEFT],[JOY_BUTTON_DPAD_LEFT],JOY_AXIS_LEFT_X,-1],
		"right":[[KEY_D,KEY_RIGHT],[JOY_BUTTON_DPAD_RIGHT],JOY_AXIS_LEFT_X,1],
		"jump":[[KEY_SPACE,KEY_W,KEY_UP],[JOY_BUTTON_A]],"attack":[[KEY_J,KEY_Z],[JOY_BUTTON_X]],
		"dash":[[KEY_K,KEY_SHIFT],[JOY_BUTTON_B]],"swap":[[KEY_TAB,KEY_Q],[JOY_BUTTON_Y]],
		"interact":[[KEY_E],[JOY_BUTTON_RIGHT_SHOULDER]],"inventory":[[KEY_I],[JOY_BUTTON_LEFT_SHOULDER]],
		"heal":[[KEY_H],[JOY_BUTTON_DPAD_UP]],"pause_game":[[KEY_ESCAPE],[JOY_BUTTON_START]]
	}
	for action in bindings:
		if not InputMap.has_action(action): InputMap.add_action(action,0.25)
		var values = bindings[action]
		for key in values[0]:
			var e = InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action,e)
		for id in values[1]:
			var e = InputEventJoypadButton.new()
			e.button_index = id
			InputMap.action_add_event(action,e)
		if values.size()>2:
			var e = InputEventJoypadMotion.new()
			e.axis = values[2]
			e.axis_value = values[3]
			InputMap.action_add_event(action,e)

func panel_style(color: Color, border: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_content_margin_all(12)
	return style

func make_label(parent: Node, value: String, font_size: int, color = Color("#f2eee3")) -> Label:
	var l = Label.new()
	l.text = value
	l.add_theme_font_size_override("font_size",font_size)
	l.add_theme_color_override("font_color",color)
	parent.add_child(l)
	return l

func build_ui():
	ui = CanvasLayer.new()
	add_child(ui)
	hud = Control.new()
	ui.add_child(hud)
	hud.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel = PanelContainer.new()
	panel.position = Vector2(14,12)
	panel.custom_minimum_size = Vector2(340,0)
	panel.add_theme_stylebox_override("panel",panel_style(Color("#17212c"),Color("#7a8d92")))
	hud.add_child(panel)
	var stack = VBoxContainer.new()
	panel.add_child(stack)
	info = make_label(stack,"Tux",18)
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(320,17)
	health_bar.show_percentage = false
	health_bar.add_theme_stylebox_override("background",panel_style(Color("#3b3038"),Color("#3b3038")))
	health_bar.add_theme_stylebox_override("fill",panel_style(Color("#bf555b"),Color("#bf555b")))
	stack.add_child(health_bar)
	goal = make_label(stack,"",14,Color("#e6d6a7"))
	var right = PanelContainer.new()
	right.position = Vector2(650,12)
	right.custom_minimum_size = Vector2(295,0)
	right.add_theme_stylebox_override("panel",panel_style(Color("#17212c"),Color("#7a8d92")))
	hud.add_child(right)
	var col = VBoxContainer.new()
	right.add_child(col)
	boss_label = make_label(col,"",16)
	boss_bar = ProgressBar.new()
	boss_bar.custom_minimum_size = Vector2(270,14)
	boss_bar.show_percentage = false
	col.add_child(boss_bar)
	hint = make_label(hud,"",15)
	hint.position = Vector2(14,505)
	hint.add_theme_color_override("font_shadow_color",Color.BLACK)
	hint.add_theme_constant_override("shadow_offset_x",2)
	hint.add_theme_constant_override("shadow_offset_y",2)
	notice = make_label(hud,"",20,Color("#fff2cb"))
	notice.position = Vector2(0,145)
	notice.size = Vector2(960,55)
	notice.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	notice.add_theme_color_override("font_shadow_color",Color.BLACK)
	notice.add_theme_constant_override("shadow_offset_y",2)
	overlay = Control.new()
	ui.add_child(overlay)
	overlay.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)

func set_mode(value: String):
	mode = value
	if is_instance_valid(player): player.enabled = value=="play"
	for enemy in enemies:
		if is_instance_valid(enemy): enemy.enabled = value=="play"
	overlay.visible = value!="play"
	hud.visible = value=="play"

func clear_overlay():
	for child in overlay.get_children():
		overlay.remove_child(child)
		child.queue_free()

func menu_box(title: String, sub: String) -> VBoxContainer:
	clear_overlay()
	var fade = ColorRect.new()
	fade.color = Color(0.025,0.045,0.065,0.88)
	overlay.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel = PanelContainer.new()
	panel.position = Vector2(180,45)
	panel.size = Vector2(600,450)
	panel.add_theme_stylebox_override("panel",panel_style(Color("#18242e"),Color("#8b9999")))
	overlay.add_child(panel)
	var v = VBoxContainer.new()
	v.add_theme_constant_override("separation",10)
	panel.add_child(v)
	var a = make_label(v,title,32,Color("#f4dfac"))
	a.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	var b = make_label(v,sub,17)
	b.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	b.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	v.add_child(HSeparator.new())
	return v

func button(v: VBoxContainer, caption: String, callback: Callable, disabled = false) -> Button:
	var b = Button.new()
	b.text = caption
	b.custom_minimum_size.y = 36
	b.disabled = disabled
	b.add_theme_font_size_override("font_size",18)
	b.add_theme_stylebox_override("normal",panel_style(Color("#2f404a"),Color("#596e75")))
	b.add_theme_stylebox_override("hover",panel_style(Color("#425865"),Color("#b9c5bd")))
	b.add_theme_stylebox_override("focus",panel_style(Color(0,0,0,0),Color("#e7c482")))
	v.add_child(b)
	b.pressed.connect(callback)
	return b

func focus_button(b: Button):
	b.call_deferred("grab_focus")

func show_menu():
	set_mode("menu")
	var v = menu_box("ODYSSEY IN ARCH","Una odisea por la libertad")
	make_label(v,"Tux y GNU • Capítulo I: Los portales",19)
	focus_button(button(v,"Nueva partida",confirm_new_game))
	button(v,"Continuar",continue_game,Save.read().is_empty())
	button(v,"Controles",show_controls)
	button(v,"Salir",func(): get_tree().quit())
	make_label(v,"Versión 0.1.0  |  AtDev  |  GPL-3.0, sin garantía (LICENSE)",14,Color("#9bacae"))

func confirm_new_game():
	if Save.read().is_empty():
		new_game()
		return
	set_mode("confirm")
	var v = menu_box("Nueva partida","Se reemplazará tu partida guardada.")
	focus_button(button(v,"Cancelar",show_menu))
	button(v,"Empezar desde cero",new_game)

func new_game():
	coins=0; potions=3; power=0; rescued_total=0; fragments=0; completed=false; play_time=0
	load_region(0)
	save_game()
	show_story()

func show_controls():
	set_mode("controls")
	var v = menu_box("Controles","Teclado y mando")
	for line in ["Mover: A/D o flechas  •  Stick / cruceta","Saltar: Espacio  •  A","Ataque: J o Z  •  X","Esquivar: K o Shift  •  B","Cambiar héroe: Q o Tab  •  Y","Interactuar: E  •  RB    |    Inventario: I  •  LB","Poción: H  •  arriba en cruceta    |    Pausa: Esc / Start"]:
		make_label(v,line,16)
	focus_button(button(v,"Volver",show_menu))

func show_story():
	set_mode("story")
	var data = Regions.REGIONS[region]
	var v = menu_box(data.name,data.subtitle)
	var l = make_label(v,data.intro,22)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	make_label(v,"Rescata a tres habitantes, derrota al jefe y activa el portal.",17)
	focus_button(button(v,"Comenzar",func():set_mode("play")))

func show_pause():
	set_mode("pause")
	var v = menu_box("Pausa",Regions.REGIONS[region].name)
	focus_button(button(v,"Continuar",func():set_mode("play")))
	button(v,"Guardar partida",func():save_game(); show_pause())
	button(v,"Inventario",show_inventory)
	button(v,"Menú principal",func():save_game(); show_menu())

func show_inventory():
	set_mode("inventory")
	var v = menu_box("Mochila","Objetos y mejoras")
	make_label(v,"Monedas: %d     Pociones: %d     Fragmentos: %d"%[coins,potions,fragments],20)
	make_label(v,"Ataque +%d   |   Rescatados: %d / 21"%[power*5,rescued_total],18)
	focus_button(button(v,"Usar poción (+40 salud)",func():use_potion();show_inventory(),potions==0 or player.hp==player.max_hp))
	button(v,"Comprar poción (15 monedas)",func():coins-=15;potions+=1;show_inventory(),coins<15)
	button(v,"Mejorar ataque (35 monedas)",func():coins-=35;power+=1;show_inventory(),coins<35 or power>=5)
	button(v,"Volver",func():set_mode("play"))

func load_region(index: int):
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	region = clampi(index,0,Regions.REGIONS.size()-1)
	rescued.clear(); dead.clear(); boss_dead=false; enemies.clear(); shots.clear()
	world = Node2D.new()
	add_child(world)
	move_child(world,0)
	platforms = Regions.platforms(region)
	cages = [Vector2(platforms[3].get_center().x,platforms[3].position.y-35),Vector2(platforms[6].get_center().x,platforms[6].position.y-35),Vector2(1450,420)]
	for rect in platforms:
		var body = StaticBody2D.new()
		var collision = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		body.position = rect.get_center()
		body.add_child(collision)
		world.add_child(body)
	player = Player.new()
	player.position = Vector2(85,385)
	world.add_child(player)
	player.attack_requested.connect(attack)
	player.changed.connect(update_hud)
	var companion = Companion.new()
	companion.target = player
	companion.position = player.position - Vector2(45,0)
	world.add_child(companion)
	world.move_child(companion,world.get_child_count()-2)
	camera = Camera2D.new()
	camera.position = Vector2(480,270)
	camera.position_smoothing_enabled = false
	world.add_child(camera)
	for i in range(5):
		var xs = [420,810,1000,1350,1530]
		spawn_enemy(Vector2(xs[i],420),i,false,"shooter" if (i+region)%3==0 else "walker")
	boss = spawn_enemy(Vector2(1790,400),5,true,Regions.REGIONS[region].kind)
	checkpoint_hp = 100
	update_hud()
	queue_redraw()

func spawn_enemy(pos: Vector2, id: int, is_boss: bool, kind: String) -> CharacterBody2D:
	var e = Enemy.new()
	e.position = pos
	e.target = player
	e.boss = is_boss
	e.kind = kind
	e.hp = 135+region*28 if is_boss else 30+region*4
	e.max_hp = e.hp
	e.title = Regions.REGIONS[region].boss if is_boss else "Vigía"
	e.defeated.connect(func(enemy):enemy_defeated(enemy,id))
	e.shoot.connect(add_shot)
	world.add_child(e)
	enemies.append(e)
	return e

func enemy_defeated(enemy, id: int):
	if not dead.has(id): dead.append(id)
	if enemy.boss:
		boss_dead = true
		coins += 45
		toast("¡Jefe vencido! Rescata a todos para activar el portal.")
	else:
		coins += 10
		toast("+10 monedas")
	update_hud()

func add_shot(origin: Vector2, direction: Vector2, damage: int):
	shots.append({"pos":origin,"vel":direction*220,"damage":damage,"life":3.0})

func attack(origin: Vector2, dir: int, heavy: bool):
	var range_x = 90 if heavy else 76
	for e in enemies:
		if not is_instance_valid(e) or not e.active: continue
		var d = e.position-origin
		if absf(d.y)<65 and absf(d.x)<range_x and d.x*dir>=-15:
			e.hurt((27 if heavy else 18)+power*5)

func use_potion():
	if potions>0 and player.hp<player.max_hp:
		potions-=1
		player.hp=mini(player.max_hp,player.hp+40)
		toast("Poción utilizada")
		update_hud()

func interact():
	for i in range(cages.size()):
		if not rescued.has(i) and cages[i].distance_to(player.position)<75:
			rescued.append(i)
			rescued_total+=1
			coins+=15
			toast("¡Habitante rescatado! +15 monedas")
			save_game()
			toast("¡Habitante rescatado! +15 monedas")
			update_hud()
			return
	if player.position.distance_to(Vector2(1980,402))<95:
		if completed: return
		if not boss_dead or rescued.size()<3:
			toast("Portal cerrado: faltan objetivos.")
			return
		fragments+=1
		if region==Regions.REGIONS.size()-1:
			completed=true
			save_game()
			show_ending()
		else:
			var message = Regions.REGIONS[region].end
			load_region(region+1)
			save_game()
			show_story()
			toast(message)
	else: toast("Acércate a una jaula o al portal.")

func show_ending():
	set_mode("ending")
	var v = menu_box("¡Los pueblos son libres!","Los portales se han cerrado")
	make_label(v,Regions.REGIONS[6].end,17)
	make_label(v,"Rescatados: %d / 21     Fragmentos: %d / 7"%[rescued_total,fragments],20)
	make_label(v,"Tiempo de juego: %d min"%int(play_time/60),17)
	focus_button(button(v,"Menú principal",show_menu))

func save_game():
	if not is_instance_valid(player): return
	var data = {"version":1,"region":region,"coins":coins,"potions":potions,"power":power,"rescued_total":rescued_total,"fragments":fragments,"rescued":rescued,"dead":dead,"boss_dead":boss_dead,"hero":player.hero,"hp":player.hp,"completed":completed,"time":play_time}
	if Save.write(data): toast("Partida guardada")
	else: toast("No se pudo guardar")

func continue_game():
	var data = Save.read()
	if data.is_empty(): return
	load_region(int(data.get("region",0)))
	coins=maxi(0,int(data.get("coins",0)));potions=maxi(0,int(data.get("potions",3)));power=clampi(int(data.get("power",0)),0,5)
	rescued_total=clampi(int(data.get("rescued_total",0)),0,21);fragments=clampi(int(data.get("fragments",0)),0,7)
	completed=bool(data.get("completed",false));play_time=maxf(0,float(data.get("time",0)))
	for i in data.get("rescued",[]):
		if int(i) in [0,1,2] and not rescued.has(int(i)): rescued.append(int(i))
	for i in data.get("dead",[]):
		var id=int(i)
		if id>=0 and id<enemies.size() and not dead.has(id):
			dead.append(id)
			enemies[id].active=false
			enemies[id].queue_free()
	boss_dead=dead.has(5)
	player.hero=clampi(int(data.get("hero",0)),0,1)
	player.hp=clampi(int(data.get("hp",100)),1,100)
	update_hud()
	if completed: show_ending()
	else: set_mode("play")

func toast(message: String):
	notice.text=message
	notice_time=2.7

func update_hud():
	if not is_instance_valid(player): return
	info.text="%s  |  %d/100 PV  |  %d monedas"%["Tux" if player.hero==0 else "GNU",player.hp,coins]
	health_bar.value=player.hp
	goal.text="%s  •  Rescates %d/3  •  Pociones %d"%[Regions.REGIONS[region].name,rescued.size(),potions]
	boss_label.text=Regions.REGIONS[region].boss if not boss_dead else ("Portal abierto" if rescued.size()==3 else "Jefe derrotado")
	boss_bar.max_value=boss.max_hp if is_instance_valid(boss) else 100
	boss_bar.value=boss.hp if is_instance_valid(boss) and not boss_dead else 0
	hint.text="Stick mover  •  A saltar  •  X atacar  •  Y cambiar  •  RB interactuar  •  LB mochila" if not Input.get_connected_joypads().is_empty() else "A/D mover  •  Espacio saltar  •  J atacar  •  Q cambiar  •  E interactuar  •  I mochila"

func _process(delta):
	if mode=="play":
		play_time+=delta
		if Input.is_action_just_pressed("pause_game"): show_pause();return
		if Input.is_action_just_pressed("inventory"): show_inventory();return
		if Input.is_action_just_pressed("heal"): use_potion()
		if Input.is_action_just_pressed("interact"): interact()
		if mode!="play": return
		camera.position.x=clampf(player.position.x,480,WIDTH-480)
		player.position.x=clampf(player.position.x,18,WIDTH-18)
		if player.position.y>620:
			player.hurt(20,player.position.x)
			player.position=Vector2(85,385)
			player.velocity=Vector2.ZERO
		if player.hp<=0:
			set_mode("dead")
			var v=menu_box("Has caído","Puedes volver al último guardado.")
			focus_button(button(v,"Reintentar",continue_game))
			button(v,"Menú principal",show_menu)
		for i in range(shots.size()-1,-1,-1):
			var s=shots[i]
			s.pos+=s.vel*delta
			s.life-=delta
			if s.pos.distance_to(player.position)<25:
				player.hurt(s.damage,s.pos.x)
				shots.remove_at(i)
			elif s.life<=0 or s.pos.y>510 or s.pos.x<0 or s.pos.x>WIDTH: shots.remove_at(i)
		notice_time=maxf(0,notice_time-delta)
		notice.visible=notice_time>0
		update_hud()
		queue_redraw()
	elif mode in ["pause","inventory"] and Input.is_action_just_pressed("pause_game"):
		set_mode("play")

func _draw():
	var data=Regions.REGIONS[region]
	var sky=Color(data.sky)
	var soil=Color(data.ground)
	var accent=Color(data.accent)
	draw_rect(Rect2(0,0,WIDTH,550),sky)
	for i in range(12):
		var x=i*190.0-80
		var height=130+((i*73+region*19)%130)
		draw_colored_polygon(PackedVector2Array([Vector2(x,450),Vector2(x+120,450-height),Vector2(x+260,450)]),sky.darkened(0.18))
		draw_colored_polygon(PackedVector2Array([Vector2(x+78,450-height*0.65),Vector2(x+120,450-height),Vector2(x+165,450-height*0.57)]),accent.darkened(0.2))
	for i in range(25):
		var x=i*87.0
		if region in [1,2,3,5,6]:
			var h=40+(i*31)%95
			draw_rect(Rect2(x,450-h,55,h),sky.darkened(0.32))
			for j in range(2):
				draw_rect(Rect2(x+9+j*23,460-h,8,12),accent.darkened(0.4))
		else:
			draw_rect(Rect2(x+15,380,9,70),soil.darkened(0.55))
			draw_colored_polygon(PackedVector2Array([Vector2(x-7,404),Vector2(x+20,348),Vector2(x+48,404)]),soil.darkened(0.28))
	for r in platforms:
		draw_rect(r,soil.darkened(0.35))
		draw_rect(Rect2(r.position,r.size*Vector2(1,0)+Vector2(0,8)),accent)
		for x in range(int(r.position.x+12),int(r.end.x)-10,32):
			draw_rect(Rect2(x,r.position.y+13,15,4),soil)
	for i in range(cages.size()):
		var p=cages[i]
		if rescued.has(i):
			draw_rect(Rect2(p-Vector2(13,2),Vector2(26,4)),accent)
		else:
			draw_rect(Rect2(p-Vector2(16,18),Vector2(32,36)),Color("#25323b"))
			draw_circle(p,9,Color("#f2d19a"))
			for j in range(4):draw_rect(Rect2(p.x-15+j*9,p.y-18,3,36),Color("#a2a9a6"))
			draw_rect(Rect2(p-Vector2(18,20),Vector2(36,4)),Color("#d0ad70"))
			draw_circle(p-Vector2(0,31),4,Color("#f6d984"))
	var open=boss_dead and rescued.size()==3
	var portal=Vector2(1980,400)
	draw_rect(Rect2(portal-Vector2(31,57),Vector2(62,106)),soil.darkened(0.5))
	draw_rect(Rect2(portal-Vector2(23,48),Vector2(46,96)),Color("#70bbaa") if open else Color("#343341"))
	draw_arc(portal,19,0,TAU,30,accent if open else Color("#756b78"),3)
	for s in shots: draw_circle(s.pos,6,Color("#f5bd71"))
