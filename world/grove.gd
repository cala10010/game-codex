extends RefCounted
## A crossing with two banks at different heights. The same functions
## generate the shoreline mesh, the walking surface and the local map.
const Props=preload("res://world/props.gd")
const SKY:=Color("75e8ee")
const GOLD:=Color("ffd284")
const CROSSINGS:=[-10.6,10.2]
const HALF:=1.39

static func stream(x:float)->float:
	return -1.46+sin(x*.38)*.63+sin(x*.71)*.23

static func ground(x:float,z:float)->float:
	var a:=stream(x)
	return .045+.69*(1.-smoothstep(a-1.26,a+1.26,z))

static func can_cross(x:float,z:float,powered:bool)->bool:
	if absf(stream(x)-z)>1.47: return true
	if powered and absf(x-2.97)<.92: return true
	for at in CROSSINGS:
		if absf(x-at)<HALF-.09: return true
	return false

static func bank(h,top:bool)->void:
	var s:=SurfaceTool.new()
	s.begin(Mesh.PRIMITIVE_TRIANGLES)
	var points:=[]
	for i in range(129):
		var x := -20.+40.*i/128.
		var z:=stream(x)+(-1.26 if top else 1.26)
		var y:=ground(x,z)
		var a:=Vector3(x,y,-13.22 if top else z)
		var b:=Vector3(x,y,z if top else 11.6)
		if i:
			for pt in [a,points[0],points[1],points[1],b,a]:
				s.add_vertex(pt)
			if top:
				h._face(points[1],b,b-Vector3.UP*1.4,points[1]-Vector3.UP*1.4,Color("18344a"))
				h._face(points[1],b,b-Vector3.UP*.12,points[1]-Vector3.UP*.12,Color("40735a"))
				if i%2==0:
					var ledge:float=h.rng.randf_range(.67,1.09)
					h.box(x,-.41,z+.02,.53,ledge,.28,Color("234048"))
					if absf(absf(x)-10.4)>1.55 and absf(x-2.97)>1.15:
						var width:float=1.18+.39*sin(x*2.325)
						Props.place(h,"cliff",Vector3(x,-.21,z+.87),width,Color("708980"),0.)
						if i%6==0:Props.place(h,"reed",Vector3(x,.58,z+.21),width*.72,Color("8bae74"),0.)
			else:
				h._face(points[1],b,b-Vector3.UP*5.2,points[1]-Vector3.UP*5.2,Color("0e243a"))
		points=[a,b]
	var terrain:=MeshInstance3D.new()
	terrain.mesh=s.commit()
	terrain.material_override=material(h,0 if top else 1)
	h.add_child(terrain)

static func material(h,kind:int)->ShaderMaterial:
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/meadow.gdshader")
	mat.set_shader_parameter("area",kind)
	mat.set_shader_parameter("terrain",h.TERRAIN)
	h.surfaces.append(mat)
	return mat

static func plane(h,pos:Vector3,span:Vector2,kind:int)->void:
	var p:=MeshInstance3D.new()
	var mesh:=PlaneMesh.new()
	mesh.size=span
	p.mesh=mesh
	p.material_override=material(h,kind)
	p.position=pos
	h.add_child(p)

static func grove(h,q)->void:
	h.lamp_at(-6.62,1.04,5.85,3.12,GOLD)
	h.lamp_at(2.78,1.23,-5.79,3.8,SKY if q.log.done("wheel") else GOLD)
	bank(h,true)
	bank(h,false)
	plane(h,Vector3(0.,-.22,-1.47),Vector2(40.,6.),2)
	for x in CROSSINGS:
		bridge(h,x,HALF,true)
	if q.log.done("wheel"):
		bridge(h,2.97,.97,false)
	for x in range(-21,24,4):
		Props.place(h,"cliff",Vector3(x,-5.,-14.2),5.98,Color("527189"),0.)
		if x%3:
			Props.place(h,"fig_tree",Vector3(x+.36,.69,-12.45),h.rng.randf_range(5.3,8.65),Color("6fa0a4"),0.)
		Props.place(h,"cliff",Vector3(x,-4.52,12.),5.91,Color("548795"),0.)
		if x%5:
			Props.place(h,"reed",Vector3(x-.4,-.11,11.8),2.86,Color("6897a4"),0.)
	fixture(h,"fig_tree",-14.28,-8.01,7.74,2.3)
	fixture(h,"wheel",2.74,-5.95,4.35,3.37)
	fixture(h,"cliff",-.83,-8.64,5.16,2.42)
	fixture(h,"cliff",10.15,-10.06,4.06,2.37)
	fixture(h,"fig_tree",18.55,-8.31,5.77,1.79)
	fixture(h,"fig_tree",-17.49,3.11,6.54,2.42)
	fixture(h,"cliff",-4.11,3.76,3.69,1.88)
	fixture(h,"fig_tree",13.16,3.77,5.91,1.72)
	fixture(h,"cliff",18.67,1.07,3.74,1.39)
	fixture(h,"bloom",-12.84,-7.79,1.63,.44)
	fixture(h,"sign",-16.66,8.24,1.68,.25)
	fixture(h,"sign",17.55,6.87,1.47,.23)
	fixture(h,"sign",15.17,-10.47,1.5,.26)
	fixture(h,"cart",-6.71,5.82,1.59,.63)
	fixture(h,"bench",3.6,8.41,1.83,.53)
	h.glow(-6.62,1.25,5.85,2.43,GOLD,.65)
	h.glow(2.78,2.73,-5.79,2.75,SKY if q.log.done("wheel") else GOLD,.46)
	# Small clusters of reed grass sit a short distance back from either bank.
	for i in range(38):
		var x:float=h.rng.randf_range(-19.8,19.8)
		if minf(absf(x+10.6),absf(x-10.2))<1.58 or absf(x-2.97)<1.25: continue
		var z:float=stream(x)+(1.6 if i%2==1 else -1.57)
		var v:float=h.rng.randf_range(.39,.89)
		Props.place(h,"reed",Vector3(x,ground(x,z)+.006,z),v,Color("7cafa3"),.18)
		if i%5==0:
			Props.place(h,"bloom",Vector3(x-.28,ground(x,z)+.008,z+.085),.47,Color("8ed5cf"),.14)
	for x in [-15.,-7.,1.,9.]:
		h.cable(x,x+8.,6.3,6.3,-12.2,1.43,h.DARK,.065)
		for i in range(1,8):
			var u:=float(i)/8.
			if i%2==0: h._light(x+i,6.17-5.72*u*(1.-u),-12.2,GOLD,.54)
	for x in [-16.6,-8.,1.21,8.44,15.98]:
		for i in range(3):
			h.box(x+i*.47,-.24,10.85,.48,h.rng.randf_range(.26,.66),.74,Color("193d46"))

static func fixture(h,id:String,x:float,z:float,w:float,d:float)->void:
	Props.place(h,id,Vector3(x,ground(x,z)+.014,z),w,Color.WHITE,d)
	h.supports.append(Rect2(x-w*.335,z-d,w*.67,d))

static func bridge(h,x:float,w:float,rope:bool)->void:
	var z:=stream(x)
	for i in range(16):
		var pz:=z+2.25-i*.3
		var y:=ground(x,pz)
		var col:Color=Color("78553f").darkened(.043*(i%3)) if rope else h.STEEL
		h.box(x,y-.097,pz,w*2.,.106,.289,col)
		for side in [-1.,1.]:
			h.box(x+side*(w-.08),y+.009,pz,.075,.011,.294,h.BRASS if rope else SKY)
	for side in [-1.,1.]:
		var sx:float=x+side*w
		for i in range(5):
			var pz:=z-2.25+i*1.13
			var y:=ground(x,pz)
			h.box(sx,y-.36,pz,.103,.98,.126,h.DARK)
			h.box(sx,y+.58,pz,.174,.072,.164,h.BRASS)
			if i%2==0: h._light(sx,y+.65,pz,GOLD if rope else SKY,.41)
			if i==4: continue
			var a:=Vector3(sx,y+.53,pz)
			for j in range(1,9):
				var u:=j/8.
				var b:=Vector3(sx,lerpf(y,ground(x,pz+1.13),u)+.53-.47*u*(1.-u),pz+1.13*u)
				h._face(a,b,b+Vector3.UP*.047,a+Vector3.UP*.047,Color("654032"))
				a=b

static func ridge(h,q)->void:
	plane(h,Vector3(0.,0.,1.07),Vector2(30.,11.08),3)
	h.box(0.,-.85,1.13,30.,.84,11.08,Color("254956"))
	for x in range(-15,17,3):
		Props.place(h,"cliff",Vector3(x,-3.67,6.78),4.61,Color("527675"),0.)
		if x%2==1:
			Props.place(h,"reed",Vector3(x,.0,6.56),1.42,Color("96bb96"),0.)
		h.box(x,-.23,-4.22,.18,.97,.18,h.STEEL)
		h._light(x,.77,-4.22,GOLD,.4)
		if x<15: h.cable(x,x+3.,.71,.71,-4.22,.28,h.INK,.063)
	Props.place(h,"fig_tree",Vector3(-12.,.03,-1.82),7.31,Color("f2c79e"),1.78)
	Props.place(h,"sign",Vector3(-12.2,.015,2.06),1.53)
	Props.place(h,"relay",Vector3(6.82,.025,-1.63),3.87,Color.WHITE if q.log.done("ruin") else Color("9aa5b0"),1.47)
	Props.place(h,"cliff",Vector3(12.93,.012,-1.07),4.12,Color("efbc92"),1.65)
	Props.place(h,"bench",Vector3(-1.21,.02,-2.04),1.96)
	Props.place(h,"bloom" if q.log.done("garden_ledge") else "flowers",Vector3(11.24,.015,2.84),2.21)
	h.supports.append_array([Rect2(-14.12,-4.5,4.07,2.62),Rect2(5.43,-4.6,2.73,2.87),Rect2(11.76,-4.5,2.9,3.29),Rect2(-2.,-2.61,1.58,.6)])
	h.glow(6.89,1.67,-1.26,3.28,SKY,.85 if q.log.done("ruin") else .31)
	for i in range(17):
		var x:float=h.rng.randf_range(-14.4,14.4)
		Props.place(h,"reed",Vector3(x,.02,-3.92),h.rng.randf_range(.49,1.86),Color("fce0a7"),.31)

