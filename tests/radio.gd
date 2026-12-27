extends SceneTree
## Replay, unfinished recordings, branch rewards and migration from v0.3.0.
const Quest=preload("res://core/journey.gd")
var g
var total:=0
var errors:=0
var shots:=""

func _initialize()->void:call_deferred("run")
func expect(ok:bool,label:String)->void:
	total+=1
	if ok:return
	errors+=1
	push_error("RADIO "+label+" / "+g.panel+" / "+g.nearby)

func snap(label:String)->void:
	if shots=="":return
	if g.panel=="chat":
		for i in 38:g._physics_process(1./60.)
	g._camera(1.,true)
	for j in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(label+".png"))

func press(k:int)->void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._unhandled_input(e)

func finish()->void:
	for i in 10:
		if g.panel!="chat":return
		press(KEY_E)
	expect(false,"stuck")

func near(id:String)->void:
	g.hero.position=g.at(Vector2(g.poi[id].x,g.poi[id].z+.68))
	g._update_targets()
	expect(g.nearby==id and g.site.can_stand(g.hero.position),"reach "+id)

func reload_game()->void:
	var loadout:=Quest.new()
	loadout.test_mode=true
	expect(loadout.read_facts(JSON.parse_string(JSON.stringify(g.journey.facts()))),"reload")
	g.journey=loadout
	g._visit(loadout.zone)

func branch(slot:int)->void:
	var q:=Quest.new()
	q.test_mode=true
	q.stage=4
	q.lamp="bridge" if slot==0 else "roof"
	q.shift.stove=true
	q.shift.sighting="gardens"
	q.shift.frames=1
	g.journey=q
	g._visit("port")
	var tape:String=["supper","rain"][slot]
	var file:AudioStream=g.audio.RECORDINGS[tape]
	expect(not file.loop and absf(file.get_length()-10.)<.05,"ten seconds once")
	for i in [1,0,3,1,2]:
		q.shift.work=i
		q.shift.step=1
		var count:int=q.shift.signatures()
		var redo:bool=q.shift.stamped(i)
		g._interact(g.gigs.CLIENT[i])
		press(KEY_E)
		press(KEY_ESCAPE)
		expect(q.shift.signatures()==count,"no half stamp")
		g._interact(g.gigs.CLIENT[i])
		if redo:expect(g.pages[0][1]!=g.gigs.REPLY[i][0],"different dialogue")
		finish()
		expect(q.shift.signatures()==count+int(not redo),"stamp once")
	expect(q.shift.rotations==5 and q.shift.stamps==15,"four authors")
	expect(g.target_id=="receiver","guide shortwave")
	if slot==0:
		g._interact("night_board")
		await snap("stamps")
		press(KEY_ESCAPE)
	near("receiver")
	press(KEY_E)
	expect(g.pages[0][1]==g.gigs.ECHO[1],"existing ship")
	press(KEY_E)
	if slot==0:await snap("call")
	finish()
	expect(g.panel=="choice" and g.menu.subject=="airtime","edit")
	press(KEY_ESCAPE)
	expect(q.shift.tape=="","back out")
	reload_game()
	near("receiver")
	press(KEY_E)
	finish()
	if slot:press(KEY_DOWN)
	await snap("pick-"+tape)
	press(KEY_E)
	expect(g.journey.shift.tape==tape,"committed")
	press(KEY_ESCAPE)
	reload_game()
	expect(g.target_id=="ship" and g.Atlas.default_route(g.journey)=="pump","board")
	g._visit("pump")
	expect(g.target_id=="shore_radio" and g.waylights.route.size()>1,"bench guide")
	near("shore_radio")
	await snap("bench-"+tape)
	press(KEY_E)
	expect(g.action=="shore_playback" and g.panel=="chat","play")
	press(KEY_UP)
	press(KEY_E)
	g.blocking.elapsed=3.
	press(KEY_R)
	expect(g.blocking.elapsed==0. and g.transcript.size()==1,"rewind without advancing")
	g.blocking.elapsed=4.
	await snap("play-"+tape)
	press(KEY_ESCAPE)
	expect(not g.journey.shift.listened,"not yet rewarded")
	reload_game()
	near("shore_radio")
	var f=g.journey.field
	var bag:Dictionary=f.bag.duplicate()
	var s=g.journey.shift
	press(KEY_E)
	finish()
	expect(s.listened and g.gigs.target(g.journey)=="" and not g.site.get_node("ShoreNote").visible,"closed")
	if slot:expect(f.bag.fruit==bag.fruit+2 and s.flask==3 and s.dry==60.,"water")
	else:expect(f.bag.meal==bag.meal+2 and f.food==100.,"supper")
	var expected:Dictionary=f.bag.duplicate()
	reload_game()
	expect(not g.site.has_node("ShoreNote"),"collected")
	near("shore_radio")
	press(KEY_E)
	finish()
	expect(g.journey.field.bag==expected and g.journey.shift.listened,"once")
	g._visit("port")
	g._interact("receiver")
	finish()
	expect(g.panel=="","cannot change")
	g._interact("night_board")
	press(KEY_E)
	expect(g.journey.shift.work>=0,"still repeatable")
	await process_frame

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args():
		shots=OS.get_environment("BEACON_SHOTS")
		if shots!="":DirAccess.make_dir_recursive_absolute(shots)
	var original:Dictionary=g.journey.facts()
	var old:Dictionary=original.duplicate(true)
	for k in ["stamps","tape","listened"]:old.shift.erase(k)
	old.stage=4
	old.lamp="bridge"
	old.shift.rotations=20
	var legacy:=Quest.new()
	expect(legacy.read_facts(old) and legacy.shift.rotations==20 and legacy.shift.stamps==0,"old v3")
	var before:Dictionary=legacy.facts()
	for bad in [{"stamps":16},{"stamps":1.3},{"stamps":true},{"stamps":15,"rotations":3},{"stamps":7,"tape":"rain"},{"stamps":15,"tape":"soda"},{"listened":1},{"listened":true}]:
		var invalid:Dictionary=before.duplicate(true)
		invalid.shift.merge(bad,true)
		expect(not legacy.read_facts(invalid) and legacy.facts()==before,"rollback "+str(bad))
	await branch(0)
	await branch(1)
	print("RADIO / ",total," checks / ",errors," failures")
	quit(int(errors>0))
