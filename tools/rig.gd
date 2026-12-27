extends Node2D
## Articulated character baker. Coordinates are in the model sheet's native units.
## Legs solve for a fixed hip-to-knee length and knee-to-ankle length in 3D.
## Projection and depth ordering are per octant. No frame blending in the game.
const REF = preload("res://assets/model.png")
var center: Vector2
var strike := -1.
var guide := 0
var facing := 1.
var front := 1.
var lateral := 0.
var tint := Color.WHITE
var anchor := Vector2.ZERO


func _ready() -> void:
	texture_filter = CanvasItem.TEXTURE_FILTER_NEAREST
	material = ShaderMaterial.new()
	material.shader = preload("res://tools/rig.gdshader")


func _draw() -> void:
	for row in range(8):
		for idx in range(25):
			guide = row
			front = cos(row * PI / 4.)
			lateral = absf(sin(row * PI / 4.))
			facing = -1. if row > 4 else 1.
			center = Vector2(52 + idx * 104, 114 + row * 128)
			strike = (idx - 17.) / 7. if idx >= 17 else -1.
			pose(0 if idx >= 17 else idx)


func project(p: Vector3) -> Vector2:
	return Vector2(front * p.x + lateral * p.z, -p.y + .28 * (front * p.z - lateral * p.x))


func piece(
	origin: Vector2, angle: float, pivot: Vector2, corners: Array, shade := 1., scale_y := 1., flip := 1.
) -> void:
	var v := PackedVector2Array()
	var u := PackedVector2Array()
	for i in range(0, corners.size(), 2):
		var pt := Vector2(corners[i], corners[i + 1])
		u.append(pt / REF.get_size())
		var local: Vector2 = origin + ((pt - pivot) * Vector2(flip, scale_y)).rotated(angle)
		v.append(center + local * Vector2(facing * .10, .10))
	draw_polygon(v, PackedColorArray([Color(shade, shade, shade)]), u, REF)


func angle_to_end(a: Vector2, b: Vector2) -> float:
	return (b - a).angle() - PI * .5


func joint(a: Vector2, b: Vector2, k: int) -> Vector2:
	return a.lerp(b, float(k) * .01)


func pose(idx: int) -> void:
	var u: float = (idx - 1.) / 16.
	var walking := idx != 0
	var sway := sin(TAU * u) if walking else 0.
	var bob := 19. * cos(2. * TAU * u) if walking else -8.
	var center3 := stance(Vector3(13. * sway, 494. - bob, 0.))
	if strike >= 0:
		center3.y -= 36. * sin(strike * PI)
		center3.z += 48. * sin(strike * PI)
	anchor = project(center3)
	var far_side: int = 1 if lateral > .1 else (-1 if front > 0 else 1)
	leg(far_side, u, walking, center3, false)
	leg(-far_side, u, walking, center3, true)
	arm(far_side, u, walking, center3, false)
	var lean := lean_angle() + ((-.037 * lateral + .018 * sway) if walking else 0.)
	if strike >= 0:
		lean -= .15 * sin(strike * PI)
	if front > .2:
		piece(
			anchor,
			lean,
			Vector2(295, 502),
			[
				194,
				261,
				267,
				241,
				345,
				239,
				408,
				271,
				402,
				345,
				388,
				473,
				389,
				533,
				213,
				531,
				214,
				392,
				202,
				361
			]
		)
		piece(
			anchor,
			lean - .04 * sway,
			Vector2(295, 502),
			[179, 471, 202, 462, 245, 448, 271, 460, 251, 555, 175, 557]
		)
	elif front < -.2:
		piece(
			anchor,
			lean,
			Vector2(1228, 502),
			[1103, 273, 1190, 241, 1311, 244, 1351, 268, 1320, 450, 1318, 536, 1126, 537, 1125, 367]
		)
		piece(anchor, lean - .04 * sway, Vector2(1228, 502), [1244, 453, 1333, 465, 1338, 556, 1252, 558])
	else:
		piece(
			anchor,
			lean,
			Vector2(747, 502),
			[676, 303, 719, 232, 814, 247, 847, 311, 846, 489, 829, 537, 686, 531, 681, 455]
		)
		piece(anchor, lean, Vector2(747, 502), [661, 461, 716, 449, 727, 567, 659, 572])
	arm(-far_side, u, walking, center3, true)
	# Lock fine face details to a whole atlas texel at every point in the step.
	var neck := (anchor + Vector2(0, -240).rotated(lean)).snapped(Vector2(10, 10))
	if front > .2:
		piece(
			neck,
			0.,
			Vector2(290, 258),
			[161, 1, 422, 1, 422, 245, 347, 265, 324, 284, 276, 276, 244, 252, 158, 251]
		)
	elif front < -.2:
		piece(
			neck, 0., Vector2(1227, 258), [1080, 2, 1372, 2, 1372, 252, 1282, 261, 1152, 257, 1082, 246]
		)
	else:
		piece(
			neck,
			0.,
			Vector2(745, 258),
			[628, 0, 892, 0, 889, 245, 812, 248, 806, 258, 692, 253, 627, 253]
		)
	if front >= -.01:
		var head := center + Vector2(neck.x * facing, neck.y) * .1
		if front > .2:
			_eye(head, 1, -11, false)
			_eye(head, 5, -11, true)
		else:
			_eye(head, 6, -11, false)


func _eye(head: Vector2, x: int, y: int, small: bool) -> void:
	# Index-built pixel accents keep irises distinct after scaling.
	var lines := ["kk", "wh", "ka"] if small else ["kkkk", "whkk", "wkak"]
	for dy in range(lines.size()):
		for dx in range(lines[dy].length()):
			var mark: String = lines[dy][dx]
			var tint_eye: Color = {
				"k": Color("241828"), "h": Color("fff8d1"), "w": Color("fff0d4"), "a": Color("c66c2b")
			}[mark]
			var at := head + Vector2((dx + x - 1) * facing + (-1 if facing < 0 else 0), dy + y)
			draw_rect(Rect2(at, Vector2.ONE), tint_eye)


func leg(s: float, u: float, walk: bool, base: Vector3, near: bool) -> void:
	var phase := fposmod(2. * u + (1. if s < 0 else 0.), 2.)
	var swing := maxf(0., phase - 1.)
	var forward := 174. * (1. - 2. * phase if phase <= 1. else -cos(PI * swing)) if walk else 0.
	var rise := 94. * pow(maxf(0., sin(PI * swing)), 1.35) if walk else 0.
	var hip := base + Vector3(54. * s, 0, forward * .09)
	var ankle := foot(s, Vector3((66. if walk else 80.) * s, 88. + rise, forward))
	var span := ankle - hip
	var lng := span.length()
	var along: float = clampf((lng * lng + 207. * 207. - 229. * 229.) / (2. * lng), 0., 207.)
	var bend := sqrt(maxf(0., 207. * 207. - along * along))
	if not walk and not keyed_pose:
		bend = 14.
	var knee := hip + span.normalized() * along + Vector3(0, span.z, -span.y).normalized() * bend
	var a := project(hip)
	var k := project(knee)
	var b := project(ankle)
	var top_angle := angle_to_end(a, k)
	var low_angle := angle_to_end(k, b)
	var light := 1. if near or not walk else .74
	var flip := 1. if s < 0. else -1.
	if lateral > .85:
		flip = 1.
	if front < -.4:
		flip = -flip
	piece(
		a,
		top_angle,
		Vector2(231, 513),
		[187, 490, 284, 488, 297, 586, 270, 707, 247, 754, 192, 750, 166, 691, 165, 564],
		light,
		a.distance_to(k) / 206.,
		flip
	)
	piece(
		k,
		low_angle,
		Vector2(217, 712),
		[
			184,
			677,
			267,
			691,
			277,
			729,
			264,
			764,
			270,
			828,
			247,
			856,
			238,
			920,
			174,
			918,
			167,
			844,
			147,
			828,
			160,
			761,
			153,
			730
		],
		light,
		k.distance_to(b) / 198.,
		flip
	)
	# Heel lifts before the toes leave the deck and levels out before landing.
	var pitch := .48 * sin(PI * swing) * lateral if walk else 0.
	if lateral > .8:
		piece(
			b,
			pitch,
			Vector2(733, 905),
			[685, 841, 780, 844, 783, 925, 846, 937, 861, 978, 857, 1005, 656, 1008, 657, 941, 681, 928],
			light
		)
	elif front < 0:
		piece(
			b,
			pitch,
			Vector2(1137, 904),
			[1089, 840, 1186, 840, 1189, 945, 1184, 1005, 1064, 1005, 1063, 927],
			light,
			1.,
			flip
		)
	else:
		piece(
			b,
			pitch,
			Vector2(371, 905),
			[315, 840, 421, 842, 420, 930, 477, 949, 477, 1010, 318, 1006],
			light,
			1.,
			-flip if lateral < .4 else 1.
		)


func arm(s: float, u: float, walk: bool, base: Vector3, near: bool) -> void:
	var a := cos(TAU * u) * s if walk else 0.
	var shoulder := base + Vector3(s * 112., -a * 8. + 191., -a * 32.)
	var elbow := shoulder + Vector3(s * 27., -124. + a * a * 20., -a * 65. - 15.)
	var wrist := elbow + Vector3(s * 11., -106. + a * a * 22. + maxf(0., -a) * 18., -a * 56. + 34.)
	if strike >= 0:
		var arc := sin(PI * strike)
		if near:
			elbow = shoulder + Vector3(55 * s, -93. + 112 * arc, 106. * arc - 23.)
			wrist = (
				elbow + Vector3(86 * s * cos(strike * PI), -62. + 120. * sin(strike * TAU), 124. * arc)
			)
		else:
			wrist.z -= 115. * arc
			elbow.z -= 62. * arc
	if keyed_pose:
		var points:=reach(s,near,shoulder,elbow,wrist)
		shoulder=points[0]
		elbow=points[1]
		wrist=points[2]
	var x := project(shoulder)
	var e := project(elbow)
	var w := project(wrist)
	if keyed_pose:equipment(near,w)
	var shade := 1. if near else .8
	var flip: float = 1. if s * front <= 0 else -1.
	if lateral > .9:
		flip = 1.
	piece(
		e,
		angle_to_end(e, w) - .16 * flip,
		Vector2(146, 434),
		[104, 416, 180, 424, 152, 516, 172, 528, 168, 598, 146, 628, 96, 610, 88, 509],
		shade,
		maxf(.51,e.distance_to(w)/158.) if keyed_pose else 1.,
		flip
	)
	piece(
		x,
		angle_to_end(x, e) - .35 * flip,
		Vector2(177, 302),
		[137, 269, 199, 261, 222, 304, 197, 385, 186, 434, 167, 461, 96, 445, 96, 390],
		shade,
		maxf(.52,x.distance_to(e)/139.) if keyed_pose else 1.,
		flip
	)

# Additional poses may override the anatomical landmarks. Walking stays
# independent from equipment and all action clips retain the old face.
var keyed_pose:=false
func stance(base:Vector3)->Vector3:return base
func foot(_side:float,p:Vector3)->Vector3:return p
func lean_angle()->float:return 0.
func reach(_side:float,_near:bool,a:Vector3,b:Vector3,c:Vector3)->Array:return [a,b,c]
func equipment(_near:bool,_wrist:Vector2)->void:pass
