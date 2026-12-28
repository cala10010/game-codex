extends SceneTree
const Page=preload("res://ui/jobs.gd")
const Pick=preload("res://ui/salvage.gd")
const Quest=preload("res://core/journey.gd")
var g
var count:=0
var errors:=0
func _initialize()->void:call_deferred("run")
func check(ok:bool,msg:String)->void:
	count+=1
	if not ok:
		errors+=1
		push_error(msg+" "+g.panel)
func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func click(r:Rect2)->void:
	var e:=InputEventMouseButton.new()
	e.pressed=true
	e.position=r.get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	g._unhandled_input(e)
func finish()->void:
	for i in 12:
		if g.panel!="chat":return
		key(KEY_E)
	check(false,"loop")
func snap(id:String)->void:
	if "--shots" not in OS.get_cmdline_user_args():return
	g._camera(1.,true)
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(OS.get_environment("BEACON_SHOTS").path_join(id+".png"))
func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	for lamp in ["roof","bridge"]:
		var q:=Quest.new()
		q.test_mode=true
		g.journey=q
		q.accept()
		g._visit("pump")
		check(q.salvage(),"salvage")
		g._visit("pump",Vector2(8.5,1.))
		g._interact(lamp)
		click(Pick.CANCEL)
		check(g.panel=="" and q.lamp=="","cancel")
		g._interact(lamp)
		await snap("choice-"+lamp)
		click(Pick.INSTALL)
		check(q.lamp==lamp and g.panel=="ignition","install")
		key(KEY_E)
		g._visit("port",Vector2(-3.45,2.14))
		g._interact("aya")
		finish()
		check(g.panel=="ending" and q.stage==4,"ending")
		click(Rect2(500,340,20,20))
		check(g.panel=="ending","backdrop")
		await snap("letter-"+lamp)
		if lamp=="roof":click(Page.SUPPER)
		else:key(KEY_B)
		var dest:="ahe" if lamp=="roof" else "night_board"
		check(g.panel=="" and g.target_id==dest and g.waylights.target==dest,"route "+dest)
		if lamp=="bridge":
			g._interact(dest)
			check(g.panel=="jobs","board")
			key(KEY_ESCAPE)
		g.hero.position=g.at(Vector2(-7.52,2.21))
		g.zoom=8.8
		g._update_targets()
		check(g.nearby=="ahe" and g.site.can_stand(g.hero.position),"approach")
		key(KEY_E)
		key(KEY_ESCAPE)
		check(g.site.get_node("NightSupper").visible and not q.log.done("late_meal"),"cancel supper")
		g.notice_life=0.
		await snap("supper-"+lamp)
		q.field.bag.meal=0
		key(KEY_E)
		finish()
		check(q.log.done("late_meal") and q.field.bag.meal==2 and not g.site.get_node("NightSupper").visible,"meal")
		var copy:=Quest.new()
		copy.test_mode=true
		check(copy.read_facts(JSON.parse_string(JSON.stringify(q.facts()))),"load")
		g.journey=copy
		g._visit("port")
		check(not g.site.get_node("NightSupper").visible,"no replay")
	print("HOMECOMING / ",count," checks / ",errors," failures")
	quit(int(errors>0))
