extends SceneTree
const GameScene = preload("res://scenes/main.tscn")
const Save = preload("res://scripts/save.gd")
const Regions = preload("res://scripts/regions.gd")
const Cast=preload("res://scripts/cast.gd")
const Colossus=preload("res://scripts/colossus.gd")
const Campaign = preload("res://scripts/campaign.gd")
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
	check(g.overlay.visible and g.overlay.get_child_count()>0,"menu actually has a visible overlay")
	check(not is_instance_valid(g.get_node_or_null("BootFallback")),"boot diagnostic removed after startup")
	for action in ["left","right","jump","attack","dash","swap","interact","inventory","heal","pause_game","run","p2_run"]:
		check(InputMap.has_action(action) and InputMap.action_get_events(action).size()>=2,"keyboard and joypad mapping: "+action)
	check(g.music_key=="menu","menu-specific music")
	check(g.music.stream.get_length()>45,"extended original soundtrack")
	g.show_cast(11)
	check(g.mode=="controls" and g.overlay.get_child_count()>1,"bestiary opens")
	g.show_menu()
	check(Cast.BOSSES.size()==24 and Cast.ALLIES.size()==12,"expanded named cast")
	g.new_game()
	check(g.music_key=="region_0","first region-specific music")
	check(g.music.stream!=null and g.music.stream.loop,"original soundtrack imported and loops")
	check(preload("res://scripts/art.gd").HEROES.get_width()==672,"prerendered character atlas")
	check(g.SCENERY.get_width()==1920,"prerendered environment atlas")
	check(g.world_art.get_width()==2048 and g.terrain_art.get_width()==512 and g.prop_art.get_width()==640,"new biome, terrain and prop atlases")
	check(g.lift.enabled==false,"moving platform paused during story")
	check(g.mode=="story" and g.intro_pages.size()>=3,"multi-page prologue")
	for i in range(g.intro_pages.size()):g.advance_story()
	check(g.mode=="play","story progresses to play")
	var regional_music=g.music.stream
	g.show_map()
	check(g.music.stream==regional_music,"map does not restart soundtrack")
	check(g.mode=="map" and not g.player.enabled,"campaign map pauses play")
	g.set_mode("play")
	for i in range(50): await physics_frame
	check(g.player.is_on_floor(),"player lands on terrain")
	var start = g.player.position
	Input.action_press("right")
	for i in range(30): await physics_frame
	Input.action_release("right")
	check(g.player.position.x>start.x+30,"horizontal movement")
	Input.action_press("jump")
	for i in range(20): await physics_frame
	Input.action_release("jump")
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
	for idx in range(Regions.REGIONS.size()):
		check(g.region==idx,"region progression "+str(idx))
		check(g.platforms.size()>=15 and g.hazards.size()==2 and is_instance_valid(g.lift),"region has layered route, hazards and lift")
		g.player.position=Vector2(85,385)
		g.refresh_music()
		check(g.music_key=="region_%d"%idx and g.music.stream!=null and g.music.stream.loop,"unique regional music "+str(idx))
		check(g.boss.project==Cast.boss(idx)[0] and g.miniboss.project==Cast.boss(idx,true)[0],"both named project bosses")
		check(g.boss.render_size>=200 and g.miniboss.render_size>=160 and Colossus.ATLAS.get_width()==1152,"larger original boss art")
		g.player.position=g.miniboss.position
		g.refresh_music()
		check(g.music_key=="boss","miniboss uses battle music")
		g.miniboss.locked_target=g.player.position
		g.miniboss.current_move=g.miniboss.pattern
		g.miniboss.volley()
		check(g.shots.size()>0 or g.miniboss.jumping,"miniboss executes unique attack")
		g.shots.clear()
		g.player.position=g.boss.position
		var full=g.boss.hp
		g.boss.hp=roundi(full*.55)
		g.boss._physics_process(0.016)
		check(g.boss.phase==1,"second battle phase")
		g.boss.hp=roundi(full*.2)
		g.boss._physics_process(0.016)
		check(g.boss.phase==2,"third battle phase")
		g.boss.hp=full
		g.refresh_music()
		check(g.music_key==("final" if idx==11 else "boss") and g.music.stream!=null,"boss music switches")
		g.show_pause()
		check(g.music_key==("final" if idx==11 else "boss") and not g.lift.enabled,"pause preserves boss track and freezes moving platform")
		g.set_mode("play")
		g.player.position=Campaign.PORTAL
		g.interact()
		check(g.region==idx,"portal locked before objectives")
		for cage in g.cages:
			g.player.position=cage
			g.interact()
		check(g.rescued.size()==3,"three rescues registered")
		g.player.position=Campaign.CHECKPOINT
		g.interact()
		check(g.checkpoint,"checkpoint activated")
		g.player.position=Vector2(2380,410)
		var prev_coins=g.coins
		g.interact()
		check(g.chest_open and g.coins==prev_coins+25,"loot chest reward")
		g.interact()
		check(g.coins==prev_coins+25,"chest cannot be collected twice")
		g.player.position=g.coin_positions[0]
		var tokens_before=g.coins
		g.collect_tokens(g.player)
		check(g.picked.has(0) and g.coins==tokens_before+1,"collectible token pickup")
		g.collect_tokens(g.player)
		check(g.coins==tokens_before+1,"token not duplicated")
		var e=g.enemies[0]
		var before=e.hp
		g.attack(e.position-Vector2(30,0),1,true)
		check(e.hp<before,"melee hits forward enemy")
		g.boss.hurt(9999)
		g.player.position=Campaign.PORTAL
		g.interact()
		check(g.region==idx and g.boss_dead and not g.miniboss_dead,"second boss required to open portal")
		for enemy in g.enemies:
			if is_instance_valid(enemy) and enemy.active: enemy.hurt(9999)
		check(g.boss_dead and g.miniboss_dead and g.dead.size()==10,"all enemy defeats registered")
		g.save_game()
		var saved=Save.read()
		check(saved.region==idx and saved.rescued.size()==3 and saved.boss_dead and saved.miniboss_dead,"saved state round-trip")
		g.continue_game()
		await process_frame
		check(g.rescued.size()==3 and g.boss_dead and g.miniboss_dead,"continue restores rescue and boss state")
		check(g.checkpoint and g.chest_open and g.picked.has(0) and g.player.position.distance_to(Campaign.CHECKPOINT)<60,"checkpoint and loot restored")
		g.player.position=Campaign.PORTAL
		g.interact()
		if idx<Regions.REGIONS.size()-1: g.set_mode("play")
		await process_frame
	check(g.completed and g.mode=="ending" and g.rescued_total==Regions.REGIONS.size()*3 and g.fragments==Regions.REGIONS.size(),"campaign victory")
	check(Save.read().completed,"ending persisted")
	g.continue_game()
	check(g.mode=="ending","completed game reopens ending")
	g.show_menu()
	check(g.music_key=="menu","menu restores title track")
	g.selected_coop=true
	g.new_game()
	g.set_mode("play")
	check(g.coop and is_instance_valid(g.partner) and g.partner.hero==1,"cooperative mode creates playable GNU")
	var lift_start=g.lift.position
	for i in range(18):await physics_frame
	check(g.lift.position.distance_to(lift_start)>3,"moving platform actually moves")
	var hp=g.player.hp
	g.player.position=g.hazards[0].get_center()-Vector2(0,10)
	g.player.invulnerable=0
	g.terrain_contact(g.player)
	check(g.player.hp<hp,"spikes damage player")
	g.player.position=g.spring_pos-Vector2(0,22)
	g.player.velocity=Vector2(0,80)
	g.terrain_contact(g.player)
	check(g.player.velocity.y< -700,"spring launches player")
	g.player.position=Vector2(85,385)
	g.player.velocity=Vector2.ZERO
	check(not g.player.can_swap and not g.partner.can_swap,"coop disables hero swapping")
	for i in range(40):await physics_frame
	var p1x=g.player.position.x
	var p2x=g.partner.position.x
	Input.action_press("p2_right")
	for i in range(27):await physics_frame
	Input.action_release("p2_right")
	check(g.partner.position.x>p2x+25 and absf(g.player.position.x-p1x)<10,"second player moves independently")
	var p2y=g.partner.position.y
	Input.action_press("p2_jump")
	for i in range(18):await physics_frame
	Input.action_release("p2_jump")
	check(g.partner.position.y<p2y-45,"second player jumps")
	var foe=g.enemies[0]
	var original_hp=foe.hp
	g.partner.position=foe.position-Vector2(30,0)
	g.partner.dash=0.2
	g.contact_combat(g.partner)
	check(foe.hp<original_hp,"rolling attack damages enemies")
	var roll_hp=foe.hp
	g.contact_combat(g.partner)
	check(foe.hp==roll_hp,"roll cannot hit same enemy twice")
	g.partner.dash=0
	g.partner.position=g.player.position+Vector2(30,0)
	g.partner.invulnerable=0
	g.partner.hurt(999,0)
	check(g.partner.downed and g.partner.hp==0,"GNU can be downed")
	g.interact(g.player)
	check(not g.partner.downed and g.partner.hp==35,"partner can revive GNU")
	g.armor=2
	g.apply_armor()
	g.partner.invulnerable=0
	g.partner.hurt(10,0)
	check(g.partner.hp==29,"armor mitigates damage")
	g.save_game()
	g.continue_game()
	check(g.coop and g.partner.hp==29 and g.armor==2,"coop save restores partner health and armor")
	Save.write({"version":1,"region":6,"coins":175,"potions":2,"power":1,"rescued_total":21,"fragments":7,"rescued":[0,1,2],"dead":[0,1,2,3,4,5],"boss_dead":true,"hero":0,"hp":80,"completed":true})
	g.continue_game()
	check(g.region==6 and not g.completed and g.rescued_total==18 and g.fragments==6 and g.coins==175,"v1 completed save migrates to expansion")
	print("RESULT: ",checks-failures,"/",checks," passed")
	quit(1 if failures else 0)
