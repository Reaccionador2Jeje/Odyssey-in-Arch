extends RefCounted

const WIDTH=4260.0
const PORTAL=Vector2(4180,402)
const BOSS_ID=8
const ENEMY_X=[420,820,1170,1530,1870,2450,3020,3530]
const CHECKPOINT=Vector2(1770,409)
const CHEST=Vector2(2380,410)
const BOSS_X=3930.0
# Ground spans [left, width, top], hand-authored to change the actual route.
const GROUNDS=[
 [[0,650,450],[735,540,450],[1370,700,450],[2150,520,450],[2770,530,430],[3390,870,450]],
 [[0,540,450],[635,350,415],[1080,440,375],[1610,490,450],[2190,500,450],[2790,390,400],[3260,1000,450]],
 [[0,790,450],[880,380,400],[1350,740,450],[2170,510,450],[2770,350,410],[3210,1050,450]],
 [[0,480,450],[570,360,430],[1010,560,450],[1650,460,450],[2190,530,450],[2810,490,420],[3400,860,450]],
 [[0,580,450],[675,370,410],[1135,430,380],[1645,470,450],[2200,410,450],[2700,430,420],[3220,1040,450]],
 [[0,720,450],[815,420,435],[1330,790,450],[2210,490,450],[2790,400,380],[3280,980,450]],
 [[0,440,450],[530,460,410],[1080,460,450],[1630,480,450],[2200,410,450],[2700,300,400],[3090,1170,450]],
 [[0,590,450],[680,300,405],[1070,460,450],[1620,480,450],[2190,430,450],[2710,420,390],[3220,1040,450]],
 [[0,500,450],[595,300,405],[985,325,360],[1400,200,400],[1680,450,450],[2220,420,450],[2730,280,385],[3100,1160,450]],
 [[0,770,450],[870,450,450],[1410,700,450],[2200,520,450],[2810,500,450],[3400,860,450]],
 [[0,520,450],[610,310,410],[1010,380,365],[1480,650,450],[2220,480,450],[2790,390,385],[3270,990,450]],
 [[0,560,450],[650,470,430],[1210,350,390],[1650,480,450],[2220,460,450],[2770,400,405],[3260,1000,450]]
]
# Each region has different ledges and elevation changes. All are one-way.
const LEDGES=[
 [[190,335,190],[475,280,160],[800,300,190],[1120,300,210],[1530,320,165],[1910,285,155],[2440,320,160],[2890,280,150],[3470,325,170]],
 [[160,315,170],[420,230,180],[690,250,190],[1120,235,190],[1485,300,160],[1835,285,180],[2400,325,180],[2855,245,190],[3470,265,180]],
 [[220,330,200],[500,240,200],[880,290,180],[1125,245,180],[1480,340,230],[1850,280,175],[2350,300,220],[2820,270,190],[3510,315,200]],
 [[140,330,170],[430,290,150],[665,280,180],[1070,315,200],[1510,345,135],[1930,310,165],[2460,310,200],[2870,290,190],[3570,290,170]],
 [[160,315,160],[405,225,170],[720,250,190],[1180,230,160],[1500,280,155],[1850,310,180],[2390,290,160],[2750,260,160],[3480,285,220]],
 [[180,300,175],[465,240,200],[855,295,180],[1120,275,190],[1455,305,170],[1940,270,160],[2370,320,210],[2830,230,190],[3380,280,180]],
 [[170,345,200],[420,260,130],[720,245,220],[1140,300,190],[1480,350,180],[1860,290,160],[2400,295,140],[2760,245,180],[3520,310,170]],
 [[160,330,170],[420,260,170],[715,250,190],[1130,315,160],[1450,275,200],[1880,310,180],[2380,325,200],[2760,230,190],[3490,285,170]],
 [[170,310,180],[460,255,135],[700,235,155],[1030,210,200],[1400,260,150],[1880,300,160],[2390,305,170],[2780,235,180],[3480,280,180]],
 [[160,340,210],[480,285,210],[875,325,230],[1170,270,165],[1500,320,185],[1880,290,170],[2400,320,170],[2880,280,180],[3490,330,200]],
 [[170,310,165],[450,245,130],[670,255,190],[1060,215,180],[1500,285,190],[1870,300,180],[2370,310,195],[2810,225,185],[3510,280,160]],
 [[160,320,170],[410,250,180],[740,275,180],[1250,240,160],[1530,315,170],[1900,280,180],[2390,295,200],[2810,250,180],[3500,280,210]]
]
const ENEMIES=["walker","shooter","hopper","shield","charge"]
static func ground(index:int)->Array:
	var result=[]
	for s in GROUNDS[index]:result.append(Rect2(s[0],s[2],s[1],160))
	return result
static func ledges(index:int)->Array:
	var result=[]
	for s in LEDGES[index]:
		# Keep essential routes accessible even to GNU's shorter jump.
		var y=maxf(s[1],floor_at(index,s[0]+s[2]/2.0)-148)
		result.append(Rect2(s[0],y,s[2],22))
	return result
static func platforms(index:int,_old:Array=[])->Array:
	return ground(index)+ledges(index)
static func floor_at(index:int,x:float)->float:
	for s in GROUNDS[index]:
		if x>=s[0] and x<=s[0]+s[1]:return s[2]
	return 450.0
static func stand(index:int,x:float,offset:float=22)->Vector2:
	for s in GROUNDS[index]:
		if x>s[0]+25 and x<s[0]+s[1]-25:return Vector2(x,s[2]-offset)
	var nearest=Vector2(85,428)
	for s in GROUNDS[index]:
		var candidate=clampf(x,s[0]+35,s[0]+s[1]-35)
		if absf(candidate-x)<absf(nearest.x-x):nearest=Vector2(candidate,s[2]-offset)
	return nearest
static func cages(index:int)->Array[Vector2]:
	var arr=ledges(index)
	return [Vector2(arr[0].get_center().x,arr[0].position.y-35),Vector2(arr[3].get_center().x,arr[3].position.y-35),Vector2(arr[8].get_center().x,arr[8].position.y-35)]
static func tokens(index:int)->Array[Vector2]:
	var result:Array[Vector2]=[]
	for j in range(5):
		var p=stand(index,470+j*650,67)
		for k in range(5):result.append(p+Vector2(k*21-42,-sin(k*PI/4)*43))
	for j in range(5):
		var l=ledges(index)[j+2]
		result.append(Vector2(l.get_center().x,l.position.y-45))
	return result
static func hazards(index:int)->Array[Rect2]:
	var result:Array[Rect2]=[]
	for x in [920.0+float(index%3)*35,2680.0+float(index%4)*38]:
		var p=stand(index,x,0)
		result.append(Rect2(p.x-22,p.y-16,44,16))
	return result
static func spring(index:int)->Vector2:
	return stand(index,1400+index%3*35,10)
static func moving(index:int)->Rect2:
	return Rect2(2020,330-index%3*25,115,20)
static func enemy_kind(index:int,enemy_id:int)->String:
	return ENEMIES[(index+enemy_id*3)%ENEMIES.size()]
