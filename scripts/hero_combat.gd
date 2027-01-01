extends RefCounted
const Heroes=preload("res://scripts/heroes.gd")
const Campaign=preload("res://scripts/campaign.gd")
var game:Node2D
var projectiles:Array=[]
var crates:Array=[]
var broken:Array[int]=[]
var assist_cd=0.0

func setup(owner:Node2D):
	game=owner
	var ledges=Campaign.ledges(game.region)
	for i in range(2):
		var ledge=ledges[[1,5][i]]
		var pos=Vector2(ledge.position.x+20,ledge.position.y-17)
		var n=StaticBody2D.new()
		n.position=pos
		var c=CollisionShape2D.new();var shape=RectangleShape2D.new()
		shape.size=Vector2(34,34);c.shape=shape;n.add_child(c)
		game.world.add_child(n);crates.append({"node":n,"pos":pos})

func restore(ids:Array):
	for v in ids:
		var i=int(v)
		if i>=0 and i<crates.size() and not broken.has(i):
			broken.append(i)
			crates[i].node.queue_free()

func break_near(origin:Vector2,range_x:float=95)->int:
	var count=0
	for i in range(crates.size()):
		if broken.has(i):continue
		var p:Vector2=crates[i].pos
		if absf(p.x-origin.x)<range_x and absf(p.y-origin.y)<80:
			broken.append(i);crates[i].node.queue_free();game.coins+=8;count+=1
			game.emit_fx(p,Color("#d7a16d"),12)
	if count>0:game.play_sfx("impact");game.toast("¡Obstáculo destruido! +%d monedas"%(count*8))
	return count

func fire(origin:Vector2,dir:Vector2,damage:int,hero:int,frost:float=0,life:float=1.1,speed:float=440):
	if projectiles.size()<48:
		projectiles.append({"pos":origin,"vel":dir.normalized()*speed,"damage":damage+game.power*3,"hero":hero,"frost":frost,"life":life})

func hit_area(actor:CharacterBody2D,radius:float,damage:int,hero:int,frost:float=0):
	for enemy in game.enemies:
		if not is_instance_valid(enemy) or not enemy.active:continue
		var extent=float(enemy.radius) if enemy.boss else 15.0
		if enemy.position.distance_to(actor.position)<radius+extent:
			enemy.hurt(damage+game.power*3)
			if frost>0:enemy.frost=maxf(enemy.frost,frost)
			game.emit_fx(enemy.position,Heroes.color(hero),10)

func use(actor:CharacterBody2D,id:int=-1,support:bool=false)->bool:
	if not is_instance_valid(actor) or actor.downed or actor.external_motion:return false
	if id<0:id=actor.hero
	if not Heroes.valid(id,game.hero_progress()):return false
	if support:
		if assist_cd>0:return false
		assist_cd=5.5
	elif actor.special_cd>0:return false
	else:actor.special_cd=float(Heroes.DATA[id][7])
	var d=Vector2(actor.facing,0)
	var origin=actor.position+d*26
	match id:
		0:
			fire(origin,d,24,id,2.0)
		1:
			if not support:
				actor.dash=.44;actor.dash_cooldown=.8;actor.rolling_hits.clear();actor.invulnerable=maxf(actor.invulnerable,.35)
			break_near(actor.position,135);hit_area(actor,95,35,id)
			fire(origin,d,24,id,0,.65,360)
		2:
			if not support:
				var distance=0.0
				for step in range(1,9):
					var movement=d*step*15
					if actor.test_move(actor.global_transform,movement):break
					distance=step*15.0
				actor.position+=d*distance
				actor.invulnerable=maxf(actor.invulnerable,.35)
				origin=actor.position+d*26
			fire(origin,d,34,id,0,.85,480)
		3:
			actor.shield_time=maxf(actor.shield_time,2.8)
			hit_area(actor,80,15,id)
		4:
			hit_area(actor,115,42,id)
			fire(origin,d,18,id,0,.28,350)
		5:
			for angle in [-.16,0,.16]:fire(origin,d.rotated(angle),11,id,0,.8,590)
			if not support:actor.speed_boost=1.4
		6:
			actor.flight_time=maxf(actor.flight_time,1.35 if support else 1.9)
			actor.velocity.y=-430
			fire(origin,d,27,id,0,1.1,400)
		7:
			var anchor=find_anchor(actor)
			if anchor!=Vector2.ZERO and not support:
				actor.grapple_target=anchor;actor.grapple_time=.8
			else:fire(origin,d,24,id,0,.65,540)
		8:
			for angle in [-.24,0.0,.24]:fire(origin,d.rotated(angle),18,id,2.4,.9,470)
			if not support:actor.velocity.y=-420
		9:
			if not support:actor.speed_boost=2.0;actor.velocity.y=-360
			for angle in [-.4,-.2,0.0,.2,.4]:fire(origin,d.rotated(angle),12,id,0,.75,600)
		10:
			actor.invulnerable=maxf(actor.invulnerable,2.0)
			hit_area(actor,130,30,id)
		11:
			actor.flight_time=maxf(actor.flight_time,1.8);actor.velocity.y=-420
			for angle in [-.36,-.18,0.0,.18,.36]:fire(origin,d.rotated(angle),22,id,0,1.25,490)
		12:
			hit_area(actor,175,36,id,3.0)
			fire(origin,-d,23,id,2.5);fire(origin,d,23,id,2.5)
		13:
			actor.shield_time=maxf(actor.shield_time,2.5)
			actor.hp=mini(actor.max_hp,actor.hp+12)
			hit_area(actor,155,40,id)

		14:
			for angle in [-.15,.15]:fire(origin,d.rotated(angle),21,id,2.8,1.0,485)
		15:
			hit_area(actor,145,38,id)
			if not support:actor.speed_boost=1.6
	game.emit_fx(actor.position,Heroes.color(id),13)
	game.play_sfx("launch")
	game.toast((Heroes.title(id)+" · apoyo: " if support else Heroes.title(id)+" · ")+Heroes.skill(id))
	return true

func find_anchor(actor:CharacterBody2D)->Vector2:
	var closest=Vector2.ZERO
	var best=290.0
	for r in game.platforms:
		if r.size.y>22:continue
		var point=Vector2(clampf(actor.position.x+actor.facing*85,r.position.x+12,r.end.x-12),r.position.y-25)
		var diff=point-actor.position
		if diff.y> -30 or diff.x*actor.facing< -35:continue
		if diff.length()<best:
			best=diff.length();closest=point
	return closest

func step(delta:float):
	assist_cd=maxf(0,assist_cd-delta)
	for i in range(projectiles.size()-1,-1,-1):
		var p=projectiles[i]
		p.life-=delta;p.pos+=p.vel*delta
		var hit=false
		for e in game.enemies:
			if not is_instance_valid(e) or not e.active:continue
			var r=float(e.radius) if e.boss else 23.0
			var h=float(e.height)/2+12 if e.boss else 30.0
			if absf(e.position.x-p.pos.x)<r and absf(e.position.y-p.pos.y)<h:
				e.hurt(p.damage)
				if p.frost>0:e.frost=maxf(e.frost,p.frost*(.55 if e.boss else 1.0))
				game.emit_fx(e.position,Heroes.color(p.hero),8);hit=true;break
		if not hit:
			for r in game.platforms:
				if r.size.y>22 and r.has_point(p.pos):hit=true;break
		if hit or p.life<=0:projectiles.remove_at(i)

func draw(n:Node2D):
	for i in range(crates.size()):
		if broken.has(i):continue
		var p:Vector2=crates[i].pos
		n.draw_rect(Rect2(p-Vector2(17,17),Vector2(34,34)),Color("#644332"))
		n.draw_rect(Rect2(p-Vector2(13,13),Vector2(26,26)),Color("#a87c4e"))
		n.draw_line(p-Vector2(14,14),p+Vector2(14,14),Color("#57392d"),4)
		n.draw_line(p+Vector2(-14,14),p+Vector2(14,-14),Color("#57392d"),4)
		n.draw_circle(p,5,Color("#f2bd75"))
	for p in projectiles:
		var color=Heroes.color(p.hero)
		n.draw_line(p.pos-p.vel.normalized()*21,p.pos,color,5)
		n.draw_circle(p.pos,8,Color(color,.4))
		n.draw_circle(p.pos,4,color)
