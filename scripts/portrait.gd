extends Node2D
var hero=0
func _draw():
	preload("res://scripts/art.gd").hero(self,hero,1 if hero==0 else -1,false,false,false,1.55)
