extends CharacterBody2D

signal attack_requested(origin: Vector2, direction: int, heavy: bool)
signal changed
var hero = 0
var hp = 100
var max_hp = 100
var facing = 1
var cooldown = 0.0
var invulnerable = 0.0
var jump_buffer = 0.0
var coyote = 0.0
var dash = 0.0
var dash_cooldown = 0.0
var enabled = true
var attack_flash = 0.0

func _ready():
	collision_layer = 2
	collision_mask = 1
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(30,44)
	shape.shape = rect
	add_child(shape)

func _physics_process(delta):
	if not enabled:
		return
	cooldown = maxf(0,cooldown-delta)
	invulnerable = maxf(0,invulnerable-delta)
	dash_cooldown = maxf(0,dash_cooldown-delta)
	attack_flash = maxf(0,attack_flash-delta)
	if Input.is_action_just_pressed("swap"):
		hero = 1-hero
		changed.emit()
	var direction = Input.get_axis("left","right")
	if absf(direction) > 0.15:
		facing = 1 if direction > 0 else -1
	coyote = 0.1 if is_on_floor() else maxf(0,coyote-delta)
	jump_buffer = 0.13 if Input.is_action_just_pressed("jump") else maxf(0,jump_buffer-delta)
	if jump_buffer > 0 and coyote > 0:
		velocity.y = -620 if hero == 0 else -600
		jump_buffer = 0
		coyote = 0
	velocity.y = minf(velocity.y+1100*delta,650)
	if Input.is_action_just_pressed("dash") and dash_cooldown <= 0:
		dash = 0.16
		dash_cooldown = 0.8
		invulnerable = maxf(invulnerable,0.2)
	if dash > 0:
		dash -= delta
		velocity = Vector2(facing*515,0)
	else:
		velocity.x = move_toward(velocity.x,direction*(240 if hero == 0 else 190),1500*delta)
	if Input.is_action_just_pressed("attack") and cooldown <= 0:
		cooldown = 0.32 if hero == 0 else 0.55
		attack_flash = 0.19
		attack_requested.emit(position,facing,hero==1)
	move_and_slide()
	queue_redraw()

func hurt(amount: int, source: float):
	if invulnerable > 0 or hp <= 0:
		return
	hp = maxi(0,hp-amount)
	invulnerable = 0.85
	velocity.y = -180
	velocity.x = 230 if position.x > source else -230
	changed.emit()

func _draw():
	if invulnerable > 0 and int(invulnerable*15)%2 == 0:
		return
	draw_set_transform(Vector2.ZERO,0,Vector2(facing,1))
	var stride = 2.0*sin(Time.get_ticks_msec()*0.018) if absf(velocity.x)>15 and is_on_floor() else 0.0
	if hero == 0:
		draw_rect(Rect2(-13,-19,26,36),Color("#182431"))
		draw_rect(Rect2(-10,-25,20,18),Color("#182431"))
		draw_rect(Rect2(-9,-9,18,24),Color("#f4eee1"))
		draw_rect(Rect2(0,-20,9,9),Color.WHITE)
		draw_rect(Rect2(6,-18,3,5),Color("#17212a"))
		draw_rect(Rect2(8,-11,9,5),Color("#eba94c"))
		draw_rect(Rect2(-16,-5,6,16),Color("#293948"))
		draw_rect(Rect2(-13,15+stride,11,6),Color("#eba94c"))
		draw_rect(Rect2(3,15-stride,11,6),Color("#eba94c"))
		draw_rect(Rect2(-13,-3,25,4),Color("#b44c44"))
	else:
		draw_rect(Rect2(-15,-14,28,31),Color("#8d674d"))
		draw_rect(Rect2(-12,-23,24,19),Color("#ad8460"))
		draw_rect(Rect2(-17,-27,6,13),Color("#d3c2a5"))
		draw_rect(Rect2(10,-27,6,12),Color("#d3c2a5"))
		draw_rect(Rect2(4,-18,5,5),Color("#181c25"))
		draw_rect(Rect2(6,-10,11,9),Color("#4f4140"))
		draw_rect(Rect2(-12,15+stride,8,7),Color("#332d31"))
		draw_rect(Rect2(4,15-stride,8,7),Color("#332d31"))
		draw_rect(Rect2(-14,-2,26,5),Color("#578e73"))
	if attack_flash > 0:
		draw_arc(Vector2(12,0),47 if hero==0 else 60,-0.9,0.9,12,Color("#ffe3a2"),5)
