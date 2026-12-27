extends "res://tools/rig.gd"
## Limb animation in model coordinates. Each hand has a fixed elbow chain.
## Wind-up and contact have separate timing so the blade can read at 1x.
const P=preload("res://actors/poses.gd")
var sheet_index:=0
var clip:=""
var time:=0.
var force:=0.
var drive:=0.
var wind:=0.
var recoil:=0.
var curve:=0.
var forward_leg:=1.
var grip_frame:=Vector2.ZERO
var tip_frame:=Vector2.ZERO
signal blade_frame(index:int,row:int,tick:int,hilt:Vector2,edge:Vector2)

func _draw()->void:
	keyed_pose=true
	for c in range(4):
		var index:=sheet_index*4+c
		clip=P.CLIPS[index]
		for row in range(8):
			guide=row
			front=cos(row*PI/4.)
			lateral=absf(sin(row*PI/4.))
			facing=-1. if row>4 else 1.
			for tick in range(P.FRAMES):
				center=P.tile(index,row,tick).position+P.SOLE
				time=float(tick)/(P.FRAMES-1)
				force=smoothstep(.08,.42,time)*(1.-smoothstep(.58,.99,time))
				wind=sin(PI*clampf(time/.33,0.,1.))
				drive=smoothstep(.21,.52,time)
				recoil=smoothstep(.16,.27,time)*(1.-smoothstep(.31,.63,time))
				curve=smoothstep(.03,.88,time)
				forward_leg=1. if lateral>.1 or front<0. else -1.
				if clip=="reverse":forward_leg*=-1.
				pose(0)
				if index<3:blade_frame.emit(index,row,tick,grip_frame,tip_frame)

func stance(base:Vector3)->Vector3:
	match clip:
		"cut","reverse","sweep":
			base.z+=94.*force-38.*wind
			base.y-=45.*force+16.*wind
			if clip=="sweep":
				base.x+=68.*force*(drive*2.-1.)
				base.y-=38.*force
		"dash":
			base.z+=25.*force
			base.y-=116.*sin(PI*time)
		"fire":
			base.z+=45.*force-48.*recoil
			base.y-=28.*force
		"guard":
			base.y-=78.*force
			base.z-=21.*force
		"hurt":
			base.z-=59.*recoil
			base.y-=71.*sin(PI*time)
		"fall":
			base.y-=336.*curve
			base.z+=68.*curve
	return base

func foot(s:float,p:Vector3)->Vector3:
	var leading:bool=s==forward_leg
	match clip:
		"cut","reverse","sweep":
			p.z+=(172. if leading else -60.)*force
			if leading:p.y+=52.*wind
			p.x+=s*56.*force
		"dash":
			var span:=sin(PI*time)
			p.z+=(195. if leading else -222.)*span
			p.y+=(44. if leading else 91.)*sin(PI*time)
			p.x+=s*36.*span
		"fire","guard":
			p.z+=(102. if leading else -67.)*force
			p.x+=s*30.*force
		"hurt":p.z-=(34. if leading else 105.)*sin(PI*time)
		"fall":
			p.z-=(176. if leading else 289.)*curve
			p.x+=s*55.*curve
			p.y+=10.*curve
	return p

func lean_angle()->float:
	var turn:=lateral*.83+.16
	match clip:
		"cut","reverse":return turn*(.28*force-.13*wind)
		"sweep":return turn*(.32*force-.2*wind)-front*.19*force
		"dash":return .64*turn*sin(PI*time)
		"fire":return turn*(.15*force-.21*recoil)
		"guard":return .17*turn*force
		"hurt":return -.36*turn*recoil
		"fall":return (.68*turn+.31)*curve
	return 0.

func reach(s:float,near:bool,shoulder:Vector3,elbow:Vector3,wrist:Vector3)->Array:
	# Rotate the shoulder with the jacket. Aiming and recoil both use the same
	# distance between elbow and hand, with caps on the wrist's reach.
	var a:=shoulder
	var lean:=lean_angle()
	a.z+=183.*sin(lean)*lateral
	a.x+=183.*sin(lean)*front
	a.y+=191.*(cos(lean)-1.)
	var resting:=Vector3(s*43.,-256.,26.)
	var goal:=resting
	var twist:=.0
	var out:=Vector3(.71*s,-.78,-.6)
	match clip:
		"cut","reverse","sweep":
			twist=-1. if clip=="reverse" else 1.
			if near:
				var lift:=lerpf(179.,-118.,drive)*twist
				var reach_z:=180.+101.*sin(drive*PI)
				var h:=Vector3(s*(104.-153.*drive),lift,reach_z)
				if clip=="sweep":
					h=Vector3(s*222.*cos(PI*drive),-36.+72.*sin(PI*drive),202.+109.*sin(PI*drive))
				goal=resting.lerp(h,maxf(wind*.95,force))
				out.y=-.7
			else:goal=resting.lerp(Vector3(61.*s,-90.,-173.),force)
		"dash":
			goal=resting.lerp(Vector3(62.*s,-97.,-238. if near else 101.),sin(time*PI))
		"fire":
			var up:=smoothstep(.0,.23,time)*(1.-smoothstep(.57,1.,time))
			goal=resting.lerp(Vector3(s*(18. if near else -112.),8.+56.*recoil,(273. if near else 203.)-35.*recoil),up)
		"guard":
			goal=resting.lerp(Vector3(-103.*s,24. if near else -56.,167.),force)
		"hurt":
			goal=resting.lerp(Vector3(143.*s,-52.,165.),recoil)
		"fall":
			goal=resting.lerp(Vector3(36.*s,-266.,104. if near else 36.),curve)
	if goal.length()>290.:goal=goal.normalized()*290.
	var length:=maxf(goal.length(),8.)
	var line:=goal/length
	var split:=clampf((length*length+138.*138.-155.*155.)/(2.*length),0.,138.)
	var dir:=(out-line*out.dot(line)).normalized()
	var e:=a+line*split+dir*sqrt(maxf(0.,138.*138.-split*split))
	return [a,e,a+goal]

func polygon_at(origin:Vector2,angle:float,points:Array,color:Color)->void:
	var arr:=PackedVector2Array()
	for pt in points:
		var p:=Vector2(pt[0],pt[1]).rotated(angle)+origin
		p.x=clampf(p.x,-94.,94.)
		p.y=clampf(p.y,-130.,25.)
		arr.append(center+Vector2(p.x*facing,p.y).round())
	if Geometry2D.triangulate_polygon(arr).size()>=3:
		draw_colored_polygon(arr,color)

func equipment(near:bool,wrist:Vector2)->void:
	if not near:return
	var w:Vector2=wrist*.1
	if clip=="fire":
		var a:float=lerpf(.99,-.06+.67*front,smoothstep(.0,.24,time)*(1.-smoothstep(.55,.96,time)))-recoil*.27
		polygon_at(w,a,[[-4,-7],[18,-7],[21,-5],[26,-5],[26,2],[9,2],[5,7],[-1,7]],Color("161426"))
		polygon_at(w,a,[[-2,-6],[16,-6],[19,-3],[24,-3],[24,0],[5,0]],Color("627a92"))
		polygon_at(w,a,[[5,-5],[17,-5],[19,-3],[6,-3]],Color("9cfff8"))
		polygon_at(w,a,[[18,-6],[21,-6],[21,.2],[18,.2]],Color("ffa44a"))
		if time>=.2 and time<.34:
			polygon_at(w,a,[[25,-3],[33,-7],[31,-3],[45,0],[32,1],[37,6],[25,2]],Color("c5fffa"))
	elif clip in ["cut","reverse","sweep","guard"]:
		var arc:float=-1.18+drive*2.06
		if clip=="reverse":arc=-arc
		if clip=="sweep":arc=lerpf(-1.45,.56,drive)
		if clip=="guard":arc=-1.21
		var unholster:=smoothstep(.0,.16,time)*(1.-smoothstep(.76,1.,time))
		var a:=lerpf(.67,arc,unholster)
		var length:=maxf(7.,(44.+4.*sin(drive*PI))*unholster)
		if clip=="guard":length=37.*unholster
		grip_frame=w*Vector2(facing,1.)
		tip_frame=grip_frame+Vector2.from_angle(a)*Vector2(facing,1.)*length
		polygon_at(w,a,[[-9,-2.5],[8,-2.5],[8,2.5],[-9,2.5]],Color("171629"))
		polygon_at(w,a,[[3,-6],[7,-5],[8,5],[4,6]],Color("e49450"))
		if length<=8.:return
		polygon_at(w,a,[[7,-3],[length-6.,-2],[length+3.,-1],[length-4.,3],[7,3]],Color("299eb6"))
		polygon_at(w,a,[[7,-1],[length+2.,-.3],[length-4.,2],[8,2]],Color("c1fff5"))
		polygon_at(w,a,[[7,-3],[12,-3],[12,3],[8,3]],Color("e2bf76"))
