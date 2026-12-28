extends SceneTree
const Quest=preload("res://core/journey.gd")
var g
var errors:=0
var checks:=0
func _initialize()->void:call_deferred("run")

func check(ok:bool,why:String)->void:
	checks+=1
	if not ok:
		errors+=1
		push_error(why+" "+g.nearby)

func key(k:int)->void:
	var event:=InputEventKey.new()
	event.pressed=true
	event.keycode=k
	g._unhandled_input(event)

func approach(id:String)->void:
	g.hero.position=g.poi[id]+Vector3(0,0,.58)
	g._update_targets()
	check(g.nearby==id and g.site.can_stand(g.hero.position),id)
	key(KEY_E)
	check(g.panel=="chat","chat "+id)

func read_all()->void:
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
	var routes:=[["lin","su","lin"],["tang","mian","tang"]]
	for first in 2:
		g.journey=Quest.new()
		g.journey.test_mode=true
		g._visit("port")
		for index in [first,1-first]:
			for id in routes[index]:
				var before:Dictionary=g.journey.facts().duplicate(true)
				approach(id)
				key(KEY_ESCAPE)
				check(g.journey.facts()==before,"cancel")
				approach(id)
				read_all()
			check(g.site.mobile.toys[index].visible,"unlocked")
			var restored:=Quest.new()
			restored.test_mode=true
			check(restored.read_facts(JSON.parse_string(JSON.stringify(g.journey.facts()))),"load")
			g.journey=restored
			g._visit("port")
			for i in 2:check(g.site.mobile.toys[i].visible==(index!=first or i==first),"restore toy")
		approach("star_model")
		var line:String=g.pages[0][1]
		var mobile=g.site.mobile
		var start:Vector3=mobile.toys[0].position
		for i in 48:g._physics_process(1./60.)
		check(mobile.toys[0].position.distance_to(start)>.5,"wind")
		if first==1:await snap("model")
		read_all()
		approach("star_model")
		check(g.pages[0][1]!=line,"return")
		read_all()
		g.zoom=5.7
		g.notice_life=0.
		if first==1:
			await snap("gallery")
			key(KEY_TAB)
			g.menu.index=9
			await snap("log")
			key(KEY_ESCAPE)
		var phase:float=mobile.phase
		key(KEY_ESCAPE)
		g._physics_process(.4)
		check(mobile.phase==phase,"paused")
		key(KEY_ESCAPE)
	print("PAPER / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
