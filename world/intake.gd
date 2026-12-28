extends RefCounted
## Pump modules share their XZ footprints between mesh, minimap, locomotion
## and the route finder. Rects butt at their short edges, no portal triggers.
const Props=preload("res://world/props.gd")
const Grove=preload("res://world/grove.gd")
const BACK:=-16.0
const Strand:=preload("res://world/strand.gd")
const FRONT:=Strand.FRONT
const JOIN:=-3.75
const LEVEL:=1.32
const STEPS:=12
const RUN:=.36
const LANDING:=JOIN-STEPS*RUN
const STAIRS:=[-8.45,8.45]
const HALF:=1.33
const DECKS:=[
	Rect2(-19.30,JOIN,12.04,9.7), Rect2(7.26,JOIN,12.04,9.7),
	Rect2(-7.26,JOIN,14.52,2.66), Rect2(-7.26,2.68,14.52,3.27)]
const BRIDGE:=Rect2(-7.26,-.12,14.52,1.8)
# The old settling pool leaves a walkable ring around its perimeter.
const TERRACES:=[
	Rect2(-12.,-13.65,8.8,5.58), Rect2(3.2,-13.65,8.8,5.58),
	Rect2(-3.2,-10.02,6.4,1.95), Rect2(-3.2,-13.65,6.4,1.55),
	Rect2(-6.,BACK,12.,2.35)]
const POOL:=Rect2(-3.2,-12.1,6.4,2.08)

static func floodway(p:Vector2)->bool:
	return absf(p.x)<2.35 and p.y>2.55 and p.y<=Strand.JOIN

static func stairs(x:float)->Rect2:
	return Rect2(x-HALF,LANDING,2.*HALF,JOIN-LANDING)

static func height(z:float)->float:
	return clampi(roundi((JOIN-z)/RUN),0,STEPS)*LEVEL/STEPS

static func contains(v:Vector2,opened:bool)->bool:
	if v.y>=Strand.JOIN:return Strand.contains(v)
	if v.y>=JOIN:
		for r in DECKS:
			if r.has_point(v):return true
		return opened and BRIDGE.has_point(v)
	if v.y>=LANDING:
		return absf(absf(v.x)-STAIRS[1])<HALF
	for r in TERRACES:
		if r.has_point(v):return true
	return false

static func build(h)->void:
	for r in TERRACES:
		var c:Vector2=r.get_center()
		Grove.plane(h,Vector3(c.x,LEVEL,c.y),r.size,7)
		h.box(c.x,LEVEL-1.63,c.y,r.size.x,1.62,r.size.y,Color("2a4544"))
	# A dark spillway and load-bearing piers anchor the raised walks.
	Grove.plane(h,Vector3(0.,-.72,-6.2),Vector2(27.,6.8),2)
	for x in [-10.5,-6.4,-3.55,.65,4.9,10.64]:
		h.box(x,-1.3,-8.22,.51,2.65,.68,h.DARK)
		h.box(x,.16,-8.08,.72,.16,.83,h.STEEL)
		h.box(x,-.45,-8.12,.71,.09,.72,h.BRASS)
		Props.make(h,"pier",x,-1.18,-7.76,2.33,Color("728985"))
	h.box(0.,-.93,-8.29,24.,2.18,.26,Color("21363e"))
	for y in [.1,.43]:
		h.box(0.,y,-7.93,23.7,.16,.18,Color("494336"))
	h.cable(-6.4,4.9,.99,1.1,-7.61,1.,h.DARK,.075)
	Grove.plane(h,Vector3(0.,LEVEL-.09,POOL.get_center().y),POOL.size,8)
	for i in range(16):
		var x:float=-3.+.4*i
		for z in [-12.11,-10.03]:
			h.box(x,LEVEL-.18,z,.385,.24+.05*sin(i*3.6),.26,Color("3a564e"))
		if i in [0,1,2,7,12,13,15]:
			Props.place(h,"reed",Vector3(x,LEVEL,-10.01),.36+.13*(i%4),Color("99b588"),.23)
	for x in [-3.21,3.21]:
		h.box(x,LEVEL-.18,-11.07,.32,.29,2.3,h.STEEL)
		h.box(x,LEVEL+.11,-11.07,.17,.04,2.3,h.BRASS)
	for x in [-2.46,-1.86]:
		h.box(x,LEVEL-.12,-11.96,.29,.41,.66,h.DARK)
		h.box(x,LEVEL-.068,-11.65,.34,.35,.11,Color("875335"))
		h.box(x,LEVEL,-11.57,.24,.22,.067,h.INK)
	for side in [-1.,1.]:
		for i in ([0,2,3,4] if side>0. else [1,2,6]):
			var x:float=side*(.25+i*.43)
			Props.place(h,"reed",Vector3(x,LEVEL,-12.14),.45+.18*(i%3),Color("93b699"),.21)
		var sx:float=8.45*side
		for i in range(STEPS+1):
			var z:float=JOIN-i*RUN
			var y:=height(z)
			h.box(sx,y-.38,z,HALF*2.+.28,.385,RUN,Color("60442f"))
			for sign_x in [-1.,1.]:
				var x:float=sx+sign_x*(HALF+.035)
				h.box(x,y-.47,z,.14,.57,RUN,h.STEEL)
				if i%4==0:
					h.box(x,y,z,.1,.82,.11,h.DARK)
					h._light(x,y+.82,z,h.GOLD,.42)
				if i<STEPS:
					var a:=Vector3(x,y+.7,z)
					var b:=Vector3(x,y+.81,z-RUN)
					h._face(a,b,b+Vector3.UP*.054,a+Vector3.UP*.054,h.BRASS)
		Props.place(h,"cliff",Vector3(side*10.79,LEVEL,-11.98),4.22,Color("bcd4cc"),1.12)
		h.supports.append(Rect2(side*10.79-1.23,-13.52,2.46,1.75))
		Props.place(h,"fig_tree",Vector3(side*8.8,.7,-14.1),6.2,Color("7fabb0"),0.)
		Props.make(h,"pier",side*5.4,.16,-16.48,5.3,Color("7dada1"))
		for j in range(4):
			Props.place(h,"reed",Vector3(side*(4.9+.58*j),LEVEL,-8.25),.68+.17*(j%3),Color("8ca979"),.18)
	# Rails face the drop. Leave the two stair mouths open.
	h.railing(-6.,LEVEL,-8.18,6,h.BRASS)
	h.railing(-5.9,LEVEL,-15.96,6,h.TEAL)
	Props.place(h,"wheel",Vector3(-2.64,LEVEL,-14.59),3.34,Color("bdcfc9"),1.18)
	h.supports.append(Rect2(-3.64,-15.94,2.02,1.39))
	Props.place(h,"bench",Vector3(2.7,LEVEL,-15.08),1.91,Color("dcc9ad"))
	h.supports.append(Rect2(1.79,-15.62,1.82,.58))
	Props.make(h,"lamp",4.13,LEVEL,-15.,1.58)
	h.glow(4.08,LEVEL+1.,-14.7,2.1,h.GOLD,.49)
	# Lunch box on the north bench.
	h.landmarks["intake_book"]=Props.place(h,"lunch",Vector3(2.7,LEVEL+.474,-14.88),.61,Color.WHITE,0.)
	h.lamp_at(4.05,LEVEL+1.,-14.8,3.4,Color("f89647"))
	h.cable(-5.36,5.4,4.53,5.25,-16.,1.11,h.DARK,.074)
	for x in [-5.36,5.4]:h.box(x,.7,-16.,.14,4.68,.12,h.DARK)
