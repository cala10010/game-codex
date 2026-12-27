extends RefCounted
const Grove=preload("res://world/grove.gd")
const Props=preload("res://world/props.gd")
const H=preload("res://core/habitat.gd")
const FURNISH:={
	"dome":2.14,"relay_pad":.94,"press":1.46,"store":1.14,
	"hut":2.04,"turret":1.51,"benchkit":1.83,"nursery":1.73,
	"solar":1.57,"catcher":1.21,"light":.63,"fence":1.83}
const CYAN:=Color("80e8ef")
const FIRE:=Color("ffc05c")

static func piece_for(kind:String)->String:
	return {"dome":"glasshouse","relay_pad":"relay","press":"derrick","store":"cache","light":"resonator"}.get(kind,kind)

static func build(h,q)->void:
	if q.log.answers.get("mandate","")=="open":
		Props.place(h,"orrery",Vector3(9.36,.04,-6.63),2.11)
		h.glow(9.36,1.03,-6.59,2.65,CYAN,.49)
	Grove.plane(h,Vector3(0,0,1.65),Vector2(34.,18.6),4)
	h.box(0.,-.62,1.66,34.,.61,18.6,Color("27434b"))
	for side in [-1.,1.]:
		for z in [-6.78,-3.68,7.92]:
			Props.place(h,"fig_tree" if z< -6. else "cliff",Vector3(side*15.66,.0,z),5.16,Color("a4cabb"),.64)
			h.supports.append(Rect2(side*15.66-1.25,z-2.07,2.5,2.13))
		h.box(side*11.76,.004,1.76,.047,.006,13.42,h.BRASS)
		for z in [-5.,8.57]:
			h.bollard(side*11.76,.0,z,FIRE)
	for z in [-5.,8.57]:
		h.box(0.,.005,z,23.54,.009,.034,h.BRASS)
	for x in range(-17,20,3):
		Props.place(h,"cliff",Vector3(x,-4.61,11.08),5.69,Color("5888a0"),0.)
		Props.place(h,"reed",Vector3(x,.02,10.72),1.73,Color("bccd95"),0.)
		Props.place(h,"reed",Vector3(x,.02,-7.08),1.71,Color("91b596"),0.)
		if x%2==0:
			Props.place(h,"bloom",Vector3(x-1.1,.02,-6.86),1.25,Color("9dbfbd"))
	for x in range(-12,13,6):
		h.box(x,.0,-7.47,.13,2.49,.13,h.DARK)
		if x<12:
			h.cable(x,x+6.,2.48,2.48,-7.41,.57,h.INK,.052)
			for j in range(1,8):
				var u:=j/8.
				h._light(x+u*6.,2.34-2.28*u*(1.-u),-7.4,FIRE,.48)
	Props.place(h,"sign",Vector3(-14.04,.02,3.63),1.61)
	Props.place(h,"cache",Vector3(-13.21,.02,.05),1.29)
	Props.place(h,"relay",Vector3(13.81,.02,2.12),2.3)
	h.glow(-13.21,.61,.11,1.52,CYAN,.44)
	h.glow(13.81,1.47,2.5,2.,FIRE,.51)
	h.supports.append_array([Rect2(-14.24,3.32,.45,.33),Rect2(-13.81,-.59,1.1,.61),Rect2(13.05,.8,1.43,1.29)])
	if q.log.done("farewell"):
		for i in range(12):
			h._light(-10.8+1.92*i,1.71,-7.03,CYAN,.71)

static func yard(g)->void:
	var h=g.site
	var q=g.journey
	if h.zone not in ["bank","wild"]: return
	var land=q.settlement
	var power:bool=land.powered()
	h.supports.resize(h.fixed_size)
	if h.build_layer:
		h.remove_child(h.build_layer)
		h.build_layer.queue_free()
	h.build_layer=Node3D.new()
	h.add_child(h.build_layer)
	for k in land.plots:
		var info:Dictionary=land.plots[k]
		var kind:String=info.kind
		var center:Vector2=land.location(int(k))
		var pt:Vector3=g.at(center)
		if kind not in ["stone","floor"]: h.supports.append(land.footprint(int(k),kind,info.get("turn",false)))
		var anchor:=Node3D.new()
		h.build_layer.add_child(anchor)
		anchor.position=pt
		if info.get("turn",false) and kind in ["fence","wall"]:
			anchor.position.z-=0.03
			anchor.rotation.y=PI*.5
		if kind=="wall":
			for i in range(5):
				block(anchor,Vector3(.0,.14+i*.26,.0),Vector3(1.94,.249,.24),Color("576474") if i%2 else Color("48515f"))
			for side in [-.87,.87]:
				block(anchor,Vector3(side,.741,.016),Vector3(.17,1.48,.31),Color("b77a51"))
			block(anchor,Vector3(.0,1.28,.0),Vector3(1.91,.089,.28),CYAN)
		elif kind=="floor":
			for j in range(6):
				block(anchor,Vector3(0.,.0,(j-2.5)*.36),Vector3(2.05,.023,.345),Color("955a3c") if j%2 else Color("b58055"))
		elif kind=="fence":
			for side in [-.77,0.,.77]:
				block(anchor,Vector3(side,.45,0),Vector3(.147,.91,.16),Color("72473e"))
				block(anchor,Vector3(side,.96,0),Vector3(.16,.12,.17),FIRE)
			for edge in [.32,.7]:
				block(anchor,Vector3(0.,edge,.036),Vector3(1.94,.11,.14),Color("b48754"))
		elif kind=="stone":
			for i in range(4):
				var p:=Vector3((i%2-.5)*1.034,.0,(int(i/2)-.5)*1.08)
				block(anchor,p,Vector3(1.01,.02,1.05),Color("63777a") if i%3 else Color("758584"))
		else:
			var piece:=piece_for(kind)
			var powered:bool=kind not in ["turret","benchkit","press","dome","relay_pad"] or power
			var hue:=Color.WHITE if powered else Color("6d7287")
			Props.place(anchor,piece,Vector3.ZERO,FURNISH[kind],hue,.77)
			if kind in ["hut","light","catcher","turret","relay_pad","dome"] and powered:
				var glow:=MeshInstance3D.new()
				anchor.add_child(glow)
				var plane:=QuadMesh.new()
				plane.size=Vector2(2.66,2.66)
				glow.mesh=plane
				glow.position=Vector3(0,.71,.26)
				glow.rotation_degrees.x=-32
				var mat:=ShaderMaterial.new()
				mat.shader=h.SHINE
				mat.set_shader_parameter("light_color",Color(FIRE if kind in ["light","hut"] else CYAN,.51))
				glow.material_override=mat
			if info.level==2:
				for v in [-.55,.55]:
					block(anchor,Vector3(v,.09,.103),Vector3(.205,.072,.22),CYAN)
	g.fixed_points=g.Places.points(h.zone,q)

static func block(parent:Node,pos:Vector3,sz:Vector3,tint:Color)->void:
	var b:=MeshInstance3D.new()
	parent.add_child(b)
	var cube:=BoxMesh.new()
	cube.size=sz
	b.mesh=cube
	b.position=pos
	var mat:=StandardMaterial3D.new()
	mat.shading_mode=BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color=tint
	b.material_override=mat

