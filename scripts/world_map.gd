extends Control
const Regions=preload("res://scripts/regions.gd")
const Adventure=preload("res://scripts/adventure.gd")
signal chosen(index:int)
const POINTS=[Vector2(60,200),Vector2(140,157),Vector2(221,187),Vector2(302,140),Vector2(386,178),Vector2(465,125),Vector2(510,62),Vector2(404,45),Vector2(323,81),Vector2(242,43),Vector2(155,78),Vector2(65,42)]
var current=0
var selected=0
var completed=false
func _ready():
	custom_minimum_size=Vector2(560,253)
	for i in range(12):
		var b=Button.new();b.position=POINTS[i]-Vector2(27,17);b.size=Vector2(54,34)
		b.text=str(i+1);b.disabled=i>current and not completed
		b.tooltip_text=Regions.REGIONS[i].name
		b.add_theme_font_size_override("font_size",18)
		b.modulate=Color("#efd69b") if i==current else (Color("#b3dcb0") if i<current else Color("#84868c"))
		add_child(b);b.pressed.connect(func():selected=i;queue_redraw();chosen.emit(i))
func _draw():
	draw_rect(Rect2(0,0,560,250),Color("#172b39"))
	for y in range(0,250,25):
		for x in range(0,560,32):
			draw_line(Vector2(x,y),Vector2(x+12,y),Color(.38,.6,.68,.14),2)
	for i in range(12):
		var p=POINTS[i]
		var c=Color(Regions.REGIONS[i].ground).darkened(.34)
		draw_circle(p,34,c);draw_circle(p+Vector2(2,-7),22,c.lightened(.23))
		if i>0:draw_line(POINTS[i-1],p,Color("#e7cd91") if i<=current else Color("#63747d"),4)
	for i in range(12):
		var p=POINTS[i]
		if i==selected:draw_arc(p,39,0,TAU,32,Color("#ffeab1"),3)
		var region=Regions.REGIONS[i].name
		var width=ThemeDB.fallback_font.get_string_size(region,HORIZONTAL_ALIGNMENT_LEFT,-1,13).x
		draw_string(ThemeDB.fallback_font,p+Vector2(-width/2,32),region,HORIZONTAL_ALIGNMENT_LEFT,-1,13,Color("#f0e6cc"))
