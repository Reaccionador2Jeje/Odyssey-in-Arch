extends SceneTree
const Scene=preload("res://scenes/main.tscn")
const Heroes=preload("res://scripts/heroes.gd")
const Art=preload("res://scripts/art.gd")
const Save=preload("res://scripts/save.gd")
var checks=0
var failures=0
func check(ok:bool,label:String):
	checks+=1
	if ok:print("PASS ",label)
	else:failures+=1;push_error("FAIL "+label)
func _initialize():call_deferred("run")
func run():
	var g=Scene.instantiate();root.add_child(g)
	await process_frame
	g.show_menu()
	await process_frame
	var credits=g.overlay.find_child("Credits",true,false)
	check(credits is Button,"credits reachable from title screen")
	credits.pressed.emit()
	await process_frame
	await process_frame
	var panel=g.overlay.get_child(1)
	check(panel.position.y+panel.size.y<=540,"credits fit viewport")
	var back=panel.get_child(0).get_child(-1)
	check(back.text=="Volver","credits return button")
	back.pressed.emit()
	await process_frame
	check(g.mode=="menu","credits return to title")
	check(Heroes.title(2)=="Chispa" and Heroes.DATA[2][3]==1,"Chispa retains slot and unlock")
	check(Heroes.title(7)=="Mora" and Heroes.DATA[7][3]==10,"Mora retains slot and unlock")
	g.new_game();g.set_mode("play")
	check(Art.ALLIES!=null and Art.ALLIES.get_width()==896 and Art.ALLIES.get_height()==672,"48 new mascot frames")
	check(Heroes.unlocked(0)==[0,1],"Tux and GNU initial roster")
	for entry in [[3,"Púa",3],[6,"Brisa",8],[8,"Nube",14],[10,"Hoja",18],[11,"Basalto",20]]:
		var slot=int(entry[0])
		var milestone=int(entry[2])
		check(Heroes.title(slot)==entry[1] and not Heroes.valid(slot,milestone-1) and Heroes.valid(slot,milestone),"same slot and threshold for "+entry[1])
	for id in range(2,8):
		var threshold=int(Heroes.DATA[id][3])
		check(not Heroes.valid(id,threshold-1) and Heroes.valid(id,threshold),"unlock milestone "+Heroes.title(id))
	check(not g.set_party_member(7,true),"locked character cannot equip")
	g.fragments=10
	for id in range(8):
		check(g.set_party_member(id,true) and g.player.hero==id and g.party_companion!=id,"equip leader "+Heroes.title(id))
	g.set_party_member(6,false)
	check(g.player.ally_hero==6,"selected follower")
	g.swap_party()
	check(g.player.hero==6 and g.party_companion==7,"swap selected teammates")
	g.show_party();check(g.mode=="party","team menu")
	g.set_mode("play")
	var c=g.hero_combat
	var e=g.enemies[0]
	# Ice projectile reaches a target and applies slow.
	g.set_party_member(0,true);g.player.special_cd=0
	g.player.position=e.position-Vector2(75,0);g.player.facing=1
	var hp=e.hp
	check(c.use(g.player) and c.projectiles.size()==1,"Tux launches ice")
	for j in range(10):c.step(.02)
	check(e.hp<hp and e.frost>0,"ice damages and slows")
	check(not c.use(g.player),"special cooldown enforced")
	g.set_party_member(1,true);g.player.special_cd=0
	g.player.position=c.crates[0].pos-Vector2(32,0);g.player.facing=1
	var coins=g.coins
	check(c.use(g.player) and c.broken.has(0) and g.coins==coins+8,"GNU breaks obstacle and charges")
	check(c.break_near(g.player.position)==0,"crate reward cannot duplicate")
	g.player.dash=0;g.player.position=Vector2(85,385);g.player.velocity=Vector2.ZERO
	g.set_party_member(2,true);g.player.special_cd=0
	var x=g.player.position.x
	check(c.use(g.player) and g.player.position.x>x+40,"Chispa teleports forward")
	check(c.projectiles.size()>0,"Chispa fire projectile")
	g.set_party_member(3,true);g.player.special_cd=0;g.player.invulnerable=0;g.player.hp=100
	check(c.use(g.player) and g.player.shield_time>0,"Púa shield")
	g.player.hurt(20,0)
	check(g.player.hp==95,"Púa mitigates damage")
	g.player.shield_time=0;g.set_party_member(4,true);g.player.invulnerable=0;g.player.hp=100
	g.player.hurt(20,0)
	check(g.player.hp==84,"Ferris passive armor")
	g.player.special_cd=0;g.player.position=g.enemies[1].position-Vector2(60,0)
	var before=g.enemies[1].hp
	check(c.use(g.player),"Ferris claw")
	check(not is_instance_valid(g.enemies[1]) or g.enemies[1].hp<before,"claw deals damage")
	g.set_party_member(5,true);g.player.special_cd=0;c.projectiles.clear()
	check(c.use(g.player) and c.projectiles.size()==3 and g.player.speed_boost>0,"Gopher triple attack and speed")
	g.set_party_member(6,true);g.player.special_cd=0
	check(c.use(g.player) and g.player.flight_time>0 and g.player.velocity.y<0,"Brisa flight and magic")
	g.set_party_member(7,true);g.player.special_cd=0
	var ledge=g.platforms[6]
	for r in g.platforms:
		if r.size.y<=22:ledge=r;break
	g.player.position=Vector2(ledge.get_center().x-55,ledge.position.y+85);g.player.facing=1
	check(c.find_anchor(g.player)!=Vector2.ZERO,"Mora finds grapple anchor")
	check(c.use(g.player) and g.player.grapple_time>0,"Mora grapple pulls toward ledge")
	g.player.grapple_time=0
	g.set_party_member(3,false);g.player.shield_time=0
	check(c.use(g.player,3,true) and g.player.shield_time>0,"reserve companion supports player")
	check(not c.use(g.player,3,true),"companion cooldown enforced")
	g.save_game();g.continue_game()
	check(g.player.hero==7 and g.party_companion==3 and g.hero_combat.broken.has(0),"save restores roster and crates")
	g.selected_coop=true;g.new_game();g.fragments=10
	g.set_party_member(5,true);g.set_party_member(4,false)
	check(g.player.hero==5 and g.partner.hero==4 and not g.player.can_swap,"coop independent characters")
	g.save_game();g.continue_game()
	check(g.coop and g.player.hero==5 and g.partner.hero==4,"coop roster persists")
	Save.write({"version":4,"region":4,"fragments":4,"hero":1,"hp":80,"coop":false})
	g.continue_game()
	check(g.player.hero==1 and g.party_companion==0 and Heroes.valid(4,g.fragments),"v4 save unlock migration")
	print("HEROES RESULT: ",checks-failures,"/",checks," passed")
	quit(1 if failures else 0)
