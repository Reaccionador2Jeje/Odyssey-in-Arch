extends CharacterBody2D
const Cast=preload("res://scripts/cast.gd")
const Assets=preload("res://scripts/assets.gd")
const Art=preload("res://scripts/art.gd")
static var ATLAS:Texture2D
static var EXPANSION:Texture2D
signal defeated(enemy)
signal shoot(origin:Vector2,direction:Vector2,damage:int)
var target:CharacterBody2D
var alternate:CharacterBody2D
var boss=true
var minor=false
var kind=""
var title=""
var project=""
var pattern=""
var tint=Color.WHITE
var atlas_index=0
var hp=300
var max_hp=300
var facing=-1
var enabled=true
var active=true
var phase=0
var windup=0.0
var flash=0.0
var frost=0.0
var cooldown=0.8
var attack_count=0
var recovery=0.0
var charge_time=0.0
var jumping=false
var spawn_position=Vector2.ZERO
var locked_target=Vector2.ZERO
var radius=54.0
var height=130.0
var render_size=200.0
var age=0.0
var current_move=""

func configure(data:Array,id:int,is_minor:bool):
	project=data[0];title=data[0]+" — "+data[1];kind=data[2];tint=Color(data[3]);pattern=data[4]
	atlas_index=id;minor=is_minor
	render_size=188.0 if minor else (320.0 if kind=="dragon" else 246.0)
	height=102.0 if minor else (172.0 if kind=="dragon" else 140.0)
	radius=48.0 if minor else (82.0 if kind=="dragon" else 62.0)

func _ready():
	if ATLAS==null:ATLAS=Assets.texture("res://assets/sprites/bosses_v4.webp")
	if atlas_index>=24 and EXPANSION==null:EXPANSION=Assets.texture("res://assets/sprites/bosses_v7.webp")
	collision_layer=4;collision_mask=1
	var shape=RectangleShape2D.new();shape.size=Vector2(radius*2,height)
	var collision=CollisionShape2D.new();collision.shape=shape;add_child(collision)
	spawn_position=position

func move_name()->String:
	match current_move:
		"walls":return "Barrera en abanico"
		"tax":return "Lluvia de fichas"
		"sweep":return "Barrido láser"
		"storm":return "Tormenta de datos"
		"mirror":return "Proyección doble"
		"slam":return "Salto sísmico"
		"pulse":return "Pulso de choque"
		"dragon":return "Aliento del portal"
		"charge":return "Embestida"
		"orbit":return "Anillo de cometas"
		"cross":return "Fuego cruzado"
		"beam":return "Rayo de gravedad"
	return "Preparando ataque"

func choose_move()->String:
	if phase==2 and attack_count%3==2:return "charge"
	if phase>=1 and attack_count%3==1:return "slam" if pattern!="slam" else "storm"
	return pattern

func fire(angle:float,damage:int=12):
	shoot.emit(position+Vector2(facing*radius,-height*.15),Vector2.from_angle(angle),damage)

func volley():
	var direction=(locked_target-position).angle()
	match current_move:
		"walls":
			for step in range(-2-phase,3+phase):fire(direction+step*.20,13)
		"tax":
			for i in range(4+phase):
				shoot.emit(locked_target+Vector2((i-2)*48,-230),Vector2(.1*facing,1),12)
		"sweep":
			for i in range(5+phase*2):fire(PI+float(i)*TAU/(5+phase*2),13)
		"storm":
			for i in range(-2-phase,3+phase):fire(direction+i*.28,12)
		"mirror":
			for offset in [-90,90]:
				var origin=position+Vector2(offset,-74)
				shoot.emit(origin,(locked_target-origin).normalized(),14)
				if phase>0:shoot.emit(origin,(locked_target+Vector2(45*facing,0)-origin).normalized(),10)
		"slam":
			velocity.y=-510; jumping=true
		"pulse":
			for d in [-1,1]:
				for j in range(1+phase):shoot.emit(position+Vector2(d*radius,height/2-12-j*42),Vector2(d,0),15)
		"dragon":
			for i in range(-3-phase,4+phase):fire(direction+i*.16,15)
			charge_time=.50
		"charge":charge_time=.55
		"orbit":
			for i in range(8+phase*3):fire(float(i)*TAU/(8+phase*3)+age*.2,14)
		"cross":
			for i in range(3+phase):
				for side in [-1,1]:
					var source=locked_target+Vector2(side*(180+i*36),-180+i*25)
					shoot.emit(source,(locked_target-source).normalized(),13)
		"beam":
			for i in range(-3-phase,4+phase):fire(direction+i*.075,17)
			charge_time=.35
	recovery=.8 if phase<2 else .6

func _physics_process(delta):
	if not enabled or not active or not is_instance_valid(target):return
	age+=delta
	flash=maxf(0,flash-delta)
	var new_phase=0 if hp*3>max_hp*2 else (1 if hp*3>max_hp else 2)
	if new_phase!=phase:
		phase=new_phase;cooldown=.45;flash=.33
	var victim=target
	if is_instance_valid(alternate) and alternate.hp>0 and (target.hp<=0 or alternate.position.distance_squared_to(position)<target.position.distance_squared_to(position)):victim=alternate
	var dist=victim.position-position
	var active_range=absf(dist.x)<520
	velocity.y=minf(750,velocity.y+1100*delta)
	if charge_time>0:
		charge_time-=delta
		velocity.x=facing*(290+phase*60)
		if absf(dist.x)<radius+24 and absf(dist.y)<height/2+28:victim.hurt(22,position.x)
	elif windup>0:
		velocity.x=0;windup-=delta
		if windup<=0:volley()
	elif jumping:
		velocity.x=facing*80
		if is_on_floor() and velocity.y>=0:
			jumping=false
			for d in [-1,1]:shoot.emit(position+Vector2(d*radius,height/2-12),Vector2(d,0),20)
	elif recovery>0:
		recovery-=delta;velocity.x=0
	else:
		facing=1 if dist.x>0 else -1
		velocity.x=facing*(70+phase*22) if active_range and absf(dist.x)>radius+68 else 0
		if active_range:
			cooldown-=delta
			if cooldown<=0:
				current_move=choose_move();attack_count+=1;locked_target=victim.position
				windup=.90-phase*.17;cooldown=1.2-phase*.22
	if absf(position.x-spawn_position.x)>135:
		velocity.x=signf(spawn_position.x-position.x)*110
	if frost>0:
		frost=maxf(0,frost-delta);velocity.x*=.42
	move_and_slide()
	if position.y>650:position=spawn_position;velocity=Vector2.ZERO
	queue_redraw()

func hurt(amount:int):
	if not active:return
	if windup>0 and pattern=="walls" and amount<999:amount=maxi(1,amount/2)
	if recovery>0 and amount<999:amount=roundi(amount*1.25)
	hp=maxi(0,hp-amount);flash=.16
	if hp<=0:
		active=false;defeated.emit(self);queue_free()

func _draw():
	if frost>0:draw_arc(Vector2.ZERO,35 if boss else 24,0,TAU,30,Color("#9edbff"),3)
	draw_set_transform(Vector2(0,height/2),0,Vector2(1,.22))
	draw_circle(Vector2.ZERO,radius,Color(0.03,.04,.05,.48))
	draw_set_transform(Vector2.ZERO)
	var bob=sin(age*4)*2
	var col=Color("#ffd0a0") if windup>0 else (Color("#ffa9a0") if flash>0 else Color.WHITE)
	var atlas=EXPANSION if atlas_index>=24 else ATLAS
	if atlas!=null:
		var cell=192.0
		draw_set_transform(Vector2(0,bob),0,Vector2(facing,1))
		draw_texture_rect_region(atlas,Rect2(-render_size/2,height/2-render_size*.85,render_size,render_size),Rect2(atlas_index%6*cell,floori((atlas_index%24)/6.0)*cell,cell,cell),col)
		draw_set_transform(Vector2.ZERO)
	else:Art.enemy(self,"dragon" if kind=="dragon" else "shield",facing,true,flash,windup,false)
	if phase>0:
		draw_arc(Vector2.ZERO,radius+7+phase*3,age*2,age*2+2.4,24,Color(tint,.75),3)
	var y=-height/2-32
	draw_rect(Rect2(-radius,y,radius*2,7),Color("#25202c"))
	draw_rect(Rect2(-radius,y,radius*2*float(hp)/max_hp,7),tint)
	var label=project+"  ·  "+str(phase+1)+"/3"
	var font=ThemeDB.fallback_font
	var w=font.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,15).x
	draw_string(font,Vector2(-w/2,y-6),label,HORIZONTAL_ALIGNMENT_LEFT,-1,15,Color("#fff0d2"))
	if windup>0:
		draw_circle(Vector2(0,y-42),12,Color("#eab16b"))
		draw_string(font,Vector2(-4,y-36),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,20,Color("#27212b"))
		draw_line(Vector2.ZERO,(locked_target-position).limit_length(280),Color(tint,.55),2)
		var attack_label=Cast.SIGNATURES[atlas_index] if current_move==pattern else move_name()
		var width=font.get_string_size(attack_label,HORIZONTAL_ALIGNMENT_LEFT,-1,14).x
		draw_string(font,Vector2(-width/2,y-50),attack_label,HORIZONTAL_ALIGNMENT_LEFT,-1,14,Color("#fff0b2"))
	if recovery>0:draw_arc(Vector2.ZERO,radius+4,0,TAU,40,Color("#a9f1c5"),2)
