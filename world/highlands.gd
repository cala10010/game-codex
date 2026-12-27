extends RefCounted
const F=preload("res://core/frontier.gd")
const Props=preload("res://world/props.gd")
const Grove=preload("res://world/grove.gd")
const FIRE=Color("ff984b")
const TEAL=Color("8ee7de")

static func shore(h,north:bool)->void:
	var terrain:=SurfaceTool.new()
	terrain.begin(Mesh.PRIMITIVE_TRIANGLES)
	var previous:=[]
	for i in range(361):
		var x:float=-54.+.3*i
		var z:=F.stream(x)+(-2.76 if north else 2.76)
		var y:=.5 if north else .05
		var a:=Vector3(x,y,-34.65 if north else z)
		var b:=Vector3(x,y,z if north else 37.3)
		if i:
			for p in [a,previous[0],previous[1],previous[1],b,a]:terrain.add_vertex(p)
			if north:
				h._face(previous[1],b,b-Vector3.UP*2.,previous[1]-Vector3.UP*2.,Color("18434b"))
				h._face(previous[1],b,b-Vector3.UP*.18,previous[1]-Vector3.UP*.18,Color("629574"))
				if i%7==0:
					h.box(x,-.81,z,.39,h.rng.randf_range(.84,1.19),.31,Color("23555a"))
		previous=[a,b]
	var mesh:=MeshInstance3D.new()
	mesh.mesh=terrain.commit()
	mesh.material_override=Grove.material(h,5 if north else 6)
	h.add_child(mesh)

static func plant(h,id:String,p:Vector2,width:float,support:Vector2,tint:=Color.WHITE)->void:
	var y:=F.elevation(p.x,p.y)
	var s:=Props.place(h,id,Vector3(p.x,y+.019,p.y),width,tint,width*.28)
	s.flip_h=h.rng.randf()>.54 and id in ["maple","fig_tree","cliff","fungus","reed","bloom"]
	if support!=Vector2.ZERO:
		h.supports.append(Rect2(p-Vector2(support.x*.5,support.y),support))

static func bridge(h,x:float,ready:bool)->void:
	var z:=F.stream(x)
	for i in range(-13,14):
		var k:=z+i*.32
		if not ready and abs(i)<9:continue
		var y:=F.elevation(x,k)
		h.box(x,y-.18,k,3.28,.18,.298,Color("806443") if i%3 else Color("906f47"))
		for s in [-1.,1.]:
			var ux:float=x+s*1.54
			if (i+12)%6==0:
				h.box(ux,y-.58,k,.18,1.6,.18,h.DARK)
				h._light(ux,y+1.04,k,TEAL if ready else FIRE,.5)
				if not ready:continue
			if ready:h.box(ux,y+.54,k,.074,.089,.335,h.BRASS)

static func build(h,q)->void:
	shore(h,true)
	shore(h,false)
	Grove.plane(h,Vector3(0.,-.17,-3.4),Vector2(108.,15.),2)
	bridge(h,F.WEST,true)
	bridge(h,F.EAST,q.log.done("planks"))
	# Major silhouettes stand back from all interaction points.
	plant(h,"derrick",Vector2(-34.,-19.71),5.79,Vector2(4.2,2.13))
	plant(h,"glasshouse",Vector2(-9.,20.65),4.71,Vector2(3.89,2.12))
	plant(h,"dish",Vector2(41.7,-22.79),3.45,Vector2(2.07,1.2))
	plant(h,"tent",Vector2(-17.2,-26.35),2.46,Vector2(1.83,1.19))
	plant(h,"stove",Vector2(-15.29,-25.83),.77,Vector2.ZERO)
	plant(h,"cache",Vector2(-46.,18.91),1.33,Vector2.ZERO)
	plant(h,"sign",Vector2(-51.4,22.03),1.46,Vector2.ZERO)
	plant(h,"sign",Vector2(-51.,-24.36),1.46,Vector2.ZERO)
	plant(h,"relay",Vector2(43.77,17.62),2.31,Vector2(1.17,.59),Color("ffc88f"))
	for id in ["north_boards","wild_boards"]:
		plant(h,"sign",F.LOGS[id]-Vector2(.93,.3),1.19,Vector2.ZERO)
	for id in ["derrick","farm_lab","wild_post","wild_home","nest"]:
		var p:Vector2=F.LOGS[id]
		h.glow(p.x,F.elevation(p.x,p.y)+1.2,p.y-.39,2.32,FIRE if id!="wild_post" else TEAL,.6)
	if q.log.done("botany"):
		for x in [-12.,-6.]:
			plant(h,"flowers",Vector2(x,20.02),1.57,Vector2.ZERO)
	if q.log.done("mill"):
		for j in range(6):
			h.box(-34.11,.51,-26.62+j*.85,1.67,.04,.29,Color("654135"))
		for x in [-34.66,-33.56]:
			h.box(x,.54,-24.48,.09,.039,5.,h.STEEL)
	# Deterministic scenery keeps old saves walkable, independent of time and
	# foliage changes. Empty margins reserve ground around ore, quests and paths.
	var rng:=RandomNumberGenerator.new()
	rng.seed=590414
	var full:=[]
	for n in range(436):
		var p:=Vector2(rng.randf_range(-52.,52.),rng.randf_range(-32.,32.))
		if F.protected(p,2.18):continue
		var north:bool=p.y<F.stream(p.x)
		var id:="maple" if p.x<9. and not north else ("fungus" if absf(p.x)<19. and north else "cliff")
		var crowded:=false
		for site in full:
			if site.distance_to(p)<5.65:
				crowded=true
				break
		if crowded:continue
		full.append(p)
		var width:=rng.randf_range(3.37,5.7)
		var tint:=Color("c6e4e2").lerp(Color.WHITE,rng.randf())
		plant(h,id,p,width,Vector2(width*.39,1.07),tint)
		if id=="fungus":
			h.glow(p.x,.9,p.y+.13,1.44,TEAL,.49)
		if n%3==0:plant(h,"reed",p+Vector2(-1.03,.24),1.01,Vector2.ZERO)
	for n in range(210):
		var x:=rng.randf_range(-53.,53.)
		var z:=F.stream(x)
		var side:float=signf(rng.randf()-.5)
		if minf(absf(x-F.WEST),absf(x-F.EAST))<2.53:continue
		var shrub:=Vector2(x,z+side*rng.randf_range(2.76,3.22))
		plant(h,"reed" if n%6 else "bloom",shrub,rng.randf_range(.52,1.23),Vector2.ZERO,Color("93bf86") if side>0 else Color("86bfc2"))
	# Grass tufts and leaf litter form small drifts along the verge.
	for i in range(284):
		var p:=Vector2(rng.randf_range(-53.,53.),rng.randf_range(-32.,32.))
		if absf(p.y-F.stream(p.x))<3.5 or F.road(p):continue
		var north:bool=p.y<F.stream(p.x)
		var gold:bool=p.x<9. and not north
		if i%4==0:
			plant(h,"reed" if not north else "bloom",p,rng.randf_range(.46,1.),Vector2.ZERO,Color("f7b57a") if gold else Color("8bb9bb"))
		var light:Color=Color("ad622c") if gold else (Color("44828b") if absf(p.x)<17. else Color("735d55"))
		for j in range(7):
			var pt:=p+Vector2(rng.randf_range(-.62,.64),rng.randf_range(-.36,.34))
			var m:=rng.randf_range(.046,.163)
			h.box(pt.x,F.elevation(pt.x,pt.y)+.007,pt.y,m*1.32,m*.37,m*.88,light.lerp(Color("dabb90"),rng.randf()*.44))
	for x in range(-56,59,4):
		if x%12==0:plant(h,"maple" if x< -5 else ("fungus" if x<19 else "cliff"),Vector2(x,-34.35),rng.randf_range(3.74,5.91),Vector2.ZERO,Color("839bbc"))
		Props.place(h,"cliff",Vector3(x,-4.37,37.63),6.73,Color("715364"),0.)
		plant(h,"reed",Vector2(x,34.03),1.72,Vector2.ZERO)
	for x in [-54.,54.]:
		for z in range(-32,36,4):
			plant(h,"cliff",Vector2(x,z),4.11,Vector2.ZERO,Color("91abb4"))
