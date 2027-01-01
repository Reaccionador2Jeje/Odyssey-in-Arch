extends SceneTree
const Scene = preload("res://scenes/main.tscn")
var failures=0

func _initialize():
	call_deferred("run")

func check(ok:bool,desc:String):
	print("PASS " if ok else "FAIL ",desc)
	if not ok:failures+=1

func frames():
	for i in range(12):await process_frame
	await RenderingServer.frame_post_draw

func capture(path:String) -> Image:
	var img=root.get_texture().get_image()
	if img!=null and not img.is_empty():
		img.save_png(path)
	return img

func diversity(img:Image) -> int:
	if img==null or img.is_empty():return 0
	var colors={}
	for y in range(0,img.get_height(),7):
		for x in range(0,img.get_width(),7):
			colors[img.get_pixel(x,y).to_rgba32()]=true
	return colors.size()

func run():
	var g=Scene.instantiate()
	root.add_child(g)
	await frames()
	check(g.overlay.visible and g.overlay.get_child_count()>1,"rendered main menu hierarchy")
	var menu=capture("res://menu-visual.png")
	check(diversity(menu)>40,"menu framebuffer is not a solid screen")
	g.new_game()
	g.cinema.time=2.0
	g.cinema.shot=2.0
	g.cinema.pose()
	await frames()
	var opening=capture("res://opening-visual.png")
	check(diversity(opening)>100,"cinematic opening")
	g.finish_scene()
	await frames()
	var level=capture("res://level-visual.png")
	check(g.hud.visible and is_instance_valid(g.player) and g.camera.is_current(),"play HUD and current camera")
	check(diversity(level)>100,"level framebuffer contains scenery and sprites")
	var first=level.get_data()
	g.fragments=10
	g.set_party_member(6,true);g.set_party_member(7,false)
	await frames()
	var allies=capture("res://allies-visual.png")
	check(diversity(allies)>100 and allies.get_data()!=first,"new playable mascots framebuffer")
	g.show_party()
	await frames()
	var roster=capture("res://roster-visual.png")
	check(diversity(roster)>50,"team selection framebuffer")
	g.show_map()
	await frames()
	var map_img=capture("res://map-visual.png")
	check(diversity(map_img)>50 and map_img.get_data()!=first,"interactive world map framebuffer")
	g.load_region(2);g.set_mode("play")
	g.player.position=g.adventure.start;g.interact()
	g.camera.position.x=clampf(g.player.position.x,480,3780)
	await frames()
	var cart=capture("res://cart-visual.png")
	check(diversity(cart)>100 and cart.get_data()!=first,"minecart set piece framebuffer")
	for idx in [4,8,11]:
		g.load_region(idx)
		g.set_mode("play")
		await frames()
		var screenshot=capture("res://region-%d-visual.png"%idx)
		check(diversity(screenshot)>100 and screenshot.get_data()!=first,"distinct rendered region "+str(idx))
	g.player.position=g.boss.position+Vector2(-150,0)
	g.camera.position.x=clampf(g.boss.position.x,480,3780)
	await frames()
	var dragon=capture("res://boss-visual.png")
	check(diversity(dragon)>100 and dragon.get_data()!=first,"colossal final boss framebuffer")
	g.fragments=24
	g.set_party_member(11,true);g.set_party_member(13,false)
	g.load_region(13);g.set_mode("play");await frames()
	var expansion=capture("res://expansion-observatory-visual.png")
	check(diversity(expansion)>100 and expansion.get_data()!=first,"expansion scenery and secret heroes")
	g.party_selected=11;g.show_party()
	await frames()
	var secrets=capture("res://expansion-roster-visual.png")
	check(diversity(secrets)>50,"secret hero roster page visible")
	g.load_region(23);g.set_mode("play");g.player.position=g.boss.position+Vector2(-160,0);g.camera.position.x=clampf(g.player.position.x,480,3780)
	await frames()
	var final=capture("res://expansion-final-visual.png")
	check(diversity(final)>100 and final.get_data()!=dragon.get_data(),"new final boss and level framebuffer")
	g.show_map()
	await frames()
	var chapter_map=capture("res://expansion-map-visual.png")
	check(diversity(chapter_map)>50,"chapter 2 map visible")

	print("VISUAL RESULT: ",16-failures,"/16 passed")
	quit(1 if failures else 0)
