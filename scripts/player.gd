extends CharacterBody2D

signal attack_requested(origin: Vector2, direction: int, heavy: bool)
signal changed
signal cue(name:String)
signal special_requested(actor)
signal swap_requested
const Heroes=preload("res://scripts/heroes.gd")
var ally_hero=1
var special_cd=0.0
var shield_time=0.0
var flight_time=0.0
var speed_boost=0.0
var grapple_time=0.0
var grapple_target=Vector2.ZERO
var external_motion=false
var swimming=false
var squash=Vector2.ONE
var was_floor=false
const Art = preload("res://scripts/art.gd")
var prefix = ""
var can_swap = true
var downed = false
var armor = 0
var attack_chain = 0
var rolling_hits: Array[int] = []
var previous_position=Vector2.ZERO
var chain_timer = 0.0
var hero = 0
var hp = 100
var max_hp = 100
var facing = 1
var cooldown = 0.0
var invulnerable = 0.0
var jump_buffer = 0.0
var coyote = 0.0
var air_dash_used=false
var dash = 0.0
var dash_cooldown = 0.0
var enabled = true
var attack_flash = 0.0

func _ready():
	floor_snap_length=10
	collision_layer = 2
	collision_mask = 1
	var shape = CollisionShape2D.new()
	var rect = RectangleShape2D.new()
	rect.size = Vector2(30,44)
	shape.shape = rect
	add_child(shape)

func _physics_process(delta):
	if not enabled or downed:return
	if external_motion:
		queue_redraw();return
	previous_position=position
	special_cd=maxf(0,special_cd-delta)
	shield_time=maxf(0,shield_time-delta)
	flight_time=maxf(0,flight_time-delta)
	speed_boost=maxf(0,speed_boost-delta)
	grapple_time=maxf(0,grapple_time-delta)
	cooldown = maxf(0,cooldown-delta)
	invulnerable = maxf(0,invulnerable-delta)
	dash_cooldown = maxf(0,dash_cooldown-delta)
	attack_flash = maxf(0,attack_flash-delta)
	chain_timer=maxf(0,chain_timer-delta)
	if chain_timer==0: attack_chain=0
	if can_swap and Input.is_action_just_pressed(prefix+"swap"):
		swap_requested.emit()
	var direction = Input.get_axis(prefix+"left",prefix+"right")
	if Input.is_action_just_pressed(prefix+"special"):special_requested.emit(self)
	if grapple_time>0:
		var diff=grapple_target-position
		if diff.length()<24 or Input.is_action_just_pressed(prefix+"jump"):
			grapple_time=0;velocity.y=-230
		else:
			velocity=diff.normalized()*520
			move_and_slide();queue_redraw();return
	if swimming:
		if absf(direction)>.1:facing=1 if direction>0 else -1
		velocity.x=move_toward(velocity.x,direction*190,delta*650)
		var vertical=Input.get_action_strength(prefix+"dive")-Input.get_action_strength(prefix+"jump")
		velocity.y=move_toward(velocity.y,vertical*175+18,delta*500)
		if Input.is_action_just_pressed(prefix+"jump"):velocity.y=-240;cue.emit("jump")
		move_and_slide();queue_redraw();return
	if absf(direction) > 0.15:
		facing = 1 if direction > 0 else -1
	if is_on_floor():air_dash_used=false
	coyote = 0.13 if is_on_floor() else maxf(0,coyote-delta)
	jump_buffer = 0.13 if Input.is_action_just_pressed(prefix+"jump") else maxf(0,jump_buffer-delta)
	if jump_buffer > 0 and coyote > 0:
		velocity.y = -float(Heroes.DATA[hero][5])
		squash=Vector2(.87,1.16);cue.emit("jump")
		jump_buffer = 0
		coyote = 0
	if Input.is_action_just_released(prefix+"jump") and velocity.y < -400:
		velocity.y=-400
	velocity.y = minf(velocity.y+1100*delta,650)
	if flight_time>0:velocity.y=minf(velocity.y,-150 if Input.is_action_pressed(prefix+"jump") else 55.0)
	if Input.is_action_just_pressed(prefix+"dash") and dash_cooldown <= 0 and not air_dash_used:
		rolling_hits.clear()
		air_dash_used=not is_on_floor()
		velocity.y*=0.2
		dash = 0.24
		dash_cooldown = 0.8
		invulnerable = maxf(invulnerable,0.2)
	if dash > 0:
		dash -= delta
		velocity.x=facing*460
	else:
		var run=Input.is_action_pressed(prefix+"run")
		var speed=float(Heroes.DATA[hero][4])*(1.38 if run else 1.0)*(1.3 if speed_boost>0 else 1.0)
		var accel=(1550.0 if is_on_floor() else 1050.0) if absf(direction)>0.1 else 1050.0
		velocity.x = move_toward(velocity.x,direction*speed,accel*delta)
	if Input.is_action_just_pressed(prefix+"attack") and cooldown <= 0:
		cooldown = 0.19 if hero==5 else (0.55 if hero in [1,4] else 0.32)
		attack_flash = 0.19
		cue.emit("impact")
		attack_chain = attack_chain%3+1
		chain_timer = 1.0
		attack_requested.emit(position,facing,hero in [1,4])
	move_and_slide()
	if is_on_floor() and not was_floor and absf(previous_position.y-position.y)>2:squash=Vector2(1.2,.8)
	was_floor=is_on_floor()
	squash=squash.lerp(Vector2.ONE,minf(1,delta*9))
	queue_redraw()

func hurt(amount: int, source: float):
	if invulnerable > 0 or hp <= 0:
		return
	var reduced=maxi(1,amount-armor*2-(4 if hero==4 else 0))
	if shield_time>0:reduced=maxi(1,ceili(reduced*.25))
	hp = maxi(0,hp-reduced)
	cue.emit("hurt")
	squash=Vector2(1.18,.85)
	if hp==0: downed=true
	invulnerable = 0.85
	velocity.y = -180
	velocity.x = 230 if position.x > source else -230
	changed.emit()
	queue_redraw()

func _draw():
	if downed:
		draw_rect(Rect2(-20,13,40,9),Color("#5d4b51"))
		draw_string(ThemeDB.fallback_font,Vector2(-27,-8),"¡Ayuda!",HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#fff0c2"))
		return
	if invulnerable > 0 and int(invulnerable*15)%2 == 0: return
	if grapple_time>0:draw_line(Vector2.ZERO,grapple_target-position,Color("#ddd1f4"),3)
	if shield_time>0:draw_arc(Vector2.ZERO,34,0,TAU,32,Color("#f8d375"),4)
	if flight_time>0:draw_arc(Vector2(0,12),30,0,PI,20,Color("#a4f2ac"),3)
	Art.hero(self,hero,facing,absf(velocity.x)>15 and is_on_floor(),not is_on_floor(),attack_flash>0,1.0,dash>0,squash,swimming,external_motion,velocity.y>50,invulnerable>.60)
