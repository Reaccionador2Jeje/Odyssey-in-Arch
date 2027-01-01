extends SceneTree
func _initialize():
	call_deferred("run")

func run():
	var game = preload("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	for i in 24:
		game.completed = false
		game.fragments = i
		game.load_region(i)
		game.show_story()
		var scene = game.cinema
		assert(scene.size == Vector2(960,540) and scene.world and scene.depth)
		assert(not game.player.enabled)
		var event := InputEventKey.new()
		event.pressed = true
		event.keycode = KEY_P
		scene._input(event)
		scene._process(2.0)
		assert(scene.time == 0)
		scene._input(event)
		for page in game.intro_pages.size():
			scene._process(1.7)
			await process_frame
			assert(scene.subtitle.size.y <= 116 and scene.subtitle.modulate.a > 0)
			if page == 0:
				event.keycode = KEY_ENTER
				scene._input(event)
			else:scene._process(20)
		assert(game.mode=="play" and game.player.enabled)
		game.completed = i in [11,23]
		if not game.completed:game.load_region(i+1)
		game.victory_scene(i)
		assert(game.cinema.outro)
		await process_frame
		event.keycode = KEY_ESCAPE
		game.cinema._input(event)
		assert(game.cinema == null and game.mode == ("ending" if game.completed else "map"))
	print("PASS 24 openings and 24 exits")
	game.queue_free()
	await process_frame
	quit()
