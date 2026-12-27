extends SceneTree
## Walk the new bypass through both arms. Inspect branch memory across a save.
const Quest=preload("res://core/journey.gd")
const Intake=preload("res://world/intake.gd")
var g
var count:=0
var errors:=0

func _initialize()->void:
	call_deferred("run")

func check(ok:bool,label:String)->void:
	count+=1
	if not ok:
		errors+=1
		push_error(label)

func key(k:int)->void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._unhandled_input(e)

func finish()->void:
	for i in range(12):
		if g.panel!="chat":return
		key(KEY_E)
	check(false,"conversation did not end")

func snap(id:String)->void:
	if DisplayServer.get_name()=="headless" or "--photos" not in OS.get_cmdline_user_args():return
	for i in range(3):await process_frame
	await RenderingServer.frame_post_draw
	var path:=OS.get_environment("BEACON_SHOTS")
	DirAccess.make_dir_recursive_absolute(path)
	root.get_texture().get_image().save_png(path+"/"+id+".png")

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	g._visit("port",Vector2(-2.75,2.6))
	g.overheard.update(g,2.1)
	check(g.overheard.who=="aya" and g.panel=="","passing greeting")
	await snap("passing")
	g._interact("aya")
	check(g.overheard.who=="","no overlapping speech")
	var opening=g.pages.front()
	key(KEY_E)
	key(KEY_UP)
	check(g.pages.front()==opening and g.transcript.is_empty(),"rewind one page")
	key(KEY_ESCAPE)
	check(q.stage==0,"cancel intro")
	g._interact("aya")
	finish()
	check(q.stage==1,"accept once")
	g._visit("pump",Vector2(-8.45,-2.85))
	for z in [-9.,-13.]:
		g.hero.position=g.at(Vector2(-8.45,-2.85))
		g._move(Vector3(0.,0.,z+2.85))
		check(is_equal_approx(g.hero.position.y,Intake.LEVEL+.022),"height")
		g._move(Vector3(16.9,0.,0.))
		check(absf(g.hero.position.x-8.45)<.02,"cross basin")
		g._move(Vector3(0.,0.,-z-2.85))
		check(g.hero.position.distance_to(g.at(Vector2(8.45,-2.85)))<.01,"descend")
	check(not g.site.can_stand(g.at(Vector2(0.,-11.))),"pool collision")
	check(not g.site.can_stand(g.at(Vector2(0.,-6.))),"spillway collision")
	g._visit("pump",Vector2(2.7,-14.01))
	g.cinematic=true
	await snap("water")
	g.cinematic=false
	check(g.nearby=="intake_book","lunch tin")
	key(KEY_E)
	key(KEY_ESCAPE)
	check(not q.log.done("intake_book"),"cancel tin")
	key(KEY_E)
	finish()
	check(q.log.done("intake_book"),"remember tin")
	key(KEY_V)
	await snap("paths")
	key(KEY_ESCAPE)
	check(q.salvage(),"salvage")
	var saved=q.facts()
	for lamp in ["roof","bridge"]:
		q=Quest.new()
		q.test_mode=true
		check(q.read_facts(saved) and q.log.done("intake_book"),"recall")
		g.journey=q
		check(q.build(lamp),"install")
		g._visit("port",Vector2(-6.7,2.41))
		g._interact("ahe")
		var length:int=g.pages.size()
		key(KEY_E)
		key(KEY_UP)
		key(KEY_ESCAPE)
		check(not q.log.done("late_meal"),"cancel meal")
		g._interact("ahe")
		key(KEY_E)
		check(g.pages[0][0]==("pilot" if lamp=="roof" else "hero"),"branch speaker")
		await snap("meal-"+lamp)
		finish()
		check(q.log.done("late_meal") and q.field.bag.meal>=2,"meal and refill")
		var copy=Quest.new()
		copy.test_mode=true
		check(copy.read_facts(q.facts()),"read with memory")
		g.journey=copy
		g._interact("ahe")
		check(g.pages.size()<length and copy.log.done("late_meal"),"no replay")
		finish()
		var old=copy.facts()
		old.journal.erase("memories")
		check(Quest.new().read_facts(old),"previous format")
	print("INTAKE / ",count," checks / ",errors," failures")
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)
