extends SceneTree
const Scene=preload("res://scenes/main.tscn")
var checks=0
var failures=0
func check(ok:bool,label:String):
	checks+=1
	if ok:print("PASS ",label)
	else:failures+=1;push_error("FAIL "+label)
func _initialize():call_deferred("run")
func run():
	var g=Scene.instantiate()
	root.add_child(g)
	await process_frame
	var jump = g.sfx_streams.get("jump")
	check(jump != null and not jump.loop and jump.get_length() > 0 and jump.get_length() <= 0.2,"short one-shot jump sound")
	var keys=["menu","boss","final","bonus","cart","water","chase"]
	for i in range(12):keys.append("region_%d"%i)
	var hashes={}
	for key in keys:
		g.set_music(key)
		var path=g.music_path(key)
		var stream=g.music.stream
		check(g.music_key==key and stream!=null and stream.loop,"cue loops "+key)
		check(stream!=null and stream.get_length()>45,"full original cue "+key)
		var sha=FileAccess.get_sha256(path)
		check(sha!="" and not hashes.has(sha),"unique file "+key)
		hashes[sha]=true
		g.set_music(key)
		check(g.music.stream==stream,"no restart for "+key)
	g.new_game()
	g.set_mode("play")
	var old=g.music.stream
	g.show_map()
	check(g.music.stream==old and g.music_target_db==-22.0,"map preserves and ducks cue")
	g.set_mode("play")
	check(g.music_target_db==-11.0,"playing restores music level")
	g.music_fade=0.0
	g.update_music_fade(0.35)
	check(is_equal_approx(g.music_fade,0.5) and g.music.volume_db<-11.0,"midpoint fade below full volume")
	g.update_music_fade(0.35)
	check(is_equal_approx(g.music_fade,1.0) and is_equal_approx(g.music.volume_db,-11.0),"fade reaches target volume")
	g.toggle_music()
	check(not g.music_on and not g.music.playing and not g.music_outgoing.playing,"mute stops both players")
	g.toggle_music()
	check(g.music_on,"music enabled again")
	g.show_menu()
	check(g.music_key=="menu","title restored")
	print("Music: ",checks," checks, ",failures," failures")
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)
