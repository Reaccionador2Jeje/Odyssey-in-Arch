extends RefCounted
# Original Blender sprites rendered offline. The game uses only textured quads.
const Assets=preload("res://scripts/assets.gd")
static var STRIDE:Texture2D
static var HEROES:Texture2D
static var ENEMIES:Texture2D
static var MOTION:Texture2D
static var ALLIES:Texture2D
static var SECRETS:Texture2D
static var LOCALS:Texture2D
static func prepare():
	if STRIDE==null:STRIDE=Assets.texture("res://assets/sprites/stride.webp")
	if HEROES==null:HEROES=Assets.texture("res://assets/sprites/heroes.png")
	if ENEMIES==null:ENEMIES=Assets.texture("res://assets/sprites/enemies.png")
	if MOTION==null:MOTION=Assets.texture("res://assets/sprites/motion_v5.webp")
	if ALLIES==null:ALLIES=Assets.texture("res://assets/sprites/allies_v6.webp")
	if SECRETS==null:SECRETS=Assets.texture("res://assets/sprites/secrets_v7.webp")
	if LOCALS==null:LOCALS=Assets.texture("res://assets/sprites/locals.webp")

const CELL=112
const TYPES=["walker","shooter","shield","hopper","charge","storm","dragon"]
static func hero(n:Node2D,id:int,facing:int,moving:bool,air:bool,attacking:bool,scale:float=1.0,rolling:bool=false,shape:Vector2=Vector2.ONE,swimming:bool=false,riding:bool=false,falling:bool=false,injured:bool=false):
	var t=Time.get_ticks_msec()
	var frame=5 if attacking else (4 if air or swimming or riding else (int(t/105)%4 if moving else 0))
	# Soft contact shadow remains cheap on an OpenGL compatibility renderer.
	if not air:n.draw_set_transform(Vector2(0,21*scale),0,Vector2(1,0.28));n.draw_circle(Vector2.ZERO,19*scale,Color(0.025,0.03,0.04,0.32))
	var angle=0.0
	if rolling:angle=fmod(t*0.027,TAU)*facing
	elif swimming:angle=facing*.35
	elif riding:angle=sin(t*.008)*.065
	n.draw_set_transform(Vector2.ZERO,angle,Vector2(facing*scale*shape.x,scale*shape.y))
	if moving and not (air or attacking or swimming or riding or injured or rolling) and STRIDE!=null and id>=0 and id<16:
		n.draw_texture_rect_region(STRIDE,Rect2(-42,-49,84,84),Rect2((int(t/48)%12)*80,id*80,80,80))
	elif id>=14 and LOCALS!=null:
		var pose=7 if injured else (5 if attacking else (6 if air or swimming or riding else (1+int(t/95)%4 if moving else 0)))
		n.draw_texture_rect_region(LOCALS,Rect2(-42,-49,84,84),Rect2(pose*CELL,(id-14)*CELL,CELL,CELL))
	elif id>=8 and id<14 and SECRETS!=null:
		var pose=7 if injured else (5 if attacking else (6 if air or swimming or riding else (1+int(t/95)%4 if moving else 0)))
		n.draw_texture_rect_region(SECRETS,Rect2(-42,-49,84,84),Rect2(pose*CELL,(id-8)*CELL,CELL,CELL))
	elif id>=2 and id<8 and ALLIES!=null:
		var pose=7 if injured else (5 if attacking else (6 if air or swimming or riding else (1+int(t/95)%4 if moving else 0)))
		n.draw_texture_rect_region(ALLIES,Rect2(-42,-49,84,84),Rect2(pose*CELL,(id-2)*CELL,CELL,CELL))
	elif id>=2:
		n.draw_circle(Vector2(0,-7),19,preload("res://scripts/heroes.gd").color(id))
	elif MOTION!=null and (moving or air or attacking or swimming or riding or injured):
		var pose=14 if injured else (15 if attacking else (10+int(t/140)%2 if swimming else (13 if riding else ((9 if falling else 8) if air else int(t/70)%8))))
		n.draw_texture_rect_region(MOTION,Rect2(-42,-49,84,84),Rect2(pose*CELL,id*CELL,CELL,CELL))
	elif HEROES!=null:
		n.draw_texture_rect_region(HEROES,Rect2(-42,-49,84,84),Rect2(frame*CELL,id*CELL,CELL,CELL))
	else:
		n.draw_circle(Vector2(0,-4),19*scale,Color("#34445f") if id==0 else Color("#916d52"))
		n.draw_circle(Vector2(5,0),9*scale,Color("#eee3c8"))
	if attacking:
		n.draw_arc(Vector2(8,0),45 if id==0 else 57,-0.95,0.95,16,Color("#f1be72"),4)
		n.draw_arc(Vector2(8,0),48 if id==0 else 60,-0.75,0.75,16,Color("#fff6ca"),2)
	n.draw_set_transform(Vector2.ZERO)

static func enemy(n:Node2D,kind:String,facing:int,boss:bool,flash:float,windup:float,moving:bool):
	var name="shooter" if kind=="burst" else kind
	var index=maxi(0,TYPES.find(name))
	var size=128.0 if boss else 70.0
	if kind=="dragon":size=149.0
	var bob=2.0*sin(Time.get_ticks_msec()*0.016) if moving else 0.0
	n.draw_set_transform(Vector2(0,(31 if boss else 16)),0,Vector2(1,0.23))
	n.draw_circle(Vector2.ZERO,28 if boss else 17,Color(0.02,0.03,0.04,0.3))
	n.draw_set_transform(Vector2(0,bob),0,Vector2(facing,1))
	var tint=Color("#ffd29f") if windup>0 else (Color("#ffb0a0") if flash>0 else Color.WHITE)
	var bottom=31.0 if boss else 16.0
	if ENEMIES!=null:
		n.draw_texture_rect_region(ENEMIES,Rect2(-size/2,bottom-size*0.86,size,size),Rect2(index*CELL,0,CELL,CELL),tint)
	else:n.draw_rect(Rect2(-size/4,-size/4,size/2,size/2),Color("#986353"))
	n.draw_set_transform(Vector2.ZERO)
