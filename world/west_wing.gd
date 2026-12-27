extends RefCounted
## West of the berth. The stage is walkable, including the three low risers.
const Props = preload("res://world/props.gd")
const Scale = preload("res://world/scale.gd")
const X := Scale.THEATRE_X
const HEIGHT := .255


static func height_at(x: float, z: float) -> float:
	if z < -2.25:
		return 0.
	var border := maxf(absf(x-X) - 4.12, z-.91)
	if border <= 0.:
		return HEIGHT
	if border < .26:
		return .17
	if border < .54:
		return .085
	return 0.


static func build(h, evening: bool) -> void:
	h.deck(-23., 0., 1.23, 18., 11.34)
	h.railing(-31.92,0,-4.1,9,h.GOLD)
	h.railing(-32.,0,6.72,9,h.GOLD)
	for x in range(-32,-14):
		h.box(x,-2.6,6.74,.98,2.56,.48,h.STEEL if x%4==0 else h.DARK)
		h.box(x,-2.42,7.,.71,2.25,.26,h.INK)
		if x%3==0: h._light(x,-.53,7.21,h.GOLD,.86)
	h.cable(-32.,-14.,-1.,-.7,7.15,1.3,h.DARK,.135)
	for x in [-31.8,-26.8,-15.55]:
		h.box(x,0.,-4.4,.42,9.,.51,h.INK)
		h.box(x-.08,0.,-4.1,.11,9.,.17,h.EDGE)
		for y in [2.3,5.,5.4]:
			h.box(x,y,-4.26,.61,.17,.6,h.STEEL)
			h._light(x,y+.08,-3.96,Color("ffae68"),.57)
	for a in [-31.8,-26.8,-15.55]:
		var b := -26.8 if a < -30 else (-15.55 if a < -18. else -11.8)
		h.cable(a,b,6.,6.,-4.1,1.10,h.DARK,.085)
		h.cable(a,b,5.61,5.61,-4.,1.44,h.DARK,.034)
		for i in range(1,10):
			var u := float(i)/10.
			h._light(lerpf(a,b,u),5.51 - 5.76*u*(1.-u),-4.,h.GOLD if i%2 else Color("ff8399"),.38)
	# Stage trim, wooden slats, apron and recessed footlights.
	for level in range(3):
		var half := 4.64 - .26*level
		h.box(X,.085*level,-.40,half*2,.084,2.*(half-2.81),Color("493448"))
		h.box(X,.085*level+.059,half-3.205,half*2,.026,.032,h.BRASS)
	for k in range(29):
		var timber := Color("965744").darkened(.12+fmod(k*.214,.26))
		h.box(X+(k-14)*.284,HEIGHT-.002,-.4,.279,.005,2.62,timber)
	h.box(X,HEIGHT+.004,-.60,5.3,.006,2.26,Color("8b4b51"))
	h.box(X,HEIGHT+.011,-.60,5.21,.006,2.18,Color("53253a"))
	for z in [-1.49,.28]:
		h.box(X,HEIGHT+.02,z,5.08,.006,.038,h.BRASS)
		for i in range(-7,8):
			var sx:=X+i*.34
			h.box(sx,HEIGHT+.021,z,.074,.007,.13,h.GOLD)
	for side in [-1.,1.]:
		for i in range(10):
			var tile := .152*(i-4.5)
			h.box(X+2.41*side,HEIGHT+.021,-.58+tile,.074,.007,.071,h.GOLD if i%2 else h.BRASS)
	for i in range(-9,10):
		h.box(X+i*.072,HEIGHT+.022,-.58,.076,.009,.08+.55*pow(1.-absf(i)/9.,2.),h.BRASS)
	for i in range(-6,7):
		if i not in [-1,0,1]:
			h._light(X+.65*i,HEIGHT+.012,.81,h.GOLD,.36)
	Props.place(h,"curtain",Vector3(X,HEIGHT,-1.7),8.4,Color.WHITE,0.)
	h.supports.append(Rect2(X-4.12,-4.45,8.24,2.9))
	for sign_x in [-1.,1.]:
		var x: float = X+3.48*sign_x
		h.glow(x,2.34,-1.56,1.58,Color("ffb43f"),.42)
		h.glow(X+1.52*sign_x,1.02,-.14,2.62,Color("ffba5a") if sign_x < 0. else Color("ff6f89"),.17)
		Props.place(h,"flowers",Vector3(X+3.69*sign_x,.26,.04),1.12)
		h.supports.append(Rect2(X+3.69*sign_x-.45,-.24,.91,.56))
		Props.place(h,"bench",Vector3(X+2.47*sign_x,.025,4.67),1.73)
		h.supports.append(Rect2(X+2.47*sign_x-.83,4.22,1.66,.58))
	h.glow(X,4.38,-1.54,1.94,Color("ffa43a"),.41)
	Props.place(h,"door",Vector3(-29.48,.01,-2.36),3.64)
	Props.place(h,"sewing",Vector3(-26.55,.01,.42),1.82)
	Props.place(h,"cart",Vector3(-29.59,.01,3.85),1.31)
	Props.make(h,"lamp",-27.31,.0,-2.32,2.12)
	h.supports.append_array([Rect2(-31.2,-4.46,4.,2.24),Rect2(-27.5,-.18,1.94,.71),Rect2(-30.08,3.16,1.,.76)])
	Props.place(h,"sewing",Vector3(-14.3,.02,-.59),1.74)
	Props.place(h,"flowers",Vector3(-15.59,.02,-1.11),1.09)
	h.supports.append(Rect2(-16.16,-1.8,2.82,1.41))
	Props.make(h,"lamp",-14.3,.0,-3.46,2.15)
	Props.place(h,"bench",Vector3(-11.45,.01,4.86),1.8)
	h.supports.append(Rect2(-12.34,4.34,1.76,.7))
	Props.place(h,"sign",Vector3(-10.23,.04,1.15),1.38)
	h.supports.append(Rect2(-10.46,.78,.45,.44))
	for x in [-29.,-25.,-17.,-13.3]:
		Props.place(h,"flowers",Vector3(x,-.56,8.12),2.5,Color("8193ba"))
	if evening:
		for i in range(12):
			h._light(X+float(i-6)*.48,3.06+.14*sin(float(i)*1.35),-1.39,Color("ffc560"),.27)
		for i in range(7):
			h._light(-3.3+i*.73,3.04+.18*sin(float(i)*2.),-3.49,Color("ffbc53"),.38)
