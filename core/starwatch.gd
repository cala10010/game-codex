extends RefCounted
## Plate positions stay fixed so that a player can identify a star by its neighbours.
const STARS:=[Vector2(335,300),Vector2(492,398),Vector2(676,238),Vector2(846,345),Vector2(1098,271)]
const COLORS:=["ffbd75","a0ecff","ffbd75","a0ecff","fff4c0"]
const PAIRS:=[true,false,false,true,false]
const KEYS:=["sky_pair","sky_wick","sky_rain"]
const TARGETS:=[3,2,1]
const CLUES:=["找两颗挨在一起的蓝星。小的那颗，亮得慢一点。","找那颗落单的橙星。它比双星高。","最后，找左下方那颗蓝星。它身边没有伴。"]
const NAMES:=["渡口双星","灯芯","雨眼"]
const NOTES:=["两颗星绕着转。老领航员等它们分开，才肯带船穿过碎石带。","橙光里夹着一长两短的闪烁。那是七号以前的引航灯，还在报平安。","蓝星前飘过一串亮点。放大了看，原来是引水驳撒出来的冰。"]
var active:=false
var cursor:=0
var message:=""

func next(log)->int:
	for i in KEYS.size():
		if not log.done(KEYS[i]):return i
	return KEYS.size()

func toggle()->void:
	active=not active
	message=""

func key(g,k:int)->void:
	var log=g.journey.log
	if k in [KEY_A,KEY_LEFT,KEY_UP,KEY_W,KEY_D,KEY_RIGHT,KEY_DOWN,KEY_S]:
		cursor=posmod(cursor+(-1 if k in [KEY_A,KEY_LEFT,KEY_UP,KEY_W] else 1),STARS.size())
		message=""
		g.audio.chime("tick")
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
		var i:=TARGETS.find(cursor)
		if i>=0 and log.done(KEYS[i]):
			message=NAMES[i]+"    /    "+NOTES[i]
		elif i!=next(log):
			message="再找找，留意星光的颜色和它旁边的小星。"
			g.audio.foley("relay")
		else:
			log.mark(KEYS[i])
			if next(log)==3:log.mark("starfall")
			message=NAMES[i]+"    /    "+NOTES[i]
			g.audio.chime("found")
			g.journey.save()
