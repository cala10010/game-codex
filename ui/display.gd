extends Control
const Trim=preload("res://ui/trim.gd")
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
const NightPages=preload("res://ui/jobs.gd")
const Work=preload("res://ui/salvage.gd")
var objects:=preload("res://ui/objects.gd").new()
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
	add_child(objects)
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
	if portrait.visible and game.panel=="chat":
		portrait.position.y=810.-portrait.size.y+roundf(13.*pow(1.-minf(1.,game.blocking.spoken*7.1),2.))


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
	if person=="hero":portrait.flip_h=not portrait.flip_h
	portrait.size*=.933
	portrait.position=Vector2(1412.-portrait.size.x if person=="hero" else 13.,810.-portrait.size.y)


func _txt(p: Vector2, s: String, sz: int, col := PEARL, center := false) -> void:
	var face:Font = Trim.PIXEL if sz>=28 or (sz<=17 and s.to_upper()==s and s.is_valid_ascii_identifier()) else FONT
	var px:=36 if sz>=32 else 30 if sz>=28 else sz
	if center:p.x-=face.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,px).x*.5
	p=p.round()
	if face==Trim.PIXEL:
		draw_string(face,p+Vector2(2,3),s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,Color("030713db"))
	else:
		draw_string_outline(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,4,Color("040a18a8"))
	draw_string(face,p,s,HORIZONTAL_ALIGNMENT_LEFT,-1,px,col)


func _draw() -> void:
	objects.start()
	if not game or not game.hero:
		return
	if game.panel in ["tidelens","album"]:
		preload("res://ui/tidelens.gd").draw(self,game)
		return
	Effects.weather(self,game)
	draw_texture_rect(vignette, Rect2(0, 0, 1440, 810), false)
	if game.panel=="jobs":
		NightPages.board(self,game)
		return
	if game.panel=="window":
		NightPages.window(self,game)
		return
	if game.panel=="ending":
		NightPages.ending(self,game)
		return
	if game.panel=="shore":
		preload("res://ui/shore.gd").panel(self,game)
		return
	if game.panel=="tuner":
		Work.bench(self,game)
		return
	if game.panel=="ignition":
		Work.cut(self,game)
		return
	if game.panel in ["bridge","roof"]:
		Work.choice(self,game)
		return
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
	draw_texture_rect(grad, Rect2(0, 810, 1440, -96), false, Color(.008, .03, .067, .95))
	Trim.zone(self,game)
	if game.on_planet:
		Effects.status(self,game)
	else:
		if game.journey.stage==0 or game.anim_time<6.:
			Trim.controls(self,Vector2(42,773),[["WASD","移动"],["E","互动"],["C","镜头"]])
	Trim.controls(self,Vector2(1006,773),[["V","地图"],["Tab","日志"],["F1","手册"],["Esc","菜单"]])
	if game.target_id != "" and game.target_id != game.nearby:
		_marker(game.target_id)
	var lens_index:int=game.lens.ZONES.find(game.journey.zone)
	if lens_index>=0 and not game.watch.active:
		var lens_id:String=game.lens.SITES[lens_index]
		if lens_id in game.poi and not game.journey.log.done(lens_id) and game.nearby!=lens_id and game.target_id!=lens_id:
			var marker:=_pos(game.poi[lens_id]+Vector3.UP*1.93)
			if Rect2(112,240,1216,397).has_point(marker):
				draw_rect(Rect2(marker-Vector2(64,23),Vector2(128,32)),INK)
				_txt(marker,"水下相机",17,ICE,true)
	if game.journey.zone=="pump" and game.journey.stage == 2 and game.nearby!="roof" and game.target_id!="roof":
		_marker("roof")
	var voice=game.overheard
	if voice.who in game.cast and game.notice_life<=0 and not game.watch.active:
		var source=game.cast[voice.who]
		var anchor:=_pos(source.position+Vector3.UP*(source.height+1.14))
		var w:=FONT.get_string_size(voice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+28.
		if Rect2(32.,136.,1376.,471.).has_point(anchor):
			anchor.x=clampf(anchor.x,24.+w*.5,1416.-w*.5)
			Trim.plaque(self,Rect2((anchor-Vector2(w*.5,29.)).round(),Vector2(w,45.)))
			_txt(anchor,voice.text,18,PEARL,true)
	if game.cat and game.cat.happy > 0:
		_txt(_pos(game.cat.position + Vector3.UP * 1.13), "喵！", 19, GOLD, true)
	if game.nearby != "" and (not game.watch.active or game.nearby=="repair"):
		Trim.prompt(self,game)
	if game.journey.write_failed:_txt(Vector2(720,732),"存档未写入，请检查存储空间。",17,GOLD,true)
	if game.notice_life > 0:
		var w := FONT.get_string_size(game.notice, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		Trim.plaque(self,Rect2(roundf(720-w*.5-26),667,w+52,48),Color("886b45"))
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
	var guided:bool=game.waylights.target==id
	if offscreen or id in ["bridge", "roof"] or id in Places.LINKS or id==game.menu.focus or id==game.tracker.waypoint or guided:
		var label:String=game.point_name(id)
		if offscreen and guided and game.waylights.remaining>0.:
			label+="   %.0f m"%game.waylights.remaining
		elif offscreen and (id==game.menu.focus or id==game.tracker.waypoint):
			label+="   %.0f m"%game.hero.position.distance_to(game.poi[id])
		var w:=FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		var x:=p.x-w*.5-23. if p.x>1150. else p.x+w*.5+23.
		draw_rect(Rect2(x-w*.5-7,p.y-14,w+14,27),Color("071326be"))
		_txt(Vector2(x,p.y+6),label,16,GOLD,true)


func _chat() -> void:
	preload("res://ui/conversation.gd").draw(self,game)


func _modal() -> void:
	draw_rect(Rect2(0, 0, 1440, 810), Color("03071799"))
	var heading := ""
	var subtitle := ""
	var msg := ""
	var tip := "E   确认          Esc   取消"
	var q = game.journey
	match game.panel:
		"pause","options","reset":
			var overlay=preload("res://ui/pause.gd")
			if game.panel=="options":overlay.options(self,game)
			elif game.panel=="reset":overlay.reset(self,game)
			else:overlay.pause(self,game)
			return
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
		"down":
			heading = "紧急回收"
			subtitle = "迟星号    /    救援信标"
			msg = "绫用牵引索把你拖回了落点。关键物品和设施已保留。"
			tip = "E   回到着陆点"
	Trim.frame(self,Rect2(292,209,856,401))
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
	if game.drone and not game.cinematic:_sentry_status()
	if game.journey.zone=="pump" and not game.cinematic and (game.flood>4.48 or game.waylights.waiting):
		var alert:=_pos(Vector3(0,.29,2.54))
		if not Rect2(-100,160,1640,520).has_point(alert):return
		var text:="距泄洪  %.1f 秒"%(6.-game.flood) if game.flood<6. else "正在泄洪"
		if game.waylights.waiting:text="先等 %.1f 秒再过闸"%(7.-game.flood)
		var width:=FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+36.
		alert.x=clampf(alert.x,width*.5+26.,1414.-width*.5)
		if alert.x<485.:alert.y=maxf(alert.y,265.)
		var colour:=Color("ffad72") if game.flood<6. else Color("ff8260")
		Trim.plaque(self,Rect2((alert-Vector2(width*.5,28)).round(),Vector2(width,42)),colour)
		_txt(alert.round(),text,18,colour,true)


func _sentry_status()->void:
	var ai=game.sentry
	if ai.mode==ai.Mode.PATROL and ai.hp>=3:return
	var p:=_pos(game.drone.position)
	# A close camera can put the machine behind the survival panel.
	# Keep the timing cue at the midpoint, above both actors.
	var top:float=p.y-camera_scale()*1.61
	var center:=Vector2(p.x,top).round()
	if center.x<532. and center.y<251.:center.y=251.
	draw_rect(Rect2(center-Vector2(34,6),Vector2(68,12)),INK)
	for i in 3:
		var col:=Color("ff8657") if i<ai.hp else Color("484152")
		var seg:=Rect2(center+Vector2(-31+i*21,-3),Vector2(19,6))
		draw_rect(seg,col)
		if i<ai.hp:draw_rect(Rect2(seg.position,Vector2(19,2)),Color("ffe7a9"))
	var ready:bool=ai.repelled and game.motion.riposte>0.
	if ai.mode!=ai.Mode.LOCK and not ready:return
	var pos:=Vector2(lerpf(p.x,_pos(game.hero.position).x,.56),top-50.)
	pos.x=clampf(pos.x,170.,1270.)
	pos.y=maxf(135.,pos.y)
	if pos.x<642. and pos.y<279.:pos.x=642.
	if pos.x>866. and pos.y<174.:pos.y=174.
	var colour:=ICE if ready else GOLD
	var box:=Rect2(pos.round()-Vector2(133,27),Vector2(266,54))
	Trim.plaque(self,box,colour)
	_txt(pos+Vector2(0,3),"已截停     J  反击" if ready else "冲撞    Q 格挡    空格 闪避",19,colour,true)
	var progress:=clampf(game.motion.riposte/1.43 if ready else 1.-ai.timer/ai.WINDUP,0.,1.)
	for i in 18:
		var full:=i<roundi(18.*progress)
		draw_rect(Rect2(box.position+Vector2(9+i*14,39),Vector2(11,5)),(ICE if ready else Color("ff9653")) if full else Color("444255"))


func camera_scale() -> float:
	return 810. / game.camera.size
