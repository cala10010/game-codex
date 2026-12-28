extends RefCounted
## The back of the orbital hall opens onto two overhead galleries. Entries
## are ground-level holes in the balustrade. These same rectangles drive V.
const Props = preload("res://world/props.gd")
const BACK := -16.45
const STEPS := 13
const DEPTH := .37
const LEVEL := 1.43
const JOIN := -3.75
const LANDING := JOIN - STEPS * DEPTH
const EAST:=11.43
const STAIRS := [-13.51, -.62, EAST]
const HALF := 1.31
const LOUNGE := Rect2(-22.7,BACK,11.34,LANDING-BACK)
const WINDOW := Rect2(-5.68,BACK,10.52,LANDING-BACK)
const ARCADE := Rect2(-11.36,-14.18,5.68,3.84)
const WALK:=Rect2(WINDOW.end.x,-14.18,5.0,3.84)
const DOCK:=Rect2(WALK.end.x,-14.18,3.16,LANDING+14.18)
const PARTS := [LOUNGE, WINDOW, ARCADE, WALK, DOCK]


static func step_rect(center: float) -> Rect2:
	return Rect2(center-HALF,LANDING,HALF*2.,JOIN-LANDING)


static func above(p: Vector2) -> bool:
	if p.y < LANDING:
		for r in PARTS:
			if r.has_point(p):return true
	else:
		for center in STAIRS:
			if absf(p.x-center)<=HALF:return true
	return false


static func height(z: float) -> float:
	return clampi(roundi((JOIN-z)/DEPTH),0,STEPS)*LEVEL/STEPS


static func stairs(h,x: float) -> void:
	for i in range(STEPS+1):
		var z := JOIN-i*DEPTH
		var y := height(z)
		h.box(x,y-.42,z,HALF*2.+.25,.424,DEPTH,Color("364156"))
		h.box(x,y-.012,z+DEPTH*.5-.014,HALF*2.+.09,.025,.056,Color("997044"))
		for sign_x in [-1.,1.]:
			var side:float=x+sign_x*(HALF+.054)
			h.box(side,y-.47,z,.127,.64,DEPTH,h.STEEL)
			if i%4==0 or i==STEPS:
				h.box(side,y,z,.093,.73,.107,h.DARK)
				h._light(side,y+.09,z,h.GOLD,.42)
			if i<STEPS:
				var post := Vector3(side,y+.72,z)
				var end := post+Vector3(0.,LEVEL/STEPS,-DEPTH)
				h._face(post,end,end+Vector3.UP*.065,post+Vector3.UP*.065,Color("bd8056"))
				h._face(post-Vector3.UP*.37,end-Vector3.UP*.37,end-Vector3.UP*.34,post-Vector3.UP*.34,h.STEEL)


static func upper_walk(h, q) -> void:
	for section in PARTS:
		var center:Vector2=section.get_center()
		h.deck(center.x,LEVEL,center.y,section.size.x,section.size.y)
		h.box(center.x,LEVEL-.65,section.end.y,section.size.x,.14,.11,h.INK)
		h.box(center.x,LEVEL-.13,section.end.y,section.size.x,.043,.065,h.BRASS)
	for x in STAIRS:
		stairs(h,x)
		# The first and last lamps spill onto both the landing and the steps.
		if x==EAST:continue # Reserve the existing fixture budget for the two busy entrances.
		h.lamp_at(x-.97,.59,JOIN-.32,2.19,Color("fdba6a"))
		h.lamp_at(x+.97,LEVEL+.57,LANDING+.14,2.54,Color("8dddea"))
	h.railing(-22.54,LEVEL,-16.42,5,h.GOLD)
	h.railing(-5.6,LEVEL,-16.42,5,h.TEAL)
	h.railing(-11.64,LEVEL,-14.16,3,h.GOLD)
	h.railing(-11.48,LEVEL,-10.4,3,h.GOLD)
	h.railing(-22.72,LEVEL,-8.5,4,h.GOLD)
	h.railing(-5.88,LEVEL,-8.56,2,h.GOLD)
	h.railing(.82,LEVEL,-8.56,2,h.TEAL)
	for x in [-22.48,-11.49,-5.49,4.69]:
		h.box(x,-.78,-16.66,.38,10.61,.52,h.STEEL)
		h.box(x+.11,-.73,-16.39,.128,10.58,.12,h.DARK)
		h.box(x,LEVEL,-16.44,.61,1.1,.47,h.DARK)
		h._light(x,LEVEL+1.1,-16.41,h.GOLD,.64)
	h.cable(-22.48,-11.49,LEVEL+6.24,LEVEL+5.94,-16.09,1.59,h.DARK,.064)
	h.cable(-11.49,-5.49,LEVEL+5.94,LEVEL+5.03,-16.09,1.25,h.DARK,.046)
	h.cable(-5.49,4.69,LEVEL+5.03,LEVEL+6.49,-16.09,1.95,h.DARK,.058)
	for x in [-21.68,-12.1,-4.76,4.26]:
		h.box(x,-6.,LANDING-.4,.49,LEVEL+5.59,.72,h.DARK)
		h.box(x+.15,-6.,LANDING-.07,.09,LEVEL+5.67,.11,h.STEEL)
		h.box(x,-1.2,LANDING-.4,.62,.2,.93,h.BRASS)
	# The underside of the galleries faces the dock, rather than empty space.
	for x in [-21.42,-15.98,-4.2,3.03]:
		Props.place(h,"girder",Vector3(x,-2.86,LANDING+.08),3.07,Color("424d67"),0.)
		h.glow(x-.69,-1.31,LANDING+.14,1.53,Color("f79c39"),.31)
	for side in [-22.61,-11.42,-5.57,4.77]:
		for z in [-15.93,-14.19,-10.3,-8.78]:
			h.box(side,LEVEL,z,.13,.88,.15,h.STEEL)
		for z in [-15.11,-9.54]:
			h.box(side,LEVEL+.82,z,.1,.073,1.98,h.BRASS)
		if side<-22.:
			h.box(side,LEVEL+.82,-12.21,.094,.069,3.81,h.BRASS)
	# Overhead cargo walk. Keep the inside of the rail free for the stairs.
	h.railing(4.8,LEVEL,WALK.position.y,4,h.TEAL)
	h.railing(4.8,LEVEL,WALK.end.y,2,h.GOLD)
	for z in [-14.12,-11.53,-8.76]:
		h.box(13.,LEVEL,z,.14,1.,.15,h.STEEL)
	h.box(13.,LEVEL+.88,-11.46,.13,.084,5.56,h.BRASS)
	h.box(13.,LEVEL+.46,-11.46,.085,.05,5.56,h.STEEL)
	Props.place(h,"hoist",Vector3(11.67,LEVEL-.08,-14.69),3.31,Color("a4b4cb"),0.)
	Props.place(h,"girder",Vector3(7.21,LEVEL-6.38,-10.12),3.65,Color("48567c"),0.)
	h.glow(11.63,LEVEL+1.13,-14.1,3.04,h.GOLD,.4)
	h.bollard(9.84,LEVEL,-10.3,h.GOLD)
	# Left gallery: broadcast booth, quiet seating and a sewing machine.
	piece(h,"door",-21.04,-15.0,3.34,Color("bbb1be"))
	preload("res://world/building.gd").build(h,piece(h,"booth",-17.41,-14.53,3.84),"booth",1.65)
	piece(h,"sewing",-12.96,-14.93,1.93)
	piece(h,"bench",-20.7,-10.38,2.03)
	piece(h,"flowers",-19.02,-10.48,.93)
	piece(h,"flowers",-12.1,-9.08,1.)
	h.supports.append_array([Rect2(-22.65,-16.45,3.,1.49),Rect2(-19.23,-16.41,3.64,1.94),
		Rect2(-13.92,-15.55,1.97,.7),Rect2(-21.71,-10.74,2.88,.55)])
	h.glow(-17.34,LEVEL+1.42,-14.42,2.21,Color("ff9233"),.23)
	h.glow(-17.37,LEVEL+1.8,-14.44,1.65,Color("ff6a46"),.32)
	h.glow(-18.36,LEVEL+3.32,-14.41,1.21,h.GOLD,.47)
	# Eastern window. The children have laid out their navigation project
	# beside the telescope. Leave the center aisle free for the player.
	piece(h,"bench",.7,-15.06,2.08)
	piece(h,"flowers",2.53,-15.19,.99)
	h.landmarks["quay_scope"]=piece(h,"telescope",-3.52,-14.17,2.63,Color("d1e6f2"))
	h.landmarks["star_model"]=piece(h,"orrery",3.54,-12.07,1.9,Color("ffe2bc"))
	# A low planter and two service fittings break up the exposed deck edge.
	for z in [-15.85]:
		piece(h,"flowers",4.68,z,.95,Color("8faaa4"))
		h.glow(4.75,LEVEL+.31,z,1.27,h.GOLD,.24)
	for z in [-14.68,-9.32]:
		h.bollard(4.84,LEVEL,z,h.TEAL)
	piece(h,"flowers",-4.89,-8.96,1.23)
	h.supports.append_array([Rect2(-4.51,-15.18,2.05,1.04),Rect2(-.33,-15.56,3.34,.61),
		Rect2(2.95,-12.74,1.32,.78)])
	h.glow(3.45,LEVEL+1.12,-12.12,2.14,h.GOLD,.33)
	h.lamp_at(3.44,LEVEL+1.09,-12.07,3.1,h.GOLD)
	h.lamp_at(-17.27,LEVEL+1.35,-14.77,3.21,Color("ff9662"))
	h.lamp_at(-3.42,LEVEL+1.44,-14.64,3.88,Color("76aeff"))


static func piece(h,id:String,x:float,z:float,width:float,tint:=Color.WHITE)->Sprite3D:
	return Props.place(h,id,Vector3(x,LEVEL+.018,z),width,tint)


static func concourse(h,q) -> void:
	upper_walk(h,q)
	h.lamp_at(-3.73,1.04,.19,2.42,Color("ffad4f"))
	Props.place(h,"tool_cart",Vector3(-4.19,.02,.22),1.13)
	h.glow(-4.21,1.18,.34,1.54,h.GOLD,.44)
	h.supports.append(Rect2(-4.66,-.18,.94,.47))
	Props.place(h,"radio",Vector3(-2.68,.016,-.58),1.12)
	h.supports.append(Rect2(-3.12,-1.13,.89,.48))
	h.glow(-2.79,.85,-.56,1.03,Color("ff9544"),.24).name="DialLight"
	update_dial(h,q.shift)
	h.landmarks["night_board"]=Props.place(h,"dispatch",Vector3(1.97,.029,-1.67),1.62)
	h.supports.append(Rect2(1.31,-2.21,1.3,.59))
	h.glow(1.98,1.26,-1.66,1.84,h.GOLD,.38)
	if q.lamp=="roof":
		Props.place(h,"rescue",Vector3(8.56,.035,-2.27),2.31,Color("a6c4d8"),1.51)
	elif q.lamp=="bridge":
		Props.place(h,"case",Vector3(9.34,.03,1.25),.88)
	# A freighter is being loaded one storey down.
	Props.place(h,"hoist",Vector3(11.89,-2.49,10.52),5.8,Color("415c81"),0.)
	Props.place(h,"girder",Vector3(-11.99,-2.14,10.18),3.12,Color("475472"),0.)
	Props.place(h,"girder",Vector3(16.42,-1.42,-2.41),4.9,Color("738196"),0.)
	Props.place(h,"bench",Vector3(-6.77,.01,4.39),2.19)
	h.supports.append(Rect2(-7.72,3.99,1.93,.44))
	if q.lamp!="":
		var bowl:=Props.place(h,"ramen" if q.lamp=="roof" else "lunch",Vector3(-6.21,.56,4.35),.59,Color.WHITE,0.)
		bowl.name="NightSupper"
		if q.log.done("late_meal"):clear_supper(h)
	if q.log.done("empty_bowl"):
		Props.place(h,"lunch",Vector3(-7.39,.55,4.32),.49,Color.WHITE,0.)


static func clear_supper(h)->void:
	var dish=h.get_node_or_null("NightSupper")
	if dish:dish.hide()


static func update_dial(h,s)->void:
	var dial=h.get_node_or_null("DialLight")
	if not dial:return
	var ready:bool=(s.stamps==15 and s.tape=="") or s.recorded!=s.aired
	var color:=Color("ff994b",.29) if s.aired==0 else Color("78dacd",.38)
	if ready:color=Color("ffb754",.63)
	dial.material_override.set_shader_parameter("light_color",color)
