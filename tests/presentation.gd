extends SceneTree
const Scene=preload("res://scenes/main.tscn")
const Art=preload("res://scripts/art.gd")
var failures:=0

func check(valid:bool,what:String):
	if not valid:
		failures+=1
		push_error("FAIL "+what)

func _initialize():call_deferred("run")

func run():
	var g=Scene.instantiate()
	root.add_child(g)
	await process_frame
	await process_frame
	check(g.ui.scale==g.camera.zoom and g.camera.zoom*960==Vector2(640,640),"virtual display scaling")
	check(g.overlay.get_child(0).get_child_count()==2,"walking pair")
	check(Art.STRIDE.get_size()==Vector2(960,1280),"12 frames for 16 heroes")
	for key in ["wind","water","steel","cave"]:
		check(g.sfx_streams[key].loop_mode==AudioStreamWAV.LOOP_FORWARD,key)
	for key in ["impact","coin","hurt","strike","launch","secret","portal","checkpoint","boss"]:
		var sound=g.sfx_streams[key]
		check(sound.loop_mode==AudioStreamWAV.LOOP_DISABLED and sound.get_length()<0.7,key)
	for menu in [g.show_menu,g.show_controls]:
		menu.call()
		await process_frame
		await process_frame
		var panel=g.overlay.get_child(-1)
		print("Menu bounds ",panel.get_rect())
		check(panel.get_rect().end.x<=960 and panel.get_rect().end.y<=540,"menu bounds")
	for i in 24:
		g.load_region(i)
		g.set_mode("play")
		for enemy in [g.miniboss,g.boss]:
			g.player.position=enemy.position-Vector2(250,0)
			g._process(0.01)
			check(g.mode=="entrance" and not enemy.enabled and not g.player.enabled,"entrance "+str(i))
			var banner=g.overlay.get_child(0)
			check(banner.actor_id==enemy.atlas_index,"correct atlas index")
			await process_frame
			if enemy.minor:
				var key=InputEventKey.new()
				key.keycode=KEY_ENTER
				key.pressed=true
				banner._input(key)
			else:banner._process(3.0)
			g._process(0.01)
			check(g.mode=="play" and enemy.enabled and g.player.enabled,"resume once")
		check(g.introduced.size()==2,"both opponents")
	g.queue_free()
	await process_frame
	print("PRESENTATION: 48 boss entrances, ",failures," failures")
	quit(1 if failures else 0)
