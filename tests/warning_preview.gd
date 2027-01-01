extends SceneTree

func _initialize():
	call_deferred("run")

func run():
	var game = preload("res://scenes/main.tscn").instantiate()
	root.add_child(game)
	await process_frame
	game.show_controls()
	await process_frame
	await process_frame
	var panel = game.overlay.get_child(1)
	print("Panel bounds ",panel.get_rect())
	assert(panel.position.y+panel.size.y <= 540)
	var original = game.music_on
	for skip in [true,false]:
		game.show_warning_preview()
		var view = game.overlay.get_child(0)
		assert(view.backdrop.texture != null)
		assert(view.page == -1)
		var key := InputEventKey.new()
		key.pressed = true
		if skip:
			key.keycode = KEY_ESCAPE
			view._input(key)
		else:
			view._process(3.1)
			view._process(0.18)
			assert(view.words.visible_characters == 3)
			key.keycode = KEY_M
			view._input(key)
			assert(view.muted)
			view._input(key)
			for i in view.PAGES.size():
				assert(view.page == i)
				await process_frame
				assert(view.words.size.y <= 350)
				view._process(12)
			view._process(4)
			assert(view.backdrop.modulate.a == 0 and view.words.text.contains("0x0000A7"))
			key.keycode = KEY_ENTER
			view._input(key)
		assert(game.overlay.get_child(0) != view and game.music_on == original)
	await process_frame
	game.queue_free()
	await process_frame
	await create_timer(0.25).timeout
	print("PASS warning preview")
	quit()
