extends SceneTree
const Scene=preload("res://scenes/main.tscn")
const Heroes=preload("res://scripts/heroes.gd")
const Regions=preload("res://scripts/regions.gd")
const Campaign=preload("res://scripts/campaign.gd")
const Cast=preload("res://scripts/cast.gd")
const Save=preload("res://scripts/save.gd")
const Art=preload("res://scripts/art.gd")
const Colossus=preload("res://scripts/colossus.gd")
var checks=0
var failures=0
func check(ok:bool,label:String):
	checks+=1
	if ok:print("PASS ",label)
	else:failures+=1;push_error("FAIL "+label)
func _initialize():call_deferred("run")
func finish_level(g):
	for cage in g.cages:
		g.player.position=cage;g.interact()
	g.miniboss.hurt(99999);g.boss.hurt(99999)
	g.player.position=Campaign.PORTAL;g.interact()
func run():
	var g=Scene.instantiate();root.add_child(g)
	await process_frame
	check(Regions.REGIONS.size()==24 and Cast.BOSSES.size()==48 and Cast.ALLIES.size()==24,"24 regions and 48 named bosses")
	var names={}
	for spec in Cast.BOSSES:
		names[spec[0]]=true
	check(names.size()==48,"unique boss projects and names")
	check(Heroes.DATA.size()==16 and Art.SECRETS!=null and Art.SECRETS.get_height()==672 and Art.LOCALS.get_size()==Vector2(896,224),"8 new animated heroes")
	Save.write({"version":6,"region":11,"fragments":12,"rescued_total":36,"rescued":[0,1,2],"dead":[8,9],"completed":true,"party_lead":0,"party_companion":7,"hero":0,"hp":85})
	g.continue_game()
	check(g.completed and g.mode=="ending" and g.fragments==12,"existing Basalto victory migrates")
	check(g.map_frontier()==11,"chapter 2 cannot be entered from practice map before activation")
	g.start_postgame()
	check(g.region==12 and g.fragments==12 and not g.completed and g.player.ally_hero==7,"continue directly into chapter 2")
	g.set_mode("play")
	g.show_map()
	await process_frame
	await process_frame
	check(g.overlay.get_child(1).position.y+g.overlay.get_child(1).size.y<=540,"paged map fits viewport")
	g.set_mode("play")
	g.show_pause();await process_frame;await process_frame
	check(g.overlay.get_child(1).position.y+g.overlay.get_child(1).size.y<=540,"expanded pause fits viewport")
	g.set_mode("play")
	for idx in range(12,24):
		check(g.region==idx and g.fragments==idx,"expansion progression %d"%idx)
		check(g.boss.project==Cast.boss(idx)[0] and g.miniboss.project==Cast.boss(idx,true)[0],"new named bosses "+Regions.REGIONS[idx].name)
		check(g.expansion_world!=null and g.expansion_terrain!=null and Colossus.EXPANSION!=null,"expansion art available")
		check(Campaign.ground(idx).size()>=6 and Campaign.ledges(idx).size()==9,"new route "+Regions.REGIONS[idx].name)
		var a=g.adventure
		for j in range(2):
			g.player.position=a.secret_points[j]
			check(a.secret_interact(g.player),"secret route opens %d/%d"%[idx,j])
			for token in a.bonus_tokens:
				g.player.position=token;a.step(.016)
			check(a.found.has(j),"secret route reward %d/%d"%[idx,j])
		if a.kind in ["wind","glide","switch"]:
			g.player.position=a.start
			check(a.activate(g.player,true),"new activated mechanic "+a.kind)
			if a.kind=="switch":
				for point in a.switch_points:
					g.player.position=point;a.step(.016)
				check(a.finished and is_instance_valid(a.bridge),"three seals create collision bridge")
				g.save_game();g.continue_game();a=g.adventure
				check(a.finished and is_instance_valid(a.bridge),"bridge restored from save")
			elif a.kind=="glide":
				g.player.position.x=a.end_x-1;a.step(.1)
				check(a.finished and not g.player.external_motion,"glider exits safely")
			else:
				g.player.position.x=a.end_x;a.step(.1)
				check(a.finished,"wind corridor completes")
		g.set_mode("play")
		finish_level(g)
		if idx<23:g.set_mode("play")
		for id in range(8,16):
			if Heroes.DATA[id][3]==g.fragments:
				check(g.party_companion==id and g.follower.hero==id,"secret recruit joins "+Heroes.title(id))
		await process_frame
	check(g.completed and g.fragments==24 and g.rescued_total==72,"true ending and 72 rescues")
	check(Heroes.unlocked(g.hero_progress()).size()==16,"full secret roster unlocked")
	g.continue_game()
	check(g.completed and g.region==23 and g.party_companion==13,"true ending survives reload")
	g.set_mode("play");g.party_selected=0;g.show_party()
	var pg=g.overlay.find_child("HeroPage",true,false)
	check(pg is Button,"secret roster page available")
	pg.pressed.emit()
	await process_frame;await process_frame
	check(g.overlay.get_child(1).position.y+g.overlay.get_child(1).size.y<=540,"secret roster fits viewport")
	for id in range(8,16):
		var b=g.overlay.find_child("HeroChoice_%d"%id,true,false)
		check(b is Button,"secret hero selection "+Heroes.title(id))
		b.pressed.emit()
		check(g.player.hero==id,"secret playable "+Heroes.title(id))
		g.set_mode("play");g.player.special_cd=0
		check(g.hero_combat.use(g.player),"new unique skill "+Heroes.title(id))
		g.show_party()
	g.show_ending()
	g.start_rush()
	check(g.rush_active and g.rush_limit==24 and g.enemies.size()==1,"boss survival arena starts")
	for i in range(24):
		check(g.rush_wave==i and g.boss.project==Cast.boss(i)[0],"survival boss %d"%(i+1))
		g.boss.hurt(99999)
		await process_frame
		await process_frame
	check(not g.rush_active and g.rush_best==24,"survival completed with record")
	check(Save.read().region==23 and Save.read().completed and Save.read().rush_best==24,"survival writes record without campaign loss")
	g.continue_game()
	g.start_plus()
	check(g.region==0 and g.ng_level==1 and g.fragments==0 and g.hero_progress()==24,"new game plus resets campaign keeps heroes")
	check(g.boss.max_hp>280 and g.player.hero>=8,"NG+ scaling and secret character retained")
	g.continue_game()
	check(g.ng_level==1 and g.hero_progress()==24 and g.player.hero>=8,"NG+ roster persisted")
	print("EXPANSION: ",checks," checks, ",failures," failures")
	g.queue_free();await process_frame
	quit(1 if failures else 0)
