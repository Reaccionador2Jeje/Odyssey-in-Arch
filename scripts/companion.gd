extends Node2D
var target: CharacterBody2D
var hero = 1
var facing = 1

func _process(delta):
	if not is_instance_valid(target) or not target.enabled: return
	hero = 1-target.hero
	facing = target.facing
	var desired = target.position-Vector2(facing*45,0)
	if position.distance_to(desired)>300: position=desired
	else: position=position.lerp(desired,minf(delta*6,1.0))
	queue_redraw()

func _draw():
	draw_set_transform(Vector2.ZERO,0,Vector2(facing*0.82,0.82))
	if hero==0:
		draw_rect(Rect2(-13,-23,26,42),Color("#182431"))
		draw_rect(Rect2(-8,-8,18,24),Color("#f4eee1"))
		draw_rect(Rect2(1,-19,8,8),Color.WHITE)
		draw_rect(Rect2(7,-17,2,5),Color("#17212a"))
		draw_rect(Rect2(8,-10,9,5),Color("#eba94c"))
		draw_rect(Rect2(-12,15,10,6),Color("#eba94c"))
		draw_rect(Rect2(3,15,10,6),Color("#eba94c"))
	else:
		draw_rect(Rect2(-15,-14,30,33),Color("#8d674d"))
		draw_rect(Rect2(-12,-23,24,18),Color("#ad8460"))
		draw_rect(Rect2(-17,-27,6,13),Color("#d3c2a5"))
		draw_rect(Rect2(10,-27,6,12),Color("#d3c2a5"))
		draw_rect(Rect2(5,-18,5,5),Color("#181c25"))
		draw_rect(Rect2(6,-10,11,9),Color("#4f4140"))
		draw_rect(Rect2(-12,15,8,7),Color("#332d31"))
		draw_rect(Rect2(4,15,8,7),Color("#332d31"))
		draw_rect(Rect2(-14,-2,26,5),Color("#578e73"))
