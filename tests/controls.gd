extends SceneTree
## Test pointer hit areas, camera correspondence and actual errand hand-offs.
const Quest=preload("res://core/journey.gd")
const Maps=preload("res://ui/maps.gd")
var g
var total:=0
var errors:=0


func _initialize()->void:call_deferred("run")


func check(ok:bool,id:String)->void:
	total+=1
	if not ok:
		errors+=1
		push_error("CONTROL "+id+" / "+g.panel+" / "+g.nearby+" / "+g.notice)


func press(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)


func click(p:Vector2,button:=1)->void:
	var e:=InputEventMouseButton.new()
	e.position=p
	e.button_index=button
	e.pressed=true
	g._unhandled_input(e)


func finish_chat()->void:
	for i in range(10):
		if g.panel!="chat":return
		press(KEY_E)
	check(false,"conversation stuck")


func approach(id:String,offset:=Vector3(0.,0.,.73))->void:
	g.hero.position=g.poi[id]+offset
	g._update_targets()
	check(g.nearby==id and g.site.can_stand(g.hero.position),"reach "+id)
	press(KEY_E)


func copy_save()->Variant:
	var q:=Quest.new()
	q.test_mode=true
	check(q.read_facts(JSON.parse_string(JSON.stringify(g.journey.facts()))),"restore during errand")
	return q


func map_click(id:String)->void:
	press(KEY_V)
	var p:Vector3=g.poi[id]
	var loc:=Maps.projected(g,Vector2(p.x,p.z))
	var actual:Vector2=g.survey.camera.unproject_position(p)+g.survey.FRAME.position
	check(actual.distance_to(loc)<.75 and g.survey.FRAME.has_point(loc),"registration "+str([id,actual,loc]))
	click(loc)
	check(g.panel=="map" and g.menu.locators[g.menu.index]==id,"pick "+id)
	check(g.menu.path.points.size()>=2,"preview "+id)
	click(loc)
	check(g.panel=="" and g.menu.focus==id,"follow "+id)
	g.menu.focus=""


func pagination()->void:
	var m=g.menu
	press(KEY_V)
	var p:=Vector2(1170.,162.+42.*12.)
	var expected:String=m.locators[m.first_row+12]
	var first:int=m.first_row
	click(p)
	check(g.panel=="map" and m.first_row==first,"map row stays under pointer")
	click(p)
	check(g.panel=="" and m.focus==expected and g.target_id==expected,"map row confirmation")
	press(KEY_V)
	press(KEY_PAGEDOWN)
	check(m.index>=m.first_row and m.index<m.first_row+13,"page down visible")
	press(KEY_F)
	check(m.locators[m.index]==expected,"return to pin")
	press(KEY_E)
	check(m.focus=="" and g.panel=="","unpin")
	press(KEY_TAB)
	p=Vector2(326.,645.)
	click(p)
	check(g.panel=="log" and m.index==10 and m.first_row==0,"log stays still")
	click(Vector2(326.,667.))
	check(g.panel=="log" and m.index==10,"log gutter")
	click(p)
	check(g.panel=="" and g.journey.track==g.tracker.IDS[10],"log row confirmation")
	press(KEY_TAB)
	press(KEY_PAGEDOWN)
	check(m.index==21 and m.journal==21,"journal page down")
	press(KEY_PAGEUP)
	press(KEY_E)
	check(g.journey.track=="" and g.panel=="","untrack")
	m.journal=0


func controls()->void:
	pagination()
	map_click("quay_scope")
	var f=g.journey.field
	var before:Dictionary=f.bag.duplicate()
	g.menu.open_page(g,"shop")
	click(Vector2(337,344))
	check(g.menu.index==2 and f.bag==before,"choose stock")
	click(Vector2(24,805))
	check(f.bag==before,"backdrop")
	click(Vector2(337,344))
	check(f.bag.cell==before.cell+1,"single transaction")
	press(KEY_ESCAPE)
	press(KEY_R)
	click(Vector2(1190,124))
	check(g.workbench.tab==3 and g.workbench.cursor==0,"workbench tab")
	click(Vector2(224,295))
	check(g.workbench.cursor==2,"workbench item")
	press(KEY_ESCAPE)
	press(KEY_TAB)
	click(Vector2(200,306))
	check(g.menu.index==2 and g.menu.journal==2,"journal")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	press(KEY_R)
	click(Vector2(630,452))
	check(g.panel=="reset" and g.journey.field==f,"protect profile")
	press(KEY_ESCAPE)
	g.menu.subject="aya"
	g.menu.index=1
	g.panel="choice"
	click(Vector2(52,52))
	click(Vector2(405,423))
	check(g.panel=="choice" and not g.journey.log.answers.has("aya"),"no consent on backdrop")
	press(KEY_ESCAPE)
	approach("night_board")
	check(g.panel=="chat" and g.journey.shift.work<0,"locked until return")
	finish_chat()
	g.hero.position=g.at(Vector2(-3.55,-13.22))
	g._update_targets()
	var first:String=g.nearby
	check(g.targets.size()>1,"overlap")
	press(KEY_Y)
	check(g.nearby!=first,"Y cycles")
	click(Vector2.ZERO,MOUSE_BUTTON_WHEEL_UP)
	check(g.nearby==first,"scroll back")
	approach("quay_scope")
	click(Vector2.ZERO,MOUSE_BUTTON_WHEEL_DOWN)
	click(Vector2(685,323))
	check(g.journey.shift.sighting=="gardens" and g.journey.shift.frames==1,"call")
	click(Vector2(615,380))
	check(copy_save().shift.frames==1,"deduplicate call")
	press(KEY_ESCAPE)
	approach("receiver",Vector3(0,0,.37))
	check(g.pages[0][1]==g.gigs.ECHO[1],"reply")
	finish_chat()
	approach("star_model",Vector3(0,0,.58))
	check(g.panel=="chat","star model")
	finish_chat()
	g.accord.open_panel(g,"assembly")
	click(Vector2(768,339))
	check(g.accord.cursor==1 and g.panel=="assembly","assembly preview")
	click(Vector2(768,339))
	click(Vector2(355,506))
	click(Vector2(372,548))
	check(g.accord.cursor==1 and g.panel=="ratify" and not g.journey.log.done("return_beacon"),"ratification gap")
	press(KEY_ESCAPE)
	press(KEY_ESCAPE)
	press(KEY_O)
	press(KEY_F)
	click(Vector2(820,295))
	check(g.panel=="album" and g.lens.species==1,"turn page")
	press(KEY_O)


func errand(i:int)->void:
	var q=g.journey
	var s=q.shift
	var count:int=s.rotations
	var coins:int=q.field.bag.coin
	approach("night_board")
	check(g.panel=="jobs","open jobs")
	var p:=Vector2(279,291+77*i)
	if g.gigs.index!=i:click(p)
	click(p)
	check(s.work==i and s.step==0 and g.target_id=="ship","choose "+str(i))
	check(copy_save().shift.work==i,"saved slip")
	g._interact("ship")
	check(g.destination=="pump","depart")
	g._visit("pump")
	check(g.target_id==g.gigs.target(q),"target in pump")
	match i:
		0:
			approach("river_stove")
			press(KEY_E)
			if not s.stove:
				q.field.give({"alloy":3,"cell":1})
				press(KEY_E)
			q.field.give({"fruit":2})
			approach("river_stove")
			click(Vector2(245,345))
			check(s.choice==1 and s.step==0,"choose bake")
			click(Vector2(245,345))
		1:
			approach("scope_pump",Vector3(.19,0,-.58))
			var prev:int=g.lens.count(q)
			click(Vector2(682,348))
			check(s.step==0,"miss")
			click(g.lens.subject())
			check(g.lens.developed and (g.lens.count(q)>prev or not g.lens.improved),"new or tied photo")
			press(KEY_E)
		2:
			approach("rain_tank",Vector3(-.74,0,.2))
			press(KEY_E)
			approach("steps_garden")
			press(KEY_E)
			check(s.step==0,"still growing")
			g.environment(56.)
			approach("steps_garden")
			press(KEY_E)
		3:
			approach("intake_book")
			press(KEY_ESCAPE)
			check(s.step==0,"no half rubbing")
			press(KEY_E)
			finish_chat()
			check(q.log.done("intake_book"),"original tin memory")
	check(s.step==1 and g.target_id=="ship","receipt "+str(i))
	g.journey=copy_save()
	q=g.journey
	s=q.shift
	g._visit("port")
	var who:String=g.gigs.CLIENT[i]
	check(g.target_id==who,"home "+who)
	g._interact(who)
	press(KEY_E)
	press(KEY_ESCAPE)
	check(s.step==1 and s.rotations==count and q.field.bag.coin==coins,"cancel before last line")
	g._interact(who)
	finish_chat()
	g.gigs.after(g,"night_delivery")
	check(s.step==0 and s.work==-1 and s.rotations==count+1 and q.field.bag.coin==coins+g.gigs.PRICE[i],"pay once")
	await process_frame


func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	controls()
	g.journey.accept()
	g._visit("pump")
	map_click("steps_garden")
	var fish=g.ecology.shoal
	check(fish.school.size()==5 and fish.lights.size()==12,"shoal and glow-worms")
	g.hero.position=g.at(Vector2(.48,-9.31))
	g.hero.moving=true
	g.environment(.3)
	check(fish.startle>0.,"fish scatter")
	g.hero.moving=false
	g.journey.field.seconds=435.
	g.hero.position=g.at(Vector2(.13,15.38))
	g.environment(1.5)
	check(fish.lights[0].visible and fish.startle==0.,"evening and stillness")
	press(KEY_V)
	var spot:Vector3=fish.school[0].position
	g._physics_process(1.)
	check(spot==fish.school[0].position,"school paused on map")
	press(KEY_ESCAPE)
	g._interact("wreck")
	click(Vector2(528,337))
	click(Vector2(528,337))
	check(g.salvage.closed==[true,false],"click upper clamp")
	click(Vector2(418,656))
	check(g.panel=="" and g.journey.stage==1,"click release")
	g.journey.salvage()
	g.journey.build("roof")
	g._visit("port")
	g.journey.finish()
	for i in [2,0,3,1,3,1]:await errand(i)
	approach("night_board")
	press(KEY_E)
	approach("night_board")
	press(KEY_Y)
	press(KEY_ESCAPE)
	check(g.journey.shift.work>=0,"keep slip")
	approach("night_board")
	press(KEY_Y)
	press(KEY_Y)
	check(copy_save().shift.work<0 and g.journey.shift.rotations==6,"put back slip")
	print("CONTROLS / ",total," checks / ",errors," failures")
	g.queue_free()
	await process_frame
	quit(1 if errors else 0)
