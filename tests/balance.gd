extends SceneTree
var g
var failed:=0
func _initialize()->void:call_deferred("run")
func run()->void:
	g=load("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	for i in range(6):
		g.journey=g.Quest.new()
		var q=g.journey
		q.test_mode=true
		q.stage=4
		q.lamp="bridge"
		for k in ["guardian","lift","convoy","recital","report"]:q.log.mark(k)
		var ops:=i%3
		if ops==2:
			q.field.give({"alloy":20,"cell":10,"fiber":5})
			q.base.place(q.field,2,"solar",Vector3.ZERO)
			q.base.place(q.field,1,"turret",Vector3.ZERO)
		g._visit("bank" if i>2 else "dam")
		g.hero.position=g.at(Vector2(13.44,2.82) if i>2 else Vector2(11.46,.88))
		g._interact("patrol" if i>2 else "dispatch_panel")
		g._advance()
		var steps:=0
		var m:=0
		var k:=0
		var f=q.field
		while g.watch.active and g.panel=="" and steps<5000:
			var offset:Vector3=g.watch.target-g.hero.position
			if ops>0:
				if offset.length()>1.24:g._move(offset.normalized()*2.22/60.)
				if g.watch.hp<=g.watch.cap-3 and offset.length()<1.86 and q.field.bag.alloy>0:g._interact("repair")
				if g.health<=2 and f.bag.meal>0:g.menu.eat(g)
				if not g.encounters.mobs.is_empty():
					if g.strike_cool<=0. and not g.encounters.closest(g,2.34).is_empty():
						g._strike()
						m+=1
					if g.encounters.energy>=31. and g.encounters.gun_cool<=0. and not g.encounters.closest(g,7.8).is_empty():
						g.encounters.fire(g)
						k+=1
			g._physics_process(1./60.)
			steps+=1
		print("WATCH ",q.zone," strat=",ops," ",g.panel," wave=",g.watch.wave," secs=",snappedf(steps/60.,.01)," shield=",g.watch.hp," hp=",g.health," shots=",k," slashes=",m)
		if (ops==0 and g.panel not in ["retry","down"]) or (ops>0 and g.panel!="victory"):failed+=1
		if q.log.done("defense")!=(i<3 and g.panel=="victory"):failed+=1
		await process_frame
	g.queue_free()
	await process_frame
	print("WATCH TESTS / ",failed," failures")
	quit(1 if failed else 0)

