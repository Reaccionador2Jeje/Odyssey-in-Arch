extends Node2D
var game:Node2D
func _ready():
	z_index=6
func _process(_delta):
	if game.mode=="play":queue_redraw()
func _draw():
	if not is_instance_valid(game.camera) or game.depth_art==null:return
	var scroll=maxf(0,game.camera.position.x-480)
	var col=game.region%4
	var row=floori((game.region%12)/4.0)
	var atlas=game.expansion_depth if game.region>=12 else game.depth_art
	for i in range(-1,7):
		var x=i*580.0-scroll*.18
		if x+580<scroll or x>scroll+960:continue
		draw_texture_rect_region(atlas,Rect2(x,465,580,290),Rect2(col*384,row*192,384,192),Color(.33,.39,.43,.75))
