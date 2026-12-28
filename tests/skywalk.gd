extends SceneTree
var g
var failures:=0
var checks:=0

func check(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	failures+=1
	push_error(label)

func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func _initialize()->void:call_deferred("run")

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	var home=g.site
	g.hero.position=g.at(Vector2(-.62,2.35))
	g._camera(1.,true)
	check(g.camera.size<11. and is_zero_approx(g.camera.rotation.y),"straight deck")
	check(g.hero.sprite.basis.z.dot(g.camera.basis.z)>.999,"upright")
	key(KEY_F6)
	g._camera(1.,true)
	check(is_zero_approx(g.camera.rotation.y) and g.camera.size==12.5,"front view")
	key(KEY_F6)
	var valid:=true
	for p in [Vector2(-.62,-11.),Vector2(11.43,-11.),Vector2(11.43,1.41),Vector2(-.62,1.41),Vector2(-.62,2.35)]:
		var to:Vector2=p-Vector2(g.hero.position.x,g.hero.position.z)
		var steps:=ceili(to.length()/.06)
		for j in steps:
			var y:float=g.hero.position.y
			g._move(Vector3(to.x,0,to.y)/steps)
			g._camera(.027)
			if not g.site.can_stand(g.hero.position) or absf(y-g.hero.position.y)>.111:valid=false
		check(Vector2(g.hero.position.x,g.hero.position.z).distance_to(p)<.02,"blocked at "+str(g.hero.position)+" toward "+str(p))
		if p.x>10. and p.y<0.:check(g.cam_target.x>6. and g.hero.position.y>1.4,"east camera")
	check(valid and home==g.site and g.panel=="","continuous walk")
	g.hero.position=g.at(Vector2(-3.22,-13.28))
	g._update_targets()
	key(KEY_E)
	key(KEY_F)
	var sky=g.gigs.sky
	check(g.panel=="window" and sky.active,"star plate")
	key(KEY_E)
	check(sky.next(q.log)==0 and not q.kit.unlocked("twin",q.log),"miss")
	key(KEY_LEFT)
	for j in 3:
		key(KEY_LEFT)
		key(KEY_E)
		check(sky.next(q.log)==j+1,"star "+str(j))
	key(KEY_E)
	key(KEY_R)
	check(sky.pattern.size()==4 and sky.flashing()>=0,"signal")
	key(KEY_E)
	check(sky.matched==0,"no early taps")
	sky.advance(g,4.)
	sky.cursor=(sky.pattern[0]+1)%5
	key(KEY_E)
	check(sky.elapsed==0. and sky.matched==0,"repeat on miss")
	for turn in 2:
		key(KEY_R)
		sky.advance(g,4.)
		for i in sky.pattern.duplicate():
			var point:Vector2=sky.STARS[i]
			var code:int=preload("res://ui/pointer.gd").press(g,point)
			key(code)
		check(q.field.bag.glass==2 and sky.pattern.is_empty() and q.log.done("star_chime"),"first clear only")
	key(KEY_ESCAPE)
	check(q.shift.frames==0 and q.kit.unlocked("twin",q.log),"independent of calls")
	q.stage=4
	q.lamp="roof"
	for id in q.field.bag:q.field.bag[id]=30
	for id in ["twin","capacitor"]:q.kit.equip(id,q)
	var copy=preload("res://core/journey.gd").new()
	copy.test_mode=true
	check(copy.read_facts(JSON.parse_string(JSON.stringify(q.facts()))) and copy.kit.has("twin") and sky.next(copy.log)==3 and copy.log.done("star_chime"),"restore")
	g._visit("wild")
	var b=g.encounters
	var m=b.hunt.alive.den14
	check(g.site.can_stand(m.home) and g.site.can_stand(b.hunt.alive.den15.home),"comet spawns")
	g.hero.position=m.home+Vector3.RIGHT
	m.windup=.01
	m.target=g.hero.position
	b.hunt.act(g,m,.02)
	check(b.shots.size()==6,"ring")
	b.shots.clear()
	m.windup=.01
	b.hunt.act(g,m,.02)
	check(b.shots.size()==1,"dart")
	b.energy=75.
	b.discharge_gun(g)
	check(m.star==3. and m.hp==5 and b.beams.back().twin,"star primer")
	var energy:float=b.energy
	g.motion.riposte=.6
	b.slash(g)
	check(m.hp==1 and m.star==0. and b.shots.is_empty() and is_equal_approx(b.energy,energy+25.),"break and parry")
	b.slash(g)
	check(q.field.ready_in("den14")>0. and q.field.bag.glass==30,"nest drops")
	print("SKYWALK / ",checks," checks / ",failures," failures")
	quit(int(failures>0))
