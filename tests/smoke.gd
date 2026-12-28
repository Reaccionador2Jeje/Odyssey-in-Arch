extends SceneTree
const GameScene = preload("res://scenes/main.tscn")
const Save = preload("res://scripts/save.gd")
var checks = 0
var failures = 0
func check(condition: bool, description: String):
	checks+=1
	if condition:
		print("PASS ",description)
	else:
		failures+=1
		push_error("FAIL "+description)

func _initialize():
	call_deferred("run")

func run():
	var g = GameScene.instantiate()
	root.add_child(g)
	await process_frame
	check(g.mode=="menu","main menu launches")
	for action in ["left","right","jump","attack","dash","swap","interact","inventory","heal","pause_game"]:
		check(InputMap.has_action(action) and InputMap.action_get_events(action).size()>=2,"keyboard and joypad mapping: "+action)
	g.new_game()
	g.set_mode("play")
	for i in range(50): await physics_frame
	check(g.player.is_on_floor(),"player lands on terrain")
	var start = g.player.position
	Input.action_press("right")
	for i in range(30): await physics_frame
	Input.action_release("right")
	check(g.player.position.x>start.x+30,"horizontal movement")
	Input.action_press("jump")
	await physics_frame
	await process_frame
	Input.action_release("jump")
	for i in range(20): await physics_frame
	check(g.player.position.y<start.y-80,"jump height")
	Input.action_press("swap")
	await physics_frame
	await process_frame
	Input.action_release("swap")
	check(g.player.hero==1,"switch GNU")
	g.player.hp=50
	g.use_potion()
	check(g.player.hp==90 and g.potions==2,"potion restores health and consumes inventory")
	g.player.invulnerable=0
	g.player.hurt(15,0)
	check(g.player.hp==75,"damage")
	g.player.hurt(15,0)
	check(g.player.hp==75,"damage cooldown")
	g.show_inventory()
	check(g.mode=="inventory" and not g.player.enabled,"inventory pauses play")
	g.set_mode("play")
	for idx in range(7):
		check(g.region==idx,"region progression "+str(idx))
		g.player.position=Vector2(1980,402)
		g.interact()
		check(g.region==idx,"portal locked before objectives")
		for cage in g.cages:
			g.player.position=cage
			g.interact()
		check(g.rescued.size()==3,"three rescues registered")
		var e=g.enemies[0]
		var before=e.hp
		g.attack(e.position-Vector2(30,0),1,true)
		check(e.hp<before,"melee hits forward enemy")
		for enemy in g.enemies:
			if is_instance_valid(enemy) and enemy.active: enemy.hurt(9999)
		check(g.boss_dead and g.dead.size()==6,"all enemy defeats registered")
		g.save_game()
		var saved=Save.read()
		check(saved.region==idx and saved.rescued.size()==3 and saved.boss_dead,"saved state round-trip")
		g.continue_game()
		await process_frame
		check(g.rescued.size()==3 and g.boss_dead,"continue restores rescue and boss state")
		g.player.position=Vector2(1980,402)
		g.interact()
		if idx<6: g.set_mode("play")
		await process_frame
	check(g.completed and g.mode=="ending" and g.rescued_total==21 and g.fragments==7,"campaign victory")
	check(Save.read().completed,"ending persisted")
	g.continue_game()
	check(g.mode=="ending","completed game reopens ending")
	print("RESULT: ",checks-failures,"/",checks," passed")
	quit(1 if failures else 0)
