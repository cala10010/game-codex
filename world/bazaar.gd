extends RefCounted
const Props=preload("res://world/props.gd")

const RED:=Color("f86b4c")
const GOLD:=Color("ffcb72")
const BLUE:=Color("68e8ed")
static func build(h,q,District)->void:
	District.ship(h,Color("fbcaae"))
	District.fixture(h,"fish",-1.02,.12,6.14,3.86)
	District.fixture(h,"trader",9.28,.33,6.16,3.72)
	District.fixture(h,"cart",4.17,-2.08,1.56,.61)
	District.fixture(h,"flowers",5.06,5.29,1.43,.55)
	District.fixture(h,"bench",-5.03,5.14,1.89,.56)
	District.fixture(h,"flowers",12.37,4.96,1.53,.65)
	for x in [-13.18,-5.38,3.94,13.08]:
		h.box(x,-.1,-4.52,.57,9.4,.52,h.INK)
		h.box(x-.12,-.1,-4.19,.059,9.4,.04,h.BRASS)
		for j in range(4):
			h.box(x,1.35*j,-4.34,.76,.13,.42,h.BRASS)
		h._light(x,3.94,-3.87,BLUE,.94)
		if x>12.:continue
		h.cable(x,x+9.,5.43,5.43,-3.95,1.18,h.DARK,.06)
		for j in range(1,10):
			var u:=float(j)/10.
			var y:=5.39-4.72*u*(1.-u)
			var xx:float=x+u*9.
			h.box(xx,y-.42,-3.92,.071,.48,.07,h.DARK)
			h.box(xx,y-.75,-3.85,.34,.42,.27,RED if j%3 else GOLD)
			for edge in [-.77,-.37]:
				h.box(xx,y+edge,-3.85,.27,.051,.28,h.INK)
			h.glow(xx,y-.53,-3.69,1.29,RED if j%3 else GOLD,.61)
	for x in [-3.19,1.25,6.6,11.84]:
		h.glow(x,1.58,.43,2.83,GOLD,.56)
	for x in [-4.6,4.19,13.24]:
		h.bollard(x,.0,1.24,GOLD)
	for x in [-1.58,8.26]:
		h.box(x,.004,2.42,5.37,.005,3.36,Color("532841"))
		for i in range(19):
			var y:=.83+.18*i
			h.box(x,.015,y,5.24,.004,.038,Color("6e3542"))
			for side in [-2.56,2.56]:
				h.box(x+side,.021,y,.14,.005,.124,h.BRASS if i%2 else GOLD)
		for z in [.83,4.02]:
			h.box(x,.024,z,5.24,.003,.054,h.BRASS)
	if q.log.done("recital"):
		for j in range(9):
			h._light(-.33+j*.76,3.67+.23*sin(j*.72),-.27,BLUE if j%2 else GOLD,.56)

