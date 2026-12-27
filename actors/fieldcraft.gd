extends RefCounted
## Real-time actions only. A shield burst is deferred until after enemy
## iteration so breaking it during a multi-shot can't mutate the loop.
const Kit=preload("res://core/loadout.gd")
const Story=preload("res://core/story.gd")
var echo:=false

func shield(g)->bool:
	var t:Dictionary=g.journey.kit.timers
	if t.lesson>0.:
		t.lesson=0.
		g.motion.guard=.2
		g.motion.counter=.17
		g.motion.block(g)
		echo=true
		return true
	if t.shield<=0.:return false
	t.shield=0.
	echo=true
	g.invincible=.54
	g.audio.foley("clang",1.29)
	return true

func update(g,dt:float)->void:
	g.journey.kit.update(g,dt)
	if echo:
		echo=false
		burst(g,3.2,2,Color("ffda8e"))

static func deflect(g,radius:float)->int:
	var b=g.encounters
	var count:int=b.shots.size()
	for i in range(count-1,-1,-1):
		var shot:Dictionary=b.shots[i]
		if b.flat(shot.pos,g.hero.position)<=radius:
			b.hits.append({"type":"block","pos":shot.pos,"life":.24})
			b.shots.remove_at(i)
	return count-b.shots.size()

static func burst(g,radius:float,strength:int,tint:Color)->void:
	var b=g.encounters
	deflect(g,radius)
	b.hits.append({"type":"emp","pos":g.hero.position,"radius":radius,"tint":tint,"life":.46})
	for mon in b.mobs.duplicate():
		if b.flat(mon.body.position,g.hero.position)<=radius and mon in b.mobs:
			b.hit(g,mon,strength,false)
	if is_instance_valid(g.drone) and b.flat(g.drone.position,g.hero.position)<=radius:b.hit(g,{"id":"drone","body":g.drone},strength,false)

static func slow(g,mon:Dictionary,seconds:float)->void:
	if mon.id=="drone":
		g.sentry.chill=seconds
	else:
		mon.chill=maxf(mon.get("chill",0.),seconds*(.57 if mon.boss else 1.))

func use_quick(g)->void:
	var q=g.journey
	var f=q.field
	var kit=q.kit
	var id:String=kit.quick
	var b=g.encounters
	if kit.stock[id]<=0:
		g._note("没有"+Kit.DATA[id][0]+"。按 R 制作或更换快捷物品。")
		return
	match id:
		"aid":
			if g.health>=f.max_hp():
				g._note("生命已满。")
				return
			Kit.heal(g,3)
		"soup":
			if f.food>=99.9 and f.heat>=99.9:
				g._note("体温和饱腹已满。")
				return
			f.food=100.
			f.heat=100.
			f.hurt_timer=0.
		"emp":
			if b.closest(g,6.).is_empty() and b.shots.is_empty():
				g._note("附近没有敌人或来袭弹幕。")
				return
			kit.stock[id]-=1
			burst(g,6.,2,Color("70d7ff"))
			g.audio.foley("clang",.73)
		"tonic","speed":
			if kit.timers[id]>0.:
				g._note("效果还在，留到稍后再喝。")
				return
			kit.timers[id]=12. if id=="tonic" else 40.
	if id!="emp":kit.stock[id]-=1
	g.audio.chime("leaf")
	g._note(Kit.DATA[id][0]+"    /    剩余 %d 份"%kit.stock[id])
	q.save()

func support(g)->void:
	var q=g.journey
	var kit=q.kit
	var t:Dictionary=kit.timers
	var id:String=kit.ally
	var b=g.encounters
	if id=="" or not kit.unlocked(id,q.log):
		g._note("按 R，翻到同伴页，接通一名伙伴的通信。")
		return
	if t.support>0.:
		g._note("支援冷却    /    还需 %d 秒"%ceili(t.support))
		return
	match id:
		"aya":
			g.invincible=maxf(2.,g.invincible)
			Kit.heal(g,2)
			for mon in b.mobs:
				if b.flat(mon.body.position,g.hero.position)<=4.8:slow(g,mon,1.8)
			if is_instance_valid(g.drone) and b.flat(g.drone.position,g.hero.position)<=4.8:g.sentry.chill=1.8
		"xiaoye":
			deflect(g,1000.)
			for mon in b.mobs:
				if b.flat(mon.body.position,g.hero.position)<10.:slow(g,mon,4.)
			if is_instance_valid(g.drone):g.sentry.chill=4.
		"eve":
			q.field.food=minf(100.,q.field.food+45.)
			q.field.heat=100.
			q.field.hurt_timer=0.
			Kit.heal(g,1)
		"mia":
			b.energy=100.
			t.speed=maxf(t.speed,10.)
			g.dash_cool=0.
		"sana":
			if g.watch.active:g.watch.hp=mini(g.watch.hp+3,g.watch.cap)
			else:
				b.overdrive=6.
				g.motion.riposte=6.
		"selene":t.shield=15.
		"rian":t.lesson=4.
		"lumi":b.energy=minf(100.,b.energy+maxi(35,12*deflect(g,1000.)))
	t.support=Kit.CREW[id][4]
	g.audio.chime("studio")
	b.hits.append({"type":"radio","pos":g.hero.position,"life":.8})
	g._note(Story.NAME[id]+"    /    "+Kit.CREW[id][5])
	q.save()

