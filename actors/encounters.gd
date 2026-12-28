extends RefCounted
## Short, telegraphed encounters. Coordinates are metres on the XZ plane,
## so dodging and projectiles have identical timing at every zoom.
const Abilities=preload("res://actors/fieldcraft.gd")
const Props=preload("res://world/props.gd")
const Puppet=preload("res://actors/puppet.gd")
const DAMAGE_RADIUS=2.43
const RANGE=7.8
const WARDEN_HP=11
const COST=31.
var hunt:=preload("res://actors/hunt.gd").new()
var keeper:=preload("res://actors/tidekeeper.gd").new()
var mobs: Array=[]
var shots: Array=[]
var hits: Array=[]
var beams: Array=[]
var energy:=100.
var gun_cool:=0.
var drone_mark:=0.
var combo:=0
var combo_time:=0.
var overdrive:=0.
const SURGE_RADIUS:=3.4
const SURGE_TIME:=.42
var surge:=0.
var surge_origin:=Vector3.ZERO

func trigger_surge(g)->void:
	surge=SURGE_TIME
	surge_origin=g.hero.position
	g.journey.field.heat=minf(100.,g.journey.field.heat+18.)

func wave_radius()->float:
	return SURGE_RADIUS*(1.-pow(surge/SURGE_TIME,2.))


func spawn(g)->void:
	surge=0.
	drone_mark=0.
	mobs.clear()
	combo=0
	combo_time=0.
	overdrive=0.
	shots.clear()
	beams.clear()
	hits.clear()
	gun_cool=0.
	keeper.spawn(g)
	hunt.load_area(g)
	var log=g.journey.log
	match g.journey.zone:
		"dam":
			if not log.done("guardian"): add(g,"guardian",Vector2(2.,1.9))
		"forest":
			if not log.done("moth"): add(g,"moth",Vector2(-1.64,-5.69))
		"pump":
			if g.journey.stage>=4 and not log.done("moth2"):
				add(g,"moth2",Vector2(9.41,2.87))
	if not g.on_planet: energy=100.

func add(g,id:String,where:Vector2,skin:="",width:=0.,life:=0)->void:
	var boss:=id in ["guardian","oracle"]
	var root:=Node3D.new()
	g.site.add_child(root)
	root.position=g.at(where)
	var kind:String={"guardian":"warden","ram":"ram","jelly":"jelly","oracle":"oracle"}.get(id,"moth")
	var size:float={"warden":3.14,"ram":1.69,"jelly":1.23,"oracle":3.98}.get(kind,1.33)
	if skin!="":kind=skin
	if width>0.:size=width
	var mon:=Puppet.make(root,kind,size)
	Props.shade(root,Vector3.ZERO,size*1.07,.84 if boss else .43)
	var hp:int={"warden":WARDEN_HP,"jelly":3,"ram":4,"oracle":23}.get(kind,4)
	if life>0:hp=life
	mobs.append({"body":root,"sprite":mon,"id":id,"home":root.position,"hp":hp,"max":hp,
		"boss":boss,"rush":0.,"origin":root.position,"windup":0.,"hit":0.,"timer":1.4,"target":root.position,"phase":0,
		"release":0.,"primed":false,"attack":0,"awake":false,"period":.9,"phase_time":0.,"hue":Color.WHITE})

func update(g,dt:float)->void:
	drone_mark=maxf(0.,drone_mark-dt)
	hunt.update(g,dt)
	keeper.cooldown=maxf(0.,keeper.cooldown-dt)
	combo_time=maxf(0.,combo_time-dt)
	if combo_time<=0.:combo=0
	overdrive=maxf(0.,overdrive-dt)
	energy=minf(100.,energy+dt*(14.7+mini(3,g.journey.settlement.active("benchkit"))*4.45))
	gun_cool=maxf(0.,gun_cool-dt)
	for group in [hits,beams]:
		for i in range(group.size()-1,-1,-1):
			group[i].life-=dt
			if group[i].life<=0: group.remove_at(i)
	# Defer removal until the shot loop owns its indexes. A shot can itself trigger the wave.
	var wave_active:=surge>0.
	surge=maxf(0.,surge-dt)
	for i in range(shots.size()-1,-1,-1):
		var shot=shots[i]
		if wave_active and flat(shot.pos,surge_origin)<=wave_radius():
			hits.append({"type":"block","pos":shot.pos,"life":.23})
			shots.remove_at(i)
			continue
		shot.pos+=shot.velocity*dt
		shot.life-=dt
		if flat(shot.pos,g.hero.position)<.48:
			if g.dash>0.:
				energy=minf(100.,energy+18.)
				overdrive=2.4
				g.audio.chime("leaf")
			else:g._hurt()
			shots.remove_at(i)
		elif shot.get("light",false) and g.watch.active and flat(shot.pos,g.watch.target)<.8:
			g.watch.hp=maxi(0,g.watch.hp-1)
			shots.remove_at(i)
		elif shot.life<=0.: shots.remove_at(i)
	var world_step:=dt
	for mon in mobs:
		dt=world_step
		mon.star=maxf(0.,mon.get("star",0.)-dt)
		if mon.get("chill",0.)>0.:
			mon.chill=maxf(0.,mon.chill-dt)
			dt*=.42
		var body:Node3D=mon.body
		var distance:=flat(body.position,g.hero.position)
		if mon.get("trail_hp",0.)>mon.hp:
			mon.trail_hp=move_toward(mon.trail_hp,mon.hp,dt*maxf(4.,mon.max*1.12))
		mon.hit=maxf(0.,mon.hit-dt)
		mon.timer=maxf(0.,mon.timer-dt)
		mon.phase_time+=dt
		if mon.has("nest"):
			hunt.act(g,mon,dt)
			continue
		if mon.id=="oracle":
			keeper.act(g,mon,dt)
			continue
		if mon.id in ["ram","jelly"]:
			g.watch.act(g,mon,dt)
			continue
		var in_range:bool=distance<(9.15 if mon.boss else 6.45)
		mon.awake=in_range or mon.hp<mon.max
		var idle:float=sin(mon.phase_time*(2.7 if mon.boss else 5.44))
		mon.sprite.position.y=(.043+idle*.03 if mon.boss else .95+idle*.108)
		var flash:bool=mon.windup>0. and fmod(mon.phase_time,.16)>.08
		mon.sprite.modulate=Color(1.9,1.22,.91) if mon.hit>0. else (Color(1.53,.66,.57) if flash else Color.WHITE)
		if mon.windup>0.:
			mon.windup-=dt
			if mon.windup<=0.: discharge(g,mon)
			continue
		if not mon.awake:
			if not mon.boss:
				body.position.x=mon.home.x+sin(mon.phase_time*.68)*1.82
				body.position.z=mon.home.z+cos(mon.phase_time*.92)*.76
			continue
		var speed:=.83 if mon.boss else 1.32
		var goal:Vector3=g.hero.position
		if mon.boss:
			goal.x=clampf(goal.x,-6.71,9.31)
			goal.z=clampf(goal.z,-2.21,4.89)
		else:
			if distance<2.17:
				goal=body.position+(body.position-goal).normalized()*1.5
			goal.x=clampf(goal.x,mon.home.x-4.7,mon.home.x+4.7)
			goal.z=clampf(goal.z,mon.home.z-1.67,mon.home.z+1.97)
		if distance>(2.03 if mon.boss else 1.22) and (mon.boss or absf(distance-3.)>.86):
			var p:Vector3=body.position.move_toward(goal,speed*dt)
			body.position=g.site.ground(p)
		if mon.timer<=0. and in_range:
			mon.attack=1 if mon.boss and distance<3.83 and mon.phase%3!=2 else 2
			mon.period=1.21 if mon.attack==1 else (.95 if mon.boss else 1.04)
			mon.windup=mon.period
			mon.target=body.position if mon.attack==1 else g.hero.position
			g.audio.chime("alert")

	for mon in mobs:
		Puppet.enemy(mon,dt)

static func flat(a:Vector3,b:Vector3)->float:
	return Vector2(a.x-b.x,a.z-b.z).length()

func discharge(g,mon:Dictionary)->void:
	var body:Node3D=mon.body
	var offset:=flat(body.position,g.hero.position)
	if mon.attack==1:
		if offset<DAMAGE_RADIUS: g._hurt()
		hits.append({"pos":body.position,"life":.43,"type":"wave"})
		g.audio.chime("slam")
	else:
		var direction:Vector3=mon.target-body.position
		direction.y=0.
		if direction.is_zero_approx(): direction=Vector3.LEFT
		for step in ([-1,0,1] if mon.boss else [0]):
			var v:=direction.normalized().rotated(Vector3.UP,step*.27)
			shots.append({"pos":body.position+Vector3.UP*(.97 if mon.boss else 1.36),
				"velocity":v*(4.64 if mon.boss else 3.62),"life":2.56})
		g.audio.chime("dart")
	mon.timer=1.83 if mon.boss and mon.hp<6 else 2.25
	mon.phase+=1

func closest(g, radius:float)->Dictionary:
	var target:={}
	if is_instance_valid(g.drone):
		var d:=flat(g.hero.position,g.drone.position)
		if d<=radius:
			radius=d
			target={"id":"drone","body":g.drone}
	for mon in mobs:
		var d:=flat(mon.body.position,g.hero.position)
		var hit_range:float=d-(.41 if mon.boss else 0.)
		if hit_range<=radius:
			radius=hit_range
			target=mon
	return target

func slash(g)->void:
	var kit=g.journey.kit
	if kit.has("wave") and Abilities.deflect(g,2.8)>0:g.audio.foley("clang",1.29)
	var enemy:=closest(g,2.34)
	if enemy.is_empty():return
	combo=combo%3+1
	combo_time=.92
	energy=minf(100.,energy+7.)
	var strength:=2 if combo==3 or overdrive>0. else 1
	if kit.has("ember") and energy>=8.:
		energy-=8.
		strength+=1
	if kit.timers.tonic>0.:strength+=1
	if combo==3:
		if kit.has("wave"):strength+=1
		if kit.has("leech"):kit.heal(g,1)
	var marked:bool=drone_mark>0. if enemy.id=="drone" else enemy.get("star",0.)>0.
	if marked:
		strength+=2
		energy=minf(100.,energy+12.)
		if enemy.id=="drone":drone_mark=0.
		else:enemy.star=0.
		g.audio.foley("clang",1.38)
	if g.motion.riposte>0.:
		if kit.has("capacitor"):
			var count:int=Abilities.deflect(g,3.)
			energy=minf(100.,energy+count*6.)
			hits.append({"type":"emp","pos":g.hero.position,"life":.46,"radius":3.,"tint":Color("ffc46f")})
		strength+=1
		g.motion.riposte=0.
	g.motion.contact_pause=.056 if marked or combo==3 else .024
	var tint:Color=Color("b2acff") if marked else g.hero.light.blade.modulate
	hit(g,enemy,strength,true,tint)
	if combo==3:
		hits.append({"pos":g.hero.position,"life":.32,"type":"combo"})
		for extra in mobs.duplicate():
			if extra!=enemy and flat(extra.body.position,g.hero.position)<2.64:
				hit(g,extra,2 if kit.has("wave") else 1,false)

func hit(g,mon:Dictionary,amount:int,turn:=true,tint:=Color("ffd27a"))->void:
	var p:Vector3=mon.body.position
	var dx:float=p.x-g.hero.position.x
	if turn:
		if absf(dx)>.01:g.strike_dir=signf(dx)
		g.hero.face=Vector2(dx,p.z-g.hero.position.z).normalized()
	var touch:=p+p.direction_to(g.hero.position)*minf(.46,p.distance_to(g.hero.position)*.37)
	hits.append({"pos":touch+Vector3.UP*(.88 if mon.id=="drone" else 1.22),"life":.34,"type":"hit","amount":amount,"tint":tint})
	g.audio.foley("hit",1.41 if amount==1 else .93,-13.)
	if mon.id=="drone":
		g.drone.flash=.17
		g.sentry.hp-=amount
		if g.sentry.hp<=0:
			g.remains.end_pose(g,g.drone.sprite,p)
			g.drone.queue_free()
			g.drone=null
			g.journey.won=true
			g.journey.field.give({"cell":1,"alloy":2,"motor":1})
			g.journey.save()
			g._note("巡检机停机    /    回收电机 × 1    电池 × 1    废合金 × 2    R 改装")
			g.audio.chime("found")
		return
	mon.hit=.17
	mon.trail_hp=maxf(mon.hp,mon.get("trail_hp",0.))
	mon.hp-=amount
	if mon.hp>0: return
	g.remains.end_pose(g,mon.sprite,p)
	if mon.has("nest"):
		hunt.defeated(g,mon)
	elif mon.id in ["ram","jelly"]:
		g.journey.field.give({"ore":1} if mon.id=="ram" else {"fiber":1})
		mon.body.queue_free()
		mobs.erase(mon)
		energy=minf(100.,energy+13.)
		g.audio.chime("leaf")
	elif mon.id=="oracle":keeper.resolve(g,false)
	elif mon.boss:
		stop_guardian(g,false)
	else:
		g.journey.log.mark(mon.id)
		g.journey.field.give({"cell":1,"fiber":2,"motor":1})
		mon.body.queue_free()
		mobs.erase(mon)
		shots.clear()
		g.journey.save()
		g._note("织电蛾坠落    /    电机 × 1    电池 × 1    苇纤维 × 2")
		g.audio.chime("found")

func fire(g)->void:
	g.motion.request(g,"pulse")

func price(g)->float:
	return 49. if g.journey.kit.has("rail") else COST

func reach(g)->float:
	return 10. if g.journey.kit.has("rail") else RANGE

func discharge_gun(g)->void:
	var kit=g.journey.kit
	var target:=closest(g,reach(g))
	if target.is_empty():
		g._note("射程内没有敌意目标。")
		return
	if energy<price(g):
		g._note("脉冲枪充能中。")
		return
	energy-=price(g)
	g.audio.foley("gun")
	var start:Vector3=g.hero.position+Vector3.UP*1.02
	var end:Vector3=target.body.position+Vector3.UP*1.23
	var tint:Color={"twin":Color("acabff"),"arc":Color("ffce62"),"frost":Color("99b6ff"),"rail":Color("ff704e")}.get(kit.slots.gun,Color("48efff"))
	beams.append({"start":start,"end":end,"life":.18,"tint":tint,"rail":kit.has("rail"),"twin":kit.has("twin")})
	var strength:=2 if g.journey.field.gear.has("coil") else 1
	if kit.has("rail"):strength+=3
	if kit.timers.tonic>0.:strength+=1
	if kit.has("twin"):
		if target.id=="drone":drone_mark=3.
		else:target.star=3.
	if kit.has("frost"):Abilities.slow(g,target,1.7)
	if kit.has("arc"):
		var next:={}
		var nearest:=4.5
		for m in mobs:
			if m==target:continue
			var distance:=flat(end,m.body.position)
			if distance<=nearest:
				nearest=distance
				next=m
		if is_instance_valid(g.drone) and target.id!="drone" and flat(end,g.drone.position)<nearest:
			next={"id":"drone","body":g.drone}
		if not next.is_empty():
			beams.append({"start":end,"end":next.body.position+Vector3.UP*.99,"life":.18,"tint":tint})
			hit(g,next,strength,false)
	if target.id=="drone" or target in mobs:hit(g,target,strength,true,tint)

func stop_guardian(g,peaceful:bool)->void:
	var q=g.journey
	if not q.log.mark("guardian"): return
	if peaceful:
		q.log.mark("bypass")
		for mon in mobs:
			if mon.id=="guardian":g.remains.end_pose(g,mon.sprite,mon.body.position,true)
	q.field.give({"cell":2,"alloy":4,"glass":1,"motor":1})
	q.save()
	g.refresh_scenery()
	g._note(("闸蟹进入休眠" if peaceful else "闸蟹的外壳破裂了")+"    /    获得稳压器与一箱材料")
	g.audio.chime("found")

