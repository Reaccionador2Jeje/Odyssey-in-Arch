extends Control

const OPENINGS = [
	"Apenas amanece. Tres pares de huellas terminan en mitad de la nieve.",
	"Una luz recorre la montaña. El último puente queda al otro lado de la grieta.",
	"Los libros siguen abiertos. De los lectores solo quedan sus sombras.",
	"El mercado enmudece cuando las puertas del sol se cierran de golpe.",
	"Entre las hojas, tres destellos piden auxilio.",
	"Una alarma rompe el silencio. Las máquinas han sellado el laboratorio.",
	"Algo se mueve entre los setos. El jardín entero cambia de color.",
	"En la fundición, el metal al rojo vivo empieza a flotar.",
	"Una ráfaga borra el sendero de la cumbre.",
	"La estación pierde energía. Solo el portal sigue encendido.",
	"Cada archivo muestra una versión distinta del mismo pueblo.",
	"En lo alto de la fortaleza, Basalto intenta cerrar la grieta desde dentro.",
	"Al otro lado de la montaña, las torres vuelven a encenderse una a una.",
	"El telescopio apunta al suelo. Una segunda constelación late bajo la ciudad.",
	"En los cristales se refleja una calle donde aún camina la gente.",
	"Una nave sin tripulación abandona el astillero.",
	"En el último espejo, tres personas golpean el cristal.",
	"El faro emite tres pulsos. Ningún barco responde.",
	"Todos los relojes se detienen al mismo tiempo.",
	"Tres golpes resuenan bajo la piedra. Luego, otros tres.",
	"La marea retrocede y deja al descubierto la entrada al santuario.",
	"Una corriente arrastra las islas hacia el mismo punto.",
	"Una veta de luz atraviesa la obsidiana y se abre en dos.",
	"Los caminos de los veinticuatro pueblos convergen en una sola grieta."
]

signal next
signal skip
const Heroes = preload("res://scripts/heroes.gd")
const Regions = preload("res://scripts/regions.gd")
const Art = preload("res://scripts/art.gd")

class Actor extends Node2D:
	var hero := 0
	var direction := 1
	var walking := false
	func _draw():
		Art.hero(self,hero,direction,walking,false,false,1.0)

var world: Texture2D
var depth: Texture2D
var index := 0
var outro := false
var accent: Color
var time := 0.0
var shot := 0.0
var duration := 0.0
var beat := -1
var left := Actor.new()
var right := Actor.new()
var subtitle := Label.new()
var heading := Label.new()
var guide := Label.new()
var paused := false
var seed_angle := 0.0

func setup(area:int, distant:Texture2D, near_layer:Texture2D, lead:int, partner:int, closing:bool):
	index = area
	world = distant
	depth = near_layer
	outro = closing
	size = Vector2(960,540)
	clip_contents = true
	var data = Regions.REGIONS[index]
	accent = Color(data.accent)
	seed_angle = index * 1.71
	left.hero = lead
	right.hero = partner
	right.direction = -1
	add_child(left)
	add_child(right)
	style(heading,Vector2(38,34),Vector2(880,92),32)
	heading.text = data.name + "\n" + data.subtitle
	style(subtitle,Vector2(55,385),Vector2(850,116),26)
	subtitle.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	subtitle.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	subtitle.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	style(guide,Vector2(30,505),Vector2(900,30),18)
	guide.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	update_guide()

func style(label:Label, pos:Vector2, bounds:Vector2, font_size:int):
	label.position = pos
	label.size = bounds
	label.add_theme_font_size_override("font_size",font_size)
	label.add_theme_color_override("font_outline_color",Color("10101d"))
	label.add_theme_constant_override("outline_size",5)
	label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(label)

func update_guide():
	guide.text = "Enter / A   Avanzar      P   %s      Esc / B   Saltar" % ("Reanudar" if paused else "Pausa")

func show_line(line:String, first:bool):
	shot = 0
	beat += 1
	if beat >= 3:
		for i in Heroes.DATA.size():
			if line.begins_with(Heroes.title(i)+" se une"):
				right.hero = i
	subtitle.text = line
	subtitle.add_theme_font_size_override("font_size",23 if line.length()>115 else 26)
	subtitle.modulate.a = 0
	duration = maxf(3.3,line.length()/15.0+1.1) + (1.1 if first else 0.0)
	pose()

func _input(event):
	if not is_visible_in_tree() or not event.is_pressed() or event.is_echo():return
	var click:bool = event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT
	if event.is_action_pressed("ui_cancel"):
		get_viewport().set_input_as_handled()
		skip.emit()
	elif event.is_action_pressed("ui_accept") or click:
		get_viewport().set_input_as_handled()
		next.emit()
	elif event is InputEventKey and event.keycode == KEY_P:
		get_viewport().set_input_as_handled()
		paused = not paused
		update_guide()

func _process(delta):
	if paused or not is_visible_in_tree():return
	time += delta
	shot += delta
	if shot >= duration:
		next.emit()
		return
	pose()

func pose():
	var walk := smoothstep(0.0,1.5,time)
	heading.modulate.a = 1.0-smoothstep(2.1,3.1,time)
	subtitle.modulate.a = smoothstep(0.0,0.24,shot)*smoothstep(0.4,1.1,time)*(1-smoothstep(duration-0.28,duration,shot))
	for actor in [left,right]:
		var side:int = -actor.direction
		actor.walking = time < 1.45
		var emphasis := smoothstep(0.0,0.45,shot)*(1-smoothstep(duration-0.45,duration,shot)) if beat >= 3 and side == 1 else 0.0
		var zoom := 2.35+0.54*walk+0.35*emphasis
		actor.scale = Vector2.ONE*zoom
		actor.position = Vector2(480+side*lerpf(520,214,walk),351-21*zoom+sin(time*3+side)*2)
		actor.queue_redraw()
	queue_redraw()

func _draw():
	var data = Regions.REGIONS[index]
	var cell := Vector2(index%4,floori((index%12)/4.0))
	var pan := sin(time*0.19+seed_angle)*40.0
	var zoom := smoothstep(0,6,time)*58
	draw_rect(Rect2(Vector2.ZERO,size),Color(data.sky))
	if world:
		draw_texture_rect_region(world,Rect2(-85+pan-zoom,-zoom,1130+2*zoom,565+zoom),Rect2(cell*Vector2(512,256),Vector2(512,256)))
	if depth:
		draw_texture_rect_region(depth,Rect2(-130+pan*2,93-zoom*0.4,1220,520),Rect2(cell*Vector2(384,192),Vector2(384,192)),Color(0.72,0.8,0.91,0.87))
	var center := Vector2(480,218)
	var strength := smoothstep(0.1,2.0,time)
	if outro:strength = 1.0-strength
	var radius := (94+sin(time*3)*4)*strength
	if radius > 1:
		for ring in 6:
			draw_circle(center,radius*(1.0+ring*0.12),Color(accent,0.065))
		draw_circle(center,radius,Color("15122de0"))
		for ring in 4:
			var a := time*(1+ring*0.32)+ring*1.67
			draw_arc(center,radius*(1-ring*0.08),a,a+4.1,40,Color(accent,1-ring*0.19),4)
	if beat <= 1 or outro:
		for i in 3:
			var progress := smoothstep(0.18+i*0.24,1.64+i*0.24,time)
			if outro:progress = 1-progress
			var home := Vector2(480+(i-1)*88,320)
			var captive := center+Vector2((i-1)*42,8+sin(time*3+i)*5)
			var pos := home.lerp(captive,progress)
			pos.y -= sin(progress*PI)*55
			draw_set_transform(pos,0,Vector2.ONE*(1.5-progress*0.5))
			draw_rect(Rect2(-12,0,24,17),[accent,Color("ec9558"),Color("8acc9f")][i])
			draw_circle(Vector2(0,-9),12,Color("f2c397"))
			draw_arc(Vector2(0,-11),10,PI,TAU,12,Color("49334a"),6)
			for x in [-4,4]:draw_circle(Vector2(x,-8),2,Color("151322"))
			if progress>0.85:
				for x in [-17,0,17]:draw_line(Vector2(x,-26),Vector2(x,20),Color("bbc4dc"),3)
				for y in [-26,20]:draw_line(Vector2(-18,y),Vector2(18,y),accent,4)
			draw_set_transform(Vector2.ZERO)
	elif beat == 2:
		for side in [-1,1]:
			var pos := center + Vector2(side*lerpf(118,38,smoothstep(0,0.8,shot)),0)
			draw_arc(pos,31,0,TAU,6,accent,5)
			draw_arc(pos,14,PI,TAU,16,Color.WHITE,4)
			draw_rect(Rect2(pos-Vector2(16,0),Vector2(32,17)),accent)
	for i in 42:
		var f := fposmod(time*0.25+i*0.618,1)
		var a := i*2.4+time*0.35
		var p := center+Vector2.from_angle(a)*(radius+210*(f if outro else 1-f))
		draw_circle(p,1+i%3,Color(accent,sin(f*PI)*0.85))
	draw_rect(Rect2(0,349,960,191),Color(data.ground).darkened(0.63))
	draw_rect(Rect2(0,349,960,4),accent)
	for i in 16:
		draw_rect(Rect2(0,353+i*8,960,8),Color(0.025,0.035,0.07,0.15+i*0.052))
	draw_rect(Rect2(0,481,960,59),Color("070911"))
