extends SceneTree
const Quest=preload("res://core/journey.gd")
const Atlas=preload("res://core/atlas.gd")
var g
var count:=0
var failed:=0
var walks:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,why:String)->void:
	count+=1
	if not ok:
		failed+=1
		if failed<=16:push_error(g.journey.zone+" / "+why)
func key(k:int)->void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._unhandled_input(e)
func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var t=g.tracker
	var q=g.journey
	var path=g.menu.path
	check(g.journal.entries(g).size()==t.IDS.size(),"ids")
	key(KEY_TAB)
	key(KEY_E)
	check(q.track=="lamp" and g.target_id=="aya","choose")
	g._interact("aya")
	while g.panel=="chat":key(KEY_E)
	check(t.flight=="pump" and g.target_id=="ship","across stations")
	key(KEY_V)
	check(g.menu.locators[g.menu.index]=="ship" and not path.points.is_empty(),"map highlights tracked waypoint")
	key(KEY_PAGEDOWN)
	key(KEY_F)
	check(g.menu.locators[g.menu.index]=="ship","return to hint")
	key(KEY_ESCAPE)
	g._interact("ship")
	check(g.destination=="pump","ship selection")
	key(KEY_ESCAPE)
	var q2:=Quest.new()
	check(q2.read_facts(JSON.parse_string(JSON.stringify(q.facts()))) and q2.track=="lamp","sticky pin")
	key(KEY_TAB)
	key(KEY_E)
	check(q.track=="","toggle")
	q.stage=4
	q.lamp="bridge"
	for flag in ["guardian","garden_ledge","garden","report","beacon","lift","manifest","address","stored","wheel","writ","empty_bowl","room","sunlight","seed","scope","return_beacon","homeland","sign_summer","sign_port","sign_zero"]:q.log.mark(flag)
	q.log.choose("memory","sealed")
	q.log.choose("mandate","open")
	q.kit.owned.lens=true
	q.kit.slots.suit="lens"
	q.field.seconds=436.
	for zone in Atlas.ARRIVALS:
		g._visit(zone)
		for dest in Atlas.ARRIVALS:
			if dest==zone:continue
			var via:Array=t.plan(q,dest)
			check(not via.is_empty() and via[0][0] in g.poi and via.back()[1]==dest,"routing "+dest)
		var start:=Time.get_ticks_msec()
		path.rebuild(g)
		var elapsed:=Time.get_ticks_msec()-start
		for id in g.poi:
			walks+=1
			path.preview(g,id)
			if path.points.is_empty():
				check(false,"unreachable "+id)
				continue
			check(g.nearest_target(g.at(path.points[-1]))==id,"finish "+id)
			var valid:=true
			var original:Vector3=g.hero.position
			for i in range(1,path.points.size()):
				var p:Vector2=path.points[i]
				var prev:Vector2=path.points[i-1]
				g._move(g.at(p)-g.hero.position)
				if not g.site.can_stand(g.at(p)) or not g.site.can_stand(g.at((p+prev)*.5)):
					if valid:print(id," cut ",p," <- ",prev)
					valid=false
			check(valid,"cross obstacle "+id)
			check(g.nearest_target(g.hero.position)==id,"movement "+id)
			g.hero.position=original
		print("MAP ",zone," ",g.poi.size()," destinations, mesh ",elapsed," ms")
		await process_frame
	g._visit("wild")
	q.log.marked.erase("return_beacon")
	q.log.answers.erase("mandate")
	q.track="door"
	g._update_targets()
	check(g.target_id in ["to_ridge_path","back_bank"],"head to observatory")
	q.log.marked.erase("lift")
	g._visit("tower")
	check(t.plan(q,"haven")[0][0]=="ship","avoid broken downlift")
	q.log.marked.erase("stored")
	q.log.marked.erase("seed")
	q.log.marked.erase("guardian")
	check(t.plan(q,"gate").is_empty() and t.plan(q,"sanctum").is_empty(),"locked areas")
	q.track="wildlife"
	g._visit("dam")
	check(t.waypoint=="to_town","prerequisite before wildlife")
	g.queue_free()
	await process_frame
	print("DIRECTIONS / ",count," checks / ",failed," failures / ",walks," paths")
	quit(1 if failed else 0)
