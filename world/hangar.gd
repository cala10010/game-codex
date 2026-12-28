extends Node3D
## Shared 3D geometry builder. Opaque industrial props share one mesh per level.
const Strand=preload("res://world/strand.gd")
const Quay=preload("res://world/quay.gd")
const Intake=preload("res://world/intake.gd")
const TERRAIN=preload("res://assets/terrain.png")
var fixtures:=PackedVector4Array()
var hues:=PackedVector3Array()

func lamp_at(x:float,y:float,z:float,r:float,hue:Color)->void:
	assert(fixtures.size()<16)
	fixtures.append(Vector4(x,z,y,r))
	hues.append(Vector3(hue.r,hue.g,hue.b))

func illuminate(mat:ShaderMaterial)->void:
	if fixtures.is_empty():return
	mat.set_shader_parameter("light_count",fixtures.size())
	mat.set_shader_parameter("fixtures",fixtures)
	mat.set_shader_parameter("hues",hues)

const Props = preload("res://world/props.gd")
const Scale = preload("res://world/scale.gd")
const West = preload("res://world/west_wing.gd")
const Atlas = preload("res://core/atlas.gd")
const Grove=preload("res://world/grove.gd")
const Frontier=preload("res://core/frontier.gd")
## Artwork anchors are distinct from the reachable interaction positions.
var landmarks:Dictionary={}
var fixed_size:=0
var build_layer: Node3D
var powered:=false
const District = preload("res://world/district.gd")
var zone := "port"
var surfaces: Array[ShaderMaterial] = []
const SHINE = preload("res://world/shine.gdshader")
const DECK = preload("res://world/deck.gdshader")
const PORT = preload("res://assets/port.png")
const STEEL := Color("26374b")
const EDGE := Color("56708a")
const DARK := Color("101827")
const INK := Color("101626")
const BRASS := Color("c37839")
const TEAL := Color("77faff")
const GOLD := Color("ffcb62")
const RUST := Color("8b4532")
var rng := RandomNumberGenerator.new()
var mesh := SurfaceTool.new()
var wet := false
var raised := false
var mobile:=preload("res://world/mobile.gd").new()
var mechanism := preload("res://world/machinery.gd").new()
var supports: Array[Rect2] = []


func build(location: String, q) -> void:
	rng.seed = 1277
	zone = location
	var lamp: String = q.lamp
	wet = location in Atlas.SURFACE
	raised = lamp == "bridge"
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	powered=q.log.done("wheel")
	if location=="wild":
		powered=q.log.done("planks")
		preload("res://world/highlands.gd").build(self,q)
		fixed_size=supports.size()
	elif location=="bank":
		preload("res://world/outpost.gd").build(self,q)
		fixed_size=supports.size()
	elif location=="forest":
		Grove.grove(self,q)
	elif location=="ridge":
		Grove.ridge(self,q)
	elif location == "pump":
		_pump(lamp)
		Strand.build(self,q)
		mechanism.build(self,q)
	elif location == "port":
		_port(lamp)
		West.build(self,q.log.done("show"))
		Quay.concourse(self,q)
		mobile.build(self,q)
	else:
		District.build(self, q)
	var lenses=preload("res://core/tidelens.gd")
	var station:int=lenses.ZONES.find(location)
	if station>=0:
		var p:Vector2=lenses.SPOTS[station]
		var z:float=p.y+(-.62 if location=="forest" else .62)
		var y:=elevation(p.x,p.y)
		landmarks[lenses.SITES[station]]=Props.place(self,"camera",Vector3(p.x,y+.024,z),.89)
		glow(p.x-.054,y+1.07,z+.03,1.26,TEAL,.38)
		supports.append(Rect2(p.x-.24,z-.18,.48,.26))
	var structure := MeshInstance3D.new()
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/structure.gdshader")
	mat.set_shader_parameter("terrain",TERRAIN)
	if location=="port":mat.set_shader_parameter("orbital",true)
	illuminate(mat)
	for surface in surfaces:illuminate(surface)
	for piece in get_children():
		if piece is Sprite3D and piece.has_meta("shell"):
			illuminate(piece.get_meta("shell").material_override)
		if piece is Sprite3D and piece.material_override is ShaderMaterial:
			illuminate(piece.material_override)
	structure.mesh = mesh.commit()
	structure.material_override = mat
	add_child(structure)


func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	mesh.set_color(tint)
	mesh.set_uv2(Vector2(a.distance_to(b),a.distance_to(d)))
	var corners:=[a,b,c,d]
	var coords:=[Vector2.ZERO,Vector2.RIGHT,Vector2.ONE,Vector2.DOWN]
	for i in [0,1,2,0,2,3]:
		mesh.set_uv(coords[i])
		mesh.add_vertex(corners[i])


func box(x: float, y: float, z: float, w: float, h: float, d: float, tint: Color) -> void:
	var p := Vector3(x - w / 2, y, z + d / 2)
	var r := Vector3.RIGHT * w
	var t := Vector3.UP * h
	var b := Vector3.FORWARD * d
	_face(p, p + r, p + r + t, p + t, tint)
	_face(p + t, p + r + t, p + r + t + b, p + t + b, tint.lightened(0.16))
	_face(p + b, p, p + t, p + t + b, tint.darkened(.28))
	_face(p + r, p + r + b, p + r + b + t, p + r + t, tint.darkened(.19))


func deck(x: float, y: float, z: float, w: float, d: float) -> void:
	var plane := MeshInstance3D.new()
	var shape := PlaneMesh.new()
	shape.size = Vector2(w, d)
	plane.mesh = shape
	var shader := ShaderMaterial.new()
	shader.shader = DECK
	shader.set_shader_parameter("terrain", TERRAIN)
	shader.set_shader_parameter("rain", wet)
	if zone=="port": shader.set_shader_parameter("apron",preload("res://assets/port_floor.png"))
	if zone=="pump": shader.set_shader_parameter("apron",preload("res://assets/pump_floor.png"))
	shader.set_shader_parameter("location", ["port","pump","haven","dam","tower","zero","vault","ark","sanctum","summer","gate"].find(zone))
	surfaces.append(shader)
	plane.material_override = shader
	plane.position = Vector3(x, y, z)
	add_child(plane)
	box(x, y - .62, z, w, .61, d, STEEL)


func glow(x: float, y: float, z: float, size: float, hue: Color, intensity: float = .76) -> MeshInstance3D:
	var lamp := MeshInstance3D.new()
	var plane := QuadMesh.new()
	plane.size = Vector2.ONE * size
	lamp.mesh = plane
	var sh := ShaderMaterial.new()
	sh.shader = SHINE
	sh.set_shader_parameter("light_color", Color(hue, intensity))
	sh.render_priority = 4
	lamp.material_override = sh
	lamp.position = Vector3(x, y, z + .12)
	if zone=="port" and y>1.54 and z> -4.67 and z<-.9:
		sh.set_shader_parameter("on_canopy",true)
	lamp.rotation_degrees.x = -32
	add_child(lamp)
	return lamp


func _light(x: float, y: float, z: float, tint: Color, size: float = 1.) -> void:
	box(x, y, z, .28 * size, .11, .23, tint)
	glow(x, y + .04, z, 1.65 * size, tint)


func billboard(
	x: float, z: float, region: Rect2, w: float, pivot: float, tint: Color = Color.WHITE
) -> Sprite3D:
	var s := Sprite3D.new()
	s.texture = PORT
	s.region_enabled = true
	s.region_rect = region
	s.pixel_size = w / region.size.x
	s.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold = .66
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	s.rotation_degrees.x = -32
	s.modulate = tint
	s.position = Vector3(x, .02, z)
	s.offset = Vector2(0, region.size.y * .5 - pivot)
	Props.cutout(s, PORT)
	s.material_override.set_shader_parameter("clean_alpha",true)
	s.add_to_group("foreground")
	add_child(s)
	return s


func crate(x: float, y: float, z: float, scale_factor: float, hue: Color) -> void:
	var k := scale_factor
	if y>=0. and y<.2: Props.shade(self,Vector3(x,y,z),1.64*k,1.39*k)
	box(x, y, z, k, .79 * k, .86 * k, hue.darkened(.27))
	box(x, y + .09 * k, z, k * .97, .58 * k, .92 * k, hue)
	for side in [-.41, .41]:
		box(x + side * k, y, z, .094 * k, k * .84, k, DARK)
		box(x + side * k, y + .72 * k, z, .116 * k, .05 * k, k * 1.01, EDGE)
	box(x, y + .4 * k, z + .47 * k, .4 * k, .16 * k, .03, DARK)
	box(x, y + .46 * k, z + .49 * k, .23 * k, .034, .02, GOLD)


func railing(x: float, y: float, z: float, n: int, tint: Color) -> void:
	for k in range(n + 1):
		var px := x + 2. * k
		box(px, y, z, .11, 1., .15, DARK)
		box(px, y, z, .24, .23, .25, STEEL)
		box(px, y + .72, z, .14, .11, .2, tint)
		if k % 3 == 0:
			_light(px, y + .94, z, tint, .65)
	box(x + n, y + .87, z, n * 2. + .13, .085, .12, STEEL)
	box(x + n, y + .46, z, n * 2., .041, .071, DARK)
	box(x + n, y + .22, z, n * 2., .025, .06, DARK)


func cable(
	x0: float, x1: float, y0: float, y1: float, z: float, sag: float, tint: Color, r: float = .045
) -> void:
	var p := Vector3(x0, y0, z)
	for i in range(1, 33):
		var u := i / 32.
		var q := Vector3(lerpf(x0, x1, u), lerpf(y0, y1, u) - 4. * u * (1. - u) * sag, z)
		_face(p, q, q + Vector3.UP * r, p + Vector3.UP * r, tint)
		p = q


func bollard(x: float, y: float, z: float, tint: Color) -> void:
	Props.shade(self,Vector3(x,y,z),1.18,.76)
	box(x, y, z, .56, .11, .42, STEEL)
	box(x, y + .1, z, .35, 1.22, .3, DARK)
	box(x, y + .87, z + .15, .27, .31, .08, tint)
	box(x, y + .22, z + .15, .22, .48, .06, STEEL)
	_light(x, y + 1.28, z, tint, 1.45)


func _port(lamp: String) -> void:
	lamp_at(-7.81,1.15,1.08,3.2,Color("ff9f42"))
	lamp_at(-5.69,1.24,1.02,2.77,Color("ff8033"))
	lamp_at(3.25,1.12,.57,2.57,Color("67eaff"))
	lamp_at(7.21,.82,.95,3.5,Color("398bff"))
	lamp_at(-9.42,1.22,.64,2.24,GOLD)
	lamp_at(1.97,1.15,-1.67,2.4,GOLD)
	lamp_at(-14.,1.,.22,3.,GOLD)
	lamp_at(-21.,1.,.88,4.,GOLD)
	deck(0, 0, 1.23, 28, 11.34)
	supports = [Rect2(-8.47,-4.4,3.45,5.18),Rect2(3.17,-4.4,7.03,5.25)]
	for x in [-11.8, -4.25, 3.14, 9.72]:
		box(x, 0, -4.55, .27, 10., .38, STEEL)
		box(x - .075, 0, -4.31, .17, 10., .18, DARK)
		box(x + .081, .12, -4.28, .025, 9., .13, EDGE)
		box(x, 0, -4.43, .65, 1.3, .51, DARK)
		box(x, .8, -4.12, .5, .13, .07, BRASS)
		for y in [1.4, 4.82, 5.3]:
			box(x, y, -4.46, .47, .1, .71, STEEL)
			box(x, y + .02, -4.07, .22, .045, .05, TEAL)
	railing(-12.08, 0, -4.1, 5, GOLD)
	railing(.84,0,-4.1,4,TEAL)
	box(0, 4.74, -4.4, 28., .32, .62, DARK)
	box(0, 4.74, -4.09, 28., .058, .05, EDGE)
	for i in range(2):
		cable(-12., 2.8, 6. - i * .35, 5.6, -3.92, 1.6 + i * .45, DARK, .066)
		cable(3.3, 12., 5.3, 5.9, -3.94, 1.6 + i * .3, DARK, .07)
	for i in range(11):
		var x := -4.2 + .68 * i
		var u := (x + 4.2) / 6.8
		var y := lerpf(5.48, 4.47, u) - 5.52 * u * (1. - u) - .15
		box(x, y, -3.74, .025, .15, .04, STEEL)
		_light(x, y - .05, -3.74, GOLD, .32)
	cable(-4.2, 2.6, 5.48, 4.47, -3.74, 1.38, DARK, .028)
	Props.make(self, "cargo", -11.8, .0, .4, 2.35, Color("8092a4"))
	var cafe:=billboard(-6.76, .72, Rect2(5, 34, 726, 928),Scale.CAFE_WIDTH,26)
	landmarks["ramen"]=cafe
	preload("res://world/building.gd").build(self,cafe,"ramen",3.23)
	billboard(6.71,.84,Rect2(737,189,782,681),Scale.SHIP_BEAM,22)
	for p in [[-7.92,1.99],[-5.62,1.99],[-6.75,3.3]]:
		glow(p[0], p[1], .38, 2.46,GOLD,.30)
	# Raised boarding ramp and a set of illuminated running strips
	for i in range(5):
		box(4.53, .005 + i * .018, .99 - i * .3, 1.68, .024, .29, STEEL)
		for j in [-.84, .84]:
			box(4.53 + j, .005 + i * .018, .98 - i * .3, .065, .04, .27, TEAL)
	bollard(3.25, 0, .54, TEAL)

	# The lane to the west stairs runs between Yun's tea counter and the
	# pallet. Keep the collision at the foot of each cutout, below its lid.
	Props.place(self,"case",Vector3(-12.95,.023,1.05),1.03,Color("c6b38d"))
	Props.make(self,"cargo",12.92,.018,1.02,1.86,Color("93a3b5"))
	supports.append_array([
		Rect2(-12.78,-.29,1.96,.70),Rect2(-13.34,.63,.78,.43),
		Rect2(12.18,.5,1.48,.53),Rect2(9.83,.42,1.3,.48),
		Rect2(-4.08,-3.51,1.56,.48)
	])
	# Hangar rim
	railing(-14., 0, 6.72, 5, GOLD)
	railing(4., 0, 6.72, 5, TEAL)
	for x in range(-14, 15):
		box(x, -2.6, 6.74, .94, 2.42, .46, DARK if x % 4 == 0 else STEEL)
		box(x, -2.45, 7.05, .67, 2.17, .23, INK)
		if x % 4 == 0:
			_light(x, -.35, 7.18, GOLD, 1.4)
	for z in [7.31, 7.55]:
		box(0, -1.38, z, 30, .22, .21, DARK)
	cable(-9., 7., -.15, -.15, 7.22, 1., INK, .125)
	for x in [-9.74,8.83,-14.01]:
		Props.make(self, "cargo", x, -1.81, 9.45, 4.26, Color("8093b8"))
	for x in [-6.2]:
		Props.make(self, "lamp", x, -1.86, 9.13, 2.93, Color("c1d3f5"))
		glow(x - .25, .46, 9.25, 3., GOLD, .66)

	Props.make(self,"cargo",10.48,.02,.88,1.62)
	Props.place(self, "flowers",Vector3(.93,.02,-3.68),1.19)
	Props.make(self, "cargo", -3.3, 0, -3.04, 1.89, Color("8aa4c0"))

	landmarks.chapel=Props.place(self,"door",Vector3(-11.54,.03,-3.12),3.58,Color("d2e0f1"))
	preload("res://world/building.gd").build(self,landmarks.chapel,"chapel",1.29)
	# Deep copper jambs and a lit sill frame the recessed door beside the stair.
	for side in [-1.,1.]:
		var edge:float=-11.54+side*1.53
		box(edge,0.,-3.52,.29,2.32,.85,DARK)
		box(edge,.09,-3.07,.13,2.12,.07,BRASS)
		_light(edge,1.57,-3.,GOLD,.66)
	box(-11.54,.003,-3.04,2.36,.028,.48,STEEL)
	box(-11.54,.033,-2.84,1.92,.012,.055,GOLD)
	glow(-11.54,.08,-2.92,2.17,TEAL,.48)


	Props.place(self,"cart",Vector3(11.59,.02,2.18),1.32)
	Props.place(self,"flowers",Vector3(7.94,.02,5.65),1.15)
	supports.append_array([Rect2(-13.,-4.5,3.2,1.4),Rect2(11.,1.71,1.14,.54)])
	Props.shade(self, Vector3(-6.72,.03,.79),4.22,.85)
	Props.shade(self, Vector3(6.67,.03,.34),7.54,1.85)

	if lamp == "roof":
		_light(-2.7, 1., -3.85, TEAL, 1.5)


func _pump(lamp: String) -> void:
	lamp_at(15.87,1.04,.07,3.21,GOLD)
	for side in [-1.,1.]:
		lamp_at(side*7.5,1.14,-1.53,2.44,GOLD)
		lamp_at(side*7.5,1.14,2.98,2.64,TEAL)
		lamp_at(side*8.45,2.12,-8.,3.4,GOLD)
	lamp_at(10.28 if lamp=="roof" else 7.78,1.55,-2.66 if lamp=="roof" else .57,3.4,GOLD if lamp!="bridge" else TEAL)
	for s in [-1., 1.]:
		# Cut a notch through the slab at each stair head. The side strips
		# continue to support the railing without covering the first steps.
		var lip:=Strand.JOIN-Strand.RUN*.5
		deck(s*13.5,0,(lip-4.7)*.5,13.,lip+4.7)
		var inner:float=Strand.STAIRS[1]-Strand.HALF-.12
		var outer:float=Strand.STAIRS[1]+Strand.HALF+.12
		deck(s*(7.+inner)*.5,0,(lip+6.7)*.5,inner-7.,6.7-lip)
		deck(s*(20.+outer)*.5,0,(lip+6.7)*.5,20.-outer,6.7-lip)
		railing(-19. if s<0. else 10.37, 0, -4.4, 4, BRASS)
	deck(0, 0, -2.77, 14., 3.86)
	deck(0, 0, 4.56, 14., 4.28)
	railing(-6., 0, -4.36, 6, BRASS)
	for x in [-18., -12., 13., 17.]:
		var h := rng.randf_range(3.9, 7.7)
		var c := Color("1d383d")
		box(x, -8., -5.45, 1.12, 8. + h, 1.23, c)
		for k in range(3):
			box(x - .45 + .22 * k, -2, -4.75, .125, 2 + h * .94, .09, c.darkened(.6))
		for k in range(4):
			box(x, k * 1.32, -5., 1.47, .12, 1.5, DARK)
			box(x, k * 1.32 + .18, -5., 1.44, .047, 1.52, STEEL)
			for j in range(4):
				var l := rng.randf_range(.28, 1.1)
				box(
					x + rng.randf_range(-.83, .83),
					k * 1.32 - l + .26,
					-4.17,
					.09,
					l,
					.1,
					Color("2a5751").lightened(rng.randf_range(-.14, .14))
				)
		_light(x, 3.17, -4.32, Color("ff612c"), 2.)
	for i in [-18, 13]:
		cable(i, i + (6 if i<0 else 4), 3.33, 3.29, -4.3, 2.4, DARK, .11)
		cable(i, i + (6 if i<0 else 4), 3.57, 3.49, -4.31, 1.95, STEEL, .052)
	for s in [-1., 1.]:
		bollard(s * 7.5, .0, -1.53, BRASS)
		bollard(s * 7.5, .0, 2.98, TEAL)
		for x in [12.9, 17.9]:
			crate(s * x, 0, 6.32, .92, STEEL)

	for i in range(3):
		box(0,-1.07+i*.14,.75-i*.17,14.,.16,.17,DARK if i%2 else RUST)
	Grove.plane(self,Vector3(0.,-.48,.73),Vector2(15.,3.51),2)
	for x in range(-19, 21, 2):
		if absf(absf(x)-10.26)<1.68:continue
		box(x, -6., 6.51, .54, 6., .41, DARK)
		box(x, -1., 6.75, 1.22, .16, .25, STEEL)
		_light(x, -.64, 6.85, TEAL, .53)
	railing(-19.84,0,6.43,4,BRASS)
	railing(-8.,0,6.43,8,BRASS)
	railing(11.84,0,6.43,4,BRASS)
	billboard(-15.91,-.64,Rect2(737,189,782,681),Scale.SHIP_BEAM,22, Color("b7d3e0"))
	Props.make(self, "hull", 14.84, .0, -.29, 6.38, Color("c6f2e8"))
	for px in [-18., -12., 13., 17.]:
		Props.make(self, "pier", px, -.22, -3.76, 4.65, Color("619695"))
	for px in [-17.28, 16.74]:
		Props.place(self,"girder",Vector3(px,-2.47,7.36),3.72,Color("6f9595"),0.)
	Props.place(self,"hoist",Vector3(18.29,-.97,-6.61),5.16,Color("698589"),0.)
	Props.place(self,"fig_tree",Vector3(-18.4,-.39,-5.25),6.8,Color("6a9e93"),0.)
	glow(16., 1.34, -.23, 4., GOLD, .72)
	supports = [Rect2(-19.51,-4.5,7.13,3.9), Rect2(11.8, -4.5, 6.78, 4.)]
	landmarks["wreck"]=Props.place(self,"case",Vector3(13.49,.034,.14),1.07)

	supports.append(Rect2(13.11,-.49,.81,.58))
	Props.place(self,"tool_cart",Vector3(-8.09,.02,2.55),1.02,Color("abb6b0"))
	landmarks["note"]=Props.place(self,"logbook",Vector3(-7.94,.59,2.69),.59,Color.WHITE,0.)
	supports.append(Rect2(-8.43,2.04,.77,.56))
	landmarks["to_forest"]=Props.place(self,"sign",Vector3(-10.68,.019,-3.24),1.27,Color("b4d4d6"))
	Intake.build(self)
	for i in [11., 17.]:
		crate(i, 0, -3.91, .97, STEEL)
	landmarks["to_haven"]=Props.place(self,"sign",Vector3(18.25,.01,2.65),1.3,Color("b6dcea"))
	Props.place(self,"reed",Vector3(-11.47,.01,-2.96),1.28,Color("91b3bf"))
	Props.place(self,"flowers",Vector3(8.84,.01,5.78),1.22,Color("81a9b4"))


func elevation(x:float,z:float) -> float:
	if zone=="pump":
		if z>=Strand.JOIN:return Strand.height(x,z)
		return Intake.height(z) if z<Intake.JOIN else mechanism.height(x,z)
	if zone=="wild":return Frontier.elevation(x,z)
	if zone=="forest": return Grove.ground(x,z)
	if zone=="port":
		return Quay.height(z) if z<Quay.JOIN else West.height_at(x,z)
	if zone=="haven":
		return .12*clampi(ceili((-z-.94)/.40),0,5)
	return 0.


func on_ground(p: Vector3) -> bool:
	var limits := Atlas.bounds(zone)
	var v := Vector2(p.x,p.z)
	if zone=="pump":return Intake.contains(v,raised)
	if zone=="port" and p.z<Quay.JOIN:return Quay.above(v)
	if zone=="wild":
		if absf(p.z)>32. or not Frontier.dry(v,powered):return false
	elif zone=="bank":
		if p.z< -6.65 or p.z>9.98:return false
	elif zone=="forest":
		if p.z < -11.1 or p.z>10.47 or not Grove.can_cross(p.x,p.z,powered):
			return false
	elif p.z < (-9. if zone=="haven" else -3.75) or p.z>5.95: return false
	if p.x < limits.x or p.x > limits.y:
		return false
	if zone=="haven" and p.z<-.84 and p.z > -3.12:
		if minf(absf(p.x+7.2),absf(p.x-3.2)) > 1.58:
			return false
	return true


func can_stand(p:Vector3)->bool:
	if not on_ground(p):return false
	var v:=Vector2(p.x,p.z)
	for r in supports:
		if r.grow(.12).has_point(v):
			return false
	return true


func ground(p: Vector3) -> Vector3:
	return Vector3(p.x, .022 + elevation(p.x,p.z), p.z)


func environment_sky(day:float,rain:float,clock:=0.) -> void:
	for mat in surfaces:
		mat.set_shader_parameter("sun",day)
		mat.set_shader_parameter("drizzle",rain)
		mat.set_shader_parameter("rain_clock",clock)

