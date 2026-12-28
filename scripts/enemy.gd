extends CharacterBody2D

signal defeated(enemy)
var target: CharacterBody2D
var boss = false
var kind = "walker"
var title = ""
var hp = 40
var max_hp = 40
var facing = -1
var cooldown = 1.0
var flash = 0.0
var windup = 0.0
var charge_time = 0.0
var enabled = true
var active = true
var attack_range = 46.0
var spawn_x = 0.0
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

func _physics_process(delta):
	if not enabled or not active or not is_instance_valid(target):
		return
	flash = maxf(0,flash-delta)
	cooldown -= delta
	velocity.y = minf(velocity.y+1100*delta,650)
	var dist = target.position-position
	facing = 1 if dist.x > 0 else -1
	phase = 1 if hp*2 < max_hp else 0
	if windup > 0:
		windup -= delta
		velocity.x = 0
		if windup <= 0:
			if kind in ["burst","dragon","shooter"]:
				shoot.emit(position+Vector2(facing*20,-12),dist.normalized(),12 if boss else 8)
				if boss:
					shoot.emit(position+Vector2(facing*20,-12),Vector2(facing,-0.4).normalized(),10)
			if kind in ["charge","dragon"]:
				charge_time = 0.38
			elif absf(dist.x)<attack_range+20 and absf(dist.y)<60:
				target.hurt(15 if boss else 9,position.x)
	elif charge_time > 0:
		charge_time -= delta
		velocity.x = facing*330
		if absf(dist.x)<65 and absf(dist.y)<60:
			target.hurt(19,position.x)
	else:
		var desired = 180.0 if kind in ["burst","shooter"] else attack_range-8
		velocity.x = facing*(80+phase*35 if boss else 62) if absf(dist.x)>desired and absf(dist.x)<390 else 0.0
		if absf(dist.x)<(340 if kind in ["burst","dragon","shooter"] else 78) and absf(dist.y)<130 and cooldown<=0:
			windup = 0.55
			cooldown = 1.5 if phase else 2.25
		if absf(position.x-spawn_x)> (360 if boss else 180):
			velocity.x = signf(spawn_x-position.x)*75
	move_and_slide()
	if position.y>650:
		position = Vector2(spawn_x,390 if boss else 420)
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
	var w = 28 if boss else 16
	var h = 31 if boss else 16
	var body = Color("#a64e60") if boss else Color("#52616b")
	if kind=="dragon": body = Color("#7952a4")
	if flash>0: body = Color.WHITE
	if windup>0: body = Color("#eb9e54")
	draw_rect(Rect2(-w,-h,2*w,2*h),body)
	draw_rect(Rect2(-w+5,-h+5,2*w-10,7),Color("#232c36"))
	draw_rect(Rect2(facing*float(w-10)-3,-h+7,6,4),Color("#f9d681"))
	draw_rect(Rect2(-w,-h-5,8,8),body)
	draw_rect(Rect2(w-8,-h-5,8,8),body)
	if kind=="dragon":
		draw_colored_polygon(PackedVector2Array([Vector2(-25,5),Vector2(-53,-35),Vector2(-58,12)]),body.darkened(0.2))
		draw_colored_polygon(PackedVector2Array([Vector2(25,5),Vector2(53,-35),Vector2(58,12)]),body.darkened(0.2))
	if kind=="shield": draw_rect(Rect2(facing*24-5,-25,10,45),Color("#9ba8ba"))
	draw_rect(Rect2(-w,-h-14,2*w,4),Color("#312b36"))
	draw_rect(Rect2(-w,-h-14,2*w*float(hp)/max_hp,4),Color("#ebbd76"))
