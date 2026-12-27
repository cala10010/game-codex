extends SceneTree
## Offline pixel sprite baker. Run with --headless --script res://tools/cat_frames.gd.
## Every frame is drawn from a small palette. No filtering or source texture needed.
const W := 72
const H := 60
const INK := Color("281b31")
const OUT := Color("643342")
const DARK := Color("98433a")
const RUST := Color("c65a2c")
const FUR := Color("f88a38")
const GOLD := Color("ffba59")
const LIT := Color("ffe09a")
const MILK := Color("fff8d8")
const SOFT := Color("f4cfac")
const SHADE := Color("c48672")
const EAR := Color("eb7272")
const JADE := Color("6ef0d4")
const TEAL := Color("246675")

var page := Image.create(W * 32, H * 4, false, Image.FORMAT_RGBA8)
var tile := Image.create(W, H, false, Image.FORMAT_RGBA8)
var origin := Vector2.ZERO
var turn := 0.0


func _initialize() -> void:
	for row in range(4):
		var count: int = [32, 24, 20, 16][row]
		for i in range(count):
			tile.fill(Color.TRANSPARENT)
			var phase := float(i) / count
			if row == 3:
				stroll(phase)
			else:
				sitting(row, phase)
			var at := Vector2i(W * i, H * row)
			for y in range(H):
				for x in range(W):
					var pos := Vector2i(x, y)
					var c := tile.get_pixelv(pos)
					if c.a == 0.:
						for d in [Vector2i.UP, Vector2i.RIGHT, Vector2i.DOWN, Vector2i.LEFT]:
							var q: Vector2i = pos + d
							if Rect2i(0, 0, W, H).has_point(q) and tile.get_pixelv(q).a > 0.:
								c = INK
								break
					if c.a > 0.:
						assert(
							x > 0 and y > 0 and x < W - 1 and y < H - 1,
							str("Cat silhouette cropped ", x, " ", y, " ", i, " ", row)
						)
						page.set_pixelv(at + pos, c)
	quit(page.save_png("res://assets/tabby.png"))


func dab(x: float, y: float, rx: float, ry: float, c: Color) -> void:
	var p := Vector2(0., 3.) + origin + Vector2(x, y).rotated(turn)
	for j in range(-floori(ry), floori(ry) + 1):
		for i in range(-floori(rx), floori(rx) + 1):
			if i * i / (rx * rx) + j * j / (ry * ry) <= 1.:
				tile.set_pixel(roundi(p.x) + i, roundi(p.y) + j, c)


func line(x: float, y: float, tx: float, ty: float, c: Color, radius := .3) -> void:
	var n := 1 + ceili(Vector2(tx - x, ty - y).length() * 1.5)
	for j in range(n + 1):
		var a := float(j) / n
		dab(lerpf(x, tx, a), lerpf(y, ty, a), radius, radius, c)


func tail(base: Vector2, tip: Vector2, knee: Vector2, curl: Vector2) -> void:
	for i in range(37):
		var f := i / 36.
		var p := base.bezier_interpolate(knee, curl, tip, f)
		var c := RUST if i % 8 < 3 else FUR
		if i >= 29:
			c = MILK
		dab(p.x, p.y, 2.7, 2.8, DARK if i < 29 else SHADE)
		dab(p.x, p.y - .7, 2.15, 2.15, c)
		if i < 28 and i % 8 >= 4:
			dab(p.x + .5, p.y - 2., 1., .6, GOLD)


func paws(x: float, y: float, near: bool) -> void:
	dab(x, y, 3.2, 2.3, OUT)
	dab(x, y - .5, 3., 1.75, SOFT if near else SHADE)
	dab(x - .5, y - .9, 2.65, 1.2, MILK if near else SOFT)
	line(x - 1., y + 1., x - 1., y + .2, SHADE)


func face(center: Vector2, angle: float, eyes_shut: bool, twitch: float, mew := false) -> void:
	origin = center.round()
	turn = angle
	# The far ear turns first. The head itself always has a fixed volume.
	for sign_x in [-1., 1.]:
		var tip: float = sign_x * (9. + (twitch * 2.6 if sign_x > 0. else 0.))
		var y: float = -13. + (2. * twitch if sign_x > 0. else 0.)
		line(tip, y, sign_x * 7., -4., RUST, 1.4)
		for i in range(8):
			var f := float(i) / 7.
			var a := lerpf(tip, 6. * sign_x, f)
			line(a, y + 1. + f * 8., sign_x * 9., -4., GOLD, 1.55)
			if i > 1:
				line(a, y + 1. + f * 8., sign_x * 8., -4., EAR, 1.05)
		line(sign_x * 10., -5., tip, y, OUT)
		line(sign_x * 9., -6., tip, y + 2., LIT)
	dab(0., 0., 10.9, 9., RUST)
	dab(-.5, .2, 10.4, 8.6, FUR)
	dab(-2., -.8, 8.8, 7., GOLD)
	dab(0., 3., 10.9, 5., LIT)
	dab(-1., 4., 9., 5., MILK)
	line(-7., -6., -3., -8., LIT)
	line(-8., -5., -5., -3., RUST)
	line(-5., -7., -4., -5., RUST)
	line(-2., -8., -2., -4., RUST)
	line(2., -8., 0., -5., DARK)
	line(6., -7., 3., -4., RUST)
	line(9., -4., 6., -2., RUST)
	line(10., 0., 7., 1., DARK)
	line(10., 3., 7., 3., FUR)
	line(-10., 2., -9., 2., RUST)
	line(-2., -2., -3., 2., MILK, 1.1)
	for x in [-6., 2.]:
		if not eyes_shut:
			dab(x, 0., 2., 2.7, INK)
			line(x - 1., 2., x + 1., 2., TEAL)
			dab(x + 1., 1., .6, 1., JADE)
			dab(x - 1., -1., .5, .5, MILK)
			line(x - 1, -3, x + 1, -3, OUT)
		else:
			line(x - 2., 1., x, 0., INK)
			line(x, 0., x + 1., 1., INK)
	line(-4., 3., -2., 3., DARK)
	dab(-3., 3., .3, .3, EAR)
	dab(-3., 4., .6, .6, OUT)
	line(-5., 5., -4., 5., OUT)
	line(-2., 5., -.5, 5., OUT)
	if mew:
		dab(-3., 6., 1.4, 1.5, OUT)
		line(-3., 7., -2., 7., EAR)
	line(4., 4., 12., 3., SOFT)
	line(5., 5., 11., 7., MILK)
	line(-8., 4., -12., 3., SOFT)
	line(-8., 5., -12., 7., MILK)
	origin = Vector2.ZERO
	turn = 0.


func sitting(row: int, u: float) -> void:
	var f := u * TAU
	var scratch := smoothstep(0., .21, u) * (1. - smoothstep(.75, 1., u)) if row == 1 else 0.
	var tick := scratch * sin((u - .21) * TAU * 5.)
	var purr := sin(u * PI) if row == 2 else 0.
	var rise := cos(f) * .6 - scratch * 1.6 + tick * .7 + purr * 2.3
	var tip := Vector2(59. + 5. * cos(f), 38. + 9. * cos(f) - 15. * purr)
	tail(Vector2(42, 43), tip, Vector2(55, 49), Vector2(62. + sin(f) * 3., 46. - purr * 5.))
	dab(35., 35., 13., 13., RUST)
	dab(34., 33., 13., 12., FUR)
	dab(33., 30. - rise, 11.7, 9., GOLD)
	line(39, 25. - rise, 36., 29. - rise, RUST, 1.)
	line(43, 28. - rise, 39., 32. - rise, RUST, 1.)
	# Far foreleg, white chest and the near foreleg.
	line(25., 33., 23., 48., SHADE, 2.7)
	paws(22., 48., false)
	dab(28., 33. - rise * .35, 8.9, 12.5, SOFT)
	dab(26., 32. - rise * .55, 6.65, 10.3, MILK)
	dab(31., 28. - rise, 5.8, 5.2, LIT)
	dab(42., 40., 9.2, 9., RUST)
	dab(42., 39., 8.4, 8., FUR)
	dab(42., 37., 7., 6., GOLD)
	line(46., 32., 43., 35., RUST, 1.)
	line(49., 36., 45., 39., RUST, 1.)
	line(49., 40., 46., 42., RUST, 1.)
	line(32., 32., 30., 48., OUT, 3.5)
	line(32., 31., 30., 47., FUR, 3.)
	line(31., 35., 29., 46., LIT, 2.)
	line(31., 36., 34., 37., RUST)
	line(28., 43., 29., 47., MILK, 2.)
	paws(28., 49., true)
	line(22., 27. - rise, 33., 26. - rise, TEAL, 1.45)
	dab(24., 30. - rise, 2.2, 2.4, OUT)
	dab(24., 30. - rise, 1.7, 1.8, GOLD)
	dab(23., 29. - rise, .5, .5, MILK)
	face(
		Vector2(25. + 2. * scratch, 18. - rise),
		.20 * scratch - .09 * purr,
		scratch > .44 or purr > .2 or (row == 0 and u > .69 and u < .76),
		maxf(0., sin(f * 3.)) if u < .18 else scratch,
		purr > .62
	)
	# The foot travels from the floor to just behind the near ear, then scratches.
	var foot := Vector2(37., 48.).lerp(Vector2(36., 22. + 3. * tick), scratch)
	var heel := Vector2(43., 45.).lerp(Vector2(46., 32. + tick), scratch)
	line(heel.x, heel.y, foot.x, foot.y, DARK, 3.)
	line(heel.x, heel.y - .6, foot.x, foot.y, FUR, 2.5)
	paws(foot.x, foot.y, true)


func stroll(u: float) -> void:
	var t := TAU * u
	var lift := cos(t * 2.) * .8
	tail(
		Vector2(48, 32), Vector2(60. + 3. * sin(t), 13. + 2. * cos(t)), Vector2(60, 31), Vector2(64, 19)
	)
	for near in [false, true]:
		if near:
			dab(36., 32. - lift, 17.3, 9.6, RUST)
			dab(35., 31. - lift, 17., 8., FUR)
			dab(34., 28. - lift, 16., 5., GOLD)
			dab(29., 36. - lift, 10., 5., SOFT)
			for i in range(4):
				line(32 + i * 5, 24. - lift, 30 + i * 5, 28. + float(i % 2) * 2. - lift, RUST, 1.)
			line(21, 30. - lift, 24., 37. - lift, MILK, 4.)
		for front in [true, false]:
			var a := t + (PI if near else 0.) + (0. if front else PI * .79)
			var x := 24. if front else 46.
			var step_x := x - cos(a) * 6. + (-1. if front else 0.)
			var step_y := (49. if near else 47.) - maxf(0., -sin(a)) * 5.
			var joint_x := x + (2. if front else -3.) - cos(a) * 3.
			var c := GOLD if near else RUST
			line(x, 32. - lift, joint_x, 40. - lift, c, 3.3)
			line(joint_x, 40. - lift, step_x, step_y, c, 2.25)
			line(step_x, step_y - 2., step_x, step_y, SOFT, 2.)
			paws(step_x - 1., step_y, near)
	line(20., 34. - lift, 25., 28. - lift, TEAL, 1.3)
	face(Vector2(17., 25. - lift), -.06, false, 0.)
