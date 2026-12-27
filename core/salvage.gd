extends RefCounted
## Two catches on the lock. No timeout. Leaving the work surface releases
## the catches. Progress is committed only by the last successful turn.
const ACCEPT := [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER]
const MARKS := [2, 4]
const STEPS := 6
var position := [0, STEPS]
var closed := [false, false]
var row := 0
var bump := 0.
var latch := 0.
var time := 0.
var assisted := false


func begin(g) -> void:
	if g.journey.stage != 1 or g.journey.zone != "pump":
		g._note("两只铜扣都松着。箱里空了。")
		return
	position = [0, STEPS]
	closed = [false, false]
	row = 0
	bump = 0.
	latch = 0.
	time = 0.
	assisted = false
	g.hero.face = Vector2(.25, -1.)
	g.notice_life = 0.
	g.panel = "tuner"
	g.audio.foley("draw")


func tick(g, dt:float) -> void:
	time += dt
	bump = maxf(0.,bump-dt)
	latch = maxf(0.,latch-dt)
	g._camera(dt)


func key(g,k:int) -> void:
	if k == KEY_ESCAPE:
		g.panel = ""
		g.audio.foley("relay",.71,-16.)
		return
	if k==KEY_F:
		assisted = true
		position[row] = MARKS[row]
		close(g)
	elif k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S,KEY_TAB]:
		if not closed[1-row]:
			row = 1-row
			bump = 0.
			g.audio.foley("switch",.78,-19.)
	elif k in [KEY_A,KEY_LEFT,KEY_RIGHT,KEY_D]:
		var shift := 1 if k==KEY_D or k==KEY_RIGHT else -1
		position[row] = clampi(position[row]+shift,0,STEPS)
		bump = 0.
		g.audio.foley("switch",1.31 if aligned() else .87,-11.)
	elif k in ACCEPT:
		close(g)


func aligned() -> bool:
	return int(position[row]) == MARKS[row]


func close(g) -> void:
	if g.panel!="tuner":return
	if not aligned():
		bump = .63
		g.audio.foley("clang",.59,-18.)
		return
	closed[row] = true
	bump = 0.
	latch = .42
	g.audio.foley("relay",1.15,-9.)
	if not closed[1-row]:
		row = 1-row
		return
	g.panel = ""
	if not g.journey.salvage():return
	g.site.mechanism.empty_case()
	g.audio.chime("found")
	g.fixed_points = g.Places.points("pump",g.journey)
	g._update_targets()
	g._dialog(g.Story.talk("wreck",g.journey),"wreck")
