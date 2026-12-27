extends SceneTree
## Replay a first crossing without a player's profile or graphics driver.
const Robot=preload("res://actors/sentry.gd")
const Quest=preload("res://core/journey.gd")
var g
var checks:=0
var errors:=0

func _initialize()->void:call_deferred("run")

func verify(ok:bool,name:String)->void:
	checks+=1
	if ok:return
	errors+=1
	push_error("Sentry / "+name)

func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func advance(frames:int)->void:
	for i in frames:g._physics_process(1./60.)

func arrange()->void:
	g._visit("pump",Vector2(1.,-2.12),true)
	g.invincible=0.
	g.hero.face=Vector2.LEFT

func run()->void:
	var machine:=Node3D.new()
	var hero:=Node3D.new()
	var ai:=Robot.new()
	machine.position=Vector3(-4.,.022,-2.44)
	for v in [Vector3(-8.,.022,-2.44),Vector3(-7.39,.23,-4.71),Vector3(-4.,.022,.1)]:
		hero.position=v
		ai.update(.1,machine,hero)
		verify(ai.mode==Robot.Mode.PATROL,"no lock across rail or stairs")
	for corner in [Vector3(-7.25,.022,-3.74),Vector3(-7.25,.022,-1.10),Vector3(-1.,.022,-1.11)]:
		ai=Robot.new()
		hero.position=corner
		ai.update(.1,machine,hero)
		verify(ai.mode==Robot.Mode.LOCK and ai.touches(corner,ai.from,ai.aim),"lock reaches deck edge")
		var aim:=ai.aim
		hero.position=Vector3.ZERO
		ai.update(.5,machine,hero)
		verify(ai.aim==aim,"fixed aim")
	var a:=Vector3(-3.,.022,-2.44)
	var b:=Vector3(3.,.022,-2.44)
	for p in [a,a.lerp(b,.5),b]:
		verify(ai.touches(p+Vector3.BACK*.91,a,b),"inner edge")
		verify(not ai.touches(p+Vector3.BACK*.93,a,b),"outer edge")
	for p in [a.lerp(b,.4),b+Vector3.RIGHT*.77]:
		ai=Robot.new()
		ai.mode=Robot.Mode.CHARGE
		ai.from=a
		ai.aim=b
		ai.timer=Robot.TRAVEL
		machine.position=a
		hero.position=p
		verify(ai.update(.48,machine,hero) and ai.mode==Robot.Mode.COOL,"swept contact including last tick")
		verify(not ai.update(.04,machine,hero),"only one hit")
	machine.free()
	hero.free()
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	g.journey.accept()
	arrange()
	advance(30)
	verify(g.sentry.lane.visible and g.sentry.lane.layers==2,"projection active")
	var old:Vector3=g.drone.position
	g.refresh_scenery()
	advance(1)
	verify(g.drone.position==old and g.sentry.lane.get_parent()==g.drone,"reproject after scenery rebuild")
	var time:float=g.sentry.timer
	key(KEY_ESCAPE)
	advance(30)
	verify(g.sentry.timer==time,"pause attack")
	key(KEY_ESCAPE)
	advance(54)
	verify(g.health==4 and g.sentry.hit and not g.sentry.lane.visible,"single wound")
	arrange()
	advance(61)
	key(KEY_SPACE)
	advance(24)
	verify(g.health==5 and not g.sentry.repelled,"dash")
	arrange()
	g.journey.kit.timers.lesson=3.
	advance(71)
	verify(g.sentry.repelled and g.health==5,"crew lesson counters")
	arrange()
	advance(52)
	key(KEY_Q)
	advance(19)
	verify(g.health==5 and not g.sentry.repelled and g.motion.riposte==0.,"guard without counter")
	arrange()
	advance(61)
	key(KEY_Q)
	advance(10)
	verify(g.health==5 and g.sentry.repelled and g.motion.riposte>1.,"counter")
	verify(g.drone.position.x<g.hero.position.x and not g.sentry.lane.visible,"stop before crossing")
	key(KEY_J)
	advance(11)
	verify(g.journey.won and not is_instance_valid(g.drone),"riposte breaks the machine")
	var q:=Quest.new()
	verify(q.read_facts(g.journey.facts()) and q.won,"victory persists")
	arrange()
	verify(g.drone==null,"no duplicate salvage")
	print("SENTRY / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
