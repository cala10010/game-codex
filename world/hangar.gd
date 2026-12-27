extends Node3D
## Builder for both 3D locations. Opaque industrial props share one mesh per level.
const Props = preload("res://world/props.gd")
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
var supports: Array[Rect2] = []


func build(on_planet: bool, lamp: String) -> void:
	rng.seed = 1277
	wet = on_planet
	raised = lamp == "bridge"
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	if wet:
		_pump(lamp)
	else:
		_port(lamp)
	var structure := MeshInstance3D.new()
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.vertex_color_use_as_albedo = true
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	structure.mesh = mesh.commit()
	structure.material_override = mat
	add_child(structure)


func _face(a: Vector3, b: Vector3, c: Vector3, d: Vector3, tint: Color) -> void:
	mesh.set_color(tint)
	for p in [a, b, c, a, c, d]:
		mesh.add_vertex(p)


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
	shader.set_shader_parameter("plate", preload("res://assets/plate.png"))
	shader.set_shader_parameter("rain", wet)
	plane.material_override = shader
	plane.position = Vector3(x, y, z)
	add_child(plane)
	box(x, y - .62, z, w, .61, d, STEEL)


func glow(x: float, y: float, z: float, size: float, hue: Color, intensity: float = .76) -> void:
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
	lamp.rotation_degrees.x = -32
	add_child(lamp)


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
	s.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	s.rotation_degrees.x = -32
	s.modulate = tint
	s.position = Vector3(x, .02, z)
	s.offset = Vector2(0, region.size.y * .5 - pivot)
	add_child(s)
	return s


func crate(x: float, y: float, z: float, scale_factor: float, hue: Color) -> void:
	var k := scale_factor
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
	box(x, y, z, .56, .11, .42, STEEL)
	box(x, y + .1, z, .35, 1.22, .3, DARK)
	box(x, y + .87, z + .15, .27, .31, .08, tint)
	box(x, y + .22, z + .15, .22, .48, .06, STEEL)
	_light(x, y + 1.28, z, tint, 1.45)


func _port(lamp: String) -> void:
	deck(0, 0, 1.23, 28, 11.34)
	supports = [Rect2(-9.3, -4.4, 5.1, 5.01), Rect2(3.44, -4.4, 6.5, 5.19)]
	for x in [-11.8, -4.25, 3.14, 11.3]:
		box(x, 0, -4.55, .27, 10., .38, STEEL)
		box(x - .075, 0, -4.31, .17, 10., .18, DARK)
		box(x + .081, .12, -4.28, .025, 9., .13, EDGE)
		box(x, 0, -4.43, .65, 1.3, .51, DARK)
		box(x, .8, -4.12, .5, .13, .07, BRASS)
		for y in [1.4, 4.82, 5.3]:
			box(x, y, -4.46, .47, .1, .71, STEEL)
			box(x, y + .02, -4.07, .22, .045, .05, TEAL)
	railing(-13.9, 0, -4.1, 14, GOLD)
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
	billboard(-6.76, .72, Rect2(5, 34, 726, 928), 4.95, 41)
	billboard(6.37, 1.05, Rect2(737, 189, 782, 681), 6.25, 80)
	for p in [[-8.44, 2.86], [-5.07, 2.86], [-6.75, 4.44]]:
		glow(p[0], p[1], .38, 3.3, GOLD, .37)
	# Raised boarding ramp and a set of illuminated running strips
	for i in range(5):
		box(4.53, .005 + i * .018, .99 - i * .3, 1.68, .024, .29, STEEL)
		for j in [-.84, .84]:
			box(4.53 + j, .005 + i * .018, .98 - i * .3, .065, .04, .27, TEAL)
	bollard(3.25, 0, .54, TEAL)
	bollard(-9.42, 0, .66, GOLD)
	for x in [-13.2, 12.9]:
		crate(x, 0, 1.02, 1., BRASS)
		crate(x, .85, 1., .85, EDGE)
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
	for x in [-10.6, 9.6, 13., -13.]:
		Props.make(self, "cargo", x, -1.81, 9.45, 4.26, Color("8093b8"))
	for x in [-7.2, 6.82]:
		Props.make(self, "lamp", x, -1.86, 9.13, 2.93, Color("c1d3f5"))
		glow(x - .25, .46, 9.25, 3., GOLD, .66)
	Props.make(self, "lamp", -9.37, .02, .92, 2.5)
	Props.make(self, "cargo", 9.5, .02, 1.03, 2.6)
	Props.make(self, "lamp", 2.05, 0, -3.16, 1.81)
	Props.make(self, "cargo", -3.3, 0, -3.04, 1.89, Color("8aa4c0"))
	Props.make(self, "lamp", -1.77, 0, -3.39, 1.62)

	if lamp == "roof":
		_light(-2.7, 1., -3.85, TEAL, 1.5)


func _pump(lamp: String) -> void:
	for s in [-1., 1.]:
		deck(s * 13.5, 0, 1., 13., 11.4)
		railing(s * 13.5 - 6., 0, -4.4, 6, BRASS)
	deck(0, 0, -2.77, 14., 3.86)
	deck(0, 0, 4.56, 14., 4.28)
	if raised:
		deck(0, .01, .8, 14., 2.5)
		for i in [-.4, 1.99]:
			box(0, .035, i, 14, .04, .08, TEAL)
	railing(-7., 0, -4.36, 7, BRASS)
	for x in [-18., -11., -6., 5., 10., 17.]:
		var h := rng.randf_range(3.9, 7.7)
		var c := Color("1d383d")
		box(x, -8., -5.45, 1.12, 8. + h, 1.23, c)
		for k in range(3):
			box(x - .45 + .22 * k, -2, -4.75, .125, 2 + h * .94, .09, c.darkened(.6))
		for k in range(4):
			box(x, k * 1.32, -5., 1.47, .12, 1.5, DARK)
			box(x, k * 1.32 + .18, -5., 1.44, .047, 1.52, STEEL)
			for j in range(12):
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
	for i in [-18, -11, -6, 5, 10]:
		cable(i, i + 11, 5.03, 5.72, -4.3, 2.4, DARK, .11)
		cable(i, i + 11, 5.42, 5.29, -4.31, 1.95, STEEL, .052)
	for s in [-1., 1.]:
		bollard(s * 7.5, .0, -1.53, BRASS)
		bollard(s * 7.5, .0, 2.98, TEAL)
		for x in [9.4, 10.48, 17.9]:
			crate(s * x, 0, 6.32, .92, STEEL)
		for i in range(4):
			box(0, -.97 + i * .18, 1.04 - i * .21, 14., .16, .18, DARK if i % 2 else RUST)
	for x in range(-19, 21, 2):
		box(x, -6., 6.51, .54, 6., .41, DARK)
		box(x, -1., 6.75, 1.22, .16, .25, STEEL)
		_light(x, -.64, 6.85, TEAL, .53)
	railing(-19., 0, 6.44, 19, BRASS)
	billboard(-15., -.84, Rect2(737, 189, 782, 681), 5.22, 85, Color("b7d3e0"))
	Props.make(self, "hull", 14.84, .0, -.29, 6.72, Color("c6f2e8"))
	for px in [-18., -11., -6., 5., 10., 17.]:
		Props.make(self, "pier", px, -.22, -3.76, 4.65, Color("619695"))
	for px in [-15., -8., 3., 13.]:
		Props.make(self, "cargo", px, -1.67, 9.14, 3.55, Color("63788a"))
	for px in [-18.3, -10., -5.7, 7., 16.4]:
		Props.make(self, "pier", px, -3.41, 9.58, 3.94, Color("648888"))
	glow(16., 1.34, -.23, 4., GOLD, .72)
	supports = [Rect2(-17.6, -4.5, 5.2, 3.9), Rect2(11.8, -4.5, 6.78, 4.)]
	crate(13.25, 0, .04, 1.18, RUST)
	_light(13.25, .95, .12, GOLD, 1.8)
	for i in [8., 9., 17.]:
		crate(i, 0, -3.91, .97, STEEL)
	for x in [7.78, 10.28]:
		var roof: bool = x > 9
		var z := -2.66 if roof else .57
		var active: bool = (roof and lamp == "roof") or (not roof and raised)
		bollard(x, 0, z, TEAL if active else GOLD)
		if active:
			box(x, 1.3, z, .055, 12., .05, TEAL)
			glow(x, 2., z, 5., TEAL)
			_light(x, 1.8, z, Color.WHITE, 2.)


func can_stand(p: Vector3) -> bool:
	if absf(p.x) > (19.3 if wet else 12.4) or p.z < -3.75 or p.z > 5.95:
		return false
	if wet and absf(p.x) < 7.26 and p.z > -1.09 and p.z < 2.68:
		if not raised or p.z < -.12 or p.z > 1.68:
			return false
	for r in supports:
		if r.grow(.12).has_point(Vector2(p.x, p.z)):
			return false
	return true
