extends Control
const Fleet=preload("res://ui/fleet.gd")
const Pages=preload("res://ui/pages.gd")
const Effects=preload("res://ui/effects.gd")
const Places=preload("res://core/landmarks.gd")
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
	add_child(Fleet.new())
	add_child(preload("res://ui/blueprint.gd").new())
	add_child(preload("res://ui/workshop.gd").new())
	add_child(preload("res://ui/naturalist.gd").new())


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
	if game.panel in ["tidelens","album"]:
		preload("res://ui/tidelens.gd").draw(self,game)
		return
	Effects.weather(self,game)
	draw_texture_rect(vignette, Rect2(0, 0, 1440, 810), false)
	if game.panel in ["flight","helm"]:
		Fleet.background(self,game)
		return
	if game.panel in game.accord.PANELS:
		preload("res://ui/accord.gd").draw(self,game)
		return
	if game.panel=="rack":
		preload("res://ui/workshop.gd").page(self,game)
		return
	if game.panel=="plan":
		preload("res://ui/layout.gd").grid(self,game)
		return
	if game.panel == "chat":
		_chat()
		return
	if game.panel=="down" and game.motion.down>0.:
		var dark:float=clampf(1.13-game.motion.down,0.,1.)
		draw_rect(Rect2(0,0,1440,810),Color(.14,.02,.08,dark*.38))
		if not game.cinematic:
			_txt(Vector2(720,674),"救援信号已发出",21,Color(PEARL,dark),true)
		return
	if game.panel != "":
		if not Pages.draw(self,game): _modal()
		return
	Effects.encounters(self,game)
	game.remains.draw(self)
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
		Effects.status(self,game)
	else:
		_txt(Vector2(46,773),"WASD   移动      E   互动      C   镜头",18)
	_txt(Vector2(770,773),"I 背包    R 改装    B 建造    V 地图    N 星图    Tab 日志    F1 帮助    Esc 菜单",18,MUTED)
	if game.target_id != "":
		_marker(game.target_id)
	var lens_index:int=game.lens.ZONES.find(game.journey.zone)
	if lens_index>=0 and not game.watch.active:
		var lens_id:String=game.lens.SITES[lens_index]
		if lens_id in game.poi and not game.journey.log.done(lens_id) and game.nearby!=lens_id and game.target_id!=lens_id:
			var marker:=_pos(game.poi[lens_id]+Vector3.UP*1.93)
			if Rect2(112,240,1216,397).has_point(marker):
				draw_rect(Rect2(marker-Vector2(64,23),Vector2(128,32)),INK)
				_txt(marker,"水下相机",17,ICE,true)
	if game.journey.zone=="pump" and game.journey.stage == 2:
		_marker("roof")
	var voice=game.overheard
	if voice.who in game.cast and game.notice_life<=0 and not game.watch.active:
		var source=game.cast[voice.who]
		var anchor:=_pos(source.position+Vector3.UP*(source.height+1.14))
		var w:=FONT.get_string_size(voice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+28.
		if Rect2(32.,136.,1376.,471.).has_point(anchor):
			anchor.x=clampf(anchor.x,24.+w*.5,1416.-w*.5)
			draw_rect(Rect2(anchor.x-w*.5,anchor.y-24.,w,35.),Color("0a1629e1"))
			_txt(anchor,voice.text,18,PEARL,true)
	if game.cat and game.cat.happy > 0:
		_txt(_pos(game.cat.position + Vector3.UP * 1.13), "喵！", 19, GOLD, true)
	if game.nearby != "" and game.notice_life <= 0 and (not game.watch.active or game.nearby=="repair"):
		var who: String = game.nearby
		var verb:String=Story.ACTIONS.get(who,"交谈")
		if who in game.forage: verb="采集"
		if who in Places.LINKS: verb="前往"
		if who.begins_with("plot") or who.begins_with("base_"): verb="管理"
		var text:String=verb+"  "+game.point_name(who)
		var p := _pos(game.hero.position) + Vector2(0, 55)
		p.x = clampf(p.x, 145, 1295)
		p.y = minf(p.y, 713)
		var w := FONT.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 19).x + 74
		draw_rect(Rect2(p.x - w / 2, p.y - 27, w, 40), INK)
		draw_rect(Rect2(p.x - w / 2 + 8, p.y - 21, 28, 28), GOLD)
		draw_string(FONT, Vector2(p.x - w / 2 + 16, p.y - 1), "E", HORIZONTAL_ALIGNMENT_LEFT, -1, 19, INK)
		_txt(Vector2(p.x - w / 2 + 47, p.y), text, 19)
	if game.journey.write_failed:_txt(Vector2(720,732),"存档未写入，请检查存储空间。",17,GOLD,true)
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
	var offscreen := p.x < 42 or p.x > 1398 or p.y<110 or p.y>738
	p.x = clampf(p.x, 44., 1396.)
	p.y = clampf(p.y, 225. if game.on_planet and p.x<503. else 142., 708.) + sin(t * 3.) * 4.
	draw_circle(p, 15, Color("091629da"))
	_diamond(p, 10, GOLD)
	if offscreen or id in ["bridge", "roof"] or id in Places.LINKS or id==game.menu.focus or id==game.tracker.waypoint:
		var label:String=game.point_name(id)
		if offscreen and (id==game.menu.focus or id==game.tracker.waypoint):
			label+="   %.0f m"%game.hero.position.distance_to(game.poi[id])
		var w:=FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		var x:=p.x-w*.5-23. if p.x>1150. else p.x+w*.5+23.
		draw_rect(Rect2(x-w*.5-7,p.y-14,w+14,27),Color("071326be"))
		_txt(Vector2(x,p.y+6),label,16,GOLD,true)


func _chat() -> void:
	var s: String = game.pages[0][0]
	var x := 477. if portrait.visible else 168.
	draw_texture_rect(grad, Rect2(0, 810, 1440, -457), false, Color(.007, .022, .063, .94))
	draw_rect(Rect2(0, 569, 1440, 241), Color("071326ef"))
	draw_line(Vector2(0, 569), Vector2(1440, 569), Color("daae70"), 2.)
	_txt(Vector2(x, 623), Story.NAME.get(s, s), 28, GOLD)
	var typeset:=preload("res://ui/typeset.gd")
	var font_size:=24
	var lines:=typeset.lines(game.pages[0][1],int(1360-x),font_size)
	while lines.size()>3 and font_size>20:
		font_size-=1
		lines=typeset.lines(game.pages[0][1],int(1360-x),font_size)
	var dy:=mini(37,floori(111./maxi(1,lines.size()-1)))
	for i in range(lines.size()):
		_txt(Vector2(x,674+i*dy),lines[i],font_size)
	if not game.transcript.is_empty():_txt(Vector2(1057,778),"↑   上一句",18,MUTED)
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
			msg = "F1  船员手册    P  宠物    L  货运    C  镜头    N  星图\nF2  隐藏界面    F3  景深    F11  全屏    M  静音    Tab  日志\n进度会自动保存，继续时从当前区域入口出发。"
			tip = "Esc   继续          R   重新开始          Q   退出游戏"
			if game.watch.active:tip="Esc   继续          Y   撤退          Q   退出游戏"
		"watch":
			heading="南滩值守" if game.watch.training else "点亮归航灯"
			subtitle="船队调度    /    三波来袭"
			msg="机械角兽会冲撞信标。拦住电母的飞弹，或冲刺穿过飞弹积蓄能量。\nJ 三连击可横扫。K 远射。信标旁按 E 用合金修补。\n营地援护    炮台 %d    木屋 %d    电力 %s"%[q.base.active("turret"),q.base.units("hut"),"正常" if q.base.powered() else "不足"]
			tip="E   点亮信标        Esc   暂不开始"
		"victory","retry":
			heading="航道安全" if game.panel=="victory" else "信号中断"
			subtitle="航道值守     /     累计守住 %d 次"%q.base.wins
			msg=game.watch.results
			tip="E   返回探索"
		"reset":
			heading = "从头开始？"
			subtitle = "迟星号    /    新航程"
			msg = "本次航行的进度会被替换，包括你选择的灯位。"
		"ending":
			heading = "回信"
			subtitle = "序章    /    灯塔七号"
			msg = (
				("你点亮了屋顶，乔音赶上了最后一碗面。" if q.lamp == "roof" else "你重新接通了断桥，乔音从邻港发来了平安电。")
				+ "\n航线已解锁。去白塔中央站，查一查这封旧信的邮戳。"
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
		y+=Pages.Maps.paragraph(self,Vector2(349,y),s,739,21,PEARL)*32
	_txt(Vector2(349, 564), tip, 20, GOLD)


func _combat() -> void:
	var p := _pos(game.hero.position)
	var m=game.motion
	if m.hurt>0.:
		draw_texture_rect(vignette,Rect2(0,0,1440,810),false,Color(2.,.04,.02,m.hurt*2.1))
	if game.journey.kit.timers.shield>0.:
		var center:=p-Vector2(0,camera_scale()*.8)
		draw_arc(center,camera_scale()*1.06,t*1.5,t*1.5+5.8,36,Color(GOLD,.81),2.,true)
		_diamond(center+Vector2.from_angle(t*1.5)*camera_scale()*1.06,6.,GOLD)
	if m.guard>0.:
		var mid:=p-Vector2(0,camera_scale()*.72)
		draw_circle(mid,camera_scale()*.96,Color(.24,.78,1.,.15))
		draw_arc(mid,camera_scale()*.96,0.,TAU,48,GOLD if m.counter>0. else ICE,3.,true)
		for j in range(6):
			_diamond(mid+Vector2.from_angle(t*3.+j*TAU/6.)*camera_scale()*.96,4.,ICE)
	if m.trail>0.:
		var shade:Color={"ember":Color("ff974b"),"leech":Color("95ec92"),"wave":Color("55b6ff")}.get(game.journey.kit.slots.blade,ICE)
		var f:float=1.-m.trail/.225
		var angle:float=atan2(m.aim.y*.61,m.aim.x)+(f*2.16-.99)*(1. if m.blade!=1 else -1.)
		for i in range(4):
			draw_arc(
				p - Vector2(0, camera_scale()*.67),
				camera_scale() * ((1.13 if m.blade!=2 else 1.61) + i * .051),
				angle - 1.1,
				angle + .41,
				26,
				Color(shade, (1. - f) * .81),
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
			if not game.cinematic:
				var phase:=clampf(1.-game.sentry.timer/.83,0.,1.)
				var tag:=a-Vector2(0,camera_scale()*1.86+30)
				draw_rect(Rect2(tag-Vector2(95,24),Vector2(190,39)),INK)
				_txt(tag,"冲撞   /   Q 格挡或闪避",16,GOLD,true)
				draw_rect(Rect2(tag+Vector2(-88,7),Vector2(176*phase,4)),Color("ff9253"))
				_diamond(a.lerp(b,phase),8.,GOLD)
		if not game.cinematic and (game.sentry.mode != 0 or game.sentry.hp < 3):
			draw_rect(Rect2(a.x - 31, a.y - camera_scale()*1.86, 62, 5), INK)
			draw_rect(Rect2(a.x - 30, a.y - camera_scale()*1.86+1., 20 * game.sentry.hp, 3), Color("ff7853"))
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
