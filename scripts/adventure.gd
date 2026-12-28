extends RefCounted
const Campaign=preload("res://scripts/campaign.gd")
const TYPES=["barrel","rope","cart","chase","rope","water","barrel","cart","water","cart","rope","chase"]
const NAMES={"barrel":"Cañón de expedición","rope":"Cruce de cuerdas","cart":"Vagoneta de montaña","water":"Gruta sumergida","chase":"Escapa de la avalancha"}
var game:Node2D
var kind=""
var start=Vector2.ZERO
var end_x=0.0
var anchor=Vector2.ZERO
var water=Rect2()
var actor:CharacterBody2D
var state=""
var timer=0.0
var angle=0.0
var obstacle_hits:Array[int]=[]
var cart_air=0.0
var cart_v=0.0
var chase_x=0.0
var finished=false
var secret_points:Array[Vector2]=[]
var found:Array[int]=[]
var bonus_id=-1
var bonus_time=0.0
var bonus_tokens:Array[Vector2]=[]
var bonus_picked:Array[int]=[]
var arena=-1
var arena_bounds=Vector2.ZERO

func setup(owner:Node2D,index:int):
	game=owner
	kind=TYPES[index]
	start=Campaign.stand(index,740 if kind!="rope" else 1080,22)
	end_x=start.x+650 if kind!="rope" else start.x+210
	anchor=start+Vector2(50,-170)
	water=Rect2(start.x-100,215,650,235)
	var ledges=Campaign.ledges(index)
	for j in [1,5]:secret_points.append(Vector2(ledges[j].get_center().x,ledges[j].position.y-48))

func track_height(x:float)->float:
	return 350.0+sin((x-start.x)*.012)*46+sin((x-start.x)*.023)*15

func music()->String:
	if bonus_id>=0:return "bonus"
	if state in ["cart","chase"]:return state
	if is_instance_valid(game.player) and game.player.swimming:return "water"
	return ""

func activate(who:CharacterBody2D,force:bool=false)->bool:
	if finished or state!="" or (not force and who.position.distance_to(start)>90):return false
	if kind=="water":return false
	actor=who;state=kind;timer=0;angle=0;cart_air=0;cart_v=0;obstacle_hits.clear()
	chase_x=actor.position.x-270
	if state in ["barrel","rope","cart"]:actor.external_motion=true
	if state=="cart":actor.position=Vector2(start.x,track_height(start.x)-25)
	game.toast(NAMES[kind]+(" · Espacio: saltar" if state=="cart" else (" · ¡Corre!" if state=="chase" else " · Espacio: soltar / disparar")))
	return true

func release(velocity:Vector2):
	if is_instance_valid(actor):
		actor.external_motion=false
		actor.velocity=velocity
		actor.invulnerable=maxf(actor.invulnerable,.35)
	state="";finished=true
	game.play_sfx("launch")

func secret_interact(who:CharacterBody2D)->bool:
	if bonus_id>=0:return false
	for i in range(secret_points.size()):
		if not found.has(i) and who.position.distance_to(secret_points[i])<48:
			bonus_id=i;bonus_time=18;bonus_picked.clear();bonus_tokens.clear()
			var origin=secret_points[i]
			for j in range(7):bonus_tokens.append(origin+Vector2((j-3)*20,-sin(j*PI/6)*65))
			game.toast("¡Ruta secreta! Recoge las 7 fichas antes de 18 s")
			game.play_sfx("secret")
			return true
	return false

func step(delta:float):
	# Fast set pieces can trigger naturally as the player runs into the marked station.
	if state=="" and not finished and kind in ["cart","chase"] and game.player.velocity.x>90 and absf(game.player.position.x-start.x)<34 and absf(game.player.position.y-start.y)<75:
		activate(game.player,true)
	for p in [game.player,game.partner]:
		if is_instance_valid(p):p.swimming=kind=="water" and water.has_point(p.position)
	if bonus_id>=0:
		bonus_time-=delta
		for i in range(bonus_tokens.size()):
			if bonus_picked.has(i):continue
			for p in [game.player,game.partner]:
				if is_instance_valid(p) and p.position.distance_to(bonus_tokens[i])<30:
					bonus_picked.append(i);game.play_sfx("coin");break
		if bonus_picked.size()==bonus_tokens.size():
			found.append(bonus_id);game.coins+=25;game.potions+=1
			game.toast("¡Secreto completado! +25 monedas y una poción")
			game.play_sfx("secret");bonus_id=-1;game.save_game()
		elif bonus_time<=0:
			bonus_id=-1;game.toast("Tiempo agotado. Puedes volver a intentarlo.")
	if state!="" and (not is_instance_valid(actor) or actor.downed):
		if is_instance_valid(actor):actor.external_motion=false
		state=""
	if state!="":
		timer+=delta
		var jump=Input.is_action_just_pressed(actor.prefix+"jump")
		match state:
			"barrel":
				angle=-.72+sin(timer*2.7)*.55
				actor.position=start+Vector2(0,-8)
				if jump or timer>3:release(Vector2.from_angle(angle)*910)
			"rope":
				var next=sin(timer*2.2)*1.05
				angle=next
				actor.position=anchor+Vector2(sin(angle),cos(angle))*170
				if (jump and timer>.15) or timer>3.7:release(Vector2(340*cos(timer*2.2),-540))
			"cart":
				if jump and cart_air<=.01:cart_v=510;game.play_sfx("jump")
				cart_air=maxf(0,cart_air+cart_v*delta);cart_v-=1100*delta
				var x=actor.position.x+285*delta
				actor.position=Vector2(x,track_height(x)-25-cart_air)
				for i in range(3):
					if not obstacle_hits.has(i) and absf(x-(start.x+160+i*155))<22 and cart_air<45:
						obstacle_hits.append(i);actor.hurt(12,x-1);game.play_sfx("hurt")
				if x>=end_x:
					var exit=Campaign.stand(game.region,end_x,30)
					actor.position=exit;release(Vector2(180,-140))
					if is_instance_valid(game.partner):game.partner.position=exit+Vector2(-45,0)
					game.coins+=12;game.toast("¡Recorrido de vagoneta completado!");game.save_game()
			"chase":
				chase_x+=delta*210
				if actor.position.x<chase_x+25:
					actor.hurt(20,chase_x);chase_x=actor.position.x-180;game.play_sfx("hurt")
				if actor.position.x>=end_x:finished=true;state="";game.coins+=10;game.toast("¡Escapaste!");game.save_game()
	# Arena begins close to a live boss. Gates disappear on defeat.
	if arena>=0:
		var foe=game.miniboss if arena==0 else game.boss
		if not is_instance_valid(foe) or not foe.active:arena=-1
		else:
			for p in [game.player,game.partner]:
				if is_instance_valid(p):p.position.x=clampf(p.position.x,arena_bounds.x+26,arena_bounds.y-26)
	elif state=="":
		for i in range(2):
			var foe=game.miniboss if i==0 else game.boss
			if is_instance_valid(foe) and foe.active and absf(game.player.position.x-foe.spawn_position.x)<210:
				arena=i
				arena_bounds=Vector2(maxf(0,foe.spawn_position.x-335),minf(Campaign.WIDTH,foe.spawn_position.x+335))
				if is_instance_valid(game.partner):game.partner.position.x=clampf(game.partner.position.x,arena_bounds.x+36,arena_bounds.y-36)
				game.toast("¡Arena! "+foe.project)
				break

func draw(n:Node2D):
	var gold=Color("#eab369")
	var dark=Color("#413024")
	if kind=="barrel":
		n.draw_set_transform(start,angle if state=="barrel" else -.65)
		n.draw_rect(Rect2(-29,-25,58,50),dark);n.draw_rect(Rect2(-25,-22,45,44),Color("#ae7041"))
		for x in [-19,13]:n.draw_rect(Rect2(x,-25,8,50),gold)
		n.draw_circle(Vector2(25,0),20,Color("#232128"));n.draw_arc(Vector2(25,0),21,0,TAU,30,gold,4)
		n.draw_set_transform(Vector2.ZERO)
	elif kind=="rope":
		var end=anchor+Vector2(sin(angle),cos(angle))*170
		n.draw_line(anchor,end,dark,7);n.draw_line(anchor+Vector2(-1,0),end,gold,3)
		n.draw_circle(end,7,gold);n.draw_circle(anchor,10,dark)
	elif kind=="cart":
		var track=PackedVector2Array()
		for x in range(int(start.x)-20,int(end_x)+21,12):track.append(Vector2(x,track_height(x)+16))
		n.draw_polyline(track,dark,15);n.draw_polyline(track,Color("#aaa899"),5)
		for x in range(int(start.x),int(end_x),35):
			var y=track_height(x)+20;n.draw_line(Vector2(x,y),Vector2(x,y+34),dark,7)
		for i in range(3):
			var x=start.x+160+i*155
			n.draw_rect(Rect2(x-13,track_height(x)-11,26,27),Color("#bd7350"))
		var pos=actor.position+Vector2(0,17) if state=="cart" and is_instance_valid(actor) else Vector2(start.x,track_height(start.x)-8)
		n.draw_rect(Rect2(pos-Vector2(26,12),Vector2(52,23)),dark)
		n.draw_rect(Rect2(pos-Vector2(24,9),Vector2(48,10)),Color("#9c9e9b"))
		for dx in [-18,18]:n.draw_circle(pos+Vector2(dx,13),8,Color("#29282b"));n.draw_circle(pos+Vector2(dx,13),3,gold)
	elif kind=="water":
		n.draw_rect(water,Color(.08,.38,.51,.44))
		var line=PackedVector2Array()
		for x in range(int(water.position.x),int(water.end.x)+1,12):line.append(Vector2(x,water.position.y+sin(x*.06+game.clock*3)*4))
		n.draw_polyline(line,Color("#9ddad8"),3)
		for i in range(15):
			var x=water.position.x+fposmod(i*47.0,water.size.x)
			var y=water.end.y-fposmod(game.clock*36+i*31,water.size.y)
			n.draw_arc(Vector2(x,y),3+i%3,0,TAU,9,Color(.8,.96,1,.5),1)
	elif kind=="chase" and state=="chase":
		n.draw_rect(Rect2(chase_x-100,0,100,540),Color(.7,.15,.1,.44))
		for i in range(9):n.draw_circle(Vector2(chase_x-18,40+i*57),35,Color("#a95642"))
	if not finished and kind!="water":
		n.draw_string(ThemeDB.fallback_font,start+Vector2(-45,-45),"E / RB",HORIZONTAL_ALIGNMENT_LEFT,-1,18,gold)
	for i in range(secret_points.size()):
		if found.has(i):continue
		var p=secret_points[i]
		n.draw_arc(p,10,game.clock,game.clock+3.6,20,Color(gold,.6),3)
		n.draw_circle(p,3,gold)
	if bonus_id>=0:
		for i in range(bonus_tokens.size()):
			if not bonus_picked.has(i):n.draw_circle(bonus_tokens[i],8,Color("#fff1a1"))
	if arena>=0:
		var foe=game.miniboss if arena==0 else game.boss
		var hue=foe.tint if is_instance_valid(foe) else gold
		var mid=(arena_bounds.x+arena_bounds.y)/2
		n.draw_arc(Vector2(mid,390),minf(220,(arena_bounds.y-arena_bounds.x)/2-20),PI,TAU,48,Color(hue,.45),15)
		n.draw_arc(Vector2(mid,390),minf(239,(arena_bounds.y-arena_bounds.x)/2-8),PI,TAU,48,Color(hue,.26),5)
		for x in [arena_bounds.x,arena_bounds.y]:
			n.draw_rect(Rect2(x-7,115,14,340),Color(.92,.54,.25,.8))
			for y in range(130,450,25):n.draw_circle(Vector2(x,y),6,Color("#ffdf92"))
