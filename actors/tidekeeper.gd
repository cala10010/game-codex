extends RefCounted
## A clock left running after the last evacuation. It can be fought, or reset
## by moving between three dials. The reset is local to a single visit.
const SEALS:=["moon_dial","sun_dial","star_dial"]
const NAMES:=["西侧月盘","东侧日盘","南侧星盘","钟心"]
const CENTER=Vector2(2.55,1.)
const RADIUS:=2.32
const BURST_RANGE:=4.3
const COST:=46.
var synced:=0
var cooldown:=0.
var clue:=0.

func spawn(g)->void:
	synced=0
	cooldown=0.
	clue=0.
	if g.journey.zone=="sanctum" and not g.journey.log.done("oracle"):
		g.encounters.add(g,"oracle",CENTER)

func target(g)->String:
	if not g.journey.log.done("oracle"):return SEALS[synced]
	return "reverse" if g.journey.log.done("second_hand") else "heart"

func use(g,id:String)->bool:
	if g.journey.zone!="sanctum": return false
	var q=g.journey
	if id=="heart":
		if not q.log.done("oracle"):
			g._note("钟心仍在跳动。月沉西，日出东，星落南。")
		elif q.log.done("second_hand"):
			g._note("钟背的刻度停在十二。按 G 释放回潮。")
		else:
			var line:="你把发烫的铜片放回钟心。残留的影子游了一圈，沉进了水里。"
			if q.log.done("chorus"):line="龙把秒针衔回钟面，朝你眨了眨眼。铜齿轮发出很轻的一声咔哒。"
			g._dialog([["heart",line],["voice","第十二号渡船，已离港。船上十二人，十一张票。\n——另一个是我女儿，她还没长到窗台那么高。"],
				["hero","这声音……何伯。原来守望者一直在等那张没卖出去的票。"]],"second_hand")
		return true
	if id not in SEALS:return false
	if q.log.done("oracle"):
		g._note("旧钟重新走了起来。")
		return true
	if id!=SEALS[synced]:
		g._note("钟摆逆行。先去"+NAMES[synced]+"。")
		return true
	synced+=1
	g.encounters.shots.clear()
	for mon in g.encounters.mobs:
		if mon.id=="oracle":
			mon.windup=0.
			mon.timer=.75
			mon.awake=true
	g.encounters.hits.append({"pos":g.poi[id],"life":.52,"type":"burst"})
	g.audio.chime("leaf")
	if synced>=SEALS.size():
		resolve(g,true)
	else:
		g._note("归位   %d / 3    ·    下一步，转动%s。"%[synced,NAMES[synced]])
	g._update_targets()
	return true

func act(g,mon:Dictionary,dt:float)->void:
	var body:Node3D=mon.body
	var combat=g.encounters
	var phase_two:bool=mon.hp*2<=mon.max or synced>=2
	var d:float=combat.flat(body.position,g.hero.position)
	var t:float=mon.phase_time
	mon.sprite.position.y=.47+.14*sin(t*2.5)
	mon.sprite.rotation_degrees.z=1.8*sin(1.22*t)
	var warning:bool=mon.windup>0. and fmod(t,.24)>.13
	mon.sprite.modulate=Color(2.,1.33,1.) if mon.hit>0. else (Color(1.64,.7,.6) if warning else (Color(1.52,.86,1.08) if phase_two else Color.WHITE))
	if not mon.awake and (d<8.97 or mon.hp<mon.max):mon.awake=true
	if not mon.awake:return
	if mon.windup>0.:
		mon.windup-=dt
		if mon.windup<=0.:
			if mon.attack==4:
				if combat.flat(mon.target,g.hero.position)<RADIUS:g._hurt()
				combat.hits.append({"pos":mon.target,"life":.43,"type":"wave"})
				g.audio.chime("slam")
			else:
				var direction:Vector3=mon.target-body.position
				direction.y=0.
				if direction.is_zero_approx():direction=Vector3.LEFT
				var ring:bool=mon.attack==5
				var count:int=(14 if phase_two else 10) if ring else (7 if phase_two else 5)
				for j in range(count):
					var a:=TAU*j/count if ring else .205*(j-(count-1)*.5)
					var velocity:=direction.normalized().rotated(Vector3.UP,a)*(3.62 if ring else 4.8)
					combat.shots.append({"pos":body.position+Vector3.UP*1.05,"velocity":velocity,"life":3.24,"lunar":true})
				g.audio.chime("dart")
			mon.timer=.94 if phase_two else 1.39
			mon.phase+=1
		return
	if mon.timer<=0.:
		mon.attack=[4,2,5,4,5,2][mon.phase%6]
		mon.period=(1.22 if mon.attack==4 else 1.04)*(.87 if phase_two else 1.)
		mon.target=g.hero.position
		mon.windup=mon.period
		g.audio.chime("alert")
	else:
		var goal:Vector3=mon.home+Vector3(1.85*sin(t*.68),0.,1.15*sin(t*.97))
		body.position=body.position.move_toward(goal,1.72*dt)

func resolve(g,peace:bool)->void:
	var q=g.journey
	if not q.log.mark("oracle"):return
	if peace:q.log.mark("chorus")
	for mon in g.encounters.mobs:
		if peace:g.remains.end_pose(g,mon.sprite,mon.body.position,true)
		mon.body.queue_free()
	g.encounters.mobs.clear()
	g.encounters.shots.clear()
	g.encounters.energy=100.
	q.field.give({"glass":3,"cell":2,"coin":16,"core":1})
	g.audio.chime("found")
	g.refresh_scenery()
	g._note(("日月星归位" if peace else "潮汐守望者已停机")+"    /    习得 G 回潮，靠近钟心听取录音")
	q.save()

func burst(g)->void:
	if not g.journey.log.done("oracle"):
		g._note("潮下秘库深处藏着这项技能。")
		return
	var combat=g.encounters
	if cooldown>0.:
		g._note("回潮还要 %d 秒。"%ceili(cooldown))
		return
	if combat.energy<COST:
		g._note("回潮需要 46 点脉冲能量。")
		return
	combat.energy-=COST
	cooldown=5.2
	g.invincible=maxf(g.invincible,.38)
	combat.hits.append({"type":"burst","pos":g.hero.position,"life":.52})
	for shot in combat.shots.duplicate():
		if combat.flat(shot.pos,g.hero.position)<=BURST_RANGE:combat.shots.erase(shot)
	for mon in combat.mobs.duplicate():
		if combat.flat(mon.body.position,g.hero.position)<=BURST_RANGE:combat.hit(g,mon,2,false)
	if is_instance_valid(g.drone) and combat.flat(g.drone.position,g.hero.position)<=BURST_RANGE:
		combat.hit(g,{"id":"drone","body":g.drone},2,false)
	g.audio.chime("studio")

