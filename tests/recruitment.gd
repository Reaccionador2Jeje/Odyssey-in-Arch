extends SceneTree
const Scene=preload("res://scenes/main.tscn")
const Heroes=preload("res://scripts/heroes.gd")
const Campaign=preload("res://scripts/campaign.gd")
const Save=preload("res://scripts/save.gd")
var checks=0
var failures=0
func check(ok:bool,description:String):
	checks+=1
	if ok:print("PASS ",description)
	else:failures+=1;push_error("FAIL "+description)
func _initialize():call_deferred("run")
func clear_region(g):
	for cage in g.cages:
		g.player.position=cage
		g.interact()
	g.boss.hurt(999999);g.miniboss.hurt(999999)
	g.player.position=Campaign.PORTAL
	g.interact()
func choose(g,id:int):
	var b=g.overlay.find_child("HeroChoice_%d"%id,true,false)
	check(b is Button,"hero button present %d"%id)
	if b is Button:b.pressed.emit()
func role(g,lead:bool):
	var b=g.overlay.find_child("RoleLeader" if lead else "RolePartner",true,false)
	check(b is Button,"role selector present")
	if b is Button:b.pressed.emit()
func run():
	var g=Scene.instantiate();root.add_child(g)
	await process_frame
	g.new_game();g.set_mode("play")
	check(g.follower.hero==1,"GNU visible from first frame")
	Input.action_press("team")
	await process_frame
	await process_frame
	Input.action_release("team")
	check(g.mode=="party","T shortcut opens team during gameplay")
	await process_frame
	await process_frame
	var panel=g.overlay.get_child(1)
	check(panel.position.y+panel.size.y<=540,"team panel fits logical screen")
	var choice=g.overlay.find_child("HeroChoice_0",true,false)
	check(choice.has_focus(),"roster keyboard/controller focus")
	choose(g,7)
	check(g.player.hero==0,"locked hero button doesn't equip")
	g.set_mode("play")
	for i in range(10):
		var old=g.fragments
		clear_region(g)
		check(g.fragments==old+1,"portal grants fragment %d"%(old+1))
		for id in Heroes.unlocked(g.fragments):
			if not Heroes.valid(id,old):
				check(g.party_companion==id and g.player.ally_hero==id and g.follower.hero==id,"automatic visible recruit "+Heroes.title(id))
				check(Save.read().party_companion==id,"new companion saved "+Heroes.title(id))
				g.set_mode("play")
				g.swap_party()
				check(g.player.hero==id,"new recruit playable by swap "+Heroes.title(id))
				g.swap_party()
		g.set_mode("play")
		await process_frame
	check(Heroes.unlocked(g.fragments).size()==8,"all heroes unlocked through portals")
	g.show_party()
	role(g,true)
	for id in range(8):
		choose(g,id)
		check(g.player.hero==id and g.player.hero!=g.party_companion,"actual roster button equips "+Heroes.title(id))
	role(g,false);choose(g,2)
	check(g.player.ally_hero==2 and g.follower.hero==2,"actual button changes visible follower")
	g.continue_game()
	check(g.player.hero==7 and g.party_companion==2,"custom party survives reload")
	Save.write({"version":5,"region":4,"fragments":4,"party_lead":0,"party_companion":1,"hero":0,"hp":70,"coop":false})
	g.continue_game()
	check(g.party_companion==4 and g.follower.hero==4 and g.player.hp==70,"old default pair receives already unlocked latest hero")
	Save.write({"version":5,"region":4,"fragments":4,"party_lead":2,"party_companion":3,"hero":2,"hp":70,"coop":false})
	g.continue_game()
	check(g.party_lead==2 and g.party_companion==3,"old custom pair retained")
	g.selected_coop=true;g.new_game();g.set_mode("play")
	clear_region(g)
	check(g.partner.hero==2 and g.player.hero==0,"co-op second player receives recruit")
	g.set_mode("play");g.show_party();role(g,true);choose(g,2)
	check(g.player.hero==2 and g.partner.hero==0,"co-op roster swaps player slots without duplicates")
	print("RECRUITMENT: ",checks," checks, ",failures," failures")
	g.queue_free();await process_frame
	quit(1 if failures else 0)
