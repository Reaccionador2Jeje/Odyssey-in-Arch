extends SceneTree
const Scene=preload("res://scenes/main.tscn")
const Adventure=preload("res://scripts/adventure.gd")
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
	g.new_game();g.set_mode("play")
	check(g.depth_art!=null and g.depth_art.get_width()==1536,"foreground atlas")
	check(preload("res://scripts/art.gd").MOTION!=null and preload("res://scripts/art.gd").MOTION.get_width()==1792,"32 new hero poses")
	check(g.camera.zoom==Vector2(2.0/3.0,2.0/3.0),"640x360 camera")
	check(g.sfx_streams.has_all(["jump","coin","impact","hurt","launch","checkpoint","secret","portal","strike","boss","wind","water","steel","cave"]),"ten effects and four soundscapes")
	for key in ["bonus","cart","water","chase"]:
		g.set_music(key);check(g.music.stream!=null and g.music.stream.loop and g.music.stream.get_length()>29,"special music "+key)
	for i in range(12):
		g.load_region(i);g.set_mode("play")
		check(g.adventure.kind==Adventure.TYPES[i] and g.ramps.size()==3,"authored regional feature and ramps "+str(i))
		check(g.adventure.secret_points.size()==2,"two secret paths "+str(i))
	g.load_region(0);g.set_mode("play")
	var a=g.adventure
	g.player.position=a.start;g.interact()
	check(a.state=="barrel" and g.player.external_motion,"cannon mounted through interact")
	a.step(3.1)
	check(a.state=="" and g.player.velocity.length()>700 and not g.player.external_motion,"cannon launches with velocity")
	g.load_region(1);g.set_mode("play");a=g.adventure
	g.player.position=a.start;g.interact()
	var first=g.player.position
	a.step(.6)
	check(a.state=="rope" and g.player.position.distance_to(first)>10,"rope swings with player attached")
	a.step(3.5)
	check(not g.player.external_motion and a.finished,"rope releases player")
	g.load_region(2);g.set_mode("play");a=g.adventure
	g.player.position=a.start;g.interact()
	var x=g.player.position.x
	a.step(.3)
	check(a.state=="cart" and g.player.position.x>x+60,"minecart auto moves")
	Input.action_press("jump")
	a.step(.05);Input.action_release("jump")
	check(a.cart_air>0,"minecart jump")
	for i in range(150):a.step(.02)
	check(a.finished and a.state=="" and not g.player.external_motion,"minecart exits onto route")
	g.load_region(5);g.set_mode("play");a=g.adventure
	g.player.position=a.water.get_center();a.step(.01)
	check(g.player.swimming,"submerged swim activated")
	g.refresh_music();check(g.music_key=="water","underwater soundtrack")
	g.player.position=Vector2(85,385);a.step(.01)
	check(not g.player.swimming,"leave water")
	g.load_region(3);g.set_mode("play");a=g.adventure
	g.player.position=a.start;g.interact()
	var old_wall=a.chase_x;a.step(.2)
	check(a.state=="chase" and a.chase_x>old_wall,"chase pursues")
	g.player.position.x=a.end_x+10;a.step(.02)
	check(a.finished and a.state=="","chase completed")
	g.load_region(4);g.set_mode("play");a=g.adventure
	g.player.position=a.secret_points[0]
	check(a.secret_interact(g.player) and a.bonus_tokens.size()==7,"hidden bonus begins")
	g.refresh_music();check(g.music_key=="bonus","bonus soundtrack")
	var coins=g.coins
	for p in a.bonus_tokens:
		g.player.position=p;a.step(.01)
	check(a.found.has(0) and a.bonus_id==-1 and g.coins==coins+25,"bonus reward awarded once")
	check(not a.secret_interact(g.player),"completed bonus cannot farm")
	g.save_game();check(Save.read().secrets.size()==1 and int(Save.read().secrets[0])==0,"secret stored")
	check(Save.read().secret_log.has(str(g.region)),"secret log survives region advancement")
	g.continue_game();check(g.adventure.found.has(0),"secret restored")
	g.player.position=g.boss.position;g.adventure.step(.01)
	check(g.adventure.arena==1,"boss arena locks")
	g.player.position.x=0;g.adventure.step(.01)
	check(g.player.position.x>3000,"arena prevents escape")
	g.boss.hurt(9999);g.adventure.step(.01)
	check(g.adventure.arena==-1,"defeated boss releases arena")
	g.save_game()
	var saved=Save.read()
	g.show_map();g.map_selected=0;g.map_enter(false)
	check(g.practice and g.region==0,"map enters unlocked practice region")
	g.coins=999999;g.save_game()
	check(Save.read().coins==saved.coins,"practice does not overwrite campaign")
	g.continue_game();check(not g.practice and g.region==saved.region and g.coins==saved.coins,"practice exits to saved journey")
	print("ADVENTURE RESULT: ",checks-failures,"/",checks," passed")
	quit(1 if failures else 0)
