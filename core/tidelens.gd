extends RefCounted
## Underwater field camera. Each record stores phase, framing score and lighting.
const ZONES := ["pump", "forest", "bank"]
const SITES := ["scope_pump", "scope_forest", "scope_bank"]
const SPOTS := [Vector2(-11.92, 4.72), Vector2(-6.15, .61), Vector2(-7., 9.22)]
const FISH := ["焰尾鲤", "月铃水母", "星帆鳐"]
const LOCAL := ["泵站西岸", "萤川林南岸", "南滩营地"]
const NOTES := [
	"旧泵停了三百年。每逢泄洪，鱼群仍会排好队，等一扇早已拆掉的闸门打开。",
	"它把河面上的雨点收进伞里。等雨停了，触须才依次亮起来。",
	"胸鳍下的三枚光斑，恰好连成一条从泵站穿过森林、通往海湾的路。"
]
const SUPPLIES := [{"meal": 1, "fiber": 2}, {"spore": 2, "resin": 1}, {"glass": 2, "cell": 1}]
const CENTER := Vector2(720, 395)
var species := 0
var cursor := CENTER
var elapsed := 0.
var developed := false
var first := false
var flash := 0.
var miss := 0.
var attempts := 0
var locked := false
var night := false
var improved := false
var score := 0


func album_page(q, index: int) -> void:
	species = posmod(index, 3)
	var frame: Array = q.log.photos.get(SITES[species], [0., 0, false])
	elapsed = frame[0]
	score = frame[1]
	night = frame[2]
	developed = true
	flash = 0.


func browse(g, key: int) -> void:
	match key:
		KEY_A, KEY_LEFT, KEY_UP, KEY_W:
			album_page(g.journey, species - 1)
		KEY_D, KEY_RIGHT, KEY_DOWN, KEY_S:
			album_page(g.journey, species + 1)
		KEY_F, KEY_ESCAPE:
			g.panel = "species"
		KEY_O:
			g.panel = ""
		KEY_E, KEY_ENTER, KEY_KP_ENTER:
			if not g.journey.log.done("tidecoat"):
				track(g)
				return
		_:
			return
	g.audio.chime("tick")


func track(g) -> void:
	g.journey.track = "shoal"
	g.menu.focus = ""
	g.tracker.clear()
	g.panel = ""
	g._update_targets()
	g._note("到面摊向绫借扳手，再去弥雨星调查" if g.journey.stage == 0 else next(g.journey))
	g.journey.save()


static func count(q) -> int:
	var n := 0
	for id in SITES:
		if q.log.done(id):
			n += 1
	return n


static func goal(q) -> Array:
	for i in range(3):
		if not q.log.done(SITES[i]):
			return [ZONES[i], SITES[i], "拍摄" + FISH[i]]
	return ["port" if q.lamp != "" else "haven", "eve", "交给伊芙"]


static func next(q) -> String:
	if q.log.done("tidecoat"):
		return "已装备潮纹内衬，精准格挡回温并清除附近弹幕"
	var target := goal(q)
	var i := SITES.find(target[1])
	if i < 0:
		return "去" + ("七号面摊西南" if q.lamp != "" else "滴水镇北岸") + "找伊芙，交付三份影像"
	return "%d / 3    到%s，拍摄%s" % [count(q), LOCAL[i], FISH[i]]


static func entry(q) -> Array:
	return [
		"逆流的星光",
		q.log.done("tidecoat"),
		next(q),
		"找岸边亮着蓝灯的水下相机，三处可按任意顺序拍摄。每种首次记录都有补给。伊芙会用三份影像制作潮纹内衬。",
		goal(q)[1]
	]


func begin(g, id: String) -> void:
	species = SITES.find(id)
	night = g.journey.field.night()
	improved = false
	score = 0
	cursor = CENTER
	elapsed = 0.
	miss = 0.
	flash = 0.
	attempts = 0
	developed = false
	locked = false
	first = false
	g.panel = "tidelens"
	g.audio.chime("ui")


func subject() -> Vector2:
	var a: float = elapsed * [.69, .51, .91][species] + [-.94, 1.27, -1.18][species]
	var width: float = [375., 240., 406.][species]
	return CENTER + Vector2(sin(a) * width, sin(a * 1.67 + .65) * 107. + sin(a * 3.27) * 20.)


func rightward() -> bool:
	return cos(elapsed * [.69, .51, .91][species] + [-.94, 1.27, -1.18][species]) >= 0.


func tolerance() -> float:
	return 66. + mini(attempts, 3) * 11.


func in_focus() -> bool:
	return (subject() - cursor).length() <= tolerance()


func aim(p: Vector2) -> void:
	cursor = p.clamp(Vector2(211, 231), Vector2(1229, 559))


func update(g, dt: float) -> void:
	flash = maxf(0., flash - dt)
	miss = maxf(0., miss - dt)
	if developed:
		return
	var move: Vector3 = g._direction()
	aim(cursor + Vector2(move.x, move.z) * 510. * dt)
	elapsed += dt * (.42 if in_focus() else 1.) / (1. + .19 * mini(attempts, 3))
	var focus := in_focus()
	if focus and not locked:
		g.audio.chime("tick")
	locked = focus


func handle(g, key: int) -> void:
	var q = g.journey
	if key == KEY_ESCAPE:
		g.panel = ""
		return
	if developed and key == KEY_F and not q.log.done("tidecoat"):
		track(g)
		return
	if key not in [KEY_SPACE, KEY_E, KEY_ENTER, KEY_KP_ENTER]:
		return
	if developed:
		g.panel = ""
		return
	if not in_focus():
		if miss < .55:
			attempts += 1
			g.audio.chime("dart")
		miss = .9
		return
	developed = true
	flash = .24
	var id: String = SITES[species]
	score = clampi(100 - roundi(subject().distance_to(cursor)), 1, 100)
	improved = not q.log.photos.has(id) or score > q.log.photos[id][1]
	first = q.log.mark(id)
	if first:
		q.field.give(SUPPLIES[species])
	if improved:
		q.log.photos[id] = [elapsed, score, night]
	var errand:bool=species==0 and g.gigs.mark(g,1)
	if first or improved or errand:
		q.save()
		g._update_targets()
	g.audio.chime("found" if first else "leaf")
