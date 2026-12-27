extends SceneTree
## Guidance and the chart use one walkable path, in both pump layouts.
var g
var lit
var errors:=0
var total:=0

func _initialize()->void:call_deferred("run")

func expect(ok:bool,label:String)->void:
	total+=1
	if ok:return
	errors+=1
	push_error("WAYLIGHT "+label)

func press(k:int)->void:
	var key:=InputEventKey.new()
	key.keycode=k
	key.pressed=true
	g._unhandled_input(key)

func walk(pos:Vector2)->void:
	g.hero.position=g.at(pos)
	g.anim_time+=.15
	g._update_targets()
	lit._process(0.)

func check_route(id:String)->void:
	g.menu.focus=id
	g._update_targets()
	lit._process(0.)
	expect(lit.visible and lit.target==id and lit.remaining>1.,"path to "+id)
	var markers:=0
	for mark in lit.sparks:
		if not mark.visible:continue
		markers+=1
		expect(mark.layers & g.survey.camera.cull_mask==0 and g.site.can_stand(mark.position),"on ground, hidden on survey")
	expect(markers>0,"visible markers")
	var way:PackedVector2Array=lit.route
	var rev:int=lit.revision
	for point in way:
		walk(point)
		if g.nearby==id:break
	expect(g.nearby==id and lit.target=="" and not lit.visible,"finish "+id)
	expect(rev==g.menu.path.revision,"no replanning on path")

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	lit=g.waylights
	expect(not lit.visible and lit.target=="","quiet until pinned")
	press(KEY_V)
	g.menu.index=g.menu.locators.find("xiaoye")
	press(KEY_E)
	var path=g.menu.path
	var rev:int=path.revision
	for i in range(40):g._update_targets()
	expect(lit.target=="xiaoye" and lit.revision==rev and path.revision==rev,"idle")
	press(KEY_V)
	press(KEY_UP)
	lit._process(0.)
	expect(not lit.visible,"no sparkles across map")
	press(KEY_ESCAPE)
	walk(Vector2(2.24,4.26))
	expect(lit.target=="xiaoye" and lit.revision>rev and lit.route[0].distance_to(Vector2(2.24,4.26))<.001,"detour")
	press(KEY_F2)
	lit._process(0.)
	expect(not lit.visible,"hide HUD")
	press(KEY_F2)
	check_route("xiaoye")
	check_route("quay_scope")
	g.journey.accept()
	g._visit("pump")
	expect(lit.target=="","clear after travel")
	check_route("wreck")
	expect(not path.crosses_floodway,"dry walking route")
	check_route("steps_garden")
	check_route("river_stove")
	walk(Vector2(-4.3,3.68))
	g.menu.focus="wreck"
	g.flood=3.82
	walk(Vector2(-4.3,3.68))
	expect(path.crosses_floodway and lit.waiting,"early warning")
	for mark in lit.sparks:
		if mark.visible:expect(mark.position.x<=-2.35,"no lights leading into water")
	walk(Vector2(-.47,4.43))
	expect(not lit.waiting,"walk out without waiting")
	walk(Vector2(-4.3,3.68))
	g.flood=.14
	walk(Vector2(-4.3,3.68))
	expect(not lit.waiting,"reopen")
	var prev:int=path.site_id
	g.journey.lamp="bridge"
	g._visit("pump")
	check_route("wreck")
	expect(prev!=path.site_id and not path.crosses_floodway,"fresh map")
	var bridge:=false
	for point in path.points:
		if absf(point.x)<1. and g.Site.Intake.BRIDGE.has_point(point):bridge=true
	expect(bridge,"prefer repaired bridge")
	print("WAYLIGHTS: ",total," checks / ",errors," failures")
	quit(int(errors>0))
