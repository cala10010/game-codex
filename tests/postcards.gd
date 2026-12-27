extends SceneTree
## Two optional audio postcards. Tests use real menu selection and chat controls.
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
	push_error("POSTCARDS "+label+" / "+g.panel+" / "+g.nearby)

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

func click(p:Vector2)->void:
	var e:=InputEventMouseButton.new()
	e.position=p
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	g._unhandled_input(e)

func collect(id:String,bit:int)->void:
	var clip:="frogs" if bit==1 else "spoons"
	var s=g.journey.shift
	var file:AudioStream=g.audio.RECORDINGS[clip]
	expect(not file.loop and absf(file.get_length()-10.)<.05,clip+" readable")
	near(id)
	press(KEY_E)
	expect(g.panel=="shore" and s.desk==id,"facility")
	click(Vector2(330,482))
	expect(g.panel=="shore" and s.choice==3,"choose")
	await snap("pick-"+clip)
	click(Vector2(330,482))
	expect(g.panel=="chat" and g.action=="save_"+clip,"preview")
	g.blocking.elapsed=5.
	click(Vector2(945,600))
	expect(g.blocking.elapsed==0. and g.transcript.is_empty(),"mouse rewind")
	press(KEY_E)
	await snap("preview-"+clip)
	press(KEY_ESCAPE)
	expect((s.recorded & bit)==0,"not collected")
	press(KEY_E)
	press(KEY_UP)
	press(KEY_E)
	finish()
	expect((s.recorded & bit)!=0 and g.target_id=="ship","return route")
	var mask:int=s.recorded
	near(id)
	press(KEY_E)
	press(KEY_UP)
	press(KEY_E)
	finish()
	expect(s.recorded==mask and s.aired==0,"no repeat")
	reload_game()
	expect(g.journey.shift.recorded==mask and g.target_id=="ship","save crossing")

func invalid()->void:
	var legacy:=Quest.new()
	var old:Dictionary=g.journey.facts()
	for k in ["recorded","aired"]:old.shift.erase(k)
	expect(legacy.read_facts(old) and legacy.shift.listened,"old save")
	var before:Dictionary=legacy.facts()
	for patch in [{"recorded":-1},{"recorded":1.5},{"recorded":true},{"recorded":4},{"recorded":1,"listened":false},{"recorded":2,"stove":false},{"recorded":1,"aired":2},{"aired":-1},{"aired":"0"},{"aired":1},{"aired":false}]:
		var broken:=before.duplicate(true)
		broken.shift.merge(patch,true)
		expect(not legacy.read_facts(broken) and legacy.facts()==before,"atomic rollback "+str(patch))

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args():
		shots=OS.get_environment("BEACON_SHOTS")
		if shots!="":DirAccess.make_dir_recursive_absolute(shots)
	var q=g.journey
	q.stage=4
	q.lamp="roof"
	q.shift.rotations=4
	q.shift.stamps=15
	q.shift.tape="rain"
	q.shift.stove=true
	q.field.seconds=557.
	g._visit("pump")
	near("river_hut")
	press(KEY_E)
	expect(q.shift.rows(g).size()==3,"before radio")
	press(KEY_ESCAPE)
	q.shift.listened=true
	invalid()
	var before:Dictionary=q.field.bag.duplicate()
	await collect("river_stove",2)
	await collect("river_hut",1)
	g._visit("port")
	for bit in [1,2]:
		var s=g.journey.shift
		var clip:="frogs" if bit==1 else "spoons"
		expect(g.target_id=="receiver","to radio")
		near("receiver")
		press(KEY_E)
		expect(g.action=="air_"+clip,"air")
		for t in 36:g._physics_process(1./60.)
		expect(g.nearby=="receiver" and g.site.can_stand(g.hero.position) and absf(g.hero.position.x-g.poi.receiver.x)>.75,"dial visible")
		expect(g.hero.face.x<0. and g.site.get_node("DialLight").material_override.get_shader_parameter("light_color").a>.6,"look at ready light")
		press(KEY_E)
		g.blocking.elapsed=4.
		press(KEY_R)
		expect(g.blocking.elapsed==0. and g.transcript.size()==1,"rewind")
		press(KEY_ESCAPE)
		expect((s.aired & bit)==0,"cancel send")
		reload_game()
		near("receiver")
		press(KEY_E)
		await snap("air-"+clip)
		finish()
		expect((g.journey.shift.aired & bit)!=0,"aired")
		reload_game()
	expect(g.journey.shift.aired==3 and g.gigs.target(g.journey)=="","both delivered")
	expect(g.journey.field.bag==before,"no item rewards")
	expect(g.site.get_node("DialLight").material_override.get_shader_parameter("light_color").g>.8,"broadcast light")
	g._interact("receiver")
	expect(g.action=="" and "勺子" in g.pages[1][1],"followup")
	finish()
	near("ahe")
	g.overheard.quiet(0.)
	g.overheard.update(g,.1)
	expect(g.overheard.topic=="enamel","market")
	await snap("market")
	g._interact("night_board")
	press(KEY_E)
	expect(g.journey.shift.work>=0 and g.gigs.target(g.journey)=="ship","ordinary jobs")
	g.journey.shift.aired=2
	g.journey.shift.step=1
	expect(g.gigs.target(g.journey)==g.gigs.CLIENT[g.journey.shift.work],"turn in priority")
	g._interact("receiver")
	finish()
	expect(g.journey.shift.aired==3 and g.journey.shift.step==1,"no lost errand")
	print("POSTCARDS / ",total," checks / ",errors," failures")
	quit(int(errors>0))
