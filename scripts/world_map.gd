extends Control
const Regions=preload("res://scripts/regions.gd")
const Adventure=preload("res://scripts/adventure.gd")
signal chosen(index:int)
const POINTS=[Vector2(60,176),Vector2(140,138),Vector2(221,165),Vector2(302,123),Vector2(386,157),Vector2(465,110),Vector2(510,55),Vector2(404,40),Vector2(323,71),Vector2(242,38),Vector2(155,69),Vector2(65,37)]
var page=0
var unlocked_to=0
var current=0
var selected=0
var completed=false
func _ready():
	custom_minimum_size=Vector2(560,225)
	for i in range(12):
		var b=Button.new();b.position=POINTS[i]-Vector2(27,17);b.size=Vector2(54,34)
		var idx=page*12+i
		b.text=str(idx+1);b.disabled=idx>unlocked_to
		b.tooltip_text=Regions.REGIONS[page*12+i].name
		b.add_theme_font_size_override("font_size",18)
		b.modulate=Color("#efd69b") if idx==current else (Color("#b3dcb0") if idx<=unlocked_to else Color("#84868c"))
		add_child(b);b.pressed.connect(func():selected=idx;queue_redraw();chosen.emit(idx))
func _draw():
	draw_rect(Rect2(0,0,560,225),Color("#172b39"))
	for y in range(0,225,25):
		for x in range(0,560,32):
			draw_line(Vector2(x,y),Vector2(x+12,y),Color(.38,.6,.68,.14),2)
	for i in range(12):
		var p=POINTS[i]
		var c=Color(Regions.REGIONS[page*12+i].ground).darkened(.34)
		draw_circle(p,34,c);draw_circle(p+Vector2(2,-7),22,c.lightened(.23))
		if i>0:draw_line(POINTS[i-1],p,Color("#e7cd91") if page*12+i<=unlocked_to else Color("#63747d"),4)
	for i in range(12):
		var p=POINTS[i]
		if page*12+i==selected:draw_arc(p,39,0,TAU,32,Color("#ffeab1"),3)
		var region=Regions.REGIONS[page*12+i].name
		var width=ThemeDB.fallback_font.get_string_size(region,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		draw_string(ThemeDB.fallback_font,p+Vector2(-width/2,32),region,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f0e6cc"))
