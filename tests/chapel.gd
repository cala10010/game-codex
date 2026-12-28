extends SceneTree
var g
var failures:=0
var checks:=0

func check(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	failures+=1
	push_error(label)

func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func _initialize()->void:call_deferred("run")

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	var home=g.site
	g.hero.position=g.at(Vector2(-11.54,-2.05))
	g._update_targets()
	var start:Vector3=g.hero.position
	var c=g.chapel
	check(g.nearby=="chapel" and home.can_stand(start),"door")
	check(home.landmarks.chapel.material_override.get_shader_parameter("relief_enabled"),"normal map")
	key(KEY_E)
	check(g.panel=="chapel" and c.target()=="exit","threshold")
	var food:int=q.field.bag.meal
	walk("ui_up",110)
	check(c.target()=="altar" and not c.candle.visible,"approach")
	key(KEY_E)
	check(c.candle.visible and c.glow.visible and c.room.fixtures.size()==9,"lamp")
	key(KEY_E)
	check(c.room.fixtures.size()==9,"lamp count")
	walk("ui_right",96)
	check(c.target()=="book","reach ledger")
	q.field.bag.meal=q.field.BAG_LIMIT
	key(KEY_E)
	check(not q.log.done("chapel_reply"),"full inventory")
	q.field.bag.meal=food
	key(KEY_E)
	key(KEY_E)
	check(q.field.bag.meal==food+1,"single reward")
	var copy=preload("res://core/journey.gd").new()
	copy.test_mode=true
	check(copy.read_facts(JSON.parse_string(JSON.stringify(q.facts()))) and copy.log.done("chapel_reply"),"save")
	walk("ui_left",96)
	walk("ui_down",96)
	walk("ui_left",63)
	g.health=1
	var night:bool=q.field.night()
	check(c.target()=="bench","rest")
	key(KEY_E)
	check(q.field.night()!=night and g.health==q.field.max_hp(),"clock and hp")
	walk("ui_right",63)
	walk("ui_down",24)
	key(KEY_E)
	check(g.site==home and g.panel=="" and g.hero.position==start and g.sky.visible,"return")
	g.journey=copy
	key(KEY_E)
	check(g.panel=="chapel" and c.candle.visible,"revisit")
	key(KEY_ESCAPE)
	check(g.panel=="" and is_zero_approx(g.camera.rotation.y),"escape")
	print("CHAPEL / ",checks," checks / ",failures," failures")
	quit(int(failures>0))

func walk(action:String,frames:int)->void:
	Input.action_press(action)
	for i in frames:g._physics_process(1./60.)
	Input.action_release(action)
