extends CharacterBody2D

signal defeated(enemy)
var target: CharacterBody2D
var alternate: CharacterBody2D
var boss = false
var kind = "walker"
var title = ""
var hp = 40
var max_hp = 40
var facing = -1
var cooldown = 1.0
var flash = 0.0
var frost=0.0
var windup = 0.0
var charge_time = 0.0
var enabled = true
var active = true
var attack_range = 46.0
var spawn_x = 0.0
var spawn_position=Vector2.ZERO
var attack_facing=-1
var phase = 0
signal shoot(origin: Vector2, direction: Vector2, damage: int)

func _ready():
	collision_layer = 4
	collision_mask = 1
	var collision = CollisionShape2D.new()
	var shape = RectangleShape2D.new()
	shape.size = Vector2(58,62) if boss else Vector2(32,32)
	collision.shape = shape
	add_child(collision)
	spawn_x = position.x
	spawn_position=position

func _physics_process(delta):
	if not enabled or not active or not is_instance_valid(target):
		return
	flash = maxf(0,flash-delta)
	cooldown -= delta
	velocity.y = minf(velocity.y+1100*delta,650)
	var victim=target
	if is_instance_valid(alternate) and alternate.hp>0 and (target.hp<=0 or alternate.position.distance_squared_to(position)<target.position.distance_squared_to(position)):
		victim=alternate
	var dist = victim.position-position
	if windup<=0 and charge_time<=0:facing = 1 if dist.x > 0 else -1
	phase = 1 if hp*2 < max_hp else 0
	if windup > 0:
		windup -= delta
		velocity.x = 0
		if windup <= 0:
			if kind in ["burst","dragon","shooter","storm"]:
				shoot.emit(position+Vector2(facing*20,-12),dist.normalized(),12 if boss else 8)
				if boss:
					shoot.emit(position+Vector2(facing*20,-12),Vector2(facing,-0.4).normalized(),10)
			if kind=="storm":
				shoot.emit(position+Vector2(0,-20),Vector2(-1,-0.15).normalized(),10)
				shoot.emit(position+Vector2(0,-20),Vector2(1,-0.15).normalized(),10)
			if kind=="hopper" and is_on_floor():
				velocity.y=-430
			if kind in ["charge","dragon"]:
				attack_facing=facing
				charge_time = 0.48 if phase else 0.38
			elif absf(dist.x)<attack_range+20 and absf(dist.y)<60:
				victim.hurt(15 if boss else 9,position.x)
	elif charge_time > 0:
		charge_time -= delta
		velocity.x = attack_facing*(390 if phase else 330)
		if absf(dist.x)<65 and absf(dist.y)<60:
			victim.hurt(19,position.x)
	else:
		var desired = 180.0 if kind in ["burst","shooter"] else attack_range-8
		velocity.x = facing*(80+phase*35 if boss else 62) if absf(dist.x)>desired and absf(dist.x)<390 else 0.0
		if absf(dist.x)<(340 if kind in ["burst","dragon","shooter","storm"] else 78) and absf(dist.y)<130 and cooldown<=0:
			windup = 0.42 if phase else 0.65
			cooldown = 1.5 if phase else 2.25
		if absf(position.x-spawn_x)> (360 if boss else 180):
			velocity.x = signf(spawn_x-position.x)*75
	if frost>0:
		frost=maxf(0,frost-delta);velocity.x*=.42
	move_and_slide()
	if position.y>650:
		position = spawn_position
		velocity = Vector2.ZERO
	queue_redraw()

func hurt(amount: int):
	if not active: return
	if kind=="shield" and windup<=0 and cooldown>0.8:
		amount = maxi(1,amount/2)
	hp = maxi(0,hp-amount)
	flash = 0.16
	if hp == 0:
		active = false
		defeated.emit(self)
		queue_free()

func _draw():
	if frost>0:draw_arc(Vector2.ZERO,35 if boss else 24,0,TAU,30,Color("#9edbff"),3)
	preload("res://scripts/art.gd").enemy(self,kind,facing,boss,flash,windup,absf(velocity.x)>10)
	var w=32 if boss else 19
	var y=-48 if boss else -28
	draw_rect(Rect2(-w,y,2*w,5),Color("#312b36"))
	draw_rect(Rect2(-w,y,2*w*float(hp)/max_hp,5),Color("#ebbd76"))
	if windup>0:
		draw_string(ThemeDB.fallback_font,Vector2(-4,y-6),"!",HORIZONTAL_ALIGNMENT_LEFT,-1,18,Color("#ffdd8a"))
