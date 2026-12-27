extends SceneTree
## Track one passage from the scenery, through the telescope, to the receiver.
var g
var errors:=0
var checks:=0

func _initialize()->void:call_deferred("run")

func expect(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	errors+=1
	push_error("ORBIT "+label)

func press(code:int)->void:
	var event:=InputEventKey.new()
	event.pressed=true
	event.keycode=code
	g._unhandled_input(event)

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	var orbit=g.orbit
	var craft=g.orbit.ship
	expect(craft.visible and (g.survey.camera.cull_mask & craft.layers)==0,"off survey")
	for moment in [0.,120.,240.,360.,480.]:
		q.field.seconds=moment
		g.environment(0.)
		expect(is_equal_approx(orbit.light.x,q.field.sunlight()) and orbit.light.w==1.,"light")
		expect(orbit.light.z<=1. and orbit.light.z>=0.,"dusk")
		if moment==360.:expect(orbit.light.y<0.,"west")
		if moment==120.:expect(orbit.light.y>0.,"east")
	g.hero.position=g.at(Vector2(-3.22,-13.28))
	g._update_targets()
	expect(g.nearby=="quay_scope","reach")
	var data:Dictionary=q.facts()
	data.shift.erase("last_call")
	data.shift.sighting="barge"
	var loaded:=preload("res://core/journey.gd").new()
	expect(loaded.read_facts(data) and loaded.shift.last_call==-1.,"legacy")
	data.shift.last_call=q.field.seconds+1.
	expect(not loaded.read_facts(data),"future")
	data.shift.last_call=false
	expect(not loaded.read_facts(data),"bool")
	for i in 3:
		press(KEY_E)
		if i!=0:press(KEY_RIGHT)
		press(KEY_E)
		press(KEY_ESCAPE)
		g._camera(1.,true)
		expect(orbit.current==i and q.shift.frames==i+1,"hailed craft")
		expect(loaded.read_facts(JSON.parse_string(JSON.stringify(q.facts()))) and loaded.shift.last_call==q.field.seconds,"save call")
		var x:float=craft.position.x
		expect(absf(x)<g.camera.size*.65,"in sight")
		g.environment(2.)
		g._camera(1.,true)
		expect(craft.position.x>x,"bow leads")
		press(KEY_E)
		press(KEY_E)
		expect(q.shift.frames==i+1 and q.shift.last_call<q.field.seconds,"no duplicate")
		var p:Vector3=craft.position
		g._physics_process(20.)
		press(KEY_ESCAPE)
		g._camera(1.,true)
		expect(craft.position==p,"freeze")
		g.environment(orbit.PERIOD)
		g._camera(1.,true)
		expect(orbit.current==(i+1)%3,"rotation")
		press(KEY_E)
		press(KEY_E)
		press(KEY_ESCAPE)
		g._camera(1.,true)
		expect(orbit.current==i and q.shift.frames==i+1,"return without duplicate")
	g._visit("pump")
	expect(not craft.visible and orbit.light==Vector4.ZERO,"clear")
	g._visit("port")
	expect(craft.visible and orbit.current==2 and orbit.light.w==1.,"restore")
	g._interact("receiver")
	expect(g.pages[0][1]==g.gigs.ECHO[2],"reply")
	print("ORBIT / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
