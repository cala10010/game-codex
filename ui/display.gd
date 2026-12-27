extends Control
const Story = preload("res://core/story.gd")
const Actor = preload("res://actors/actor.gd")
const FONT = preload("res://assets/NotoSansSC.otf")
const ART = preload("res://assets/aya.png")
const GOLD := Color("ffd88a")
const ICE := Color("8aede8")
const PEARL := Color("fff9eb")
const MUTED := Color("b5cddc")
const INK := Color("081324ee")
var game
var portrait := TextureRect.new()
var t := 0.
var last_person := ""
var grad := GradientTexture2D.new()
var vignette := GradientTexture2D.new()
var mist: Texture2D


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	size = Vector2(1440, 810)
	grad.gradient = Gradient.new()
	grad.gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0)])
	grad.width = 8
	grad.height = 128
	grad.fill_to = Vector2.DOWN
	vignette.gradient = Gradient.new()
	vignette.gradient.offsets = PackedFloat32Array([.0, .54, 1.])
	vignette.gradient.colors = PackedColorArray(
		[Color(0, 0, 0, 0), Color(.01, .012, .08, .04), Color(.005, .011, .05, .66)]
	)
	vignette.width = 356
	vignette.height = 200
	vignette.fill = GradientTexture2D.FILL_RADIAL
	vignette.fill_from = Vector2(.5, .52)
	vignette.fill_to = Vector2(1., 1.03)
	portrait.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	portrait.mouse_filter = Control.MOUSE_FILTER_IGNORE
	portrait.material = ShaderMaterial.new()
	portrait.material.shader = preload("res://ui/portrait.gdshader")
	add_child(portrait)


func _process(dt: float) -> void:
	t += dt
	queue_redraw()
	var speaker: String = game.pages[0][0] if game.panel == "chat" else ""
	if speaker != last_person:
		last_person = speaker
		_show_portrait(speaker)


func _show_portrait(person: String) -> void:
	portrait.visible = true
	portrait.flip_h = person in ["pilot","su","mian","courier","lizi","zhixia","sana","post"]
	var atlas := AtlasTexture.new()
	if person == "aya":
		portrait.texture = ART
		portrait.size = Vector2(428, 452)
	elif person == "hero":
		atlas.atlas = Actor.PILOT
		atlas.region = Rect2(56, 0, 222, 249)
		portrait.texture = atlas
		portrait.size = Vector2(378, 424)
	elif person in Actor.NPC or person in Actor.TOWN:
		atlas.atlas = Actor.CREW if person in Actor.NPC else Actor.sheet(person)
		var region: Rect2 = Actor.NPC[person] if person in Actor.NPC else Actor.TOWN[person]
		region.size.y = minf(region.size.y, region.size.x * 1.05)
		atlas.region = region
		portrait.texture = atlas
		portrait.size = Vector2(406, 426)
	else:
		portrait.visible = false
		return
	var tex_height: float = portrait.texture.get_height()
	portrait.material.set_shader_parameter("step_size", maxf(1., tex_height / 205.))
	portrait.position = Vector2(43, 810 - portrait.size.y)


func _txt(p: Vector2, s: String, sz: int, col := PEARL, center := false) -> void:
	if center:
		p.x -= FONT.get_string_size(s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz).x * .5
	draw_string_outline(FONT, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, 5, Color("040a18b6"))
	draw_string(FONT, p, s, HORIZONTAL_ALIGNMENT_LEFT, -1, sz, col)


func _draw() -> void:
	if not game or not game.hero:
		return
	_weather()
	draw_texture_rect(vignette, Rect2(0, 0, 1440, 810), false)
	if game.panel == "flight":
		draw_rect(Rect2(0, 0, 1440, 810), Color("061326"))
		for i in range(115):
			var a := Vector2.from_angle(i * 2.4)
			var n := fmod(826. + i * 17. + (2.3 - game.transit) * 460., 760.)
			draw_line(
				Vector2(720, 405) + a * n, Vector2(720, 405) + a * n * 1.22, Color(.38, .78, 1., .32), 1.4
			)
		draw_rect(Rect2(0, 343, 1440, 125), Color("041324ec"))
		_txt(Vector2(720, 394), "迟星号    /    自动航行", 31, PEARL, true)
		_txt(Vector2(720, 437), "E    跳过", 18, ICE, true)
		return
	if game.panel == "chat":
		_chat()
		return
	if game.panel != "":
		_modal()
		return
	_combat()
	if game.cinematic:
		return
	draw_texture_rect(grad, Rect2(0, 0, 1440, 172), false, Color(.016, .037, .09, .81))
	draw_texture_rect(grad, Rect2(0, 810, 1440, -123), false, Color(.008, .03, .067, .95))
	_txt(Vector2(46, 44), game.Atlas.PLACES[game.journey.zone][2], 15, ICE)
	_txt(Vector2(44, 86), game.Atlas.PLACES[game.journey.zone][0], 33)
	_txt(Vector2(56+34*game.Atlas.PLACES[game.journey.zone][0].length(), 84), "星灯小剧场" if game.journey.zone=="port" and game.hero.position.x < -12. else game.Atlas.PLACES[game.journey.zone][1], 19, MUTED)
	var width := FONT.get_string_size(game.objective(), HORIZONTAL_ALIGNMENT_LEFT, -1, 21).x
	var tx := 1393. - width
	_txt(Vector2(tx, 62), game.objective(), 21)
	_diamond(Vector2(tx - 23, 54), 8, GOLD)
	if game.on_planet:
		for i in range(5):
			draw_rect(
				Rect2(46 + 28 * i, 109, 23, 6), Color("ffa06c") if game.health > i else Color("2f3843")
			)
		_txt(Vector2(46, 773), "J   刀击      空格   闪避", 19)
	else:
		_txt(Vector2(46, 773), "WASD   移动      E   互动", 19)
	_txt(Vector2(1018, 773), "C   镜头       Tab   日志       Esc   菜单", 19, MUTED)
	if game.target_id != "":
		_marker(game.target_id)
	if game.on_planet and game.journey.stage == 2:
		_marker("roof")
	if game.cat and game.cat.happy > 0:
		_txt(_pos(game.cat.position + Vector3.UP * 1.13), "喵！", 19, GOLD, true)
	if game.nearby != "" and game.notice_life <= 0:
		var who: String = game.nearby
		var text: String = Story.ACTIONS.get(who, "交谈") + "  " + game.point_name(who)
		var p := _pos(game.hero.position) + Vector2(0, 55)
		p.x = clampf(p.x, 145, 1295)
		p.y = minf(p.y, 713)
		var w := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 74
		draw_rect(Rect2(p.x - w / 2, p.y - 27, w, 40), INK)
		draw_rect(Rect2(p.x - w / 2 + 8, p.y - 21, 28, 28), GOLD)
		draw_string(FONT, Vector2(p.x - w / 2 + 16, p.y - 1), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK)
		_txt(Vector2(p.x - w / 2 + 47, p.y), text, 19)
	if game.notice_life > 0:
		var w := FONT.get_string_size(game.notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_rect(Rect2(720 - w / 2 - 26, 667, w + 52, 48), INK)
		_txt(Vector2(720, 699), game.notice, 20, GOLD, true)


func _pos(p: Vector3) -> Vector2:
	return game.camera.unproject_position(p)


func _diamond(p: Vector2, r: float, c: Color) -> void:
	draw_polyline(
		PackedVector2Array(
			[
				p + Vector2.UP * r,
				p + Vector2.RIGHT * r,
				p + Vector2.DOWN * r,
				p + Vector2.LEFT * r,
				p + Vector2.UP * r
			]
		),
		c,
		2,
		true
	)
	draw_circle(p, 2.6, c)


func _marker(id: String) -> void:
	if not id in game.poi:
		return
	var p := _pos(game.poi[id] + Vector3.UP * (2.14 if id != "ship" else 1.18))
	var offscreen := p.x < 42 or p.x > 1398
	p.x = clampf(p.x, 44., 1396.)
	p.y = clampf(p.y, 136., 708.) + sin(t * 3.) * 4.
	draw_circle(p, 15, Color("091629da"))
	_diamond(p, 10, GOLD)
	if offscreen or id in ["bridge", "roof"]:
		_txt(p + Vector2(-52 if p.x > 1250 else 52, 6), game.point_name(id), 16, GOLD, true)


func _chat() -> void:
	var s: String = game.pages[0][0]
	var x := 477. if portrait.visible else 168.
	draw_texture_rect(grad, Rect2(0, 810, 1440, -457), false, Color(.007, .022, .063, .94))
	draw_rect(Rect2(0, 569, 1440, 241), Color("071326ef"))
	draw_line(Vector2(0, 569), Vector2(1440, 569), Color("daae70"), 2.)
	_txt(Vector2(x, 623), Story.NAME.get(s, s), 28, GOLD)
	var row := 0
	for paragraph in game.pages[0][1].split("\n"):
		var line := ""
		for ch in paragraph:
			if FONT.get_string_size(line + ch, HORIZONTAL_ALIGNMENT_LEFT, -1, 24).x > 1360 - x:
				_txt(Vector2(x, 677 + row * 37), line, 24)
				line = ""
				row += 1
			line += ch
		_txt(Vector2(x, 677 + row * 37), line, 24)
		row += 1
	_txt(Vector2(1190, 778), "E   继续" if game.pages.size() > 1 else "E   收起", 18, MUTED)
	_diamond(Vector2(1298, 771 + sin(t * 3) * 3), 6, GOLD)


func _modal() -> void:
	draw_rect(Rect2(0, 0, 1440, 810), Color("03071799"))
	var heading := ""
	var subtitle := ""
	var msg := ""
	var tip := "E   确认          Esc   取消"
	var q = game.journey
	match game.panel:
		"travel":
			heading = "灯塔七号" if game.on_planet else "弥雨星"
			subtitle = "迟星号    /    航线确认"
			msg = "终点为灯塔七号的夜班泊位。可以随时再次出发。" if game.on_planet else "前往弥雨星泵站。旧舰在东侧，巡检机还在活动。"
			tip = "E   自动航行          Esc   留在这里"
		"bridge", "roof":
			heading = "给断桥供电" if game.panel == "bridge" else "点亮高台天线"
			subtitle = "安装引航灯    /    灯芯 × 1    合金 × 2"
			msg = (
				("展开折叠桥，永久开通近路。巡检艇将改停邻港。" if game.panel == "bridge" else "给巡检艇指路，让乔音今晚回家。断桥将保持关闭。")
				+ "\n只有一枚灯芯，安装后无法改动。"
			)
			tip = "E   安装          Esc   先看看别处"
		"pause":
			heading = "暂歇"
			subtitle = "星海拓荒     /     灯塔七号"
			msg = "E  互动      J  刀击      空格  闪避      C  切换镜头\nF2  隐藏界面    F3  景深    F11  全屏    M  静音    Tab  日志\n进度在任务节点自动保存，继续时从当前区域入口出发。"
			tip = "Esc   继续          R   重新开始          Q   退出游戏"
		"reset":
			heading = "从头开始？"
			subtitle = "迟星号    /    新航程"
			msg = "本次航行的进度会被替换，包括你选择的灯位。"
		"log":
			heading = "航行日志"
			subtitle = "岑野    /    " + q.inventory()
			msg = (
				"当前目标    "
				+ q.objective()
				+ "\n"
				+ ["支线    找一找带纸船的小铃。", "纸船    找戴星星帽子的苏遥画星图。", "纸船    把星图带给小铃。", "纸船    已收下一颗纸星星。"][q.boat]
				+ "\n"
				+ ("螺帽今天很开心。" if q.pet else "螺帽在夜班泊位等你。")
			)
			msg += "\n" + ["去舷窗边看看阿棠的玩具火箭。", "找飞船旁抱兔子的棉棉。", "把兔子画像带回给阿棠。", "兔子船长已乘火箭出发。"][q.rocket]
			tip = "Tab   返回"
		"ending":
			heading = "回信"
			subtitle = "序章    /    灯塔七号"
			msg = (
				("你点亮了屋顶，乔音赶上了最后一碗面。" if q.lamp == "roof" else "你重新接通了断桥，乔音从邻港发来了平安电。")
				+ "\n核心中仍有一封旧信，发自三百年前。"
			)
			tip = "首航完成       E   继续探索"
		"down":
			heading = "紧急回收"
			subtitle = "迟星号    /    救援信标"
			msg = "绫用牵引索把你拖回了落点。关键物品和设施已保留。"
			tip = "E   回到着陆点"
	draw_rect(Rect2(292, 209, 856, 401), INK)
	draw_rect(Rect2(292, 209, 856, 3), GOLD)
	_txt(Vector2(349, 271), subtitle, 20, ICE)
	_txt(Vector2(346, 334), heading, 39)
	var y := 403
	for s in msg.split("\n"):
		_txt(Vector2(349, y), s, 22)
		y += 37
	_txt(Vector2(349, 564), tip, 20, GOLD)


func _weather() -> void:
	if game.on_planet:
		draw_texture_rect(grad, Rect2(0, 0, 1440, 610), false, Color(.12, .33, .38, .24))
		for i in range(570):
			var len_px := 7. + float(i % 5) * 6.
			var p := Vector2(
				fposmod(i * 67.72 - t * (130. + i % 9 * 12.), 1440.),
				fposmod(i * 432.5 + t * (689. + i % 17 * 71.), 835.) - 23.
			)
			draw_line(
				p, p + Vector2(-len_px * .22, len_px), Color(.62, .87, .91, .08 + (i % 5) * .042), 1.
			)
		for i in range(62):
			var p := Vector2(fposmod(i * 77.7, 1440.), fposmod(i * 135.9, 301.) + 273.)
			var f := fposmod(t * 2. + i * .73, 1.)
			draw_arc(p, f * 7., 0., PI, 8, Color(.5, .88, .9, .48 * (1. - f)), 1.)
	else:
		for i in range(72):
			var p := Vector2(
				fposmod(i * 317.12 + sin(t * .5 + i) * 24., 1440.),
				fposmod(i * 176.6 - t * (6. + i % 8), 805.)
			)
			draw_circle(p, 1. + (i % 3) * .45, Color(1., .8, .42, .3 + .29 * sin(t + i * 3.1)))
		var steam := _pos(Vector3(-7.18, 1.25, .79))
		for i in range(20):
			var f := fposmod(t * .48 + i * .051, 1.)
			draw_circle(
				steam + Vector2(sin(t * 2. + i * .7) * 9. * f, -f * 61.),
				2. + 8. * f,
				Color(1, .96, .93, .10 * (1. - f))
			)


func _combat() -> void:
	var p := _pos(game.hero.position)
	if game.strike_cool > .10:
		var f: float = (.37 - game.strike_cool) / .27
		var angle: float = (PI if game.strike_dir < 0 else 0.) + f * 2.4 - 1.2
		for i in range(4):
			draw_arc(
				p - Vector2(0, 36),
				camera_scale() * (1.37 + i * .064),
				angle - 1.1,
				angle + .41,
				26,
				Color(.51, 1., 1., (1. - f) * .81),
				4.,
				true
			)
	if game.dash > 0:
		draw_line(
			p,
			p - Vector2(game.dash_vector.x, game.dash_vector.z * .52) * 105.,
			Color(.51, .83, 1., .64),
			5.
		)
	if not game.on_planet:
		return
	if game.drone:
		var a := _pos(game.drone.position)
		if game.sentry.mode == 1:
			var b := _pos(game.sentry.aim)
			draw_line(a, b, Color(1, .17, .06, .4), 31.)
			draw_line(a, b, Color(1., .73, .39), 3.)
			draw_circle(b, 26, Color(1, .5, .14), false, 2.)
		if game.sentry.mode != 0 or game.sentry.hp < 3:
			draw_rect(Rect2(a.x - 31, a.y - 126, 62, 5), INK)
			draw_rect(Rect2(a.x - 30, a.y - 125, 20 * game.sentry.hp, 3), Color("ff7853"))
	if game.flood > 4.48:
		var corner := _pos(Vector3(-2.35, 0, 2.52))
		var other := _pos(Vector3(2.35, 0, 6.12))
		draw_rect(
			Rect2(corner, other - corner),
			Color(1., .53, .22, .22) if game.flood < 6. else Color(.16, .84, 1., .69)
		)
		_txt(
			corner + Vector2((other.x - corner.x) / 2, 38),
			"泄洪预警" if game.flood < 6. else "泄洪中",
			19,
			PEARL,
			true
		)


func camera_scale() -> float:
	return 810. / game.camera.size
