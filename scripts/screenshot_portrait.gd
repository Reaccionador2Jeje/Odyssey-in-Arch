extends Control
const Portrait=preload("res://scripts/portrait.gd")
var ids:Array[int]=[0,1]
func _ready():
	custom_minimum_size=Vector2(0,96)
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	for id in ids:
		var p=Node2D.new()
		p.set_script(Portrait)
		p.hero=id
		add_child(p)
	resized.connect(layout_portraits)
	layout_portraits()
func layout_portraits():
	if get_child_count()<2:return
	get_child(0).position=Vector2(size.x/2-65,54)
	get_child(1).position=Vector2(size.x/2+65,54)
	queue_redraw()
func _draw():
	draw_rect(Rect2(size.x/2-125,3,250,90),Color("#233642"))
	draw_rect(Rect2(size.x/2-125,3,250,90),Color("#61757c"),false,2)
