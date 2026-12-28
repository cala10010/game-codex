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
# Repeat the guide lights by ear or by sight. Only the first clear pays.
var pattern:Array[int]=[]
var elapsed:=0.
var matched:=0
const BEAT:=.82

func flashing()->int:
	if pattern.is_empty() or elapsed>=pattern.size()*BEAT:return -1
	return pattern[int(elapsed/BEAT)] if fmod(elapsed,BEAT)<.56 else -1

func advance(g,dt:float)->void:
	if pattern.is_empty() or elapsed>=pattern.size()*BEAT:return
	var old:=flashing()
	elapsed+=dt
	var light:=flashing()
	if light>=0 and light!=old:g.audio.foley("relay",.84+.14*light)
	if elapsed>=pattern.size()*BEAT:message="轮到你了。按刚才的顺序点亮四颗星。"

func start(g)->void:
	pattern.clear()
	var choices:=[0,1,2,3,4]
	choices.shuffle()
	for i in 4:pattern.append(choices[i])
	replay(g)

func replay(g)->void:
	elapsed=0.
	matched=0
	message="记住亮起的顺序，等最后一颗熄灭。"
	g.audio.foley("relay",.84+.14*pattern[0])

func echo(g)->void:
	if elapsed<pattern.size()*BEAT:return
	if cursor!=pattern[matched]:
		replay(g)
		message="这颗早了一拍。看，再来一遍。"
		return
	matched+=1
	g.audio.foley("relay",.84+.14*cursor)
	message="接上了！    %d / 4"%matched
	if matched<4:return
	pattern.clear()
	g.audio.chime("found")
	message="四盏灯都亮了。窗外那艘小船也跟着闪了四下。"
	var q=g.journey
	if q.log.done("star_chime"):return
	if q.field.bag.glass>q.field.BAG_LIMIT-2:
		message="回声晶放不下了。腾出两个空位再来接灯。"
		return
	q.log.mark("star_chime")
	q.field.give({"glass":2})
	message="引航员往托盘里放了两枚回声晶。「拿去试枪吧。」"
	q.save()

var active:=false
var cursor:=0
var message:=""

func next(log)->int:
	for i in KEYS.size():
		if not log.done(KEYS[i]):return i
	return KEYS.size()

func toggle()->void:
	pattern.clear()
	active=not active
	message=""

func key(g,k:int)->void:
	var log=g.journey.log
	if k==KEY_R and log.done("starfall"):
		if pattern.is_empty():start(g)
		else:replay(g)
		return
	if k in [KEY_A,KEY_LEFT,KEY_UP,KEY_W,KEY_D,KEY_RIGHT,KEY_DOWN,KEY_S]:
		cursor=posmod(cursor+(-1 if k in [KEY_A,KEY_LEFT,KEY_UP,KEY_W] else 1),STARS.size())
		if pattern.is_empty():message=""
		g.audio.chime("tick")
	elif k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
		if not pattern.is_empty():
			echo(g)
			return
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
