extends SceneTree
## First-day loop, including new shelter actions, paused UI and both deployments.
const Quest=preload("res://core/journey.gd")
var g
var total:=0
var errors:=0

func _initialize()->void:call_deferred("run")

func check(ok:bool,id:String)->void:
	total+=1
	if not ok:
		errors+=1
		push_error("NIGHT "+id+" / "+g.panel+" / "+g.nearby+" / "+g.notice)

func press(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func stand(x:float,z:float,id:String)->void:
	g.hero.position=g.at(Vector2(x,z))
	g._update_targets()
	check(g.site.can_stand(g.hero.position) and g.nearby==id,"approach "+id)

func act(x:float,z:float,id:String)->void:
	stand(x,z,id)
	press(KEY_E)

func copy(q)->Variant:
	var result:=Quest.new()
	result.test_mode=true
	check(result.read_facts(JSON.parse_string(JSON.stringify(q.facts()))),"roundtrip")
	return result

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	q.accept()
	g._visit("pump")
	var start:Vector3=g.hero.position
	for x in g.Site.Strand.STAIRS:
		g.hero.position=g.at(Vector2(x,5.62))
		g._move(Vector3.BACK*4.73)
		check(absf(g.hero.position.z-10.35)<.01 and is_equal_approx(g.hero.position.y-.022,g.Site.Strand.LEVEL),"descend")
		g._move(Vector3.FORWARD*4.73)
		check(absf(g.hero.position.z-5.62)<.01 and is_zero_approx(g.hero.position.y-.022),"return")
	g.hero.position=g.at(Vector2(-3.6,15.61))
	g._move(Vector3.RIGHT*3.16)
	check(absf(g.hero.position.x+.44)<.01 and is_equal_approx(g.hero.position.y-.022,g.Site.Strand.LEVEL+.036),"on deck")
	g._move(Vector3.RIGHT*3.)
	check(absf(g.hero.position.x-2.56)<.01 and is_equal_approx(g.hero.position.y-.022,g.Site.Strand.LEVEL),"cross")
	g._move(Vector3.LEFT*6.16)
	check(absf(g.hero.position.x+3.6)<.01,"west bank")
	g.hero.position=start
	var s=q.shift
	var f=q.field
	var v2:Dictionary=q.facts()
	v2.version=2
	v2.erase("shift")
	var old:=Quest.new()
	check(old.read_facts(v2) and not old.shift.stove and old.shift.tank==2.,"migration")
	var base:Dictionary=q.facts()
	for bad in [{"tank":12},{"rain":[]},{"seed":1e7},{"work":2},{"step":1},{"stove":2},{"flask":.5},{"soak":-1}]:
		var save:Dictionary=base.duplicate(true)
		save.shift.merge(bad,true)
		check(not q.read_facts(save) and q.facts()==base,"transaction "+str(bad))
	act(-5.42,15.61,"river_stove")
	var before:Dictionary=f.bag.duplicate()
	press(KEY_E)
	check(g.panel=="shore" and not s.stove and before==f.bag,"not enough")
	var t:float=f.seconds
	g._physics_process(3.)
	check(f.seconds==t,"freeze clock")
	press(KEY_DOWN)
	press(KEY_E)
	check(g.menu.focus=="p13" and g.target_id=="p13","find salvage")
	act(-12.1,11.57,"p13")
	check(f.bag.alloy==5,"castings")
	act(-5.42,15.61,"river_stove")
	press(KEY_ESCAPE)
	check(not s.stove and f.bag.alloy==5,"cancel work")
	press(KEY_B)
	press(KEY_E)
	check(s.stove and f.bag.alloy==2 and f.bag.cell==0 and g.panel=="","stove")
	s.soak=92.
	f.heat=7.
	g.environment(5.)
	check(s.soak==0. and f.heat>60. and f.safe,"radiant heat")
	act(9.51,15.02,"rain_tank")
	press(KEY_E)
	check(s.flask>=2 and s.tank<1.,"fill")
	act(6.65,13.13,"steps_garden")
	press(KEY_E)
	check(s.growth(f.seconds)==55 and f.bag.fruit==0,"plant")
	var saved=copy(q)
	g.journey=saved
	g._visit("port")
	g.environment(23.)
	g._visit("pump")
	q=g.journey
	f=q.field
	s=q.shift
	check(s.stove and s.growth(f.seconds)==32 and s.tank>0.,"return")
	act(6.65,13.13,"steps_garden")
	press(KEY_E)
	check(s.harvests==0 and s.growth(f.seconds)>0,"too early")
	act(-7.07,14.52,"river_hut")
	press(KEY_E)
	check(s.sleeps==1 and f.clock_text()=="06:42" and s.growth(f.seconds)==0,"sleep through harvest")
	act(6.45,13.01,"steps_garden")
	press(KEY_E)
	check(s.harvests==1 and f.bag.fruit==4 and s.growth(f.seconds)<0,"pick")
	s.perform(g,"pick")
	check(f.bag.fruit==4 and s.harvests==1,"cannot pick twice")
	act(-4.12,15.17,"river_stove")
	press(KEY_E)
	check(s.meals==1 and f.bag.fruit==3 and f.bag.meal==3,"cook")
	f.food=22.
	press(KEY_H)
	check(f.bag.meal==2 and f.food>=77.,"eat")
	g.hero.position=g.at(Vector2(0.,4.))
	g.anim_time=6.11
	g.invincible=0.
	g._physics_process(.02)
	check(s.soak>=99. and g.health==4,"flood")
	g.health=1
	g.invincible=0.
	g._hurt(false)
	check(g.panel=="down","rescue")
	g._advance()
	check(s.soak==0. and s.stove and s.harvests==1,"keep camp")
	act(12.65,.8,"wreck")
	press(KEY_E)
	check(q.stage==1 and g.salvage.bump>0.,"locked")
	press(KEY_W)
	press(KEY_F)
	press(KEY_ESCAPE)
	check(q.stage==1 and g.panel=="","abort after one catch")
	press(KEY_E)
	check(g.salvage.closed==[false,false],"reset clamps")
	press(KEY_F)
	press(KEY_F)
	check(q.stage==2 and not g.site.mechanism.cell.visible,"retrieve")
	while g.panel=="chat":press(KEY_E)
	for lamp in ["bridge","roof"]:
		g.journey=copy(q)
		g._visit("pump")
		g._interact(lamp)
		press(KEY_ESCAPE)
		check(g.journey.lamp=="" and g.panel=="","cancel "+lamp)
		g._interact(lamp)
		press(KEY_E)
		var m=g.site.mechanism
		g._physics_process(2.13)
		check(g.panel=="ignition" and (m.ship.visible if lamp=="roof" else m.arms[0][0].position.x< -3.7),"during "+lamp)
		if lamp=="roof":press(KEY_ESCAPE)
		else:g._physics_process(3.)
		check(g.panel=="" and not g.journey.build(lamp) and m.time==m.TIMER,"settle")
		g.journey=copy(g.journey)
		g._visit("pump")
		check(g.site.can_stand(g.at(Vector2(0.,.67)))==(lamp=="bridge") and not g.site.mechanism.cell.visible,"reload "+lamp)
		await process_frame
	print("NIGHT / ",total," checks / ",errors," failures")
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)
