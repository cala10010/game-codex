extends RefCounted
## Site-specific collision, structures, lights and foreground scenery.
const Props = preload("res://world/props.gd")
const Scale = preload("res://world/scale.gd")
const Atlas = preload("res://core/atlas.gd")
const TORCH := Color("ff9749")
const SKY := Color("66e7fa")
const LILAC := Color("d796ff")


static func build(h, q) -> void:
	var w: float = Atlas.EDGES[h.zone].y
	if h.zone=="summer":
		preload("res://world/solstice.gd").build(h,q,load("res://world/district.gd"))
		return
	if h.zone == "haven":
		village(h,q)
	else:
		h.deck(0.,0.,1.12,2.*w,11.12)
		h.railing(-w,0.,-4.28,int(w),SKY)
		match h.zone:
			"gate":preload("res://world/solstice.gd").door(h,q,load("res://world/district.gd"))
			"ark": preload("res://world/bazaar.gd").build(h,q,load("res://world/district.gd"))
			"tower": tower(h,q)
			"zero": observatory(h,q)
			"dam": dam(h,q)
			"vault": vault(h,q)
			"sanctum": sanctum(h,q)
	for x in range(-int(w),int(w)):
		h.box(x,-4.12,6.54,.97,4.,.31,h.DARK)
		h.box(x,-2.23,6.78,.87,1.92,.17,h.STEEL if x%3==0 else h.INK)
		if x%4==0: h._light(x,-.32,6.93,TORCH if h.zone=="haven" else SKY,.55)
	for a in [-w,4.]:
		h.railing(a,0.,6.51,int((w-4.)/2.),h.GOLD)
	h.cable(-w,0.,-.42,-.72,7.,1.0,h.DARK,.142)
	h.cable(0.,w,-.3,-.78,7.,1.83,h.INK,.145)
	if h.zone not in ["vault","sanctum"]:
		for i in range(6):
			var x: float = (i-2.5)*5.38
			if i in [2,3]: continue
			if i == 0 and h.zone != "tower":
				Props.make(h,"cargo",x,-1.34,8.97,3.8,Color("697790"))
			else:
				Props.place(h,"flowers",Vector3(x,-1.42,8.91),3.2,Color("7c8eb3"))


static func fixture(h,id:String,x:float,z:float,w:float,depth:float,tint:=Color.WHITE) -> Sprite3D:
	var y: float = h.elevation(x,z)
	if depth>0.:
		h.supports.append(Rect2(x-w*.43,z-depth,w*.86,depth+.02))
	var face:=Props.place(h,id,Vector3(x,y+.016,z),w,tint,maxf(.55,depth*1.15))
	if id in ["inn","forge","postoffice","villa","parlor","greenhouse"] and depth>1.:
		preload("res://world/building.gd").build(h,face,id,minf(depth,w*.6))
	return face


static func ship(h, tint:Color) -> void:
	h.billboard(-9.25,-.35,Rect2(737,189,782,681),Scale.SHIP_BEAM,22,tint)
	h.supports.append(Rect2(-12.82,-4.43,7.10,4.02))
	Props.shade(h,Vector3(-9.18,.01,-.32),7.13,1.94)
	h.bollard(-6.06,0.,.06,SKY)
	for x in [-10.6,-9.3]:
		h.box(x,.001,-.36,.066,.017,2.78,SKY)
	h.glow(-9.92,.03,.81,1.36,SKY,.41)


static func village(h,q) -> void:
	h.lamp_at(-9.8,1.94,-5.39,3.2,TORCH)
	h.lamp_at(-.2,1.46,-5.46,3.48,Color("ff722b"))
	h.lamp_at(7.14,2.12,-5.22,3.55,SKY)
	if q.log.done("lift"):h.lamp_at(9.26,1.43,1.61,2.97,SKY)
	h.deck(0.,0.,2.91,30.,7.95)
	h.deck(0.,.60,-6.54,30.,7.12)
	h.railing(-15.,.60,-10.,15,TORCH)
	# Two real five-step staircases span the drainage trench.
	for x in [-7.2,3.2]:
		for i in range(5):
			var d := -.94 - (.2+.4*i)
			h.box(x,-.26,d,3.59,.38+.12*i,.404,Color("785542"))
			h.box(x,.117+.12*i,d+.18,3.61,.014,.048,Color("efa959"))
			for side in [-1.79,1.79]:
				h.box(x+side,.12*i,d,.097,.84,.11,h.DARK)
				h.box(x+side,.77+.12*i,d,.14,.08,.42,h.BRASS)
				if i%2==0: h._light(x+side,.89+.12*i,d,TORCH,.48)
	for pair in [[-15.,3],[-5.38,3],[5.03,5]]:
		h.railing(pair[0],.60,-3.09,pair[1],TORCH)
	preload("res://world/grove.gd").plane(h,Vector3(0.,-.79,-2.02),Vector2(30.,2.3),2)
	for i in range(84):
		var x:float=h.rng.randf_range(-14.,14.)
		var d:float=h.rng.randf_range(-2.96,-1.)
		h.box(x,-.99,d,h.rng.randf_range(.06,.49),.04,.02,Color("41a3ac"))
	fixture(h,"inn",-10.28,-5.52,5.76,4.6)
	fixture(h,"forge",-1.46,-5.55,5.55,4.7)
	fixture(h,"tank",7.24,-5.46,4.25,4.7)
	fixture(h,"flowers",1.82,-6.37,1.46,.75)
	fixture(h,"cart",-6.53,-7.55,1.35,.77)
	fixture(h,"bench",11.63,-7.55,1.71,.62)
	Props.make(h,"lamp",-5.01,.62,-5.57,2.14)
	Props.make(h,"lamp",10.67,.62,-5.66,2.12)
	h.glow(-9.8,2.01,-5.39,3.51,TORCH,.63)
	h.glow(.03,2.07,-5.46,2.61,TORCH,.62)
	h.glow(7.14,3.45,-5.22,2.67,SKY,.53)
	for x in [-13.4,-5.39,1.65,10.14,14.]:
		h.box(x,-.3,-9.65,.19,8.6,.22,h.DARK)
		h._light(x,6.,-9.4,TORCH,.58)
	for x in [-13.4,-5.4,2.6]:
		h.cable(x,x+8.,5.8,6.42,-9.35,1.24,h.DARK,.06)
		h.cable(x,x+8.,6.33,6.68,-9.36,.87,h.INK,.032)
	fixture(h,"sign",-12.5,1.02,1.52,.4)
	fixture(h,"sign",12.84,3.69,1.48,.34)
	fixture(h,"elevator",9.26,1.45,3.68,2.24,Color.WHITE if q.log.done("lift") else Color("81828d"))
	if q.log.done("lift"):
		h.glow(9.26,1.43,1.61,2.88,SKY,.62)
	fixture(h,"sign",7.31,5.86,1.17,.32)
	fixture(h,"bench",3.06,5.45,1.65,.62)
	fixture(h,"flowers",5.34,5.55,1.83,.74)
	for pt in q.field.SITES:
		for d in [-.82,.82]:
			h.box(pt.x+d,.012,pt.y,.034,.008,1.46,Color("9eb6b5"))
			h.box(pt.x,.012,pt.y+d,1.65,.008,.031,Color("b2b8aa"))
	for x in [-6.83,.21]:
		h.bollard(x,0.,2.43,TORCH)
	# Lights strung from the hut to the rain tower.
	for x in [-12.,-4.04,3.92]:
		h.cable(x,x+7.97,4.66,4.66,-5.16,.72,h.INK,.052)
		for k in range(8):
			var u := (k+.5)/8.
			h._light(x+u*7.97,4.57 - 2.88*u*(1.-u),-5.13,TORCH,.41)


static func tower(h,q) -> void:
	ship(h,Color("c9ddff"))
	for x in [-13.,-5.46,5.32,12.65]:
		h.box(x,-.15,-4.12,.48,10.,.41,Color("b5cde2"))
		h.box(x,0.,-3.9,.19,9.,.05,Color("394875"))
		h.box(x,0.,-3.81,.056,9.,.08,SKY)
		for i in range(4):
			h.box(x,i*2.42,-4.02,.73,.094,.72,Color("eeb36c"))
	h.box(0.,5.56,-4.21,28.,.31,.63,Color("dde9ff"))
	h.box(0.,5.45,-3.84,28.,.071,.13,h.BRASS)
	fixture(h,"postoffice",-1.57,-.61,4.56,3.88)
	fixture(h,"elevator",7.89,-.59,4.02,3.88)
	fixture(h,"flowers",1.57,-.22,1.58,.76)
	fixture(h,"bench",3.95,-.51,1.92,.54)
	fixture(h,"cart",11.34,1.,1.53,.73)
	fixture(h,"bench",6.18,4.93,1.84,.69)
	fixture(h,"flowers",-4.72,4.74,1.52,.65)
	h.glow(-1.56,1.23,-.28,2.86,TORCH,.32)
	h.glow(7.89,2.02,-.42,3.38,SKY,.51 if q.log.done("lift") else .13)
	for x in range(-5,11):
		h.box(x, .015, 3.64,.4,.018,.05,Color("af7f50"))


static func observatory(h,q) -> void:
	ship(h,Color("9a92ca"))
	for x in [-13.42,-5.21,5.81,12.21]:
		Props.make(h,"pier",x,-.14,-3.63,3.72,Color("6b72b4"))
	h.cable(-12.4,5.7,5.5,6.3,-3.9,3.25,h.DARK,.081)
	h.cable(-5.12,12.1,5.6,4.74,-3.81,1.52,h.DARK,.05)
	fixture(h,"greenhouse",.80,.05,5.26,4.31, Color.WHITE if q.log.done("garden") else Color("707eac"))
	fixture(h,"orrery",11.88,1.92,1.49,.66,Color.WHITE if q.log.done("stored") else Color("61729e"))
	if q.log.done("stored"):h.glow(11.88,1.18,1.92,2.73,SKY,.49)
	fixture(h,"relay",9.36,-.56,2.67,3.)
	fixture(h,"bench",-3.85,-.56,1.6,.66,Color("97839e"))
	for x in [-4.62,4.51,6.14,11.18]:
		fixture(h,"flowers",x,4.82,1.35,.54,Color("8374cf"))
		h.glow(x,.64,4.99,1.78,LILAC,.27)
	h.glow(.61,1.16,.34,3.55,SKY,.71 if q.log.done("garden") else .2)
	h.glow(9.32,1.8,-.36,2.91,LILAC,.42)


static func dam(h,q) -> void:
	for x in [-14.,-10.,-4.45,.85,7.44,13.54]:
		h.box(x,-3.,-5.3,1.,11.,1.45,Color("1f3845"))
		Props.make(h,"pier",x,-.22,-3.83,4.45,Color("5c8389"))
		h._light(x,3.23,-4.,TORCH,.77)
	for x in [-14.,-9.,-4.,1.,6.]:
		h.cable(x,x+9.6,5.6,4.51,-4.2,2.2,h.DARK,.094)
	for x in [-5.3,8.7]:
		h.bollard(x,0.,-2.65,SKY)
		h.bollard(x,0.,5.27,TORCH)
	fixture(h,"door",12.13,-.32,3.65,4.1,Color("668793"))
	fixture(h,"sign",-12.5,.4,1.34,.43)
	Props.make(h,"cargo",-8.68,.02,-2.52,1.99,Color("9eb6bf"))
	h.box(3.8,.004,5.02,2.12,.012,1.46,h.INK)
	for i in range(8):
		h.box(2.91+i*.25,.017,5.02,.085,.018,1.5,h.STEEL)
	for side in [-1.,1.]:
		h.box(3.8+side*1.04,.03,5.02,.02,.052,1.49,SKY)
	h.glow(3.8,.09,5.08,2.7,SKY,.45)
	if q.log.done("guardian"):
		fixture(h,"warden",11.01,2.42,2.92,.84,Color("657c89"))
		h.glow(11.1,1.52,2.54,2.32,SKY,.3)


static func vault(h,q) -> void:
	for x in [-13.4,-7.93,8.36,13.14]:
		Props.place(h,"spire",Vector3(x,-.11,-3.9),5.65,Color("657ea8"),0.)
	for x in [-4.,-1.84,2.36,4.85]:
		Props.place(h,"spire",Vector3(x,-.3,-4.6),h.rng.randf_range(1.17,2.36),Color("7d93af"),0.)
	for i in range(3):
		var x := -4.7+i*5.22
		var z := -1.41 if i==1 else -.27
		var tint:Color=[SKY,TORCH,LILAC][i]
		Props.place(h,"resonator",Vector3(x,.023,z),1.68 if i==1 else 1.38,tint.lerp(Color.WHITE,.33))
		h.glow(x,1.38,z+.39,2.81,tint,.98 if q.log.done("vault") else .31)
		h.box(x,.009,z+.1,1.73,.006,.076,tint)
	for x in [-12.,-7.3,-3.44,3.92,7.88,11.78]:
		Props.place(h,"spire",Vector3(x,-2.54,8.14),4.55,Color("404973"),0.)
	fixture(h,"gate",-11.27,.51,3.87,4.8,Color("8f9bbb"))
	fixture(h,"greenhouse",10.64,.28,3.72,4.52,Color("9e83b8"))
	h.glow(10.6,1.,.6,3.24,LILAC,.44)

	var hinge:=SKY if q.log.done("seed") else Color("626a8e")
	fixture(h,"gate",7.67,-2.49,1.91,1.74,hinge)
	h.glow(7.73,-.13,-2.01,1.6,hinge,.86)

static func sanctum(h,q)->void:
	var awake:bool=not q.log.done("oracle")
	fixture(h,"gate",-12.41,.68,3.58,4.78,Color("a4917e"))
	for sign_x in [-1.,1.]:
		for i in range(3):
			var x:float=(14.68-i*2.04)*sign_x
			Props.place(h,"spire",Vector3(x,-.57,-4.12),4.5-i*.85,Color("8395ae"),0.)
			Props.place(h,"spire",Vector3(x*.91,-2.66,8.67),4.9-i*.47,Color("4c6781"),0.)
		for k in range(5):
			var x:float=sign_x*(4.6+k*2.19)
			h.box(x,-1.2,-4.55,.56,1.92,.84,h.DARK)
			h._light(x,.84,-4.52,SKY if k%2==0 else TORCH,.61)
	var idx:=0
	for gate in ["moon_dial","sun_dial","star_dial"]:
		var p:Vector2=preload("res://core/landmarks.gd").GATES.sanctum[gate]
		var tint:Color=[SKY,TORCH,LILAC][idx]
		Props.place(h,"crystal",Vector3(p.x,.024,p.y),1.08,tint.lerp(Color.WHITE,.29))
		h.glow(p.x,.39,p.y+.17,1.84,tint,.74)
		idx+=1
	if not awake:
		Props.place(h,"resonator",Vector3(2.55,.01,.99),1.38,Color("ffe2ad"))
		h.glow(2.55,1.01,1.24,3.62,TORCH,.81)
		if q.log.done("chorus"):
			Props.place(h,"oracle",Vector3(6.15,1.03,-4.43),2.24,Color("98d4ee"),0.)
