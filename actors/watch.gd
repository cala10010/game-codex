extends RefCounted
## Three combat waves in the floodgate or camp. Only the floodgate can sign
## the final chapter. The simulation never corrupts a permanent building.
const Props=preload("res://world/props.gd")
const WAVES=[["ram","jelly"],["jelly","ram","ram"],["ram","jelly","jelly","ram"]]
const LANTERN=Vector2(4.86,1.86)
var active:=false
var hp:=0
var cap:=0
var wave:=0
var timer:=0.
var turret:=0.
var target:=Vector3.ZERO
var strength:=0
var signal_node:Node3D
var results:=""
var training:=false
var salvaged_wave:=0

func clear()->void:
	active=false
	salvaged_wave=0
	wave=0
	timer=0.
	hp=0
	signal_node=null

func request(g)->void:
	var q=g.journey
	training=q.zone=="bank"
	if not training:
		if not q.log.done("guardian"):
			g._note("先让闸蟹停机，调度台才会响应。")
			return
		if not q.log.done("convoy") or not q.log.done("lift") or not q.log.done("recital"):
			g._note(g.Encore.chapter(q))
			return
		training=q.log.done("defense")
	g.panel="watch"

func start(g)->void:
	var base=g.journey.base
	active=true
	salvaged_wave=0
	wave=0
	timer=.91
	turret=.8
	strength=mini(4,base.active("turret"))
	cap=9+mini(5,base.units("hut")*2)+(2 if g.journey.log.done("bypass") else 0)
	hp=cap
	results=""
	g.panel=""
	g.menu.focus=""
	g.notice_life=0.
	var bank:bool=g.journey.zone=="bank"
	target=g.at(Vector2(13.76,2.1) if bank else LANTERN)
	if not bank:
		signal_node=Node3D.new()
		g.site.add_child(signal_node)
		signal_node.position=target
		Props.place(signal_node,"relay",Vector3.ZERO,1.78)
		if strength>0:Props.place(signal_node,"turret",Vector3(1.96,.0,.4),1.32)
	g.encounters.energy=100.
	g.audio.chime("travel")
	g._update_targets()

func spawn_wave(g)->void:
	var bank:bool=g.journey.zone=="bank"
	var slots:Array=[Vector2(12.12,-4.5),Vector2(13.29,9.67),Vector2(14.,-2.),Vector2(11.9,8.62)] if bank else [Vector2(-3.,-.68),Vector2(12.72,4.29),Vector2(-1.3,4.88),Vector2(10.,-2.54)]
	for i in range(WAVES[wave].size()):
		var unit:String=WAVES[wave][i]
		g.encounters.add(g,unit,slots[i])
		var mon:Dictionary=g.encounters.mobs.back()
		mon.timer=.32+(.84 if bank else .31)*i
		if wave==2 and i==3:
			mon.max=6
			mon.hp=6
			mon.sprite.scale=Vector3.ONE*1.25
			mon.hue=Color("ffaa82")
	wave+=1
	g.audio.chime("alert")

func intercept(g,id:String)->bool:
	if not active:return false
	if g.hero.position.distance_to(target)<1.86:
		if hp>=cap:
			g._note("信标完好。把敌人引离信标！")
		elif g.journey.field.bag.alloy==0:
			g._note("修补信标需要一块废合金。")
		else:
			hp=mini(cap,hp+3)
			g.journey.field.bag.alloy-=1
			g.audio.chime("leaf")
			g._note("消耗一块废合金，修补了信标。")
	else:g._note("返回信标按 E 可修补。暂停后按 Y 可撤退。")
	return true

func update(g,dt:float)->void:
	if not active or g.panel!="":return
	if hp<=0:
		end(g,false)
		return
	var battle=g.encounters
	if battle.mobs.is_empty():
		if wave>=WAVES.size():
			if not g.remains.items.is_empty():return
			end(g,true)
			return
		if wave>salvaged_wave:
			salvaged_wave=wave
			g.journey.field.give({"alloy":1})
			hp=mini(cap,hp+1)
			battle.energy=minf(100.,battle.energy+36.)
			if training:
				g.health=mini(g.journey.field.max_hp(),g.health+1)
				g._note("演练补给    /    生命、合金、信标耐久各 +1")
			else:g._note("船队送来一块合金，信标恢复一点耐久。")
		timer-=dt
		if timer<=0.:
			spawn_wave(g)
			timer=2.84
		return
	if strength<=0:return
	turret-=dt
	if turret<=0.:
		var nearest:Dictionary=battle.mobs[0]
		for mon in battle.mobs:
			if mon.body.position.distance_to(target)<nearest.body.position.distance_to(target):nearest=mon
		turret=2.4/sqrt(float(strength))
		var start:=target+Vector3(1.96,1.04,.4)
		if g.journey.zone=="bank":
			for k in g.journey.base.plots:
				if g.journey.base.plots[k].kind=="turret":
					start=g.at(g.journey.base.location(int(k)))+Vector3.UP*1.04
					break
		battle.beams.append({"start":start,"end":nearest.body.position+Vector3.UP*.94,"life":.18})
		battle.hit(g,nearest,1,false)

func act(g,mon:Dictionary,dt:float)->void:
	var battle=g.encounters
	var ram:bool=mon.id=="ram"
	var body:Node3D=mon.body
	var d:float=battle.flat(body.position,target)
	mon.awake=true
	mon.sprite.position.y=.024+absf(sin(mon.phase_time*11.))*.039 if ram else .68+sin(mon.phase_time*3.72)*.16
	mon.sprite.flip_h=body.position.x<target.x
	var warning:bool=mon.windup>0. and fmod(mon.phase_time,.19)>.09
	mon.sprite.modulate=Color(2.,1.,.6) if mon.hit>0. else (Color(1.4,.63,.5) if warning else mon.hue)
	if mon.windup>0.:
		mon.windup-=dt
		if mon.windup<=0.:
			if ram:
				mon.rush=.46
				mon.origin=body.position
			else:
				for i in [-1.,0.,1.]:
					var diff:Vector3=mon.target-body.position
					diff.y=0.
					if diff.length_squared()<.001:diff=Vector3.LEFT
					battle.shots.append({"pos":body.position+Vector3.UP*1.11,
						"velocity":diff.normalized().rotated(Vector3.UP,i*.22)*3.74,"life":2.75,"light":i==0.})
				mon.timer=1.95
				mon.phase+=1
			g.audio.chime("dart")
		return
	if mon.rush>0.:
		mon.rush=maxf(0.,mon.rush-dt)
		body.position=mon.origin.lerp(mon.target,1.-mon.rush/.46)
		if battle.flat(body.position,g.hero.position)<.87:g._hurt()
		if mon.rush<=0.:
			if battle.flat(body.position,target)<1.42:
				hp=maxi(0,hp-2)
				g.audio.chime("slam")
			mon.timer=1.8
			mon.phase+=1
		return
	if mon.timer<=0. and d<(4.13 if ram else 6.75):
		mon.attack=3 if ram else 2
		mon.target=target if ram or mon.phase%2 else g.hero.position
		mon.windup=1.07 if ram else .89
		mon.period=mon.windup
		g.audio.chime("alert")
		return
	if ram or d>4.2:
		var speed:=1.76 if ram else 1.38
		if ram and mon.phase>0 and mon.timer>0.:
			body.position=body.position.move_toward(mon.home,dt*1.31)
			return
		if g.journey.zone=="bank":
			var field=g.journey.base
			speed*=1.-minf(.36,field.units("fence")*.06)
		body.position=body.position.move_toward(target,dt*speed)

func end(g,success:bool)->void:
	var q=g.journey
	active=false
	for mon in g.encounters.mobs:mon.body.queue_free()
	g.encounters.mobs.clear()
	g.encounters.shots.clear()
	if is_instance_valid(signal_node):signal_node.queue_free()
	signal_node=null
	if success:
		q.base.wins+=1
		q.field.give({"coin":12,"glass":1,"cell":2,"alloy":3})
		if not training:
			q.log.mark("defense")
			results="船队进入航道。回灯塔七号找程岚站长。"
		else:results="获得回声晶 × 1、电池 × 2、废合金 × 3 和 12 港币。"
		g.audio.chime("found")
		g.panel="victory"
	else:
		results="已停止值守，永久设施没有损失。补充热饭，或用合金在信标旁按 E 进行修补。"
		g.panel="retry"
	g._update_targets()
	q.save()

