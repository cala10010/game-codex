extends RefCounted
## Low terrace below the floodway. One terrain function is used for material
## placement, footsteps, the survey map, and movement over the two staircases.
const Props := preload("res://world/props.gd")
const Grove := preload("res://world/grove.gd")
const FRONT := 22.
const JOIN := 5.95
const LEVEL := -1.12
const STAIRS := [-10.26,10.26]
const HALF := 1.38
const COUNT := 10
const RUN := .4
const LANDING := JOIN+COUNT*RUN
const SHORE := Rect2(-18.42,LANDING,36.84,FRONT-LANDING)
const FIRE := Vector2(-4.75,14.74)
const HUT := Vector2(-7.29,13.86)
const CISTERN := Vector2(10.27,14.65)
const SHOAL := 2.74
const SPAN := 1.32
const CHANNEL := 1.49


static func stairs(center:float)->Rect2:
	return Rect2(center-HALF,JOIN,2.*HALF,LANDING-JOIN)


static func stream(z:float)->float:
	return .43+sin(z*.68)*.93


static func on_board(x:float,z:float)->bool:
	return absf(z-15.61)<SPAN and absf(x-stream(15.61))<SHOAL


static func height(x:float,z:float)->float:
	if z<LANDING:
		return LEVEL*clampi(roundi((z-JOIN)/RUN),0,COUNT)/COUNT
	if on_board(x,z):
		return LEVEL+.036
	return LEVEL


static func contains(v:Vector2)->bool:
	if v.y<LANDING:
		return absf(absf(v.x)-STAIRS[1])<HALF
	if not SHORE.has_point(v):return false
	return absf(v.x-stream(v.y))>CHANNEL+.14 or absf(v.y-15.61)<SPAN


static func build(h,q)->void:
	bank(h,true)
	bank(h,false)
	for side in [-1.,1.]:
		var sx:float=side*STAIRS[1]
		for j in range(COUNT+1):
			var z:=JOIN+j*RUN
			var y:=height(sx,z)
			h.box(sx,y-.35,z,2.*HALF+.24,.35,RUN,Color("453126"))
			# Each tread has a dark riser and a worn wooden lip.
			h.box(sx,y-.055,z,2.*HALF,.057,RUN+.014,Color("755235"))
			h.box(sx,y-.044,z+RUN*.5,2.*HALF,.05,.052,Color("ac8055"))
			for sign_x in [-1.,1.]:
				var x:float=sx+sign_x*(HALF+.075)
				h.box(x,y-.45,z,.12,.59,RUN,h.STEEL)
				if j%2==0 or j==5:
					h.box(x,y,z,.12,.74,.16,h.DARK)
					h.box(x,y+.54,z,.16,.107,.19,h.BRASS)
					if j%5==0:h._light(x,y+.72,z,h.GOLD,.47)
				if j<COUNT:
					var p:=Vector3(x,y+.63,z)
					var end:=p+Vector3(0.,LEVEL/COUNT,RUN)
					var w:=Vector3.RIGHT*.053
					var top:=Vector3.UP*.085
					h._face(p-w,end-w,end+w,p+w,h.DARK)
					h._face(p-w+top,end-w+top,end+w+top,p+w+top,h.BRASS)
					for offset in [-w,w]:
						h._face(p+offset,end+offset,end+offset+top,p+offset+top,h.STEEL)
		for x in [1.65,6.34,13.69,18.37]:
			Props.make(h,"pier",side*x,-2.83,7.46,2.76,Color("678a86"))
			Props.place(h,"reed",Vector3(side*(x+.54),LEVEL,10.51),1.42,Color("92ad75"),0.)
		for x in [2.9,4.4,7.01,13.04,15.25,16.75]:
			var pt:=Vector3(side*x,-1.98,9.41+.41*sin(x))
			Props.place(h,"cliff",pt,3.61,Color("879d8e"),0.)
		for j in range(4):
			var pt:=Vector3(side*18.41,LEVEL-.28,11.2+j*3.1)
			Props.place(h,"cliff",pt,2.36+.48*(j%2),Color("819984"),0.)
			Props.place(h,"reed",pt+Vector3(-side*.85,.23,.38),.88+.18*j,Color("7b9779"),0.)
		for j in range(8):
			var pt:=Vector3((2.54+j*2.18)*side,LEVEL-.19,22.91+.23*cos(j))
			Props.place(h,"reed",pt,1.09+.39*(j%3),Color("5d8162"),0.)
		for j in [0,2,5,7,10,12]:
			var z:float=10.+j
			if absf(z-15.61)<1.91:continue
			Props.place(h,"reed",Vector3(stream(z)+1.44*side,LEVEL-.07,z),.74+.24*(j%2),Color("93ab79"),0.)
		for i in range(2):
			var xx:float=side*(15.17+i*1.08)
			Props.place(h,"fig_tree",Vector3(xx,LEVEL,12.1-i*1.58),4.65+i*.74,Color("84a4ae"),.82)
		h.supports.append(Rect2(14.33 if side>0. else -16.71,9.89,2.38,2.22))
		var canopy:=Props.place(h,"fig_tree",Vector3(side*14.63,LEVEL,20.59),5.25,Color("608593"),1.79)
		canopy.flip_h=side>0.
		h.supports.append(Rect2(side*14.63-.47,19.98,.94,.72))
		Props.place(h,"fig_tree",Vector3(side*7.21,LEVEL-.43,23.83),4.18,Color("56797f"),0.)
	# The board is a horizontal surface. The far handrail can be seen behind
	# the player's legs, the near edge is physically below the walking surface.
	var x0:=stream(15.61)
	# Stone footings with timber end beams anchor both ends in the path.
	for side in [-1.,1.]:
		var end:float=x0+side*SHOAL
		for i in 4:
			var z:=14.605+i*.67
			h.box(end+side*.13,LEVEL-.1,z,.43,.123,.658,Color("49493f") if i%2 else Color("555143"))
		h.box(end,LEVEL-.15,15.61,.143,.2,2.74,Color("553420"))
		for z in [14.36,16.86]:
			h.box(end,LEVEL+.045,z,.17,.028,.21,h.STEEL)
			h.box(end,LEVEL+.073,z,.063,.024,.062,h.BRASS)
		Props.shade(h,Vector3(end,LEVEL,15.61),1.45,3.74)
		Props.place(h,"reed",Vector3(end+side*.18,LEVEL-.08,14.02),.78,Color("92ac79"),0.)
	var board:=Props.plank(h,"footboard",Vector3(x0,LEVEL+.036,15.61),Vector2(2.*SHOAL,2.*SPAN),Color("b5aa99"))
	board.material_override.set_shader_parameter("tile",5.)
	board.material_override.set_shader_parameter("boardwalk",true)
	var back:=Props.place(h,"footrail",Vector3(x0,LEVEL+.062,14.27),5.52,Color("dbdcca"),0.)
	back.remove_from_group("foreground")
	back.scale.y=1.48
	var edge:=Props.place(h,"footedge",Vector3(x0,LEVEL-.18,16.98),5.59,Color("baa28e"),0.)
	edge.remove_from_group("foreground")
	for s in [-1.,1.]:
		var x:float=x0+2.58*s
		h.glow(x,LEVEL+.35,14.24,1.38,h.GOLD,.54)
		h.lamp_at(x,LEVEL+.41,14.21,1.67,h.GOLD)
		Props.place(h,"iris",Vector3(x0+2.35*s,LEVEL,17.47),1.16,Color("beb976"),0.)
	for point in [Vector2(-.54,12.08),Vector2(.52,13.54),Vector2(-1.05,17.95),Vector2(.8,20.34),Vector2(6.34,22.93),Vector2(-4.63,23.25)]:
		Props.place(h,"lily",Vector3(point.x,LEVEL-.21,point.y),.94,Color("a7cab2"),0.)
	for j in range(19):
		var x:float=-17.79+j*1.92
		if absf(x)<2.1:continue
		var id:="willow_rock" if j%3!=1 else "iris"
		Props.place(h,id,Vector3(x,LEVEL-.18,22.35+.21*sin(j*.74)),1.62+.34*cos(j*3.61),Color("698679"),0.)
	# Shelter, stove socket and the eastern catchment.
	h.landmarks["river_hut"]=Props.place(h,"shelter",Vector3(HUT.x,LEVEL+.018,HUT.y-.38),4.58,Color("e1eaf2"),1.57)
	preload("res://world/building.gd").build(h,h.landmarks.river_hut,"shelter",2.14)
	h.supports.append(Rect2(HUT.x-2.12,HUT.y-2.65,4.19,2.19))
	h.lamp_at(HUT.x+.13,LEVEL+1.27,HUT.y-.15,3.57,Color("ffb14e"))
	h.glow(HUT.x+.10,LEVEL+1.39,HUT.y-.45,2.82,Color("ffb451"),.4)
	if q.shift.stove:
		h.landmarks["river_stove"]=Props.place(h,"stove",Vector3(FIRE.x,LEVEL+.028,FIRE.y),1.18)
		h.lamp_at(FIRE.x,LEVEL+.65,FIRE.y,3.84,Color("ff8e3b"))
		h.glow(FIRE.x,LEVEL+.77,FIRE.y,2.96,Color("ff9c31"),.43)
	else:
		h.landmarks["river_stove"]=Props.place(h,"tool_cart",Vector3(FIRE.x,LEVEL+.028,FIRE.y),1.03,Color("98adbe"))
	h.supports.append(Rect2(FIRE.x-.38,FIRE.y-.57,.76,.56))
	h.landmarks["rain_tank"]=Props.place(h,"catcher",Vector3(CISTERN.x,LEVEL+.023,CISTERN.y),1.38,Color("c5dbc6"))
	h.supports.append(Rect2(CISTERN.x-.52,CISTERN.y-.69,1.04,.67))
	h.glow(CISTERN.x,LEVEL+1.41,CISTERN.y,2.1,h.TEAL,.3)
	h.lamp_at(CISTERN.x,LEVEL+.79,CISTERN.y,2.3,h.TEAL)
	h.landmarks["steps_garden"]=Props.place(h,"glasshouse",Vector3(6.82,LEVEL+.018,12.01),3.39,Color("a0cbbd"))
	h.supports.append(Rect2(5.42,10.04,2.65,1.98))
	for pt in [Vector2(-16.18,16.05),Vector2(-3.48,11.13),Vector2(-11.74,19.09),Vector2(11.15,18.12),Vector2(3.36,19.57)]:
		Props.place(h,"willow_rock" if pt.y>16. or pt.x<0. else "iris",Vector3(pt.x,LEVEL+.02,pt.y),1.19,Color("8aa19a"),.35)
	Props.place(h,"bench",Vector3(-12.52,LEVEL+.023,14.33),1.8,Color("d3cad0"))
	h.supports.append(Rect2(-13.37,13.98,1.67,.42))
	if q.shift.tape!="":
		h.landmarks["shore_radio"]=Props.place(h,"radio",Vector3(-12.46,LEVEL+.47,14.42),.79,Color("ffdcb4"),0.)
		var hue:=Color("ffd584") if q.shift.tape=="supper" else Color("7fe3d9")
		h.glow(-12.42,LEVEL+.97,14.48,1.4,hue,.39)
		if not q.shift.listened:Props.place(h,"logbook",Vector3(-13.1,LEVEL+.47,14.46),.47,Color.WHITE,0.).name="ShoreNote"
	var plants:=[]
	for n in [0,1,2]:
		var loc:=Vector3(6.+float(n)*.76,LEVEL+.19,12.26-.17*(n%2))
		var sprout:=Props.place(h,"reed",loc,.58,Color("6fbc62"),.39)
		var fruit:=Props.place(h,"berry",loc,.75,Color.WHITE,.5)
		plants.append([sprout,fruit])
	h.set_meta("pots",plants)
	flower(h,0)
	# Keep the far corners covered all the way to the 16:9 camera limits.
	Grove.plane(h,Vector3(0.,LEVEL-.27,20.54),Vector2(43.,30.56),2)
	h.set_meta("brook",h.surfaces.back())


static func bank(h,left:bool)->void:
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	var prev:=[]
	for i in range(51):
		var z:=lerpf(LANDING,FRONT,i/50.)
		var outer:float=SHORE.position.x if left else SHORE.end.x
		var edge:=stream(z)-CHANNEL if left else stream(z)+CHANNEL
		var a:=Vector3(outer,LEVEL,z)
		var b:=Vector3(edge,LEVEL,z)
		if i:
			for pt in [a,prev[0],prev[1],prev[1],b,a]:mesh.add_vertex(pt)
			h._face(prev[1],b,b-Vector3.UP*.7,prev[1]-Vector3.UP*.7,Color("172f3a"))
			if absf(z-15.61)>1.71 and i%3==0:
				var id:="willow_rock" if i%12!=0 else "iris"
				var piece:=Props.place(h,id,Vector3(edge,LEVEL-.19,z+.24),.79+.33*absf(cos(z*2.9)),Color("799175"),0.)
				piece.flip_h=i%2==0
		prev=[a,b]
	var ground:=MeshInstance3D.new()
	ground.mesh=mesh.commit()
	var mat:=Grove.material(h,9)
	mat.set_shader_parameter("shore",preload("res://assets/strand.png"))
	ground.material_override=mat
	h.add_child(ground)

static func flower(h,progress:int)->void:
	if not h.has_meta("pots"):return
	for pair in h.get_meta("pots"):
		pair[0].visible=progress==1
		pair[1].visible=progress==2
