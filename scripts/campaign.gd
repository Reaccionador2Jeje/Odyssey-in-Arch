extends RefCounted

const WIDTH=3220.0
const PORTAL=Vector2(3140,402)
const BOSS_ID=8
const ENEMY_X=[420,810,1000,1350,1530,1870,2310,2670]
const CHECKPOINT=Vector2(1770,409)

static func platforms(index:int, original:Array)->Array:
	var result=original.duplicate()
	result.append_array([Rect2(2140,450,640,100),Rect2(2840,450,380,100),
		Rect2(1780,320-(index%3)*20,175,20),Rect2(2040,335,170,20),
		Rect2(2290,310-(index%2)*25,185,20),Rect2(2520,340,160,20),
		Rect2(2810,320,165,20)])
	return result

static func enemy_kind(index:int, enemy_id:int)->String:
	return ["walker","shooter","hopper","shield","charge"][(index+enemy_id*3)%5]
