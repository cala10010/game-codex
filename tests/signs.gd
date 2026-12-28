extends SceneTree
## Exercise the camera at both approaches, with two competing destinations.
const Signs=preload("res://ui/signs.gd")
const Props=preload("res://world/props.gd")
var g
var checks:=0
var errors:=0
var shots:=""

func _initialize()->void:call_deferred("run")

func check(ok:bool,why:String)->void:
	checks+=1
	if ok:return
	errors+=1
	if errors<8:push_error("SIGNS "+why+" "+str(g.hero.position)+" "+str(g.zoom))

func place(x:float,z:float,zoom:float)->void:
	g.hero.position=g.at(Vector2(x,z))
	g.zoom=zoom
	g._camera(1.,true)
	g._update_targets()

func snap(id:String)->void:
	check(g.site.can_stand(g.hero.position),"unreachable "+id)
	if shots=="":return
	for i in 4:await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(shots.path_join(id+".png"))

func inspect()->void:
	var h=g.hud
	var signs=Signs.new()
	signs.start(h,g)
	if g.nearby!="":signs.reserve(h.Trim.prompt_rect(h,g))
	var blockers:Array=signs.taken.duplicate()
	signs.gather(h,g)
	var seen:=[]
	for item in signs.labels:
		var r:Rect2=item.rect
		check(Signs.SIDE.encloses(r),"out of bounds")
		var free:=true
		for rect in blockers:
			if rect.intersects(r):free=false
		check(free,"blocked")
		blockers.append(r)
		if item.has("speech"):continue
		check(item.id not in seen and item.id!=g.nearby,"double "+item.id)
		seen.append(item.id)
		if item.edge:check(item.bearing.length()==1. and " m" in item.label,"offscreen "+item.id)
	if g.target_id in g.poi and g.target_id!=g.nearby:check(g.target_id in seen,"missing "+g.target_id)
	if g.journey.zone=="pump" and g.journey.stage==2 and g.nearby!="roof":check("roof" in seen,"missing lamp")

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	if "--shots" in OS.get_cmdline_user_args():
		shots=OS.get_environment("BEACON_SHOTS")
		if shots!="":DirAccess.make_dir_recursive_absolute(shots)
	for id in Signs.ICONS.values():check(id in Props.PIECES or id in Props.FRAMES,id)
	for zoom in g.Scale.CAMERA:
		for x in [-21.,-8.,-5.,0.,5.,8.]:
			place(x,2.35,zoom)
			inspect()
	g.notice_life=0.
	place(0.,2.35,12.5)
	await snap("port")
	place(-4.73,1.42,8.8)
	await snap("cafe")
	g.journey.accept()
	g._visit("pump")
	g.notice_life=0.
	place(-11.,1.4,12.5)
	await snap("ferry")
	place(-7.82,3.35,8.8)
	await snap("record")
	check(g.journey.salvage(),"lamp")
	g._visit("pump")
	for id in ["bridge","roof","scope_pump","note","river_stove","rain_tank","intake_book","wreck"]:
		check(is_instance_valid(g.site.landmarks.get(id)),"no art "+id)
	for zoom in g.Scale.CAMERA:
		for z in [.55,2.9,-2.56,15.3,-12.]:
			for x in [-11.55,-8.32,-4.1,.03,4.95,6.54,7.1,8.8,10.2,12.47,14.3]:
				place(x,z,zoom)
				inspect()
	g.notice_life=0.
	place(5.,3.26,12.5)
	await snap("both")
	place(7.55,.75,5.7)
	await snap("close")
	place(14.,1.32,8.8)
	await snap("return")
	place(-8.5,3.18,12.5)
	await snap("far")
	print("SIGNS / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
