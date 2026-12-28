extends Node2D
var target: CharacterBody2D
var hero = 1
var facing = 1

func _process(delta):
	if not is_instance_valid(target) or not target.enabled: return
	hero = target.ally_hero
	facing = target.facing
	var desired = target.position-Vector2(facing*45,0)
	if position.distance_to(desired)>300: position=desired
	else: position=position.lerp(desired,minf(delta*6,1.0))
	queue_redraw()

func _draw():
	preload("res://scripts/art.gd").hero(self,hero,facing,true,false,false,0.82)
