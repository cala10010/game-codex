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
	go(.21,-2.05,2)
	g.hero.face=Vector2.LEFT

func _physics_process(_dt:float)->void:
	tick+=1
	if tick<314:
		if g.drone:
			if g.sentry.mode==2 and g.sentry.timer<.265 and not parried:
				key(KEY_Q)
				parried=true
			if g.sentry.mode==3 and g.strike_cool<=0.:key(KEY_J)
		elif tick<173:
			if tick==113:Input.action_press("ui_right")
			if tick==143:key(KEY_SPACE)
		if tick==173:Input.action_release("ui_right")
		if tick==184:
			g._visit("forest",Vector2(-4.16,-6.41),true)
			go(-4.16,-6.41,1)
		if tick in [205,235,269,300]:key(KEY_K)
	if tick==314:
		g.journey.log.marked.erase("guardian")
		g.journey.log.marked.erase("bypass")
		print("Training room drone ",g.journey.won," moth ",g.journey.log.done("moth"))
		g._visit("dam",Vector2(-.47,2.93),true)
		go(-.47,2.93,1)
		g.hero.face=Vector2.RIGHT
		g.cinematic=false
	if tick in [338,363,388] or tick in [478,504,529,555]:
		key(KEY_J)
	if tick==464:key(KEY_Q)
	if tick in [586,614,642]:key(KEY_K)
	if tick==681:
		print("Training room defender ",g.journey.log.done("guardian"))
		g._visit("sanctum",Vector2(-1.33,2.23),true)
		go(-1.33,2.23,0)
		g.hero.face=Vector2.RIGHT
		g.cinematic=false
	if tick in [705,735,762]:key(KEY_K)
	if tick==827:Input.action_press("ui_left")
	if tick==829:key(KEY_SPACE)
	if tick==837:Input.action_release("ui_left")
	if tick==850:
		g.health=1
		g.invincible=0.
	if tick==931:Input.action_press("ui_right")
	if tick==983:Input.action_release("ui_right")
	if tick==1030 and g.panel=="":
			g.view_mode=1
			g.zoom=8.8
	if tick==1140:
		print("COMBAT REEL    ",g.panel,"   guard test ",parried,"     hp ",g.health)
		g.set_physics_process(false)
		g.audio.queue_free()
	if tick==1169:get_tree().quit()
