extends SceneTree
## Follow the actual A* route, including the repair and both ways of cooking.
const Kitchen=preload("res://core/kitchen.gd")
const Shore=preload("res://ui/shore.gd")
const Quest=preload("res://core/journey.gd")
var g
var checks:=0
var errors:=0
var shots:=""

func _initialize()->void:call_deferred("run")

func check(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	errors+=1
	push_error("KITCHEN "+label+" / "+g.nearby+" / "+g.target_id+" / "+g.panel)

func press(code:int)->void:
	var e:=InputEventKey.new()
	e.keycode=code
	e.pressed=true
	g._unhandled_input(e)

func click_supply()->void:
	var e:=InputEventMouseButton.new()
	e.position=Shore.SUPPLY.get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._unhandled_input(e)

func snap(id:String)->void:
	if shots=="":return
	g._camera(1.,true)
	for i in 5:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(id+".png"))

func walk(id:String)->void:
	g._update_targets()
	check(g.target_id==id,"guide "+id)
	if g.nearby==id:return
	var way:PackedVector2Array=g.waylights.route
	check(way.size()>1 and g.waylights.target==id,"lights "+id)
	for stop in way:
		var foot:Vector3=g.at(stop)
		check(g.site.can_stand(foot),"walkable "+str(foot))
		g.hero.position=foot
		g.anim_time+=.11
		g._update_targets()
		if g.nearby==id:break
	check(g.nearby==id,"arrive "+id)

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args():
		shots=OS.get_environment("BEACON_SHOTS")
		if shots!="":DirAccess.make_dir_recursive_absolute(shots)
	var q=g.journey
	var s=q.shift
	var f=q.field
	q.stage=4
	q.lamp="bridge"
	q.won=true
	g._visit("port")
	press(KEY_H)
	check(f.bag.meal==2 and "已经吃饱" in g.notice,"full meal")
	g._interact("night_board")
	press(KEY_E)
	check(s.work==0 and s.step==0,"accepted")
	f.bag.cell=0
	g._visit("pump")
	press(KEY_B)
	check(g.panel=="shore" and Shore.need(g)=="p14","plan parts")
	press(KEY_ESCAPE)
	f.bag.cell=1
	g._visit("pump")
	g.notice_life=0.
	await snap("repair")
	walk("p1")
	press(KEY_E)
	check(f.bag.alloy==5 and f.bag.cell==1,"salvage")
	walk("p11")
	press(KEY_E)
	check(f.bag.fruit==2,"berries")
	walk("river_stove")
	press(KEY_E)
	check(s.rows(g).size()==1 and Shore.need(g)=="","ready to build")
	click_supply()
	check(g.panel=="shore" and not s.stove,"hidden button")
	press(KEY_E)
	check(s.stove and f.bag.cell==0 and f.bag.alloy==2,"repair once")
	walk("river_stove")
	press(KEY_E)
	check(Shore.need(g)=="rain_tank","soup needs water")
	await snap("soup")
	press(KEY_DOWN)
	check(Shore.need(g)=="","bake without water")
	press(KEY_E)
	check(s.step==1 and s.meals==1 and f.bag.meal==3 and f.bag.fruit==0,"packed")
	walk("ship")
	g._visit("port")
	walk("ahe")
	press(KEY_E)
	press(KEY_E)
	press(KEY_E)
	check(s.work==-1 and s.rotations==1 and s.stamps==1 and f.bag.coin==20,"paid")
	f.bag.alloy=2
	f.bag.cell=0
	s.stove=false
	s.work=0
	f.next_harvest.clear()
	g._visit("pump",Vector2(-4.12,15.17),true)
	check(g.target_id=="p2","case by the landing")
	press(KEY_E)
	press(KEY_E)
	check("F" in s.hint and Shore.need(g)=="p14","locate case")
	await snap("case")
	press(KEY_DOWN)
	await snap("detail")
	press(KEY_UP)
	click_supply()
	check(g.menu.focus=="p14" and g.panel=="","click")
	walk("p14")
	press(KEY_E)
	check(f.can_pay(f.RECIPES.stove) and g.menu.focus=="","one box")
	walk("p11")
	press(KEY_E)
	walk("river_stove")
	press(KEY_E)
	press(KEY_E)
	f.bag.fruit=1
	press(KEY_E)
	press(KEY_F)
	check(g.menu.focus=="rain_tank","keyboard water")
	walk("rain_tank")
	press(KEY_E)
	press(KEY_E)
	check(s.flask==2 and g.menu.focus=="","filled")
	walk("river_stove")
	press(KEY_E)
	press(KEY_E)
	check(s.step==1 and s.meals==2 and f.bag.fruit==0 and s.flask==1,"soup")
	var loaded:=Quest.new()
	check(loaded.read_facts(JSON.parse_string(JSON.stringify(q.facts()))) and loaded.shift.step==1,"reload")
	for id in Kitchen.FRUIT+Kitchen.CELLS+Kitchen.SCRAP:f.next_harvest[id]=f.seconds+30.
	s.step=0
	check(Kitchen.target(q)=="river_hut","rest when bare")
	s.seed_at=f.seconds
	check(Kitchen.target(q)=="steps_garden","ripe in garden")
	s.stove=false
	f.bag.alloy=0
	check(Kitchen.target(q)=="river_hut","rest when no metal")
	f.next_harvest.erase("p6")
	check(Kitchen.target(q)=="p6","other shore")
	f.next_harvest.erase("p8")
	check(Kitchen.target(q)=="p8","north backup")
	print("KITCHEN / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
