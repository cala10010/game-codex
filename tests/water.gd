extends SceneTree
const Shift=preload("res://core/night_shift.gd")
const Quest=preload("res://core/journey.gd")
const Shore=preload("res://ui/shore.gd")
var g
var checks:=0
var errors:=0

func _initialize()->void:call_deferred("run")

func expect(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	push_error("WATER "+label)
	errors+=1

func key(k:int)->void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._unhandled_input(e)

func click(p:Vector2)->void:
	var e:=InputEventMouseButton.new()
	e.position=p
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	g._unhandled_input(e)

func run()->void:
	var s:=Shift.new()
	for t in [0.,45.,67.9,68.,83.5,135.4,136.,152.,203.82,204.,271.9,272.,360.,416.9,7100.]:
		for level in [0.,.3,.96,.9998,1.,1.99,2.04,2.999]:
			s.last_rain=t
			s.tank=level
			var n:=s.available()
			var wait:=s.next_cup(t)
			expect(wait>0 and wait<150,"forecast within two showers")
			s.refill(t+wait-1)
			expect(s.available()==n,"not yet full")
			s.refill(t+wait)
			expect(s.available()==n+1,"ready")
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	q.stage=4
	q.lamp="bridge"
	s=q.shift
	var f=q.field
	s.stove=true
	s.tank=.96
	s.work=2
	f.seconds=152.
	s.last_rain=f.seconds
	g._visit("pump",Vector2(9.51,15.02),true)
	expect(s.available()==0 and s.next_cup(f.seconds)==55,"dry to drizzle")
	expect("55" in g.objective(),"task explains water")
	key(KEY_E)
	expect(g.panel=="shore" and s.desk=="rain_tank","tank")
	key(KEY_E)
	expect(s.flask==0 and "55" in s.rows(g)[0][2] and s.water_due,"empty")
	g._physics_process(20.)
	expect(f.seconds==152. and s.tank==.96,"menu freezes")
	click(Shore.EXIT.get_center())
	expect(g.panel=="","return")
	g.environment(40.)
	var copy:=Quest.new()
	copy.test_mode=true
	expect(copy.read_facts(JSON.parse_string(JSON.stringify(q.facts()))),"reload")
	expect(copy.shift.next_cup(copy.field.seconds)==15,"countdown persisted")
	g.environment(15.)
	expect(not s.water_due and s.available()==1,"ready once")
	key(KEY_E)
	key(KEY_E)
	expect(s.flask==1 and s.available()==0 and g.panel=="","take a cup")
	s.flask=3
	s.tank=2.42
	key(KEY_E)
	key(KEY_E)
	expect(s.flask==3 and s.tank==2.42 and g.panel=="shore","full bottle")
	f.food=100.
	f.heat=100.
	f.bag.meal=1
	click(Shore.EAT.get_center())
	expect(f.bag.meal==1,"full")
	f.food=25.
	click(Shore.EAT.get_center())
	expect(g.panel=="shore" and f.food==80. and f.bag.meal==0,"eat at tank")
	key(KEY_H)
	expect(f.bag.meal==0 and f.food==80.,"empty lunch box")
	key(KEY_ESCAPE)
	g._interact("river_stove")
	f.bag.meal=99
	f.bag.fruit=2
	key(KEY_E)
	expect(f.bag.fruit==2 and s.flask==3 and f.bag.meal==99,"too many meals")
	key(KEY_ESCAPE)
	g._interact("steps_garden")
	key(KEY_E)
	expect(s.flask==2 and s.growth(f.seconds)==55,"plant")
	g._interact("steps_garden")
	key(KEY_DOWN)
	key(KEY_E)
	expect(g.menu.focus=="river_hut" and g.panel=="","find rest")
	g.environment(55.)
	g._interact("steps_garden")
	f.bag.fruit=99998
	key(KEY_E)
	expect(f.bag.fruit==99998 and s.growth(f.seconds)==0 and s.step==0,"storage full")
	f.bag.fruit=0
	key(KEY_E)
	expect(f.bag.fruit==4 and s.growth(f.seconds)==-1 and s.step==1,"harvest once")
	print("WATER / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
