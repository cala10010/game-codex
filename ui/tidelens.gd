extends RefCounted
## A 300 × 120 pixel water column, with independent caudal, fin and bell cycles.
const SEA := [Color("268798"), Color("268579"), Color("415993")]
const SUN := [Color("9df4f1"), Color("dbf399"), Color("bdc1ff")]
const GLOW := [Color("ffb449"), Color("8affed"), Color("fba4ee")]
const DEEP := Color("051429")
const WHITE := Color("fff6d6")
const VIEW := Rect2(120, 155, 1200, 480)


static func dot(h, p: Vector2, x: float, y: float, w: float, d: float, col: Color, unit := 4.) -> void:
	h.draw_rect(Rect2(p + Vector2(roundf(x), roundf(y)) * unit, Vector2(w, d) * unit), col)


static func water(h, n: int, t: float, night: bool) -> void:
	var base: Color = SEA[n]
	var sun: Color = SUN[n]
	if night:
		base = base.lerp(Color("151353"), .62)
		sun = sun.lerp(Color("8b8aff"), .55)
	var a := VIEW.position
	for y in range(120):
		var c := base.lerp(DEEP, smoothstep(-15., 130., y))
		h.draw_rect(Rect2(a.x, a.y + 4 * y, 1200, 4), c.lerp(sun, .39 * exp(-y * .107)))
	# Discrete shafts of light scattered by the surface.
	for j in range(8):
		var x := 65. + j * 31. + sin(t * .34 + j) * 8.
		for i in range(4):
			var width := 5. + i * 4. + sin(float(j) * 19.) * 4.
			var far := x - 37.
			var p := PackedVector2Array(
				[
					a + Vector2(x, 0) * 4,
					a + Vector2(x + width, 0) * 4,
					a + Vector2(far + width * 1.5, 120) * 4,
					a + Vector2(far, 120) * 4
				]
			)
			h.draw_polygon(
				p,
				PackedColorArray([Color(sun, .054), Color(sun, .054), Color(sun, 0.), Color(sun, 0.)])
			)
	for i in range(110):
		var u := fposmod(i * 73. + sin(t * 1.4 + i) * 5., 286.) + 1.
		dot(
			h,
			a,
			u,
			fposmod(i * 17.37 + sin(i + t), 7.),
			2 + i % 11,
			1,
			Color(sun, .15 + .12 * cos(i + t * 2.))
		)
	for i in range(21):
		var x := i * 14 + 2
		var top := int(56. + 19. * sin(i * 1.8 + n) + 8. * cos(i * 2.81))
		var stone := Color(DEEP, .23)
		if n == 0:
			dot(h, a, x, top, 10, 120 - top, stone)
			dot(h, a, x - 1, top, 12, 3, stone)
			for j in range(3):
				dot(h, a, x + 1 + 3 * j, top + 6., 1, 3, Color(GLOW[0], .3))
		else:
			for j in range(6):
				var y := top + j * 4
				dot(h, a, maxi(0, x - j * 2), y, mini(6 + j * 4, 299 - x), 4, stone)
			dot(h, a, maxi(0, x - 10), top + 24, mini(26, 299 - x), 96 - top, stone)
	# Irregular reef steps and light-catching shelves.
	for i in range(60):
		var x := 5 * i
		var y := int(87. + sin(i * .24) * 7. + cos(i * .58 + n) * 6. + sin(i * 2.3) * 2.)
		dot(h, a, x, y, 5, 120 - y, Color("082237").lerp(base, .24))
		dot(h, a, x, y, 5, 1, Color(sun, .21))
	for i in range(24):
		var x := int(fposmod(13. + i * 83., 276.))
		var y := 100 + int(8 * sin(i * 7. + n))
		var hue := Color(GLOW[n], .42 if night else .29)
		for j in range(4):
			var r := 2 + j % 3
			var height := 3 + int(absf(sin(i + j * 7.)) * 7)
			dot(h, a, x + j * 4, y - height, r, height, Color(base.lerp(DEEP, .16), .78))
			dot(h, a, x + j * 4, y - height, r, 1, hue)
	for i in range(98):
		var x := int(fposmod(i * 37., 296.))
		var height := int(8. + 11. * (1. + cos(x * .045)) + sin(x * .7) * 4.)
		dot(h, a, x, 120 - height, 4, height, Color("0a2437"))
		if i % 3 == 0:
			var length := height + 9 + i % 7
			for j in range(length):
				var sway := x + sin(j * .29 + t * .83 + i) * 1.6
				dot(h, a, sway, 119 - j, 1, 1, Color("143b48"))
				if j % 4 == 0:
					dot(
						h,
						a,
						clampf(sway - (3 if j % 8 == 0 else 0), 0, 296),
						118 - j,
						4,
						2,
						Color("20505a")
					)
			if i % 2 == 0:
				dot(h, a, clampf(x, 0, 296), 119 - length, 2, 2, Color(GLOW[n], .72))
	for i in range(71):
		var x := fposmod(i * 89. + sin(i + t * .54) * 3., 296.) + 1.
		var y := fposmod(i * 47. - t * (2. + i % 6), 115.) + 2.
		dot(h, a, x, y, 1, 1, Color(sun, .36 + .25 * sin(i + t)))
		if i % 6 == 0:
			h.draw_circle(a + Vector2(x, y) * 4, 5., Color(sun, .4), false, 1.5)
	# A distant school, with a separate current for each shoal.
	for i in range(18):
		var x := fposmod(i * 13. + t * (7. + i % 2 * 4.), 280.) + 9.
		var y := float(33 + 42 * (i % 2)) + sin(i * 11. + t) * 4. + 9. * cos(i * .44 + t * .7)
		var c := Color(DEEP, .39)
		dot(h, a, x, y, 6, 2, c)
		dot(h, a, x + 1, y - 1, 3, 1, c)
		dot(h, a, x - 2, y - 1 + sin(t * 5 + i), 2, 3, c)


static func carp(h, p: Vector2, t: float, face: int) -> void:
	# Spine bends more strongly near the tail. The top ray has a small notch.
	var red := Color("e95436")
	var gold := Color("ffa034")
	var dark := Color("962b48")
	for i in range(19):
		var f := i / 18.
		var y := sin(7. * t - i * .16) * f * 4.
		var r := int(2. + f * 8.)
		var x := (i - 32) * face
		dot(h, p, x, y - r, 1, 2 * r, dark)
		dot(h, p, x, y - r + 1, 1, r, red)
		dot(h, p, x, y + r * .4, 1, ceili(r * .5), gold)
		if i > 2:
			dot(h, p, x, y - r, 1, 1, WHITE)
		if i < 7:
			dot(h, p, x, y - 4, 1, 7, Color("0b394b"))
	for x in range(-16, 20):
		var r := ceilf(sqrt(maxf(0., 1. - pow((x - 2.) / 18., 2.))) * 8.)
		var dy := sin(t * 6. + x * .17) * maxf(0., -x / 13.)
		if x >= -8 and x < 8:
			dot(h, p, x * face, dy - r - 4 + (x + 8) * .24, 1, 5, red)
		dot(h, p, x * face, dy - r, 1, 2 * r + 1, dark)
		dot(h, p, x * face, dy - r + 1, 1, r + 2, red if x < 0 or x > 8 else WHITE)
		dot(h, p, x * face, dy - r + 1, 1, 2, gold)
		if r > 2:
			dot(h, p, x * face, dy + 2, 1, r - 1, WHITE if x > -6 else gold)
		if x % 4 == 0:
			dot(h, p, x * face, dy - 2, 1, 1, WHITE)
	for j in range(8):
		dot(h, p, (4 - j) * face, 1 + j * (.67 + .25 * sin(t * 6)), 1, 5, red if j < 6 else gold)
	dot(h, p, 12 * face - 2, -4, 5, 5, WHITE)
	dot(h, p, 12 * face - 1, -3, 3, 3, DEEP)
	dot(h, p, 12 * face, -3, 1, 1, WHITE)


static func medusa(h, p: Vector2, t: float) -> void:
	var radius := 15. + 2.5 * sin(t * 4.)
	for i in range(-3, 4):
		for j in range(21 + roundi(4 * cos(i * 5.))):
			var x := i * 3.6 + sin(j * .28 + t * 3. + i * .76) * (1. + j * .08)
			dot(h, p, x, j, 1 if i % 2 else 2, 1, Color("94ffe5") if i % 2 else Color("55b5f3"))
			if j % 8 == 0:
				dot(h, p, x, j, 2, 2, WHITE)
	for i in range(-17, 18):
		var v := 1. - i * i / (radius * radius)
		if v < 0.:
			continue
		var height := sqrt(v) * (14. - sin(t * 4.) * 2.)
		dot(h, p, i, -height, 1, ceilf(height) + 2, Color("45bbcf"))
		dot(h, p, i, -height, 1, 2, Color("bffff2"))
		dot(h, p, i, sin(i * .75), 1, 2, WHITE)
		if abs(i) < 6:
			dot(h, p, i, -height * .63, 1, ceilf(height * .43), Color("8cfedd"))
		if i % 4 == 0:
			dot(h, p, i, -height + 3, 1, 2, WHITE)
	dot(h, p, -7, -10, 4, 2, WHITE)


static func ray_fish(h, p: Vector2, t: float, face: int) -> void:
	for i in range(30):
		var off := sin(i * .16 - t * 4.) * i * .21
		dot(h, p, (-12 - i) * face, off, 1, 2, Color("d385ef"))
		if i > 26:
			dot(h, p, (-12 - i) * face, off, 2, 2, WHITE)
	for i in range(-18, 18):
		var body := sqrt(1. - pow(i / 18., 2.)) * 7.
		var wing := maxf(0., 1. - absf(i + 6.) / 13.) * (10. + 5. * sin(t * 3. - i * .09))
		var r := ceilf(body + wing)
		dot(h, p, i * face, -r, 1, 2 * r + 1, Color("9e75ea"))
		dot(h, p, i * face, -r, 1, 2, Color("efaeff"))
		dot(h, p, i * face, r - 1, 1, 2, WHITE)
		dot(h, p, i * face, -body * .8, 1, ceilf(body * 1.2), Color("585aca"))
	for i in range(3):
		dot(h, p, (-8 + i * 6) * face - 1, -2 + 2 * (i % 2), 3, 3, WHITE)
	dot(h, p, 12 * face - 1, -4, 3, 3, DEEP)
	dot(h, p, 12 * face, -4, 1, 1, WHITE)


static func draw(h, g) -> void:
	var s = g.lens
	var n: int = s.species
	var t: float = s.elapsed
	var target: Vector2 = s.subject()
	var album: bool = g.panel == "album"
	var recorded: bool = g.journey.log.done(s.SITES[n])
	var done: bool = s.developed
	var hot: bool = s.in_focus()
	var accent: Color = h.ICE if hot else h.GOLD
	h.draw_rect(Rect2(0, 0, 1440, 810), Color("030d1bec"))
	h.draw_rect(VIEW.grow(3), Color("557c88"))
	water(h, n, t, s.night)
	if not album or recorded:
		for i in range(10, 0, -1):
			h.draw_circle(target, 14. * i, Color(GLOW[n], .046 if s.night else .026))
		var face := 1 if s.rightward() else -1
		match n:
			0:
				carp(h, target, t, face)
			1:
				medusa(h, target, t)
			2:
				ray_fish(h, target, t, face)
	else:
		h.draw_rect(VIEW, Color(DEEP, .55))
		h._txt(s.CENTER, "尚未记录    /    " + s.LOCAL[n], 25, h.PEARL, true)
	h._txt(
		Vector2(120, 66),
		"MIYU    /    0%d      ·      " % [n + 1] + ("水下相册" if album else "水下相机"),
		16,
		h.ICE
	)
	h._txt(Vector2(119, 121), s.FISH[n], 38)
	h._txt(Vector2(135 + s.FISH[n].length() * 38, 118), s.LOCAL[n], 22, h.MUTED)
	for i in range(3):
		var found: bool = g.journey.log.done(s.SITES[i])
		var x := 818 + i * 176
		h._diamond(Vector2(x, 107), 7., h.GOLD if found else h.MUTED)
		h._txt(Vector2(x + 18, 114), s.FISH[i], 20, h.GOLD if found else h.PEARL)
		if i == n:
			h.draw_rect(Rect2(x - 7, 130, 128, 2), h.ICE)
	if done and recorded:
		h.draw_rect(Rect2(143, 177, 209, 40), h.INK)
		h._txt(
			Vector2(159, 204), ("夜间" if s.night else "白昼") + "    /    对焦  %03d" % s.score, 19, h.ICE
		)
	if album:
		h._txt(Vector2(120, 691), s.NOTES[n] if recorded else s.next(g.journey), 21, h.PEARL)
		h._txt(Vector2(120, 752), "A / D   翻页       F   野外手记       O   关闭", 19, h.MUTED)
		h._txt(
			Vector2(984, 752),
			(
				"E   追踪调查    ·    %d / 3" % s.count(g.journey)
				if not g.journey.log.done("tidecoat")
				else "潮纹内衬   /   已装备"
			),
			19,
			h.GOLD
		)
		return
	if not done:
		var c: Vector2 = s.cursor
		var r: float = s.tolerance()
		h.draw_circle(c, r, Color(accent, .33), false, 2.)
		for x in [-1., 1.]:
			for y in [-1., 1.]:
				var edge := c + Vector2(x, y) * r
				h.draw_line(edge, edge - Vector2(x * 21, 0), accent, 4.)
				h.draw_line(edge, edge - Vector2(0, y * 21), accent, 4.)
		h._diamond(c, 4., h.PEARL)
		h._txt(
			Vector2(120, 699),
			"已对焦    /    按 E 拍摄" if hot else ("差一点！把光圈移到生物中心" if s.miss > 0 else "将生物中心移入取景圈"),
			24,
			accent
		)
		h._txt(Vector2(120, 753), "鼠标或 WASD   移动镜头       左键或 E   拍摄       Esc   返回", 19, h.MUTED)
		h._txt(Vector2(1114, 752), "伊芙的水下调查    %d / 3" % s.count(g.journey), 18, h.ICE)
	else:
		h.draw_rect(VIEW, Color(WHITE, s.flash * 2.))
		h._txt(Vector2(120, 688), s.NOTES[n], 21, h.PEARL)
		h._txt(
			Vector2(120, 747),
			(
				"首次记录    /    " + g.journey.field.describe(s.SUPPLIES[n])
				if s.first
				else ("已更新最佳影像" if s.improved else "相册保留了对焦更好的影像")
			),
			20,
			h.GOLD
		)
		h._txt(
			Vector2(935, 747),
			(
				"F   追踪下一步          E   离开相机"
				if not g.journey.log.done("tidecoat")
				else "完成调查    /    E   离开相机"
			),
			20,
			h.ICE
		)
