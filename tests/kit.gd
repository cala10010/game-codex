extends SceneTree
## Input -> workshop -> combat, including persistence and cooldowns. Independent save.
const Kit=preload("res://core/loadout.gd")
const Quest=preload("res://core/journey.gd")
var g
var failures:=0
var checks:=0
func check(value:bool,label:String)->void:
	checks+=1
	if not value:
		failures+=1
		push_error("WORKSHOP: "+label)

func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func _initialize()->void:call_deferred("run")
func run()->void:
	g=load("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var q=g.journey
	var kit=q.kit
	var b=g.encounters
	var f=q.field
	var original:Dictionary=f.bag.duplicate()
	q.stage=4
	q.lamp="roof"
	key(KEY_I)
	key(KEY_R)
	check(g.panel=="rack","direct switch")
	key(KEY_E)
	check(kit.owned.is_empty() and original==f.bag,"can't pay")
	key(KEY_S)
	key(KEY_E)
	check(kit.owned.is_empty() and original==f.bag,"locked")
	key(KEY_W)
	for id in f.bag:f.bag[id]=100
	for k in Kit.NOTES:q.log.mark(k)
	for k in Kit.CREW.values():
		if k[1] in q.log.FLAGS:q.log.mark(k[1])
	q.log.mark("rain_song")
	q.log.mark("sunlight")
	q.log.choose("archive","quiet")
	q.log.choose("memory","signed")
	for page in range(3):
		for i in range(Kit.PAGES[page].size()):
			var id:String=Kit.PAGES[page][i]
			var before:Dictionary=f.bag.duplicate()
			key(KEY_E)
			check((kit.quick==id and kit.stock[id]==1) if page==2 else kit.has(id),id+" installed")
			for item in Kit.DATA[id][2]:
				check(before[item]-f.bag[item]==Kit.DATA[id][2][item],id+" price "+item)
			if page!=2:
				var balance:Dictionary=f.bag.duplicate()
				key(KEY_E)
				check(kit.has(id)==(id=="drill"),"detach "+id)
				key(KEY_E)
				check(kit.has(id) and balance==f.bag,"reuse "+id)
			key(KEY_S)
		key(KEY_D)
	key(KEY_E)
	key(KEY_R)
	check(g.panel=="" and kit.ally=="aya","connected")
	g.health=2
	key(KEY_X)
	check(g.health==4 and kit.timers.support==28.,"healing call")
	kit.equip("eve",q)
	key(KEY_X)
	check(g.health==4 and kit.timers.support==28.,"shared cooldown")
	g._visit("wild")
	check("buried" not in g.poi,"secret hidden")
	kit.equip("lens",q)
	g._update_targets()
	check("buried" in g.poi,"lens")
	kit.equip("boots",q)
	g._update_targets()
	check("buried" not in g.poi,"group change")
	var ore:int=f.bag.ore
	var mineral:=""
	for keyname in g.poi:
		if keyname.begins_with("field_ore"):
			mineral=keyname
			break
	check(mineral!="","found ore")
	g._interact(mineral)
	check(f.bag.ore==ore+2 and not mineral in g.poi,"single press drill")
	key(KEY_SPACE)
	g.dash=0.
	key(KEY_SPACE)
	check(g.dash>0. and g.motion.step_window==0. and g.dash_cool==.96,"second step")
	g.dash=0.
	key(KEY_SPACE)
	check(g.dash==0.,"no third dash")
	key(KEY_I)
	key(KEY_B)
	check(g.panel=="plan","inventory to yard")
	key(KEY_ESCAPE)
	g._visit("bank")
	kit.equip("guard",q)
	key(KEY_Q)
	check(g.motion.counter==.24,"precision guard")
	b.energy=10.
	g.motion.counter=0.
	g.invincible=0.
	var hp:int=g.health
	g._hurt()
	check(g.health==hp and b.energy==0.,"reduced drain")
	kit.equip("solar",q)
	g.health=2
	f.safe=true
	kit.update(g,12.)
	check(g.health==3,"sun armor")
	kit.quick="aid"
	key(KEY_Z)
	check(g.health==f.max_hp() and kit.stock.aid==0,"first aid")
	kit.quick="soup"
	f.heat=3.
	f.food=18.
	key(KEY_Z)
	check(f.heat==100. and f.food==100.,"soup")
	b.add(g,"ram",Vector2(-12.2,4.41),"ram",1.22,52)
	b.add(g,"ram",Vector2(-10.4,4.41),"ram",1.22,52)
	var primary:Dictionary=b.mobs[0]
	var second:Dictionary=b.mobs[1]
	b.energy=100.
	b.discharge_gun(g)
	check(primary.hp==48 and b.energy==51.,"rail")
	kit.equip("arc",q)
	b.discharge_gun(g)
	check(primary.hp==47 and second.hp==51 and b.beams.size()==3,"arc")
	b.energy=100.
	kit.equip("frost",q)
	b.discharge_gun(g)
	check(primary.chill==1.7,"frost")
	kit.quick="tonic"
	key(KEY_Z)
	b.discharge_gun(g)
	check(primary.hp==44,"tonic")
	kit.timers.tonic=0.
	b.shots.append({"pos":g.hero.position})
	kit.quick="emp"
	key(KEY_Z)
	check(primary.hp==42 and second.hp==49 and b.shots.is_empty(),"electromagnetic burst")
	b.shots.append({"pos":g.hero.position})
	for i in range(3):b.slash(g)
	check(primary.hp==37 and b.shots.is_empty(),"tidal finisher")
	kit.equip("leech",q)
	g.health=2
	for i in range(3):b.slash(g)
	check(g.health==3 and primary.hp==33,"healing finisher")
	kit.equip("ember",q)
	b.slash(g)
	check(primary.hp==31,"ember")
	kit.quick="speed"
	key(KEY_Z)
	check(kit.timers.speed==40.,"speed")
	for crew in ["xiaoye","mia","sana","eve","rian","lumi","selene"]:
		if not kit.unlocked(crew,q.log):continue
		kit.timers.support=0.
		kit.equip(crew,q)
		key(KEY_X)
		check(kit.timers.support==kit.CREW[crew][4],crew+" support")
		match crew:
			"xiaoye":check(second.chill==4.,crew+" slow")
			"mia":check(b.energy==100.,crew+" recharge")
			"sana":check(b.overdrive>0.,crew+" burst")
			"eve":check(g.health==4,crew+" cure")
			"rian":
				g.invincible=0.
				g._hurt()
				check(g.fieldcraft.echo and g.motion.riposte>0. and kit.timers.lesson==0.,crew+" auto counter")
				g.fieldcraft.echo=false
				b.energy=0.
			"lumi":check(b.energy==35.,crew+" minimum recharge")
			"selene":
				g.invincible=0.
				g._hurt()
				check(g.fieldcraft.echo and g.health==4,crew+" shield")
	var snap=JSON.parse_string(JSON.stringify(q.facts()))
	var q2:=Quest.new()
	check(q2.read_facts(snap),"save compatible")
	check(q2.kit.facts()==kit.facts(),"restored sockets and cooldowns")
	snap.kit.slots.blade="drill"
	check(not q2.read_facts(snap),"invalid slot")
	check(q2.kit.facts()==kit.facts(),"failed load is atomic")
	g.queue_free()
	await process_frame
	print("WORKSHOP / ",checks," checks / ",failures," failures")
	quit(1 if failures else 0)

