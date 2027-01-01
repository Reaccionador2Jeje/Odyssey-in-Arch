extends Node2D

const Regions = preload("res://scripts/regions.gd")
const Player = preload("res://scripts/player.gd")
const Enemy = preload("res://scripts/enemy.gd")
const Save = preload("res://scripts/save.gd")
const Companion = preload("res://scripts/companion.gd")
const Campaign = preload("res://scripts/campaign.gd")
const WIDTH = Campaign.WIDTH
const BOSS_ID=Campaign.BOSS_ID
const PortraitStrip=preload("res://scripts/screenshot_portrait.gd")
const Assets=preload("res://scripts/assets.gd")
const Art=preload("res://scripts/art.gd")
var SCENERY:Texture2D
const Heroes=preload("res://scripts/heroes.gd")
const HeroCombat=preload("res://scripts/hero_combat.gd")
var hero_combat:RefCounted
var party_lead=0
var party_companion=1
var party_selected=0
var party_edit_leader=true
var legacy_fragments=0
var ng_level=0
var rush_active=false
var rush_wave=0
var rush_limit=12
var rush_best=0
var rush_pending=false
var rush_hp=100
var rush_partner_hp=100
var rush_potions=3
var expansion_world:Texture2D
var expansion_depth:Texture2D
var expansion_terrain:Texture2D
var expansion_props:Texture2D
var follower: Node2D
const Adventure=preload("res://scripts/adventure.gd")
const WorldMap=preload("res://scripts/world_map.gd")
const Depth=preload("res://scripts/depth_layer.gd")
var adventure:RefCounted
var depth_art:Texture2D
var ramps:Array=[]
const Stage = preload("res://scripts/stage.gd")
const Foley = preload("res://scripts/foley.gd")
const VIEW_SCALE = Vector2(640.0/960.0,360.0/540.0)
var portrait_pin:Stage
var introduced:Dictionary={}
var ambience:=AudioStreamPlayer.new()
var sounds_on:=true
var lite:=false
var hud_clock:=0.0
var sfx_streams:Dictionary={}
var sfx_players:Array=[]
var sfx_index=0
var map_selected=0
var practice=false
var secret_log:Dictionary={}
const Cast=preload("res://scripts/cast.gd")
const Colossus=preload("res://scripts/colossus.gd")
const MIDBOSS_ID=9
const Lift=preload("res://scripts/lift.gd")
var world_art:Texture2D
var terrain_art:Texture2D
var prop_art:Texture2D
var lift:AnimatableBody2D
var hazards:Array[Rect2]=[]
var spring_pos=Vector2.ZERO
var music_key=""
var particles:Array=[]
var shake=0.0
var clock=0.0
var partner: CharacterBody2D
var coop = false
var checkpoint = false
var chest_open = false
var armor = 0
var music: AudioStreamPlayer
var music_outgoing: AudioStreamPlayer
var music_fade=1.0
var music_target_db=-13.0
var music_resume=0.0
const MUSIC_FADE_TIME=0.7
var music_on = true
var selected_coop = false
var stage_page = 0
var intro_pages: Array[String] = []
var effects: Array = []
var coin_positions:Array[Vector2]=[]
var picked:Array[int]=[]
var partner_label: Label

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
var miniboss:CharacterBody2D
var miniboss_dead=false
var mode = "menu"
var completed = false
var cages = [Vector2(310,310),Vector2(1080,230),Vector2(1450,420)]
var platforms: Array = []
var play_time = 0.0

func apply_detail():
	Engine.max_fps=30 if lite else 60

func store_preferences():
	var prefs=ConfigFile.new()
	prefs.set_value("video","lite",lite)
	prefs.set_value("sound","effects",sounds_on)
	prefs.set_value("sound","music",music_on)
	if prefs.save("user://preferences.cfg")!=OK:push_warning("No se pudieron guardar las preferencias.")

func _ready():
	var prefs=ConfigFile.new()
	prefs.load("user://preferences.cfg")
	var gpu=RenderingServer.get_video_adapter_name()
	lite=bool(prefs.get_value("video","lite","Intel" in gpu and ("3000" in gpu or "SNB" in gpu)))
	sounds_on=bool(prefs.get_value("sound","effects",true))
	music_on=bool(prefs.get_value("sound","music",true))
	apply_detail()
	# The boot overlay is part of the scene, independent of script resources.
	Art.prepare()
	SCENERY=Assets.texture("res://assets/sprites/scenery.webp")
	world_art=Assets.texture("res://assets/sprites/world_v3.webp")
	terrain_art=Assets.texture("res://assets/sprites/tile_v3.webp")
	prop_art=Assets.texture("res://assets/sprites/prop_v3.webp")
	depth_art=Assets.texture("res://assets/sprites/depth_v5.webp")
	setup_input()
	build_ui()
	setup_music()
	setup_sfx()
	load_region(0)
	show_menu()
	var boot=get_node_or_null("BootFallback")
	if boot!=null:boot.queue_free()
	print("Odyssey: menú listo; texturas ", "OK" if SCENERY!=null and Art.HEROES!=null and Art.ENEMIES!=null else "modo de reserva")

func setup_music():
	music=AudioStreamPlayer.new()
	music_outgoing=AudioStreamPlayer.new()
	add_child(music)
	add_child(music_outgoing)
	set_music("menu")

func music_path(key:String) -> String:
	return "res://assets/audio/"+("odyssey.ogg" if key=="menu" else (key+".ogg" if key in ["boss","final","bonus","cart","water","chase"] else "regions/"+key+".ogg"))

func set_music(key:String):
	if key==music_key:return
	var song=Assets.song(music_path(key))
	if song==null:return
	music_key=key
	music_resume=0.0
	# Keep only two compressed streams during the short transition.
	music_outgoing.stop()
	music_outgoing.stream=null
	var audible=music_on and DisplayServer.get_name()!="headless"
	if audible and music.playing:
		music_outgoing.stream=music.stream
		music_outgoing.volume_db=music.volume_db
		music_outgoing.play(music.get_playback_position())
	music.stop()
	music.stream=song
	song.loop=true
	music_fade=0.0 if audible else 1.0
	music.volume_db=-60.0 if audible else music_target_db
	if audible:music.play()

func refresh_music():
	if mode in ["menu","controls","confirm","ending"]:
		set_music("menu")
	else:
		var near_boss=nearest_boss()
		if mode in ["play","story","entrance"]:
			var special=adventure.music() if adventure!=null else ""
			set_music(("final" if near_boss==boss and region in [11,Regions.REGIONS.size()-1] else "boss") if is_instance_valid(near_boss) else (special if special!="" else "region_%d"%int(Regions.REGIONS[region].get("music",region))))
	music_target_db=-22.0 if mode in ["pause","inventory","map","dead","party"] else -11.0

func update_music_fade(delta:float):
	music_fade=minf(1.0,music_fade+delta/MUSIC_FADE_TIME)
	var incoming=maxf(0.001,sin(music_fade*PI*0.5))
	music.volume_db=music_target_db+linear_to_db(incoming)
	if music_outgoing.playing:
		music_outgoing.volume_db=music_target_db+linear_to_db(maxf(0.001,cos(music_fade*PI*0.5)))
		if music_fade>=1.0:
			music_outgoing.stop()
			music_outgoing.stream=null

func setup_sfx():
	add_child(ambience)
	ambience.volume_db=-24
	sfx_streams["jump"]=Assets.song("res://assets/audio/sfx/jump.ogg")
	for key in ["wind","cave","water","steel","strike","impact","hurt","launch","checkpoint","coin","secret","boss","portal"]:
		sfx_streams[key]=Foley.make(key)
	for i in range(5):
		var p=AudioStreamPlayer.new();p.volume_db=-9;add_child(p);sfx_players.append(p)

func play_sfx(name:String):
	if not sounds_on or not sfx_streams.has(name) or DisplayServer.get_name()=="headless":return
	var p=sfx_players[sfx_index%sfx_players.size()];sfx_index+=1
	p.stream=sfx_streams[name];p.play()

func nearest_boss():
	var nearest=null
	var distance=460.0
	for e in [boss,miniboss]:
		if not is_instance_valid(e) or not e.active:continue
		var d=absf(player.position.x-e.position.x)
		if is_instance_valid(partner):d=minf(d,absf(partner.position.x-e.position.x))
		if d<distance:nearest=e;distance=d
	return nearest

func toggle_music():
	music_on=not music_on
	if music_on:
		if music.stream and DisplayServer.get_name()!="headless":music.play(music_resume)
	else:
		music_resume=music.get_playback_position()
		music.stop()
		music_outgoing.stop()
		music_outgoing.stream=null

func setup_input():
	var bindings = {
		"left":[[KEY_A] if coop else [KEY_A,KEY_LEFT],[JOY_BUTTON_DPAD_LEFT],JOY_AXIS_LEFT_X,-1],
		"right":[[KEY_D] if coop else [KEY_D,KEY_RIGHT],[JOY_BUTTON_DPAD_RIGHT],JOY_AXIS_LEFT_X,1],
		"jump":[[KEY_SPACE,KEY_W] if coop else [KEY_SPACE,KEY_W,KEY_UP],[JOY_BUTTON_A]],"attack":[[KEY_J,KEY_Z],[JOY_BUTTON_X]],
		"dive":[[KEY_S] if coop else [KEY_S,KEY_DOWN],[JOY_BUTTON_DPAD_DOWN]],"p2_dive":[[KEY_DOWN],[JOY_BUTTON_DPAD_DOWN]],"dash":[[KEY_K],[JOY_BUTTON_B]],"run":[[KEY_SHIFT],[JOY_BUTTON_LEFT_STICK],JOY_AXIS_TRIGGER_RIGHT,1],"swap":[[KEY_TAB,KEY_Q],[JOY_BUTTON_Y]],
		"special":[[KEY_F],[JOY_BUTTON_RIGHT_STICK]],"p2_special":[[KEY_PERIOD],[JOY_BUTTON_RIGHT_STICK]],"assist":[[KEY_R],[],JOY_AXIS_TRIGGER_LEFT,1],
		"interact":[[KEY_E],[JOY_BUTTON_RIGHT_SHOULDER]],"inventory":[[KEY_I],[JOY_BUTTON_LEFT_SHOULDER]],
		"heal":[[KEY_H],[JOY_BUTTON_DPAD_UP]],"pause_game":[[KEY_ESCAPE],[JOY_BUTTON_START]],
		"map":[[KEY_P], [JOY_BUTTON_BACK]],
		"team":[[KEY_T],[]],
		"p2_left":[[KEY_LEFT],[JOY_BUTTON_DPAD_LEFT],JOY_AXIS_LEFT_X,-1],
		"p2_right":[[KEY_RIGHT],[JOY_BUTTON_DPAD_RIGHT],JOY_AXIS_LEFT_X,1],
		"p2_jump":[[KEY_UP],[JOY_BUTTON_A]],"p2_attack":[[KEY_M],[JOY_BUTTON_X]],
		"p2_dash":[[KEY_N],[JOY_BUTTON_B]],"p2_run":[[KEY_COMMA],[JOY_BUTTON_LEFT_STICK],JOY_AXIS_TRIGGER_RIGHT,1],"p2_interact":[[KEY_L],[JOY_BUTTON_RIGHT_SHOULDER]],
		"p2_heal":[[KEY_O],[JOY_BUTTON_DPAD_UP]]
	}
	for action in bindings:
		if not InputMap.has_action(action): InputMap.add_action(action,0.25)
		else: InputMap.action_erase_events(action)
		var values = bindings[action]
		for key in values[0]:
			var e = InputEventKey.new()
			e.physical_keycode = key
			InputMap.action_add_event(action,e)
		for id in values[1]:
			var e = InputEventJoypadButton.new()
			e.button_index = id
			e.device = 1 if action.begins_with("p2_") else 0
			InputMap.action_add_event(action,e)
		if values.size()>2:
			var e = InputEventJoypadMotion.new()
			e.axis = values[2]
			e.device = 1 if action.begins_with("p2_") else 0
			e.axis_value = values[3]
			InputMap.action_add_event(action,e)

func panel_style(color: Color, border: Color) -> StyleBoxFlat:
	var style = StyleBoxFlat.new()
	style.bg_color = color
	style.border_color = border
	style.set_border_width_all(2)
	style.set_content_margin_all(8)
	style.shadow_color=Color(0,0,0,.45)
	style.shadow_size=3
	style.shadow_offset=Vector2(2,3)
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
	ui.layer=10
	ui.scale=VIEW_SCALE
	add_child(ui)
	hud = Control.new()
	ui.add_child(hud)
	hud.size=Vector2(960,540)
	hud.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var panel = PanelContainer.new()
	panel.position = Vector2(77,12)
	panel.custom_minimum_size = Vector2(270,0)
	panel.add_theme_stylebox_override("panel",panel_style(Color("#251e21"),Color("#c8a574")))
	hud.add_child(panel)
	portrait_pin=Stage.new()
	portrait_pin.kind="portrait"
	portrait_pin.position=Vector2(44,50)
	hud.add_child(portrait_pin)
	var stack = VBoxContainer.new()
	panel.add_child(stack)
	info = make_label(stack,"Tux",18)
	health_bar = ProgressBar.new()
	health_bar.custom_minimum_size = Vector2(254,12)
	health_bar.show_percentage = false
	health_bar.add_theme_stylebox_override("background",panel_style(Color("#3b3038"),Color("#3b3038")))
	health_bar.add_theme_stylebox_override("fill",panel_style(Color("#bf555b"),Color("#bf555b")))
	stack.add_child(health_bar)
	goal = make_label(stack,"",14,Color("#e6d6a7"))
	partner_label=make_label(stack,"",14,Color("#acf0d1"))
	stack.add_theme_constant_override("separation",1)
	var right = PanelContainer.new()
	right.position = Vector2(650,12)
	right.custom_minimum_size = Vector2(295,0)
	right.add_theme_stylebox_override("panel",panel_style(Color("#251e21"),Color("#c8a574")))
	hud.add_child(right)
	var col = VBoxContainer.new()
	right.add_child(col)
	boss_label = make_label(col,"",16)
	boss_label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	boss_label.custom_minimum_size.x=270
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
	overlay.size=Vector2(960,540)

func mix_ambience():
	var scene_sound="wind"
	if region in [4,6,17,20]:scene_sound="water"
	elif region in [2,7,11,19,22]:scene_sound="cave"
	elif region in [5,9,10,13,15,23]:scene_sound="steel"
	if not sounds_on or mode not in ["play","story","entrance"]:
		ambience.stop()
		return
	if ambience.stream!=sfx_streams[scene_sound]:
		ambience.stream=sfx_streams[scene_sound]
	ambience.pitch_scale=0.88+0.035*(region%8)
	if not ambience.playing and DisplayServer.get_name()!="headless":ambience.play()

func set_mode(value: String):
	mode = value
	mix_ambience()
	if is_instance_valid(player): player.enabled = value=="play"
	if is_instance_valid(partner):partner.enabled=value=="play"
	for enemy in enemies:
		if is_instance_valid(enemy): enemy.enabled = value=="play"
	overlay.visible = value!="play"
	hud.visible = value=="play"
	if is_instance_valid(lift):lift.enabled=value=="play"
	refresh_music()
	queue_redraw()

func clear_overlay():
	for child in overlay.get_children():
		overlay.remove_child(child)
		child.queue_free()

func menu_box(title: String, sub: String) -> VBoxContainer:
	clear_overlay()
	var fade = ColorRect.new()
	fade.color = Color(0.025,0.045,0.065,0.58)
	overlay.add_child(fade)
	fade.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	var panel = PanelContainer.new()
	panel.position = Vector2(180,45)
	panel.size = Vector2(600,450)
	panel.add_theme_stylebox_override("panel",panel_style(Color("#282229"),Color("#d0a66f")))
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
	b.add_theme_stylebox_override("normal",panel_style(Color("#49382f"),Color("#a47c54")))
	b.add_theme_stylebox_override("hover",panel_style(Color("#654b36"),Color("#eed7a0")))
	b.add_theme_stylebox_override("focus",panel_style(Color(0,0,0,0),Color("#e7c482")))
	v.add_child(b)
	b.pressed.connect(callback)
	return b

func focus_button(b: Button):
	call_deferred("focus_if_visible",b)

func focus_if_visible(b: Button):
	if is_instance_valid(b) and b.is_inside_tree() and b.is_visible_in_tree():b.grab_focus()

func show_menu():
	set_mode("menu")
	var v = menu_box("ODYSSEY IN ARCH","Una odisea por la libertad")
	v.add_theme_constant_override("separation",5)
	var vista=Stage.new()
	vista.world=world_art
	vista.near_layer=depth_art
	overlay.add_child(vista)
	overlay.move_child(vista,0)
	overlay.get_child(1).color.a=0.11
	var card=v.get_parent()
	card.position=Vector2(476,40)
	card.size=Vector2(455,460)
	card.add_theme_stylebox_override("panel",panel_style(Color("112332f6"),Color("d4ae73")))
	focus_button(button(v,"Nueva partida · 1 jugador",func(): selected_coop=false;confirm_new_game()))
	button(v,"Nueva partida · cooperativo local",func():selected_coop=true;confirm_new_game())
	button(v,"Continuar",continue_game,Save.read().is_empty())
	button(v,"Controles y opciones",show_controls)
	button(v,"Reparto y bestiario",show_cast)
	button(v,"Créditos",show_credits).name="Credits"
	button(v,"Salir",func(): get_tree().quit())
	make_label(v,"0.8.0   ·   AtDev   ·   GPL-3.0, sin garantía",14,Color("#9bacae"))

func show_credits():
	set_mode("controls")
	var v=menu_box("Créditos","Odyssey in Arch  ·  AtDev")
	v.add_theme_constant_override("separation",6)
	make_label(v,"Desarrollo, arte y música  ·  AtDev",19,Color("#f4dfac"))
	make_label(v,"Godot Engine  ·  Blender  ·  GIMP",16)
	make_label(v,"Mascotas originales  ·  GPL-3.0",19,Color("#f4dfac"))
	make_label(v,"Chispa, Mora, Luma, Pipo, Púa, Brisa, Nube, Hoja y Basalto",17)
	make_label(v,"Mascotas de la comunidad",19,Color("#f4dfac"))
	for line in [
		"Tux  ·  Larry Ewing (lewing@isc.tamu.edu) y GIMP",
		"Ferris  ·  Karen Rustad Tölva  ·  CC0",
		"Gopher  ·  Renée French  ·  Adaptación 3D y animación",
		"go.dev/blog/gopher  ·  creativecommons.org/licenses/by/4.0/",
		"GNU  ·  Proyecto GNU  ·  Modelo 3D propio"
	]:
		var label=make_label(v,line,15)
		label.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	focus_button(button(v,"Volver",show_menu))

func show_cast(page:int=0):
	set_mode("controls")
	var idx=clampi(page,0,Regions.REGIONS.size()-1)
	var v=menu_box("Reparto y bestiario",Regions.REGIONS[idx].name+"  ·  "+str(idx+1)+"/"+str(Regions.REGIONS.size()))
	for character in Cast.ALLIES[idx]:make_label(v,character,17)
	make_label(v,Cast.name_for(idx,true),17,Color("#f0bd88"))
	make_label(v,Cast.name_for(idx),17,Color("#f0bd88"))
	focus_button(button(v,"Siguiente región",func():show_cast((idx+1)%Regions.REGIONS.size())))
	button(v,"Anterior región",func():show_cast((idx+Regions.REGIONS.size()-1)%Regions.REGIONS.size()))
	button(v,"Protagonistas",func():show_party(true))
	button(v,"Volver",show_menu)

func confirm_new_game():
	if Save.read().is_empty():
		new_game()
		return
	set_mode("confirm")
	var v = menu_box("Nueva partida","Se reemplazará tu partida guardada.")
	focus_button(button(v,"Cancelar",show_menu))
	button(v,"Empezar desde cero",new_game)

func hero_progress()->int:
	return maxi(fragments,legacy_fragments)

func new_game(plus:bool=false):
	practice=false; rush_active=false; rush_pending=false
	if not plus:legacy_fragments=0;ng_level=0;rush_best=0
	secret_log.clear()
	party_lead=0;party_companion=1;party_selected=0;party_edit_leader=true
	coins=0; potions=3; power=0; rescued_total=0; fragments=0; completed=false; play_time=0
	coop=selected_coop;armor=0
	setup_input()
	load_region(0)
	save_game()
	show_story()

func show_warning_preview():
	clear_overlay()
	var preview = preload("res://scripts/warning_preview.gd").new()
	preview.closed.connect(func():
		music.stream_paused = false
		music_outgoing.stream_paused = false
		show_controls()
	, CONNECT_ONE_SHOT)
	music.stream_paused = true
	music_outgoing.stream_paused = true
	overlay.add_child(preview)

func show_controls():
	set_mode("controls")
	var v = menu_box("Controles","Teclado y mando")
	v.add_theme_constant_override("separation",3)
	for line in ["Jugador 1: A/D, Espacio, Shift correr, J atacar, K rodar, E","Jugador 2: flechas, M atacar, N rodar, coma correr, L interactuar","H / O: poción    |    I: mochila    |    P: mapa    |    Esc: pausa","Mando: Stick, A salto, X ataque, B esquiva, RB interactuar","Q/Y: cambiar · T: equipo · F/R3: poder · R/LT: apoyo"]:
		make_label(v,line,16)
	button(v,"Música: "+("activada" if music_on else "desactivada"),func():toggle_music();store_preferences();show_controls())
	button(v,"Efectos y ambiente: "+("sí" if sounds_on else "no"),func():
		sounds_on=not sounds_on
		store_preferences()
		if not sounds_on:
			for audio in sfx_players:audio.stop()
		mix_ambience()
		show_controls())
	button(v,"Detalle: "+("ligero" if lite else "completo"),func():
		lite=not lite
		apply_detail()
		store_preferences()
		show_controls())
	button(v,"Antipiratería · Vista previa con sonidos de terror",show_warning_preview)
	focus_button(button(v,"Volver",show_menu))

func show_story():
	set_mode("story")
	stage_page=0
	intro_pages.assign([Cutscene.OPENINGS[region]])
	var names = Cast.ALLIES[region].map(func(person):return person.get_slice(",",0))
	intro_pages.append("%s, %s y %s quedan atrapados." % names)
	intro_pages.append("Dos guardianes bloquean el paso: %s y %s." % [Cast.boss(region,true)[0],Cast.boss(region)[0]])
	if not practice:
		for i in range(2,Heroes.DATA.size()):
			if fragments==Heroes.DATA[i][3] and fragments>legacy_fragments:
				intro_pages.append("%s se une al equipo. %s" % [Heroes.title(i),Heroes.DATA[i][2]])
	start_scene(region,false)

const Cutscene = preload("res://scripts/cutscene.gd")
var cinema: Cutscene

func start_scene(area:int, closing:bool):
	clear_overlay()
	cinema = Cutscene.new()
	overlay.add_child(cinema)
	cinema.setup(area,expansion_world if area>=12 else world_art,
		expansion_depth if area>=12 else depth_art,party_lead,party_companion,closing)
	cinema.next.connect(advance_story)
	cinema.skip.connect(finish_scene)
	cinema.show_line(intro_pages[0],true)

func advance_story():
	stage_page+=1
	if stage_page>=intro_pages.size():
		finish_scene()
	else:
		cinema.show_line(intro_pages[stage_page],false)

func finish_scene():
	var closing = cinema.outro
	clear_overlay()
	cinema = null
	if not closing:set_mode("play")
	elif completed:show_ending()
	else:show_map(true)

func victory_scene(area:int):
	set_mode("ending" if completed else "map")
	stage_page = 0
	intro_pages.assign(["El último portal se cierra." if completed else "El camino a %s queda abierto." % Regions.REGIONS[region].name])
	if completed:
		intro_pages.append("Los veinticuatro pueblos vuelven a encender sus luces." if area==Regions.REGIONS.size()-1 else "Basalto descubre una segunda red de portales bajo las torres de Manjaro.")
	start_scene(area,true)

func map_frontier()->int:
	if practice:
		var saved=Save.read()
		if not saved.is_empty():return clampi(int(saved.get("region",region)),0,Regions.REGIONS.size()-1)
	return maxi(region,mini(Regions.REGIONS.size()-1,fragments-(1 if completed else 0)))

func show_map(travel:bool=false,page:int=-1):
	set_mode("map")
	var page_index=clampi(region/12 if page<0 else page,0,1)
	var v=menu_box("Mapa de regiones","Fragmentos %d / %d · Capítulo %d/2"%[fragments,Regions.REGIONS.size(),page_index+1])
	v.add_theme_constant_override("separation",3)
	var atlas=WorldMap.new()
	atlas.current=region;atlas.page=page_index;atlas.selected=clampi(region,page_index*12,page_index*12+11);atlas.completed=completed
	atlas.unlocked_to=map_frontier()
	v.add_child(atlas)
	map_selected=atlas.selected
	var detail=make_label(v,Regions.REGIONS[map_selected].name+" · "+Adventure.NAMES[Adventure.TYPES[map_selected]],17)
	var enter=button(v,"Entrar a "+Regions.REGIONS[map_selected].name,func():map_enter(travel),map_selected>atlas.unlocked_to)
	atlas.chosen.connect(func(idx):
		map_selected=idx
		enter.disabled=idx>atlas.unlocked_to
		detail.text=Regions.REGIONS[idx].name+" · "+Adventure.NAMES[Adventure.TYPES[idx]]+" · Secretos %d/2"%secret_log.get(str(idx),[]).size()
		enter.text=("Repetir (práctica): " if idx<region else "Entrar a ")+Regions.REGIONS[idx].name
	)
	focus_button(enter)
	button(v,"Capítulo "+str(2-page_index),func():show_map(travel,1-page_index))
	button(v,"Volver",func():show_ending() if completed else (show_story() if travel else set_mode("play")))

func map_enter(travel:bool):
	if map_selected<0 or map_selected>map_frontier():return
	if map_selected!=region or completed:
		if not practice:save_game()
		practice=true
		load_region(map_selected);completed=false;show_story()
	elif travel:show_story()
	else:set_mode("play")

func show_pause():
	if rush_active:
		set_mode("pause")
		var rv=menu_box("Supervivencia de jefes","Combate %d/%d"%[rush_wave+1,rush_limit])
		focus_button(button(rv,"Continuar",func():set_mode("play")))
		button(rv,"Equipo y habilidades",func():show_party())
		button(rv,"Salir a la campaña",continue_game)
		return
	set_mode("pause")
	var v = menu_box("Pausa",Regions.REGIONS[region].name)
	v.add_theme_constant_override("separation",3)
	focus_button(button(v,"Continuar",func():set_mode("play")))
	button(v,"Finalizar práctica" if practice else "Guardar partida",func():continue_game() if practice else pause_save())
	button(v,"Inventario",show_inventory)
	button(v,"Equipo y habilidades",func():show_party())
	button(v,"Mapa de regiones",show_map)
	if fragments>=Regions.BASE_COUNT and not practice:button(v,"Supervivencia de jefes",start_rush)
	button(v,"Música: "+("activada" if music_on else "desactivada"),func():toggle_music();store_preferences();show_pause())
	button(v,"Menú principal",func():save_game();practice=false;show_menu())

func apply_party():
	if not Heroes.valid(party_lead,hero_progress()):party_lead=0
	if not Heroes.valid(party_companion,hero_progress()) or party_companion==party_lead:
		party_companion=1 if party_lead!=1 else 0
	if is_instance_valid(player):
		player.hero=party_lead;player.ally_hero=party_companion
		player.grapple_time=0;player.flight_time=0
		player.queue_redraw()
	if is_instance_valid(follower):
		follower.hero=party_companion;follower.queue_redraw()
	if is_instance_valid(partner):
		partner.hero=party_companion;partner.ally_hero=party_lead
		partner.grapple_time=0;partner.flight_time=0;partner.queue_redraw()
	update_hud()

func swap_party():
	if coop or not is_instance_valid(player) or player.downed or player.external_motion:return
	var old=party_lead;party_lead=party_companion;party_companion=old
	apply_party()
	save_game()
	toast(Heroes.title(party_lead)+" al frente")

func set_party_member(id:int,lead:bool)->bool:
	if not Heroes.valid(id,hero_progress()):return false
	if lead:
		if id==party_companion:party_companion=party_lead
		party_lead=id
	else:
		if id==party_lead:party_lead=party_companion
		party_companion=id
	apply_party()
	save_game()
	return true

# A newly earned hero joins the active pair immediately; previous heroes stay unlocked.
func recruit_after_fragment(previous:int):
	for id in Heroes.unlocked(hero_progress()):
		if not Heroes.valid(id,maxi(previous,legacy_fragments)):
			party_companion=id
			party_selected=id
			party_edit_leader=true

func show_party(catalogue:bool=false):
	set_mode("controls" if catalogue else "party")
	var v=menu_box("Catálogo (solo consulta)" if catalogue else "Equipo · %d/%d disponibles"%[Heroes.unlocked(hero_progress()).size(),Heroes.DATA.size()],"J1: "+Heroes.title(party_lead)+"   |   "+("J2: " if coop else "Compañero: ")+Heroes.title(party_companion))
	if not catalogue:
		var roles=HBoxContainer.new();v.add_child(roles)
		for lead in [true,false]:
			var role=Button.new()
			role.name="RoleLeader" if lead else "RolePartner"
			role.text=("✓ " if party_edit_leader==lead else "")+("Elegir líder (J1)" if lead else ("Elegir jugador 2" if coop else "Elegir compañero"))
			role.size_flags_horizontal=Control.SIZE_EXPAND_FILL;role.custom_minimum_size.y=32
			role.pressed.connect(func():party_edit_leader=lead;show_party())
			roles.add_child(role)
	var hero_page=0 if party_selected<8 else 1
	v.add_theme_constant_override("separation",5)
	var grid=GridContainer.new();grid.columns=2;v.add_child(grid)
	var description=HBoxContainer.new();v.add_child(description)
	var portrait=TextureRect.new();portrait.custom_minimum_size=Vector2(58,58)
	portrait.expand_mode=TextureRect.EXPAND_IGNORE_SIZE;portrait.stretch_mode=TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	description.add_child(portrait)
	var detail=make_label(description,"",16,Color("#f5d8aa"))
	detail.size_flags_horizontal=Control.SIZE_EXPAND_FILL
	detail.autowrap_mode=TextServer.AUTOWRAP_WORD_SMART
	detail.custom_minimum_size.y=50
	var choices:Array[Button]=[]
	var refresh=func(id:int):
		party_selected=id
		var data=Heroes.DATA[id]
		var texture=AtlasTexture.new()
		texture.atlas=Art.HEROES if id<2 else (Art.ALLIES if id<8 else Art.SECRETS)
		texture.region=Rect2(0,(id if id<2 else (id-2 if id<8 else id-8))*112,112,112)
		if id>=8 and not Heroes.valid(id,hero_progress()):
			portrait.texture=null
			detail.text="Personaje secreto · completa el capítulo extra (%d fragmentos)"%data[3]
			return
		portrait.texture=texture
		detail.text=data[1]+" — "+data[2]+(" · Requiere %d fragmentos"%data[3] if not Heroes.valid(id,hero_progress()) else "")
	for i in range(hero_page*8,mini(hero_page*8+8,Heroes.DATA.size())):
		var b=Button.new();b.name="HeroChoice_%d"%i
		var available=Heroes.valid(i,hero_progress())
		var badge=" [J1]" if i==party_lead else ((" [J2]" if coop else " [Apoyo]") if i==party_companion else "")
		b.text=(Heroes.title(i) if available or i<8 else "???")+(badge if available else "  ·  %d frag."%Heroes.DATA[i][3])
		b.custom_minimum_size=Vector2(275,32);b.add_theme_font_size_override("font_size",18)
		b.modulate=Heroes.color(i) if available else Color("#a9a5a3")
		grid.add_child(b);choices.append(b)
		b.focus_entered.connect(func():refresh.call(i))
		b.mouse_entered.connect(func():refresh.call(i))
		b.pressed.connect(func():
			refresh.call(i)
			if not catalogue and set_party_member(i,party_edit_leader):show_party()
		)
	refresh.call(clampi(party_selected,0,Heroes.DATA.size()-1))
	focus_button(choices[party_selected-hero_page*8])
	var page_button=button(v,"Héroes secretos ▶" if hero_page==0 else "◀ Héroes originales",func():party_selected=8 if hero_page==0 else 0;show_party(catalogue))
	page_button.name="HeroPage"
	if catalogue:
		button(v,"Volver",show_cast)
	else:
		button(v,"Volver a jugar",func():set_mode("play"))
		

func pause_save():
	save_game();show_pause()

func show_inventory():
	set_mode("inventory")
	var v = menu_box("Mochila","Objetos y mejoras")
	if rush_active:
		make_label(v,"Pociones disponibles: %d"%potions,20)
		focus_button(button(v,"Usar poción (+40 salud)",func():use_potion();show_inventory(),potions==0 or player.hp==player.max_hp))
		button(v,"Volver a la arena",func():set_mode("play"))
		return
	make_label(v,"Monedas: %d     Pociones: %d     Fragmentos: %d"%[coins,potions,fragments],20)
	make_label(v,"Ataque +%d • Armadura %d • Rescatados: %d / %d"%[power*5,armor,rescued_total,Regions.REGIONS.size()*3],18)
	focus_button(button(v,"Usar poción (+40 salud)",func():use_potion();show_inventory(),potions==0 or player.hp==player.max_hp))
	button(v,"Comprar poción (15 monedas)",func():coins-=15;potions+=1;show_inventory(),coins<15)
	button(v,"Mejorar ataque (35 monedas)",func():coins-=35;power+=1;show_inventory(),coins<35 or power>=5)
	button(v,"Mejorar armadura (45 monedas)",func():coins-=45;armor+=1;apply_armor();show_inventory(),coins<45 or armor>=3)
	button(v,"Volver",func():set_mode("play"))

func apply_armor():
	player.armor=armor
	if is_instance_valid(partner):partner.armor=armor

func load_region(index: int):
	if is_instance_valid(world):
		remove_child(world)
		world.queue_free()
	region = clampi(index,0,Regions.REGIONS.size()-1)
	introduced.clear()
	mix_ambience()
	if region>=12 and expansion_world==null:
		expansion_world=Assets.texture("res://assets/sprites/world_v7.webp")
		expansion_depth=Assets.texture("res://assets/sprites/depth_v7.webp")
		expansion_terrain=Assets.texture("res://assets/sprites/tile_v7.webp")
		expansion_props=Assets.texture("res://assets/sprites/prop_v7.webp")
	rescued.clear(); dead.clear(); boss_dead=false; miniboss_dead=false; enemies.clear(); shots.clear()
	partner=null;follower=null
	checkpoint=false;chest_open=false;effects.clear();picked.clear();coin_positions.clear()
	world = Node2D.new()
	add_child(world)
	move_child(world,0)
	platforms = Campaign.platforms(region,Regions.platforms(region))
	platforms.append(Rect2(2230,450,630,160))
	coin_positions.assign(Campaign.tokens(region))
	cages=Campaign.cages(region)
	hazards=Campaign.hazards(region)
	spring_pos=Campaign.spring(region)
	particles.clear()
	lift=Lift.new()
	lift.position=Campaign.moving(region).get_center()
	lift.color=Color(Regions.REGIONS[region].accent)
	lift.enabled=mode=="play"
	world.add_child(lift)
	for rect in platforms:
		var body = StaticBody2D.new()
		var collision = CollisionShape2D.new()
		var shape = RectangleShape2D.new()
		shape.size = rect.size
		collision.shape = shape
		collision.one_way_collision=rect.size.y<=22
		body.position = rect.get_center()
		body.add_child(collision)
		world.add_child(body)
	player = Player.new()
	player.position = Vector2(85,385)
	player.can_swap=not coop
	player.hero=party_lead;player.ally_hero=party_companion
	world.add_child(player)
	player.attack_requested.connect(attack)
	player.cue.connect(play_sfx)
	player.special_requested.connect(use_hero_skill)
	player.swap_requested.connect(swap_party)
	player.changed.connect(update_hud)
	if coop:
		partner=Player.new()
		partner.hero=party_companion;partner.ally_hero=party_lead
		partner.prefix="p2_"
		partner.can_swap=false
		partner.position=Vector2(140,385)
		world.add_child(partner)
		partner.attack_requested.connect(attack)
		partner.cue.connect(play_sfx)
		partner.special_requested.connect(use_hero_skill)
		partner.changed.connect(update_hud)
	else:
		follower = Companion.new()
		follower.target = player
		follower.hero=party_companion
		follower.position = player.position - Vector2(45,0)
		world.add_child(follower)
		world.move_child(follower,world.get_child_count()-2)
	apply_armor()
	camera = Camera2D.new()
	camera.position = Vector2(480,270)
	camera.zoom=VIEW_SCALE
	camera.position_smoothing_enabled = false
	world.add_child(camera)
	camera.make_current()
	for i in range(Campaign.ENEMY_X.size()):
		spawn_enemy(Campaign.stand(region,Campaign.ENEMY_X[i],16),i,false,Campaign.enemy_kind(region,i))
	boss=spawn_colossus(Campaign.BOSS_X,BOSS_ID,false)
	miniboss=spawn_colossus(2540.0,MIDBOSS_ID,true)
	adventure=Adventure.new();adventure.setup(self,region)
	hero_combat=HeroCombat.new();hero_combat.setup(self)
	var depth=Depth.new();depth.game=self;world.add_child(depth)
	ramps.clear()
	for x in [365.0,1540.0,2910.0]:
		var ground=Campaign.stand(region,x,0)
		var base=ground.y
		var points=PackedVector2Array([Vector2(ground.x-40,base),Vector2(ground.x+40,base-25),Vector2(ground.x+40,base)])
		ramps.append(points)
		var body=StaticBody2D.new();var collision=CollisionShape2D.new();var shape=ConvexPolygonShape2D.new()
		shape.points=points;collision.shape=shape;body.add_child(collision);world.add_child(body)
	update_hud()
	queue_redraw()

func use_hero_skill(actor:CharacterBody2D):
	if mode=="play" and hero_combat!=null:hero_combat.use(actor)

func introduce(e):
	introduced[e.atlas_index]=true
	set_mode("entrance")
	clear_overlay()
	var splash=Stage.new()
	splash.kind="boss"
	splash.actor_id=e.atlas_index
	splash.tint=e.tint
	splash.finished.connect(func():
		clear_overlay()
		set_mode("play")
	,CONNECT_ONE_SHOT)
	overlay.add_child(splash)
	play_sfx("boss")

func spawn_colossus(x:float,id:int,minor:bool):
	var e=Colossus.new()
	e.configure(Cast.boss(region,minor),Cast.index(region,minor),minor)
	e.position=Campaign.stand(region,x,e.height/2)
	e.target=player;e.alternate=partner
	e.hp=roundi((180+region*20 if minor else 280+region*29)*(1.25 if coop else 1.0))
	if region in [11,23] and not minor:e.hp=(720 if region==11 else 1150) if not coop else (900 if region==11 else 1450)
	e.hp=roundi(e.hp*(1.0+ng_level*.30))
	e.max_hp=e.hp
	e.defeated.connect(func(enemy):enemy_defeated(enemy,id))
	e.shoot.connect(func(origin,direction,damage):add_boss_shot(origin,direction,damage,e.tint,e.phase))
	world.add_child(e);enemies.append(e)
	return e

func spawn_enemy(pos: Vector2, id: int, is_boss: bool, kind: String) -> CharacterBody2D:
	var e = Enemy.new()
	e.position = pos
	e.target = player
	e.alternate=partner
	e.boss = is_boss
	e.kind = kind
	e.hp = roundi((135+region*22 if is_boss else 30+region*3) * (1.25 if coop else 1.0))
	e.max_hp = e.hp
	e.title = Regions.REGIONS[region].boss if is_boss else "Vigía"
	e.defeated.connect(func(enemy):enemy_defeated(enemy,id))
	e.shoot.connect(add_shot)
	world.add_child(e)
	enemies.append(e)
	return e

func enemy_defeated(enemy, id: int):
	if rush_active and enemy.boss:
		if rush_pending:return
		rush_pending=true
		rush_best=maxi(rush_best,rush_wave+1)
		var progress=Save.read()
		if not progress.is_empty():
			progress["rush_best"]=rush_best;Save.write(progress)
		rush_hp=mini(100,player.hp+12)
		rush_partner_hp=mini(100,partner.hp+12) if is_instance_valid(partner) else 100
		rush_potions=potions
		call_deferred("advance_rush")
		return
	if not dead.has(id): dead.append(id)
	if enemy.boss:
		if id==MIDBOSS_ID:miniboss_dead=true
		else:boss_dead=true
		coins+=35 if id==MIDBOSS_ID else 70
		potions+=1
		for actor in [player,partner]:
			if is_instance_valid(actor) and not actor.downed:actor.hp=mini(actor.max_hp,actor.hp+25)
		emit_fx(enemy.position,Color("#ffcf8c"),24)
		shake=7
		toast("¡"+enemy.project+" derrotado!"+(" Portal listo." if boss_dead and miniboss_dead and rescued.size()==3 else " Continúa el rescate."))
	else:
		coins += 10
		toast("+10 monedas")
	update_hud()

func add_shot(origin: Vector2, direction: Vector2, damage: int):
	shots.append({"pos":origin,"vel":direction*220,"damage":damage,"life":3.0})

func add_boss_shot(origin:Vector2,direction:Vector2,damage:int,color:Color,phase:int):
	if shots.size()<90:shots.append({"pos":origin,"vel":direction*(250+phase*32),"damage":damage,"life":3.0,"color":color,"radius":8+phase})

func attack(origin: Vector2, dir: int, heavy: bool):
	var range_x = 90 if heavy else 76
	var actor=player if player.position.distance_to(origin)<5 else partner
	var hero_id=int(actor.hero) if is_instance_valid(actor) and actor.position.distance_to(origin)<5 else (1 if heavy else 0)
	if hero_id==1 and hero_combat!=null:hero_combat.break_near(origin)
	if hero_id==4:range_x=106
	for e in enemies:
		if not is_instance_valid(e) or not e.active: continue
		var d = e.position-origin
		if absf(d.y)<(100 if e.boss else 65) and absf(d.x)<range_x+(e.radius if e.boss else 0) and d.x*dir>=(-e.radius if e.boss else -15):
			var combo= is_instance_valid(actor) and actor.position.distance_to(origin)<5 and actor.attack_chain==3
			var damage=int(Heroes.DATA[hero_id][6])+power*5+(12 if combo else 0)
			e.hurt(damage)
			play_sfx("strike")
			effects.append({"pos":e.position,"life":0.16,"text":"","burst":true,"dir":dir})
			effects.append({"pos":e.position,"life":0.32,"text":str(damage)+("!" if combo else "")})
			emit_fx(e.position,Color("#efcb83"),9)
			shake=maxf(shake,4.0 if combo else 2.0)

func use_potion(target=null):
	if target==null:target=player
	if potions>0 and target.hp<target.max_hp and not target.downed:
		potions-=1
		target.hp=mini(target.max_hp,target.hp+40)
		toast("Poción utilizada")
		update_hud()

func interact(actor=null):
	if actor==null:actor=player
	if actor.downed:return
	var other=partner if actor==player else player
	if is_instance_valid(other) and other.downed and actor.position.distance_to(other.position)<90:
		other.downed=false;other.hp=35;other.invulnerable=2.0
		other.queue_redraw()
		toast("¡Compañero reanimado!")
		update_hud()
		return
	if rush_active:return
	if not checkpoint and actor.position.distance_to(Campaign.CHECKPOINT)<85:
		checkpoint=true
		play_sfx("checkpoint")
		save_game()
		toast("Punto de control activado")
		return
	if not chest_open and actor.position.distance_to(Campaign.CHEST)<75:
		chest_open=true;coins+=25;potions+=1
		toast("Cofre: +25 monedas, +1 poción")
		save_game()
		return
	for i in range(cages.size()):
		if not rescued.has(i) and cages[i].distance_to(actor.position)<75:
			rescued.append(i)
			rescued_total+=1
			coins+=15
			toast("¡"+Cast.ALLIES[region][i]+" rescatado! +15 monedas")
			save_game()
			toast("¡"+Cast.ALLIES[region][i]+" rescatado! +15 monedas")
			update_hud()
			return
	if actor.position.distance_to(Campaign.PORTAL)<95:
		if completed: return
		if not boss_dead or not miniboss_dead or rescued.size()<3:
			toast("Portal cerrado: faltan objetivos.")
			return
		play_sfx("portal")
		if practice:continue_game();return
		var previous_fragments=fragments
		fragments+=1
		recruit_after_fragment(previous_fragments)
		if region in [Regions.BASE_COUNT-1,Regions.REGIONS.size()-1]:
			apply_party()
			completed=true
			save_game()
			victory_scene(region)
		else:
			var previous_area = region
			load_region(region+1)
			save_game()
			victory_scene(previous_area)
	else:
		if adventure.secret_interact(actor):return
		if adventure.activate(actor):return
		toast("Acércate a una jaula, mecanismo o portal.")

func show_ending():
	set_mode("ending")
	var full=region>=Regions.REGIONS.size()-1 and fragments>=Regions.REGIONS.size()
	var v=menu_box("¡Final verdadero!" if full else "¡Los pueblos son libres!","La red de portales se ha cerrado" if full else "Capítulo I terminado · el mundo continúa")
	make_label(v,"Rescatados: %d · Fragmentos: %d/%d · NG+ %d"%[rescued_total,fragments,Regions.REGIONS.size(),ng_level],16)
	if not full and fragments>=Regions.BASE_COUNT:
		focus_button(button(v,"Continuar capítulo II · 12 regiones",start_postgame))
	var survival_button=button(v,"Supervivencia de jefes · récord %d"%rush_best,start_rush)
	if full:focus_button(survival_button)
	button(v,"Nueva partida+ (conservar héroes)",confirm_plus)
	button(v,"Mapamundi · práctica",func():show_map())
	button(v,"Menú principal",show_menu)

func start_postgame():
	if not completed or region!=Regions.BASE_COUNT-1 or fragments<Regions.BASE_COUNT:return
	completed=false;practice=false
	load_region(Regions.BASE_COUNT)
	save_game();show_story()

func confirm_plus():
	set_mode("confirm")
	var v=menu_box("Nueva partida+","Reinicia la campaña, conserva héroes y aumenta la dificultad.")
	focus_button(button(v,"Cancelar",show_ending))
	button(v,"Comenzar NG+",start_plus)

func start_plus():
	legacy_fragments=hero_progress()
	ng_level=mini(99,ng_level+1)
	var old_lead=party_lead
	var old_companion=party_companion
	selected_coop=coop
	new_game(true)
	party_lead=old_lead;party_companion=old_companion
	apply_party();save_game();show_story()

func start_rush():
	if fragments<Regions.BASE_COUNT:return
	save_game()
	rush_limit=24 if fragments>=24 else 12
	rush_active=true;practice=true;rush_pending=false;rush_wave=0
	rush_hp=100;rush_partner_hp=100;rush_potions=3;coins=0
	load_rush_wave()

func load_rush_wave():
	load_region(rush_wave)
	for e in enemies:
		if is_instance_valid(e) and e!=boss:
			e.active=false;e.queue_free()
	enemies=[boss];miniboss=null
	boss_dead=false;miniboss_dead=true
	boss.hp=roundi(boss.max_hp*.85);boss.max_hp=boss.hp
	boss.position=Campaign.stand(region,3910,boss.height/2);boss.spawn_position=boss.position
	player.position=Campaign.stand(region,3650,25);player.hp=maxi(1,rush_hp)
	if is_instance_valid(partner):
		partner.position=Campaign.stand(region,3590,25);partner.hp=maxi(1,rush_partner_hp)
	potions=rush_potions;shots.clear();adventure.finished=true
	set_mode("play")
	toast("Supervivencia %d/%d: %s"%[rush_wave+1,rush_limit,boss.project])

func advance_rush():
	if not rush_active:return
	rush_wave+=1;rush_pending=false
	if rush_wave>=rush_limit:
		rush_active=false
		set_mode("ending")
		var v=menu_box("¡Supervivencia completada!","Has derrotado %d jefes consecutivos."%rush_limit)
		focus_button(button(v,"Volver a la campaña",continue_game))
	else:load_rush_wave()

func save_game():
	if not is_instance_valid(player) or practice:return
	if adventure!=null:secret_log[str(region)]=adventure.found.duplicate()
	var data = {"version":7,"legacy_fragments":legacy_fragments,"ng_level":ng_level,"rush_best":rush_best,"party_lead":player.hero,"party_companion":party_companion,"broken_crates":hero_combat.broken if hero_combat!=null else [],"coop":coop,"armor":armor,"partner_hp":partner.hp if is_instance_valid(partner) else 100,"checkpoint":checkpoint,"chest":chest_open,"picked":picked,"secret_log":secret_log,"feature_done":adventure.finished if adventure!=null else false,"secrets":adventure.found if adventure!=null else [],"region":region,"coins":coins,"potions":potions,"power":power,"rescued_total":rescued_total,"fragments":fragments,"rescued":rescued,"dead":dead,"boss_dead":boss_dead,"miniboss_dead":miniboss_dead,"hero":player.hero,"hp":player.hp,"completed":completed,"time":play_time}
	if Save.write(data): toast("Partida guardada")
	else: toast("No se pudo guardar")

func continue_game():
	practice=false; rush_active=false; rush_pending=false
	var data = Save.read()
	if data.is_empty(): return
	secret_log=data.get("secret_log",{}) if data.get("secret_log",{}) is Dictionary else {}
	var old=int(data.get("version",1))==1
	var old_roster=int(data.get("version",1))<3
	var old_kali=old and int(data.get("region",0))==6
	coop=bool(data.get("coop",false))
	setup_input()
	armor=clampi(int(data.get("armor",0)),0,3)
	fragments=clampi(int(data.get("fragments",0)),0,Regions.REGIONS.size())
	legacy_fragments=clampi(int(data.get("legacy_fragments",0)),0,Regions.REGIONS.size())
	ng_level=clampi(int(data.get("ng_level",0)),0,99)
	rush_best=clampi(int(data.get("rush_best",0)),0,24)
	party_lead=int(data.get("party_lead",data.get("hero",0)))
	party_companion=int(data.get("party_companion",1 if party_lead!=1 else 0))
	# Upgrade v5 saves that never changed the original pair. Do not override a custom team.
	if int(data.get("version",1))==5 and party_lead==0 and party_companion==1 and fragments>0:
		for candidate in Heroes.unlocked(fragments):
			if Heroes.DATA[candidate][3]>=Heroes.DATA[party_companion][3]:party_companion=candidate
	party_selected=party_companion
	party_edit_leader=true
	if not Heroes.valid(party_lead,hero_progress()):party_lead=0
	if not Heroes.valid(party_companion,hero_progress()) or party_companion==party_lead:party_companion=1 if party_lead!=1 else 0
	load_region(int(data.get("region",0)))
	coins=maxi(0,int(data.get("coins",0)));potions=maxi(0,int(data.get("potions",3)));power=clampi(int(data.get("power",0)),0,5)
	rescued_total=clampi(int(data.get("rescued_total",0)),0,Regions.REGIONS.size()*3);fragments=clampi(int(data.get("fragments",0)),0,Regions.REGIONS.size())
	completed=bool(data.get("completed",false));play_time=maxf(0,float(data.get("time",0)))
	if old_kali:
		rescued_total=maxi(0,rescued_total-data.get("rescued",[]).size())
		fragment_adjust(data)
		data["rescued"]=[];data["dead"]=[];completed=false
	checkpoint=bool(data.get("checkpoint",false))
	adventure.restore_finished(bool(data.get("feature_done",false)))
	for id in data.get("secrets",[]):
		if int(id) in [0,1] and not adventure.found.has(int(id)):adventure.found.append(int(id))
	chest_open=bool(data.get("chest",false))
	for i in data.get("picked",[]):
		if int(i)>=0 and int(i)<coin_positions.size() and not picked.has(int(i)):picked.append(int(i))
	for i in data.get("rescued",[]):
		if int(i) in [0,1,2] and not rescued.has(int(i)): rescued.append(int(i))
	for i in data.get("dead",[]):
		var id=BOSS_ID if old and int(i)==5 else int(i)
		if id>=0 and id<enemies.size() and not dead.has(id):
			dead.append(id)
			enemies[id].active=false
			enemies[id].queue_free()
	boss_dead=dead.has(BOSS_ID)
	if old_roster and boss_dead and not dead.has(MIDBOSS_ID):
		dead.append(MIDBOSS_ID);miniboss.active=false;miniboss.queue_free()
	miniboss_dead=dead.has(MIDBOSS_ID)
	hero_combat.restore(data.get("broken_crates",[]))
	apply_party()
	player.hp=clampi(int(data.get("hp",100)),1,100)
	if coop:
		partner.hp=clampi(int(data.get("partner_hp",100)),1,100)
	if checkpoint:
		player.position=Campaign.CHECKPOINT+Vector2(0,-25)
		if is_instance_valid(partner):partner.position=player.position+Vector2(45,0)
	update_hud()
	if completed: show_ending()
	else: set_mode("play")

func fragment_adjust(data:Dictionary):
	if bool(data.get("completed",false)):fragments=maxi(0,fragments-1)

func toast(message: String):
	notice.text=message
	notice_time=2.7

func update_hud():
	if not is_instance_valid(player): return
	if portrait_pin.actor_id!=player.hero:
		portrait_pin.actor_id=player.hero
		portrait_pin.queue_redraw()
	info.text="%s    %d PV    ◆ %d"%[Heroes.title(player.hero),player.hp,coins]
	health_bar.value=player.hp
	partner_label.visible=true
	if coop and is_instance_valid(partner):partner_label.text=Heroes.title(partner.hero)+": %d/100 PV"%partner.hp+(" (caído)" if partner.downed else "")
	else:partner_label.text="Compañero: "+Heroes.title(party_companion)
	partner_label.text+=" · %d/%d"%[Heroes.unlocked(hero_progress()).size(),Heroes.DATA.size()]
	partner_label.text+=" · "+("LISTO" if player.special_cd<=0 else "%.1fs"%player.special_cd)
	goal.text=("Supervivencia %d/%d · Pociones %d"%[rush_wave+1,rush_limit,potions]) if rush_active else "%s  •  Rescates %d/3  •  Pociones %d"%[Regions.REGIONS[region].name,rescued.size(),potions]
	var current=nearest_boss()
	boss_label.text=current.title+" · Fase "+str(current.phase+1) if is_instance_valid(current) else ("Portal abierto" if boss_dead and miniboss_dead and rescued.size()==3 else "Jefes: %d/2"%[int(boss_dead)+int(miniboss_dead)])
	boss_bar.visible=is_instance_valid(current)
	boss_bar.max_value=current.max_hp if is_instance_valid(current) else 100
	boss_bar.value=current.hp if is_instance_valid(current) else 0
	hint.text="P1: A/D, Espacio, J, E  •  P2: flechas, M, L  •  P mapa" if coop else ("Stick mover  •  A saltar  •  X atacar  •  Y cambiar  •  RB interactuar  •  Start equipo" if not Input.get_connected_joypads().is_empty() else "A/D mover  •  Shift correr  •  Espacio saltar  •  J atacar  •  F poder  •  T equipo  •  E interactuar")

	if play_time>12:hint.text=""
	if adventure!=null and adventure.bonus_id>=0:
		hint.text="SECRETO  ·  %d / 7  ·  %d s"%[adventure.bonus_picked.size(),ceili(adventure.bonus_time)]
	elif adventure!=null and adventure.state!="":hint.text=Adventure.NAMES[adventure.kind]+"  ·  Espacio / A: salto o lanzamiento"

func collect_tokens(actor: CharacterBody2D):
	if actor.downed:return
	for i in range(coin_positions.size()):
		if not picked.has(i) and actor.position.distance_to(coin_positions[i])<29:
			picked.append(i);coins+=1;play_sfx("coin")
			effects.append({"pos":coin_positions[i],"life":0.32,"text":"+1"})
			emit_fx(coin_positions[i],Color("#f7cf68"),5)

func contact_combat(actor: CharacterBody2D):
	if actor.downed:return
	if actor.hero==1 and actor.dash>0 and hero_combat!=null:hero_combat.break_near(actor.position,65)
	for enemy in enemies:
		if not is_instance_valid(enemy) or not enemy.active:continue
		var d=enemy.position-actor.position
		if actor.dash>0 and absf(d.x)<56 and absf(d.y)<52 and not actor.rolling_hits.has(enemy.get_instance_id()):
			actor.rolling_hits.append(enemy.get_instance_id())
			enemy.hurt((23 if actor.hero==1 else 16)+power*4)
		elif not enemy.boss and actor.velocity.y>70 and absf(d.x)<34 and d.y>20 and d.y<48 and actor.previous_position.y<actor.position.y:
			enemy.hurt(22+power*4)
			actor.velocity.y=-365
			actor.invulnerable=maxf(actor.invulnerable,0.25)
			effects.append({"pos":enemy.position,"life":0.32,"text":"¡Rebote!"})

func emit_fx(pos:Vector2,color:Color,count:int):
	for i in range(count):
		if particles.size()>=(40 if lite else 88):break
		particles.append({"p":pos,"v":Vector2(randf_range(-100,100),randf_range(-130,-25)),"life":randf_range(.2,.5),"c":color})

func terrain_contact(actor:CharacterBody2D):
	if actor.downed:return
	for h in hazards:
		if h.intersects(Rect2(actor.position-Vector2(15,20),Vector2(30,42))) and actor.invulnerable<=0:
			actor.hurt(12,h.get_center().x)
			emit_fx(actor.position,Color("#e88c72"),7)
			shake=4
	if actor.velocity.y>=0 and absf(actor.position.x-spring_pos.x)<25 and absf(actor.position.y+22-spring_pos.y)<25:
		actor.velocity.y=-850
		emit_fx(spring_pos,Color("#f8e4a3"),12)

func _physics_process(delta):
	if mode=="play":
		if adventure!=null:adventure.step(delta)
		if hero_combat!=null:hero_combat.step(delta)

func _process(delta):
	clock+=delta
	refresh_music()
	update_music_fade(delta)
	if mode=="entrance":return
	if is_instance_valid(cinema) and cinema.is_visible_in_tree():return
	if mode=="play":
		var challenger=nearest_boss()
		if is_instance_valid(challenger) and challenger.hp>0 and not introduced.has(challenger.atlas_index) and not rush_pending and adventure.state=="":
			introduce(challenger)
			return
		play_time+=delta
		if Input.is_action_just_pressed("pause_game"): show_pause();return
		if Input.is_action_just_pressed("team"): party_edit_leader=true;party_selected=party_lead;show_party();return
		if Input.is_action_just_pressed("inventory"): show_inventory();return
		if Input.is_action_just_pressed("map") and not rush_active:show_map();return
		if Input.is_action_just_pressed("heal"): use_potion()
		if not coop and Input.is_action_just_pressed("assist") and hero_combat!=null:hero_combat.use(player,party_companion,true)
		if Input.is_action_just_pressed("interact"): interact()
		if is_instance_valid(partner):
			if Input.is_action_just_pressed("p2_interact"):interact(partner)
			if Input.is_action_just_pressed("p2_heal"):use_potion(partner)
		if mode!="play": return
		var center=player.position.x
		if is_instance_valid(partner):
			center=(player.position.x+partner.position.x)/2
			# Shared screen, soft tether keeps both players visible.
			if absf(player.position.x-partner.position.x)>780:
				if player.position.x>partner.position.x:player.position.x=partner.position.x+780
				else:partner.position.x=player.position.x+780
			if player.downed and absf(player.position.x-partner.position.x)>300:player.position=partner.position-Vector2(65,0)
			if partner.downed and absf(player.position.x-partner.position.x)>300:partner.position=player.position+Vector2(65,0)
		if is_instance_valid(partner):center=(player.position.x+partner.position.x)/2
		else:center+=clampf(player.velocity.x*.25,-90,90)
		if adventure.arena>=0:center=(adventure.arena_bounds.x+adventure.arena_bounds.y)/2
		camera.position.x=lerpf(camera.position.x,clampf(center,480,WIDTH-480),1.0-exp(-delta*9))
		camera.position.y=lerpf(camera.position.y,clampf(player.position.y-75,220,270),1.0-exp(-delta*4))
		shake=move_toward(shake,0,delta*22)
		camera.offset=Vector2(sin(clock*85),cos(clock*71))*shake
		for actor in [player,partner]:
			if not is_instance_valid(actor):continue
			actor.position.x=clampf(actor.position.x,18,WIDTH-18)
			if actor.external_motion:continue
			if not rush_active:collect_tokens(actor)
			contact_combat(actor)
			terrain_contact(actor)
			if actor.position.y>620:
				actor.hurt(20,actor.position.x)
				actor.position=Campaign.CHECKPOINT if checkpoint else Vector2(85,385)
				actor.velocity=Vector2.ZERO
		if player.hp<=0 and (not is_instance_valid(partner) or partner.hp<=0):
			set_mode("dead")
			var v=menu_box("Has caído","Puedes volver al último guardado.")
			focus_button(button(v,"Volver a la campaña" if rush_active else "Reintentar",continue_game))
			button(v,"Menú principal",show_menu)
		for i in range(shots.size()-1,-1,-1):
			var s=shots[i]
			s.pos+=s.vel*delta
			s.life-=delta
			var victim=player if not player.downed and s.pos.distance_to(player.position)<25 else (partner if is_instance_valid(partner) and not partner.downed and s.pos.distance_to(partner.position)<25 else null)
			if is_instance_valid(victim):
				victim.hurt(s.damage,s.pos.x)
				shots.remove_at(i)
			elif s.life<=0 or s.pos.y>510 or s.pos.x<0 or s.pos.x>WIDTH: shots.remove_at(i)
		for i in range(particles.size()-1,-1,-1):
			var f=particles[i]
			f.life-=delta
			f.p+=f.v*delta
			f.v.y+=delta*280
			if f.life<=0:particles.remove_at(i)
		for i in range(effects.size()-1,-1,-1):
			effects[i].life-=delta
			if effects[i].life<=0:effects.remove_at(i)
		notice_time=maxf(0,notice_time-delta)
		notice.visible=notice_time>0
		hud_clock+=delta
		if hud_clock>=0.1:
			hud_clock=0
			update_hud()
		queue_redraw()
	elif mode in ["pause","inventory","map","party"] and (Input.is_action_just_pressed("pause_game") or (mode=="party" and Input.is_action_just_pressed("team"))):
		set_mode("play")

func _draw():
	var data=Regions.REGIONS[region]
	var sky=Color(data.sky)
	var scroll=maxf(0,camera.position.x-480) if is_instance_valid(camera) else 0.0
	var soil=Color(data.ground)
	var accent=Color(data.accent)
	draw_rect(Rect2(0,0,WIDTH,550),sky)
	for band in range(7):
		draw_rect(Rect2(0,band*64,WIDTH,64),sky.lerp(sky.lightened(0.18),band/7.0))
	# Offline-rendered, region-specific scenery with 2D parallax.
	var col=region%4
	var row=floori((region%12)/4.0)
	var stage_world=expansion_world if region>=12 else world_art
	var stage_depth=expansion_depth if region>=12 else depth_art
	var stage_props=expansion_props if region>=12 else prop_art
	var stage_terrain=expansion_terrain if region>=12 else terrain_art
	if stage_world!=null:
		for i in range(-1,8):
			var x=i*960.0+scroll*.66
			if x+960<scroll-12 or x>scroll+972:continue
			draw_texture_rect_region(stage_world,Rect2(x,0,960,480),Rect2(col*512,row*256,512,256))
	else:
		for i in range(10):
			if SCENERY!=null:draw_texture_rect_region(SCENERY,Rect2(i*395.0+scroll*.28,205,480,245),Rect2((region%5)*384,0,384,216))
	Stage.horizon(self,scroll,clock,accent,region)
	if stage_depth!=null:
		for i in range(9):
			var x=i*560.0+scroll*.40
			if x+480<scroll-12 or x>scroll+1052:continue
			draw_texture_rect_region(stage_depth,Rect2(x-80,190,560,280),Rect2(col*384,row*192,384,192),Color(.7,.77,.84,.86))
	# Regional atmosphere stays behind the interactive plane for clear silhouettes.
	var light=Color("fff0b4") if region in [3,5,7,17,18] else Color(data.sky)
	draw_rect(Rect2(scroll-12,-60,984,610),Color(light,0.11))
	if not lite:
		for beam in 4:
			var bx=scroll+fposmod(beam*314+region*37-scroll*0.11+sin(clock*0.37)*9,1320)-110
			draw_colored_polygon(PackedVector2Array([Vector2(bx,-60),Vector2(bx+46,-60),Vector2(bx-48,450),Vector2(bx-190,450)]),Color(accent,0.06))
	# Thin animated waterfalls and glints behind the collision plane.
	if region in [0,4,6,8]:
		for x in [660.0,1310.0,2730.0]:
			draw_rect(Rect2(x-17,116,34,325),Color(.53,.79,.91,.17))
			for j in range(12):
				var yy=116+fposmod(clock*95+j*31,325)
				draw_line(Vector2(x-14+j%4*8,yy),Vector2(x-11+j%4*8,yy+24),Color(.82,.94,1,.39),2)
	# Scenery ornaments stand on solid ground behind actors.
	if stage_props!=null:
		for r in Campaign.ground(region):
			for x in range(int(r.position.x)+100,int(r.end.x)-45,230):
				if x<scroll-90 or x>scroll+1050:continue
				draw_texture_rect_region(stage_props,Rect2(x-75,r.position.y-135,150,150),Rect2(col*160,row*160,160,160),Color(.82,.86,.94,.84))
	for r in platforms:
		if r.end.x<scroll-12 or r.position.x>scroll+975:continue
		var ledge=r.size.y<=22
		if ledge:draw_rect(Rect2(r.position+Vector2(5,9),r.size),Color(0,0,0,0.25))
		draw_rect(r,soil.darkened(.62))
		if stage_terrain!=null:
			var xx=r.position.x+maxi(0,floori((scroll-12-r.position.x)/128.0))*128
			while xx<minf(r.end.x,scroll+980):
				var w=minf(128,r.end.x-xx)
				draw_texture_rect_region(stage_terrain,Rect2(xx,r.position.y-11,w,40 if ledge else 96),Rect2(col*128,row*96,w,96))
				xx+=w
		if not lite:Stage.border(self,r,scroll,clock,soil,accent,region)
		else:draw_rect(Rect2(r.position,Vector2(r.size.x,3)),accent)
		if not ledge:
			for tx in range(int(r.position.x)+145,int(r.end.x)-28,420):
				if tx>=scroll-70 and tx<=scroll+1030:Stage.lantern(self,Vector2(tx,r.position.y),clock)
		if not ledge:draw_rect(Rect2(r.position+Vector2(0,80),Vector2(r.size.x,80)),soil.darkened(.63))
	for points in ramps:
		draw_colored_polygon(points,soil.darkened(.32))
		draw_line(points[0],points[1],accent,4)
		draw_line(points[1],points[2],soil.darkened(.6),3)
	if adventure!=null:adventure.draw(self)
	if hero_combat!=null:hero_combat.draw(self)
	for h in hazards:
		for n in range(4):
			var x=h.position.x+n*11
			draw_colored_polygon(PackedVector2Array([Vector2(x,h.end.y),Vector2(x+5.5,h.position.y),Vector2(x+11,h.end.y)]),Color("#ceac94"))
		draw_rect(Rect2(h.position.x,h.end.y-2,h.size.x,4),Color("#62463c"))
	draw_rect(Rect2(spring_pos-Vector2(22,3),Vector2(44,13)),Color("#394b56"))
	draw_polyline(PackedVector2Array([spring_pos+Vector2(-17,7),spring_pos+Vector2(17,3),spring_pos+Vector2(-17,0)]),Color("#cbd6d4"),3)
	draw_rect(Rect2(spring_pos-Vector2(25,7),Vector2(50,5)),Color("#f0b45b"))
	# Cheap ambient effects, limited to the visible viewport.
	for i in range(14 if lite else 36):
		var px=fposmod(i*103.7+clock*(11+region%4*3),960)
		var py=fposmod(i*53.7+clock*(18 if region in [0,8] else -6),470)
		draw_circle(Vector2(scroll+px,py),1.4 if region in [0,8] else 1.0,Color(accent,.42))
	for i in range(coin_positions.size()):
		if picked.has(i):continue
		var p=coin_positions[i]+Vector2(0,sin(Time.get_ticks_msec()*0.004+i)*2)
		draw_circle(p+Vector2(0,1),8,Color("#79512b"))
		draw_circle(p,7,Color("#efb94f"))
		draw_circle(p-Vector2(1,1),4,Color("#fff0a0"))
	for i in range(cages.size()):
		var p=cages[i]
		var name=Cast.ALLIES[region][i].split(",")[0]
		draw_string(ThemeDB.fallback_font,p+Vector2(-25,-43),name,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fff0d4"))
		if rescued.has(i):
			draw_rect(Rect2(p-Vector2(13,2),Vector2(26,4)),accent)
		else:
			draw_rect(Rect2(p-Vector2(16,18),Vector2(32,36)),Color("#25323b"))
			# Each captive has a different costume, complexion and silhouette.
			var colors=[Color("#f4c18e"),Color("#91c9de"),Color("#add88e"),Color("#d5abd9"),Color("#e8ab78"),Color("#d7d7cd")]
			var clothing=colors[(region*3+i)%colors.size()]
			draw_circle(p+Vector2(0,-6),8,Color("#e9c39b") if i!=2 else Color("#d9b18e"))
			draw_rect(Rect2(p-Vector2(8,-2),Vector2(16,14)),clothing)
			draw_circle(p+Vector2(-3,-6),1.4,Color("#302d35"))
			draw_circle(p+Vector2(3,-6),1.4,Color("#302d35"))
			if i==0:draw_rect(Rect2(p-Vector2(11,15),Vector2(22,5)),Color("#344557"))
			elif i==1:draw_arc(p+Vector2(0,-11),8,PI,TAU,12,Color("#704939"),4)
			else:draw_circle(p+Vector2(5,-13),4,clothing)
			for j in range(4):draw_rect(Rect2(p.x-15+j*9,p.y-18,3,36),Color("#a2a9a6"))
			draw_rect(Rect2(p-Vector2(18,20),Vector2(36,4)),Color("#d0ad70"))
			draw_circle(p-Vector2(0,31),4,Color("#f6d984"))
	var open=boss_dead and miniboss_dead and rescued.size()==3
	var portal=Campaign.PORTAL
	var cp=Campaign.CHECKPOINT
	draw_rect(Rect2(cp.x-3,cp.y-56,6,94),soil.darkened(0.55))
	draw_colored_polygon(PackedVector2Array([cp+Vector2(3,-55),cp+Vector2(37,-42),cp+Vector2(3,-29)]),Color("#7cdaa1") if checkpoint else Color("#d7b36b"))
	var box=Campaign.CHEST
	draw_rect(Rect2(box-Vector2(19,13),Vector2(38,30)),Color("#523c34"))
	draw_rect(Rect2(box-Vector2(16,11),Vector2(32,10)),Color("#ad8653") if not chest_open else Color("#51473c"))
	draw_rect(Rect2(box-Vector2(4,4),Vector2(8,9)),Color("#e7c778"))
	for effect in effects:
		if effect.has("burst"):
			var k=1.0-effect.life/0.16
			for ray in 7:
				var d=Vector2.from_angle(ray*TAU/7+0.4)
				draw_line(effect.pos+d*(8+k*30),effect.pos+d*(28+k*20),Color(1,0.87,0.57,1-k),4)
			continue
		draw_string(ThemeDB.fallback_font,effect.pos-Vector2(10,22+(0.32-effect.life)*50),effect.text,HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("#ffedbd"))
	draw_rect(Rect2(portal-Vector2(31,57),Vector2(62,106)),soil.darkened(0.5))
	draw_rect(Rect2(portal-Vector2(23,48),Vector2(46,96)),Color("#70bbaa") if open else Color("#343341"))
	draw_arc(portal,19,0,TAU,30,accent if open else Color("#756b78"),3)
	for s in shots:
		var radius=float(s.get("radius",6))
		var color:Color=s.get("color",Color("#f5bd71"))
		draw_circle(s.pos,radius+3,Color(color,.3))
		draw_circle(s.pos,radius,color)
		draw_circle(s.pos,radius*.44,Color("#fff5d3"))

	for f in particles:
		draw_circle(f.p,2.5,Color(f.c,clampf(f.life*3,0,1)))
	for i in range(3):
		draw_arc(portal,23+i*5,clock*1.2+i,clock*1.2+i+2.1,16,Color(accent,.65 if open else .2),2)
