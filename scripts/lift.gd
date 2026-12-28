extends AnimatableBody2D
var origin=Vector2.ZERO
var elapsed=0.0
var distance=80.0
var enabled=false
var color=Color("#7daab2")
func _ready():
	collision_layer=1
	collision_mask=0
	var c=CollisionShape2D.new()
	var shape=RectangleShape2D.new();shape.size=Vector2(115,20);c.shape=shape;c.one_way_collision=true
	add_child(c)
	origin=position
func _physics_process(delta):
	if enabled:
		elapsed+=delta
		position=origin+Vector2(sin(elapsed*1.1)*distance,sin(elapsed*.8)*25)
func _draw():
	draw_rect(Rect2(-58,-10,116,20),color.darkened(.48))
	draw_rect(Rect2(-56,-10,112,5),color.lightened(.25))
	for x in [-40,-20,0,20,40]:draw_rect(Rect2(x,-1,8,5),color)
