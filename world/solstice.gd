extends RefCounted
## An inhabited cylinder. Water runs down the gap between the arrivals
## platform and the piazza, crossed by two short limestone bridges.
const Props=preload("res://world/props.gd")
const IVORY=Color("d6ae7e")
const STONE=Color("8a6355")
const BRASS=Color("a06127")
const OLIVE=Color("284239")
const GOLD=Color("ffda70")
const MINT=Color("6bfff6")

static func promenade(h,x0:float,x1:float,z:float)->void:
	var n:=maxi(1,roundi((x1-x0)/1.86))
	var w:float=(x1-x0)/n
	for i in range(n+1):
		var x:=x0+i*w
		h.box(x,.0,z,.27,.72,.32,IVORY)
		h.box(x,.72,z,.38,.08,.41,STONE)
		if i%3==0:
			h.box(x,.8,z,.13,.24,.13,BRASS)
			h._light(x,1.09,z,GOLD,.68)
		if i==n:continue
		h.box(x+w*.5,.51,z,w,.109,.109,OLIVE)
		for j in range(4):h.box(x+w*(j+.5)*.25,.12,z,.049,.44,.05,BRASS)
	h.box((x0+x1)*.5,.01,z,x1-x0,.14,.27,IVORY)

static func build(h,q,d)->void:
	# Each deck has a slightly different undercroft.
	h.deck(-12.5,.0,1.12,11.,11.12)
	h.deck(7.,.0,1.12,22.,11.12)
	h.deck(-5.5,-.37,1.12,3.,11.12)
	for interval in [Vector2(-4.39,-2.82),Vector2(-.66,1.41),Vector2(3.57,6.44)]:
		h.supports.append(Rect2(-7.05,interval.x,3.10,interval.y-interval.x))
		for x in [-7.1,-3.9]:
			h.box(x,-.02,(interval.x+interval.y)*.5,.13,.26,interval.y-interval.x,IVORY)
	for z in [-1.74,2.49]:
		h.deck(-5.5,.0,z,3.01,2.16)
		for side in [-1.,1.]:
			h.box(-5.5,.0,z+side*1.08,3.4,.16,.21,IVORY)
			h.box(-5.5,.16,z+side*1.08,3.4,.033,.14,BRASS)
			for x in [-7.07,-3.93]:h.bollard(x,.01,z+side*1.08,GOLD)
	for a in [Vector2(-18.,-7.),Vector2(-4.,18.)]:
		promenade(h,a.x,a.y,-4.23)
		promenade(h,a.x,a.y,6.52)
		for index in range(24):
			var x:float=lerpf(a.x,a.y,index/23.)
			h.box(x,-4.48,6.45,(a.y-a.x)*.044,4.19,.32,STONE if index%6!=0 else IVORY)
		h.box((a.x+a.y)*.5,-.29,6.65,a.y-a.x,.24,.26,IVORY)
		h.box((a.x+a.y)*.5,-.57,6.68,a.y-a.x,.078,.13,BRASS)
	# Travertine ledge, brass piping and the shadowed service gallery below.
		for x in range(int(a.x),int(a.y),2):
			h.box(x+.34,-4.35,6.72,1.47,3.61,.25,Color("3b2631"))
			h.box(x+.34,-1.24,6.89,1.29,.19,.21,BRASS)
			h.box(x+.34,-1.17,7.02,1.06,.046,.05,GOLD)
			h.box(x+1.28,-4.22,6.75,.36,3.69,.37,STONE)
			h.box(x+1.28,-.92,6.98,.48,.34,.31,IVORY)
		for v in [-1.45,-1.65]:
			h.box((a.x+a.y)*.5,v,7.09,a.y-a.x,.081,.15,OLIVE)
	h.billboard(-13.24,-.26,Rect2(737,189,782,681),7.32,22,Color("fff0c6"))
	h.supports.append(Rect2(-16.75,-4.44,6.83,4.22))
	Props.shade(h,Vector3(-13.15,.01,-.29),7.13,1.94)
	for x in [-16.36,-9.79]:h.bollard(x,.0,.38,MINT)
	d.fixture(h,"sign",-8.82,1.10,1.33,.59)
	d.fixture(h,"citrus",-8.63,-1.61,2.37,.91)
	d.fixture(h,"bench",-11.31,4.86,2.12,.69)
	for x in [-15.24,-2.18,3.34,11.08,16.68]:
		d.fixture(h,"flowers",x,5.35,1.58,.59)
	d.fixture(h,"citrus",-2.64,-1.17,2.69,.99)
	d.fixture(h,"fountain",1.19,.09,3.16,1.65)
	h.glow(1.15,1.45,.08,3.16,GOLD,.23)
	d.fixture(h,"bench",.78,5.54,2.2,.61)
	d.fixture(h,"citrus",4.74,3.84,2.31,.83)
	d.fixture(h,"parlor",8.59,-.75,3.62,2.68)
	h.glow(8.45,2.03,-.67,3.03,GOLD,.25)
	d.fixture(h,"citrus",5.98,-1.84,1.92,.86)
	d.fixture(h,"villa",14.46,-.57,5.07,3.48)
	if q.log.done("room"):
		h.glow(13.61,.82,-.31,2.8,GOLD,.5)
		d.fixture(h,["flowers","citrus","bench","glasshouse"][q.patio],12.3,.23,1.45,.53)
	d.fixture(h,"bench",14.17,4.99,1.91,.66)
	d.fixture(h,"citrus",16.79,4.18,2.24,.82)
	for x in [-12.2,-4.4,5.11,12.9]:
		Props.place(h,"citrus",Vector3(x,-2.4,9.58),4.01,Color("625462"),0.)
		Props.place(h,"flowers",Vector3(x-1.81,-1.62,9.21),2.78,Color("8d7774"),0.)
	for x in [-16.49,-2.65,5.87,16.97]:
		h.box(x,.0,-4.16,.104,4.3,.12,OLIVE)
		h._light(x,4.31,-4.13,GOLD,.68)
	for pair in [Vector2(-16.49,-2.65),Vector2(-2.65,5.87),Vector2(5.87,16.97)]:
		h.cable(pair.x,pair.y,4.12,4.12,-4.16,.83,OLIVE,.033)
		for j in range(1,11):
			var k:=j/11.
			var height:=4.05-.83*4.*k*(1.-k)
			h.box(lerpf(pair.x,pair.y,k),height-.18,-4.13,.18,.2,.067,[IVORY,Color("dd6543"),Color("238f98")][j%3])

static func door(h,q,d)->void:
	d.fixture(h,"door",-12.43,.36,3.55,3.81,Color("c7d2ff"))
	d.fixture(h,"telescope",-5.33,.93,3.6,2.61)
	d.fixture(h,"orrery",2.,-.31,2.68,2.36)
	d.fixture(h,"relay",10.66,.55,2.83,3.24,Color("a7c6ef"))
	var log=q.log
	var tint:Color={"open":GOLD,"mail":Color("cd98ff"),"consent":MINT}.get(log.answers.get("mandate",""),Color("6ebcff"))
	for x in [-14.5,-9.7,-7.69,6.08,8.09,13.95]:
		Props.make(h,"pier",x,-.38,-3.93,2.88,Color("596d98"))
		h._light(x,2.68,-3.84,tint,.74)
	for x in [-8.12,6.52]:
		d.fixture(h,"bench",x,4.95,1.78,.61,Color("98b2ca"))
		h.bollard(x-1.11,.0,4.8,tint)
	h.glow(2.06,1.72,-.21,3.33,tint,.61)
	h.glow(10.71,1.94,.69,2.82,tint,.42)
	for i in range(17):
		var r:=Vector2.from_angle(float(i)/16.*PI)
		h.box(2.+3.64*r.x,.017,-.28+3.64*r.y,.114,.021,.11,tint)
		if log.done("return_beacon") and i%4==0:h.glow(2.+3.64*r.x,.038,-.28+3.64*r.y,1.86,tint,.54)

