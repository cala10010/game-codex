extends RefCounted
## Individual terrritories persist by nest number. Drops and respawn deadlines
## are committed together. An elite hunt is repeatable after retreat, until won.
const Terrain=preload("res://core/frontier.gd")
const ACTORS={
	"comet":["碎星水母","jelly",6,1.74,"d4acff"],
	"skitter":["巡林蜂","moth",3,1.25,"ffe1a6"],
	"ram":["铜背角兽","ram",6,1.86,"ffb77d"],
	"crone":["眠菇螟","moth",5,1.44,"82ffd7"],
	"jelly":["雷电母","jelly",5,1.6,"93d5ff"],
	"alpha":["铸角","ram",21,3.72,"ff9664"]}
const LOOT={
	"comet":{"glass":2,"cell":1,"coin":4},
	"skitter":{"motor":1,"alloy":2,"coin":3},
	"ram":{"motor":1,"ore":2,"coin":4},
	"crone":{"spore":2,"resin":2,"coin":5},
	"jelly":{"cell":2,"glass":1,"coin":6},
	"alpha":{"core":1,"plate":3,"coin":23}}
var in_duel:=false
var respawn:=0.
var cannons:=0.
var alive:={}

func load_area(g)->void:
	in_duel=false
	alive.clear()
	respawn=.55
	cannons=.0
	if g.journey.zone=="wild":repopulate(g)

func repopulate(g)->void:
	for i in range(Terrain.HOMES.size()):
		var id:="den"+str(i)
		if id in alive or g.journey.field.ready_in(id)>0:continue
		var pos:Vector2=Terrain.HOMES[i][1]
		if g.hero.position.distance_to(g.at(pos))<4.9:continue
		# Older saves may already have a structure on a newly added nest.
		if not g.site.can_stand(g.at(pos)):continue
		add(g,id,Terrain.HOMES[i][0],pos)

func add(g,id:String,kind:String,place:Vector2)->void:
	var d:Array=ACTORS[kind]
	var battle=g.encounters
	battle.add(g,kind,place,d[1],d[3],d[2])
	var m:Dictionary=battle.mobs.back()
	m.nest=id
	m.hue=Color(d[4])
	m.boss=kind=="alpha"
	m.timer=.95
	m.stagger=.0
	m.name=d[0]
	m.march=0.
	alive[id]=m

func summon(g)->void:
	if in_duel or g.journey.log.done("alpha") or not g.journey.log.done("relay"):return
	add(g,"forge","alpha",Vector2(46.2,20.3))
	in_duel=true
	g.audio.chime("alert")
	g._note("铸角出动    /    躲开冲锋，等它停下再反击")

func defeated(g,mon:Dictionary)->void:
	var q=g.journey
	var battle=g.encounters
	alive.erase(mon.nest)
	var items:Dictionary=LOOT[mon.id]
	if mon.id=="alpha":
		in_duel=false
		q.log.mark("alpha")
	else:q.field.next_harvest[mon.nest]=q.field.seconds+135.
	mon.body.queue_free()
	battle.mobs.erase(mon)
	q.field.give(items)
	q.field.hunted+=1
	battle.energy=minf(100.,battle.energy+16.)
	q.save()
	g.audio.chime("leaf")
	g._note(mon.name+"    /    "+q.field.describe(items))

func update(g,dt:float)->void:
	if g.journey.zone!="wild":return
	respawn-=dt
	if respawn<=0.:
		respawn=1.21
		repopulate(g)
	cannons-=dt
	if cannons>0.:return
	cannons=.67
	var land=g.journey.wilderness
	if land.active("turret")==0:return
	for k in land.plots:
		if land.plots[k].kind!="turret":continue
		var start:Vector3=g.at(land.location(int(k)))
		var near:={}
		var dist:=8.6
		for m in g.encounters.mobs:
			var d:=start.distance_to(m.body.position)
			if d<dist and m.awake:
				dist=d
				near=m
		if near.is_empty():continue
		cannons=1.63
		g.encounters.beams.append({"start":start+Vector3.UP,"end":near.body.position+Vector3.UP*.83,"life":.19})
		g.encounters.hit(g,near,land.plots[k].level,false)
		break

func arc(g,m:Dictionary,count:int,speed:float,ring:=false)->void:
	var start:Vector3=m.body.position
	var aim:Vector3=m.target-start
	aim.y=0.
	if aim.is_zero_approx():aim=Vector3.RIGHT
	for n in range(count):
		var angle:float=TAU*n/count if ring else (n-(count-1)*.5)*.25
		g.encounters.shots.append({"pos":start+Vector3.UP*.94,"velocity":aim.normalized().rotated(Vector3.UP,angle)*speed,"life":2.14,"lunar":m.id=="crone"})
	g.audio.chime("dart")

static func rush_end(g,src:Vector3,to:Vector3)->Vector3:
	var v:Vector3=to-src
	v.y=0.
	var p:=src
	for i in range(36):
		var next:=p+v.normalized()*.2
		if not g.site.can_stand(next):break
		p=next
		if p.distance_to(src)>v.length()+1.33:break
	return g.site.ground(p)

func act(g,m:Dictionary,dt:float)->void:
	var b=g.encounters
	var root:Node3D=m.body
	var s:Sprite3D=m.sprite
	var boss:bool=m.id=="alpha"
	var rush:bool=m.id=="ram" or boss
	var range_to_player:float=b.flat(root.position,g.hero.position)
	var d:float=b.flat(m.home,g.hero.position)
	var limit:=12.3 if boss else 8.6
	m.awake=d<=limit and (range_to_player<(.68*limit+(.91 if g.journey.field.night() else 0.)) or m.hp<m.max or boss)
	if d>limit+2. and m.windup<=0. and m.rush<=0.:
		if boss and d>24.:
			m.hp=m.max
		var to:Vector3=root.position.move_toward(m.home,dt*2.84)
		if g.site.can_stand(to):root.position=to
		elif root.position.distance_to(g.hero.position)>16.:root.position=m.home
		s.flip_h=root.position.x<m.home.x
		return
	if not rush:s.position.y=.73+.16*sin(m.phase_time*3.)
	else:s.position.y=.07*absf(sin(m.march*3.7))
	s.modulate=Color(1.8,.73,.37) if m.windup>0. and fmod(m.phase_time,.23)>.115 else m.hue
	if m.stagger>0.:
		m.stagger=maxf(0.,m.stagger-dt)
		return
	if m.windup>0.:
		m.windup=maxf(0.,m.windup-dt)
		if m.windup<=0.:
			if rush:
				m.rush=.54
				m.origin=root.position
			else:
				if m.id=="comet":
					if m.phase%2==0:arc(g,m,6,2.52,true)
					else:arc(g,m,1,5.1)
				else:arc(g,m,1 if m.id=="skitter" else 3,3.15 if m.id=="crone" else 4.13)
				m.timer=2.33 if m.id=="skitter" else 1.94
				m.phase+=1
		return
	if m.rush>0.:
		m.rush=maxf(0.,m.rush-dt)
		m.march+=dt*9.
		root.position=m.origin.lerp(m.target,1.-m.rush/.54)
		if b.flat(root.position,g.hero.position)<(1.36 if boss else .93):g._hurt()
		if m.rush<=0.:
			m.phase+=1
			m.timer=2.21 if not boss or m.hp>10 else 1.76
			m.stagger=1.04
			if boss:arc(g,m,11 if m.hp>10 else 16,3.44,true)
			b.hits.append({"pos":root.position,"type":"combo","life":.32})
			g.audio.chime("slam")
		return
	if not m.awake:return
	s.flip_h=root.position.x<g.hero.position.x
	if m.timer<=0. and range_to_player<=(6.71 if rush else 6.33):
		m.attack=3 if rush else 2
		m.period=1.19 if rush else .95
		if boss and m.hp<=10:m.period=.89
		m.windup=m.period
		m.target=rush_end(g,root.position,g.hero.position) if rush else g.hero.position
		g.audio.chime("alert")
		return
	if range_to_player>(2.33 if rush else 3.9):
		var step:=1.57*dt if rush else 1.15*dt
		var p:=root.position.move_toward(g.hero.position,step)
		if g.site.can_stand(p):
			root.position=g.site.ground(p)
			m.march+=step
