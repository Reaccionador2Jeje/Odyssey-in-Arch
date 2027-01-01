extends Node2D
## Displays the title vista, HUD portrait or a boss entrance, in virtual 960x540 units.
const Art = preload("res://scripts/art.gd")
const Cast = preload("res://scripts/cast.gd")
const Colossus = preload("res://scripts/colossus.gd")
signal finished
var kind := "title"
var world:Texture2D
var near_layer:Texture2D
var elapsed := 0.0
var actor_id := 0
var tint := Color.WHITE
var age := 0.0

class Walker extends Node2D:
	var hero := 0
	func _draw():
		preload("res://scripts/art.gd").hero(self,hero,1,true,false,false,1.85)

func _ready():
	if kind=="title":
		for id in 2:
			var actor=Walker.new()
			actor.hero=id
			add_child(actor)
	if kind=="portrait":
		set_process(false)

func _process(delta):
	if not is_visible_in_tree():return
	elapsed += delta
	if kind=="boss" and elapsed>=2.65:
		finished.emit()
		return
	if elapsed-age < 1.0/30:return
	age=elapsed
	if kind=="title":
		for actor in get_children():
			actor.position=Vector2(fposmod(age*65+370-actor.hero*122,1130)-90,405)
			actor.queue_redraw()
	queue_redraw()

func _input(event):
	if kind!="boss" or not is_visible_in_tree() or not event.is_pressed() or event.is_echo():return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("ui_accept") or (event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_LEFT):
		get_viewport().set_input_as_handled()
		finished.emit()

func _draw():
	if kind=="portrait":
		draw_circle(Vector2.ZERO,33,Color("caaa70"))
		draw_circle(Vector2.ZERO,30,Color("14222b"))
		Art.hero(self,actor_id,1,false,false,false,0.79)
		return
	if kind=="boss":
		entrance()
		return
	draw_rect(Rect2(0,0,960,540),Color("274868"))
	if world:
		for i in 2:
			draw_texture_rect_region(world,Rect2(i*1080-fposmod(age*7,1080),0,1080,540),Rect2(0,0,512,256))
	for i in 32:
		draw_circle(Vector2(fposmod(i*113-age*12,960),fposmod(i*47+age*18,440)),1+i%2,Color(1,1,1,0.53))
	if near_layer:
		for i in 3:
			draw_texture_rect_region(near_layer,Rect2(i*600-fposmod(age*22,600),145,600,300),Rect2(0,0,384,192))
	draw_rect(Rect2(0,442,960,98),Color("182e42"))
	for i in range(19):
		var x := i*60-fposmod(age*40,60)
		draw_circle(Vector2(x,464),33,Color("a1c3d7"))
		draw_circle(Vector2(x,455),26,Color("e3edf1"))
	draw_rect(Rect2(0,473,960,67),Color("112439"))

func entrance():
	var spec = Cast.BOSSES[actor_id]
	var p := smoothstep(0.0,0.54,age)
	var out := 1.0-smoothstep(2.28,2.65,age)
	modulate.a = out
	draw_rect(Rect2(0,0,960,540),Color("08101be8"))
	draw_rect(Rect2(0,74,960*p,4),tint)
	draw_rect(Rect2(960*(1-p),462,960*p,4),tint)
	var center := Vector2(200,267)
	for i in 5:
		var r := 100+20*i+sin(age*3+i)*6
		draw_arc(center,r,age+i,age+i+4.4,48,Color(tint,0.30-i*0.04),4)
	var atlas = Colossus.EXPANSION if actor_id>=24 else Colossus.ATLAS
	if atlas:
		var cell=Rect2(actor_id%6*192,floori((actor_id%24)/6.0)*192,192,192)
		var side := 356.0+age*12
		var travel := (1-p)*320
		var offset := Vector2(-travel,0)
		match actor_id%4:
			1:offset=Vector2(0,-travel)
			2:offset=Vector2(0,travel)
			3:side*=0.4+0.6*p
		draw_texture_rect_region(atlas,Rect2(center+offset-Vector2.ONE*side/2,Vector2.ONE*side),cell)
	var font=ThemeDB.fallback_font
	var x=406+(1-p)*500
	draw_string(font,Vector2(x,170),"GUARDIÁN" if actor_id%2 else "JEFE DE REGIÓN",0,-1,19,tint)
	var fs=40
	while fs>18 and font.get_string_size(spec[0],0,-1,fs).x>518:fs-=1
	draw_string(font,Vector2(x,235),spec[0],0,-1,fs,Color("fff2db"))
	draw_multiline_string(font,Vector2(x,277),spec[1],0,512,23,2,Color("e3dbd0"))
	draw_multiline_string(font,Vector2(x,374),Cast.SIGNATURES[actor_id],0,510,21,3,tint)
	draw_string(font,Vector2(760,511),"Enter / A   Saltar",0,-1,18,Color("e3dbd0"))

# Scroll factors are independent of the collision plane and the front silhouettes.
static func horizon(n:Node2D,scroll:float,t:float,accent:Color,idx:int):
	var x := scroll+fposmod(775-scroll*0.09+idx*119,1160)-90
	var sun := Vector2(x,80+idx%4*11)
	for i in 4:
		n.draw_circle(sun,35+i*15,Color(accent,0.08))
	n.draw_circle(sun,27,Color(accent.lightened(0.55),0.86))
	for i in 7:
		var pos:=Vector2(scroll+fposmod(193*i-scroll*0.21-t*5,1320)-135,70+(i*57+idx*31)%114)
		for j in 3:
			n.draw_line(pos+Vector2(16*j,-j*5),pos+Vector2(115-17*j,-j*5),Color(accent,0.13),4)

static func border(n:Node2D,r:Rect2,scroll:float,t:float,soil:Color,accent:Color,idx:int):
	var top := r.position.y
	var edge := soil.lerp(accent,0.62)
	n.draw_rect(Rect2(r.position+Vector2(0,5),Vector2(r.size.x,5)),Color(0,0,0,0.24))
	n.draw_line(r.position,Vector2(r.end.x,top),edge,4)
	for x in range(int(r.position.x)+7,int(r.end.x)-5,23):
		if x<scroll-20 or x>scroll+980:continue
		var h:=4+(x*13+idx)%11
		var base:=Vector2(x,top)
		if idx in [0,8,15,19,22]:
			n.draw_colored_polygon(PackedVector2Array([base,base+Vector2(h,0),base+Vector2(4,h+3)]),Color(accent,0.71))
		else:
			var wind:=sin(t*1.8+x)*2.3
			for j in [-1,0,1]:
				n.draw_line(base,base+Vector2(wind+j*5,-h+absf(j)*3),edge.lightened(0.08*j+0.1),2)
		if x%5==0:n.draw_circle(base+Vector2(5,5),3,soil.darkened(0.4))

static func lantern(n:Node2D,base:Vector2,t:float):
	var flame:=base-Vector2(0,58)
	var f:=sin(t*7+base.x)*2+cos(t*11)
	n.draw_line(base-Vector2(24,0),base+Vector2(14,0),Color(0,0,0,0.38),6)
	n.draw_line(base,flame,Color("422e29"),7)
	n.draw_line(base+Vector2(2,0),flame+Vector2(2,0),Color("a96e43"),2)
	for i in 5:
		n.draw_circle(flame,19+9*i+f,Color(1,0.64,0.21,0.065))
	n.draw_rect(Rect2(flame+Vector2(-8,3),Vector2(16,7)),Color("503c33"))
	n.draw_colored_polygon(PackedVector2Array([flame+Vector2(-7,3),flame+Vector2(f,-19+f),flame+Vector2(7,3)]),Color("ff973e"))
	n.draw_circle(flame,4,Color("fff1ad"))
