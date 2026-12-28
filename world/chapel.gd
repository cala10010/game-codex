extends RefCounted
## Interior occupies a separate stage, so the port, its route and NPCs stay intact.
const Props=preload("res://world/props.gd")
const BASE=Vector3(150.,0.,0.)
const ALTAR=Vector2(0,-2.65)
const BOOK=Vector2(3.72,-1.57)
const BENCH=Vector2(-2.48,1.16)
var room
var walker
var candle:Sprite3D
var glow:MeshInstance3D
var line:=""
var stride:=0.
var timer:=0.
var obstacles:Array[Rect2]=[]

func enter(g)->void:
	room=preload("res://world/hangar.gd").new()
	room.zone="chapel"
	room.position=BASE
	g.add_child(room)
	room.mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	room.deck(0.,0.,0.,13.,10.)
	room.surfaces[0].shader=preload("res://world/chapel_floor.gdshader")
	room.surfaces[0].set_shader_parameter("terrain",room.TERRAIN)
	room.box(0,-.34,-9.6,19.,10.,.26,room.INK)
	room.box(0,0,-4.52,11.,.12,.14,room.BRASS)
	Props.place(room,"curtain",Vector3(0,.05,-4.13),10.8,Color("bdc9eb"),0.)
	Props.place(room,"orrery",Vector3(0,.33,-3.47),2.06,Color("fcd9a0"),0.)
	room.box(0,0,-3.47,3.2,.28,1.09,room.STEEL)
	room.box(0,.28,-3.47,3.31,.06,1.12,room.BRASS)
	obstacles.clear()
	for side in [-1.,1.]:
		var x:float=side*2.48
		for z in [-.92,1.16]:
			Props.place(room,"bench",Vector3(x,.01,z),2.02,Color("deaca1"))
			obstacles.append(Rect2(x-1.13,z-.44,2.26,.62))
		Props.place(room,"flowers",Vector3(side*2.68,.02,-3.11),1.39)
		room.box(side*5.68,0.,0.,.6,5.5,10.,room.DARK)
		for z in [-3.5,.4,3.83]:
			room.box(side*5.27,0,z,.38,4.55,.43,room.STEEL)
			room.box(side*5.27,.12,z,.43,.08,.47,room.BRASS)
			room._light(side*5.21,2.13,z,room.GOLD,.89)
			room.lamp_at(BASE.x+side*5.,1.65,z,3.4,room.GOLD)
		room.lamp_at(BASE.x+x,.91,-2.62,2.7,Color("538eaa"))
	room.box(BOOK.x,0.,BOOK.y,.96,.77,.74,room.DARK)
	room.box(BOOK.x,.77,BOOK.y,1.16,.08,.82,room.BRASS)
	Props.place(room,"logbook",Vector3(BOOK.x,.85,BOOK.y),.98,Color("c1ab93"),0.)
	obstacles.append(Rect2(BOOK.x-.62,BOOK.y-.56,1.24,1.06))
	candle=Props.place(room,"wick",Vector3(0,.35,-3.02),.63,Color.WHITE,0.)
	glow=room.glow(0,1.03,-2.95,2.7,room.GOLD)
	var mesh:=MeshInstance3D.new()
	mesh.mesh=room.mesh.commit()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/structure.gdshader")
	mat.set_shader_parameter("terrain",room.TERRAIN)
	mesh.material_override=mat
	room.add_child(mesh)
	walker=preload("res://actors/actor.gd").new()
	room.add_child(walker)
	walker.setup("hero",Vector3(0,.022,2.7))
	walker.face=Vector2.UP
	g.panel="chapel"
	g.sky.hide()
	g.orbit.ship.hide()
	g.audio.foley("relay")
	timer=0.
	stride=0.
	sync(g)
	say("门上贴着一行小字。「灯留给还在路上的人。」")
	tick(g,0.)

func sync(g)->void:
	var lit:bool=g.journey.log.done("chapel_lit")
	candle.visible=lit
	glow.visible=lit
	if lit and room.fixtures.size()==8:room.lamp_at(BASE.x,1.,-2.81,3.64,room.GOLD)
	room.illuminate(room.surfaces[0])
	room.illuminate(walker.sprite.material_override)
	for obj in room.get_children():
		if obj is Sprite3D:room.illuminate(obj.material_override)

func say(text:String)->void:
	line=text
	timer=5.

func target()->String:
	var p:=Vector2(walker.position.x,walker.position.z)
	if p.distance_to(ALTAR)<1.58:return "altar"
	if p.distance_to(BOOK)<1.34:return "book"
	if p.distance_to(BENCH)<1.36:return "bench"
	if p.y>2.54 and absf(p.x)<1.4:return "exit"
	return ""

func tick(g,dt:float)->void:
	timer=maxf(0.,timer-dt)
	var dir:Vector3=g._direction()
	var start:Vector3=walker.position
	for axis in [Vector3.RIGHT,Vector3.BACK]:
		var dest:Vector3=walker.position+dir*axis*minf(.14,dt*2.34)
		var p:=Vector2(dest.x,dest.z)
		var blocked:=absf(p.x)>4.65 or p.y< -2.55 or p.y>3.83
		for rect in obstacles:
			if rect.grow(.11).has_point(p):blocked=true
		if not blocked:walker.position=dest
	var distance:float=start.distance_to(walker.position)
	walker.moving=distance>.0001
	if walker.moving:
		walker.face=Vector2(dir.x,dir.z)
		walker.advance_step(distance)
		stride+=distance
		if stride>.55:
			stride=0.
			g.audio.tread("port",walker.position)
	g.camera.rotation=Vector3(deg_to_rad(-g.Scale.PITCH),0.,0.)
	g.camera.size=8.32
	g.camera.position=BASE+Vector3(walker.position.x*.09,1.38,-1.14+walker.position.z*.39)+g.camera.basis.z*30.

func leave(g)->void:
	g.panel=""
	room.queue_free()
	g.sky.show()
	g.hero.moving=false
	g._camera(1.,true)
	g._update_targets()
	g.audio.foley("relay")

func key(g,k:int)->void:
	if k==KEY_ESCAPE:
		leave(g)
		return
	if k not in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:return
	var q=g.journey
	match target():
		"exit":
			leave(g)
			return
		"altar":
			if q.log.mark("chapel_lit"):
				sync(g)
				say("灯芯亮了。右手边那本簿子里，露出一角折过的纸。")
				g.audio.chime("found")
			else:say("灯罩上多了一枚指印。有人刚来过。")
		"book":
			if not q.log.done("chapel_lit"):say("「妈，别等我吃饭。要是先到了，就替我点盏灯。」")
			elif not q.log.done("chapel_reply") and q.field.bag.meal>=q.field.BAG_LIMIT:
				say("饭盒塞不下了。腾个空位再来拿吧。")
				return
			elif q.log.mark("chapel_reply"):
				q.field.give({"meal":1})
				say("纸条背面写着：「你点的灯，我从船上看见了。给你留了份热饭。」")
				g.audio.chime("leaf")
			else:say("纸条下多了一行小字：「这回换我等你。」")
		"bench":
			var f=q.field
			var food:float=f.food
			f.rest(not f.night())
			f.food=minf(food,f.food)
			q.shift.refill(f.seconds)
			g.health=f.max_hp()
			g.environment(0.)
			say("你被换班铃叫醒了。生命和体温已恢复。")
		_:
			say("正前方是灯台，右边有留言簿，左边的长椅可以休息。")
			return
	q.save()

func hud(h,g)->void:
	var f=g.journey.field
	h.Trim.plaque(h,Rect2(39,33,356,60))
	h._txt(Vector2(60,72),"归航礼拜堂     /     "+f.clock_text(),21,h.GOLD)
	var actions:={"altar":"看看灯台" if g.journey.log.done("chapel_lit") else "点一盏灯","book":"翻留言簿","bench":("休息到清晨" if f.night() else "休息到入夜")+"    饱腹最多减 12","exit":"返回泊位"}
	h.Trim.plaque(h,Rect2(127,669,1186,110))
	h._txt(Vector2(720,712),line if timer>0. else "灯台在正前方。右边有留言簿，左边的长椅可以休息。",22,h.PEARL,true)
	h._txt(Vector2(720,752),"WASD    移动          E    "+actions.get(target(),"查看四周")+"          Esc    返回泊位",18,h.GOLD,true)
