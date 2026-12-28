extends RefCounted
## One-shot pump sequences. State is committed before the sequence starts.
## Re-loading the site always builds the finished, traversable version.
const Props=preload("res://world/props.gd")
const SLIDE := 7.13
const ROOF := Vector3(10.52,.38,-3.34)
const CAP := Vector3(10.52,2.247,-4.46)
const TIMER := 4.82
var lamp:=""
var time:=TIMER
var arms:=[]
var strobes:=[]
var warnings:=[]
var spray:MeshInstance3D
var search:MeshInstance3D
var pulse:MeshInstance3D
var ship:Sprite3D
var shadow:MeshInstance3D
var cell:Sprite3D
var sparkle:MeshInstance3D


func point(h,at:Vector3,size:float,hue:Color,power:=.52)->MeshInstance3D:
	h.glow(at.x,at.y,at.z,size,hue,power)
	return h.get_child(-1)


static func height(x:float,z:float)->float:
	if x<9.45 or x>11.65 or z> -2.77 or z< -3.76:return 0.
	return .115*clampi(ceili((-z-2.77)/.23),1,3)


func build(h,q)->void:
	lamp=q.lamp
	cell=Props.place(h,"wick",Vector3(13.49,.47,-.18),.31,Color.WHITE,0.)
	sparkle=point(h,Vector3(13.49,.68,-.19),1.93,h.GOLD)
	if q.stage>=2:empty_case()
	for j in range(3):
		var z:float=-2.77-j*.23
		h.box(10.55,j*.115,(z-4.03)*.5,2.2,.115,z+4.03,h.STEEL)
		h.box(10.55,j*.115+.077,z,2.21,.037,.025,h.BRASS)
	h.landmarks["roof"]=Props.place(h,"beacon" if lamp=="roof" else "blackout",ROOF,1.88,Color.WHITE if lamp=="roof" else Color("a7c0c3"),.58)
	h.supports.append(Rect2(9.89,-3.98,1.24,.65))
	h.landmarks["bridge"]=Props.place(h,"lever",Vector3(8.14,.032,.17),1.07,Color("b1c1b8") if lamp=="roof" else Color.WHITE)
	h.supports.append(Rect2(7.85,-.38,.56,.52))
	for side in [-1.,1.]:
		var x:float=side*2.55
		Props.place(h,"traffic",Vector3(x,.026,2.62),.89,Color("c3d1d9"),.29)
		warnings.append(point(h,Vector3(x-.151,1.09,2.09),2.25,Color("ff5b18"),.92))
		warnings.append(point(h,Vector3(x-.15,1.17,2.13),.59,Color("ffb241"),1.))
	spray=MeshInstance3D.new()
	spray.mesh=PlaneMesh.new()
	spray.mesh.size=Vector2(5.08,4.17)
	spray.position=Vector3(0.,.041,4.55)
	spray.material_override=ShaderMaterial.new()
	spray.material_override.shader=preload("res://world/spillway.gdshader")
	spray.material_override.render_priority=0
	h.add_child(spray)
	flood(0.)
	if lamp=="bridge":
		bridge(h)
	elif lamp=="roof":
		beacon(h)
	else:
		point(h,Vector3(8.14,.68,-.12),1.45,h.GOLD,.36)


func empty_case()->void:
	cell.visible=false
	sparkle.visible=false


func bridge(h)->void:
	for side in [-1.,1.]:
		var x:float=side*SLIDE*.5
		var panel:=Props.plank(h,"span",Vector3(x,.017,.782),Vector2(SLIDE+.012,2.09),Color("a6c1be"))
		var fascia:=Props.place(h,"winch",Vector3(x,-.48,1.85),SLIDE+.008,Color("82a7a8"),0.)
		fascia.scale.y=.65
		fascia.remove_from_group("foreground")
		for slab in [panel,fascia]:
			slab.material_override.set_shader_parameter("span_clip",true)
			slab.material_override.set_shader_parameter("tile",3.9)
			arms.append([slab,slab.position,side])
		for j in range(4):
			var wx:float=x+side*(-2.39+j*1.59)
			strobes.append([point(h,Vector3(wx,.107,1.54),1.16,h.TEAL,.49),absf(wx)])
		h.lamp_at(side*3.92,.38,.74,3.06,Color("38aca9"))
	pulse=point(h,Vector3(8.03,.78,-.16),1.62,h.TEAL,.73)


func beacon(h)->void:
	pulse=point(h,CAP+Vector3(0,.04,.22),5.5,Color("ffb23c"),.83)
	search=MeshInstance3D.new()
	search.mesh=QuadMesh.new()
	search.mesh.size=Vector2(9.21,3.61)
	search.mesh.center_offset=Vector3(4.605,0.,0.)
	search.position=CAP+Vector3(0.,0.,.34)
	search.rotation_degrees.x=-32.
	search.material_override=ShaderMaterial.new()
	search.material_override.shader=preload("res://world/signal_cone.gdshader")
	search.material_override.render_priority=5
	h.add_child(search)
	ship=Props.place(h,"rescue",Vector3.ZERO,4.45,Color("dddccf"),0.)
	ship.visible=false
	Props.shade(h,Vector3.ZERO,5.32,1.49)
	shadow=h.get_child(-1)
	shadow.visible=false
	for pt in [Vector3(1.4,1.26,-.68), Vector3(1.96,1.3,-.72)]:
		var engine:=point(h,pt,2.65 if pt.x<1.5 else .81,h.TEAL,.72)
		engine.reparent(ship,false)
		engine.position=Vector3(pt.x,1.37,.21)
	sweep(0.)


func sweep(clock:float)->void:
	if not search:return
	var arc:=sin(1.14*clock-.45)
	search.scale.x=arc if absf(arc)>.001 else .001
	search.material_override.set_shader_parameter("intensity",.55*absf(arc))
	pulse.scale=Vector3.ONE*(.76+.37*(1.-absf(arc)))


func flood(t:float)->void:
	spray.visible=t>4.48
	if spray.visible:spray.material_override.set_shader_parameter("phase",t)
	var warning:=t>4.48 and (t>6. or sin((t-4.48)*11.3)>-.36)
	for light in warnings:light.visible=warning


func start(g)->void:
	time=0.
	g.panel="ignition"
	g.notice_life=0.
	g.audio.foley("relay",.68)
	pose()


func pose()->void:
	if lamp=="bridge":
		var extend:=smoothstep(.66,2.84,time)
		var raise:=smoothstep(1.6,3.17,time)
		for arm in arms:
			var base:Vector3=arm[1]
			arm[0].position=base+Vector3(arm[2]*SLIDE*(1.-extend),-.42*(1.-raise),0.)
		for led in strobes:led[0].visible=time>3.04+.101*led[1]
		pulse.visible=time>=.48
	else:
		pulse.visible=time>=.49
		search.visible=time>=.56
		sweep(time+.28)
		var f:=clampf((time-.56)/3.64,0.,1.)
		var arch:=sin(f*PI)
		ship.visible=f>0. and f<1.
		shadow.visible=ship.visible
		ship.position=Vector3(24.-36.*f,2.32+1.15*arch,-2.79+3.15*arch)
		ship.rotation_degrees.z=-4.5*cos(PI*f)
		shadow.position=Vector3(ship.position.x,.06,1.82+1.51*arch)


func tick(g,dt:float)->void:
	var previous:=time
	time=minf(TIMER,time+dt)
	if time>=.52 and previous<.52:g.audio.chime("found")
	if lamp=="bridge":
		if time>=.73 and previous<.73:g.audio.foley("sweep",.91,-15.)
		if time>=2.83 and previous<2.83:g.audio.foley("clang",.59,-11.)
		if time>=3.19 and previous<3.19:g.audio.foley("relay",.88,-11.)
	else:
		if time>=1.37 and previous<1.37:g.audio.foley("sweep",1.05,-12.)
		for t in [2.61,3.24]:
			if time>=t and previous<t:g.audio.foley("horn",1.13 if t<3. else 1.,-14.)
	pose()
	g._camera(dt)
	if time>=TIMER:finish(g)


func finish(g)->void:
	time=TIMER
	pose()
	g.panel=""
	g._note("桥面扣紧了。走中间这条路回船。" if lamp=="bridge" else "两声短笛。乔音看见雾灯了。")
	g._update_targets()


func shot()->Vector3:
	var amount:=smoothstep(.0,1.9,time)
	if lamp=="bridge":
		return Vector3(lerpf(6.51,.17,amount),.41,.04)
	return Vector3(lerpf(9.82,4.01,smoothstep(.9,3.31,time)),1.11,-1.63)


func frame()->float:
	if lamp=="bridge":return lerpf(8.47,11.38,smoothstep(.21,1.67,time))
	return lerpf(7.81,10.96,smoothstep(.92,2.63,time))


func caption()->String:
	if time<.72:return ""
	if lamp=="bridge":
		return "何伯    /    等等，我听见绞盘在转……" if time<2.84 else "何伯    /    哎，过来了！头一筐青菜给面摊留着。"
	return "乔音    /    岑野，再晃一下，我看见了！" if time<2.46 else "乔音    /    七号，给我留个空位。马上就到。"
