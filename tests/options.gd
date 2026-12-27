extends SceneTree
const Settings=preload("res://core/preferences.gd")
const Quest=preload("res://core/journey.gd")
const Save=preload("res://core/save_store.gd")
const Menu=preload("res://ui/pause.gd")
var g
var total:=0
var errors:=0

func _initialize()->void:call_deferred("run")

func expect(ok:bool,label:String)->void:
	total+=1
	if ok:return
	errors+=1
	push_error("OPTIONS "+label+" / "+g.panel)

func press(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func click(p:Vector2)->void:
	var e:=InputEventMouseButton.new()
	e.pressed=true
	e.button_index=MOUSE_BUTTON_LEFT
	e.position=p
	g._unhandled_input(e)

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var path:="user://check-options-"+str(Time.get_ticks_usec())
	var p=g.settings
	var before:Dictionary=g.journey.facts()
	press(KEY_ESCAPE)
	press(KEY_F1)
	click(Vector2(566,638))
	expect(g.panel=="guide" and g.menu.index==1,"guide click")
	press(KEY_ESCAPE)
	expect(g.panel=="pause","manual goes back")
	click(Menu.card(1).get_center())
	expect(g.panel=="options","open from pause")
	press(KEY_LEFT)
	press(KEY_DOWN)
	click(Vector2(817,302))
	expect(p.values==[9,5,10,1,1,1] and g.audio.mix.is_equal_approx(Vector3(.9,.5,1.)),"mix")
	for i in range(3,6):click(Vector2(624,243+i*66))
	expect(p.values==[9,5,10,0,0,0] and not g.use_focus,"switches")
	press(KEY_F3)
	expect(g.use_focus and p.values[3]==1,"F3 synchronised")
	expect(p.cursor==5,"F3 preserves selected row")
	press(KEY_UP)
	for i in range(12):p.change(g,0,-1)
	expect(p.values[0]==0 and g.audio.gain(0.)<=-80.,"min")
	p.write(path)
	var loaded:=Settings.new()
	loaded.read(path)
	expect(loaded.values==p.values and not p.failed,"settings persisted")
	var bad:=ConfigFile.new()
	bad.set_value("preferences","1",77)
	bad.set_value("preferences","3",[])
	bad.save(path)
	loaded=Settings.new()
	loaded.read(path)
	expect(loaded.values==Settings.DEFAULTS,"bad values")
	DirAccess.remove_absolute(path)
	click(Menu.BACK.get_center())
	expect(g.panel=="pause","return")
	g.watch.active=true
	press(KEY_R)
	expect(g.panel=="pause" and g.journey.facts()==before,"block reset during defense")
	g.watch.active=false
	click(Menu.card(3).get_center())
	click(Vector2(740,552))
	expect(g.panel=="reset" and g.journey.facts()==before,"gap")
	click(Menu.CANCEL.get_center())
	expect(g.panel=="" and g.journey.facts()==before,"cancel")
	press(KEY_F1)
	press(KEY_ESCAPE)
	expect(g.panel=="","manual opened directly")
	g.journey.write_failed=true
	g.request_exit()
	expect(g.panel=="pause" and g.journey.write_failed,"do not close on failure")
	g.journey.write_failed=false
	press(KEY_R)
	var original=g.journey
	click(Menu.RESET.get_center())
	expect(original!=g.journey and g.panel=="" and g.journey.test_mode and p==g.settings,"separate preferences")
	var q:=Quest.new()
	q.stage=4
	q.lamp="bridge"
	expect(Save.write(q,path),"original")
	var fresh:=Quest.new()
	fresh.serial=q.serial
	fresh.primary_ok=true
	expect(Save.restart(fresh,path) and fresh.serial==q.serial+1,"restart")
	expect(Save.read(path+".bak").stage==4 and Save.read(path).stage==0,"keep previous journey")
	expect(not Save.restart(q,path),"bad restart")
	var dir:=ProjectSettings.globalize_path(path+".restart")
	expect(DirAccess.make_dir_absolute(dir)==OK,"simulate blocked destination")
	expect(not Save.restart(Quest.new(),path),"blocked")
	var safe:=Quest.new()
	expect(Save.load_best(safe,path) and safe.serial==2 and safe.stage==0,"blocked file ignored")
	DirAccess.remove_absolute(dir)
	for suffix in ["",".bak",".restart.new",".restart"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
	print("OPTIONS / ",total," checks / ",errors," failures")
	quit(int(errors>0))
