extends "res://tests/fieldview.gd"
## Motion review in seeded arenas. Gameplay advances with the normal physics
## clock. Only scene changes, starting conditions and inputs are scripted.
var tick:=0
var parried:=false
func run(game:Node)->void:
	g=game
	provision()
	g._visit("pump",Vector2(1.,-2.44),true)
	g.journey.field.seconds=156.
	g.hero.face=Vector2.LEFT
	g.cinematic=true
	go(.21,-2.44,2)
	g.hero.face=Vector2.LEFT

func _physics_process(_dt:float)->void:
	tick+=1
	if tick<219:
		if g.drone:
			if g.sentry.mode==2 and g.sentry.timer<.20 and not parried:
				key(KEY_Q)
				parried=true
			if g.sentry.mode==3 and g.strike_cool<=0.:key(KEY_J)
		elif tick<137:
			if tick==103:Input.action_press("ui_right")
			if tick==128:key(KEY_SPACE)
		if tick==137:Input.action_release("ui_right")
		if tick==145:
			g._visit("forest",Vector2(-4.16,-6.41),true)
			go(-4.16,-6.41,1)
		if tick in [152,167,182,197]:key(KEY_K)
	if tick==219:
		g.journey.log.marked.erase("guardian")
		g.journey.log.marked.erase("bypass")
		g._visit("dam",Vector2(-.26,2.),true)
		go(-.26,2.,1)
		g.hero.face=Vector2.RIGHT
		g.cinematic=false
	if tick in [245,258,271] or tick in [313,326,339,352]:
		key(KEY_J)
	if tick==296:key(KEY_Q)
	if tick in [365,379,393]:key(KEY_K)
	if tick==423:
		g._visit("sanctum",Vector2(-1.33,2.23),true)
		go(-1.33,2.23,0)
		g.hero.face=Vector2.RIGHT
		g.cinematic=false
	if tick in [447,462,478]:key(KEY_K)
	if tick==490:Input.action_press("ui_left")
	if tick==495:key(KEY_SPACE)
	if tick==503:Input.action_release("ui_left")
	if tick==508:
		g.health=1
		g.invincible=0.
	if tick==571:Input.action_press("ui_right")
	if tick==610:Input.action_release("ui_right")
	if tick==662:
		print("COMBAT REEL    ",g.panel,"   guard test ",parried,"     hp ",g.health)
		g.set_physics_process(false)
		g.audio.queue_free()
	if tick==681:get_tree().quit()
