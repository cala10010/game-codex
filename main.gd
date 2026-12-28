extends Node3D

const Site = preload("res://world/hangar.gd")
const Actor = preload("res://actors/actor.gd")
const Quest = preload("res://core/journey.gd")
const Story = preload("res://core/story.gd")
const Sentry = preload("res://actors/sentry.gd")
const Overlay = preload("res://ui/display.gd")
const Atlas = preload("res://core/atlas.gd")
const Places = preload("res://core/landmarks.gd")
const Props = preload("res://world/props.gd")
const Scale = preload("res://world/scale.gd")
const Episodes=preload("res://core/episodes.gd")
const Expedition=preload("res://core/expedition.gd")
const Ecology=preload("res://world/ecology.gd")
const Encounters=preload("res://actors/encounters.gd")
const Journal=preload("res://core/journal.gd")
var chapel:=preload("res://world/chapel.gd").new()
var gigs:=preload("res://core/jobs.gd").new()
var salvage:=preload("res://core/salvage.gd").new()
var lens:=preload("res://core/tidelens.gd").new()
var tracker:=preload("res://core/tracker.gd").new()
var accord:=preload("res://core/accord.gd").new()
var journal=Journal
var menu:=Expedition.new()
var ecology:=Ecology.new()
var encounters:=Encounters.new()
var remains:=preload("res://actors/remains.gd").new()
var fieldcraft:=preload("res://actors/fieldcraft.gd").new()
var workbench:=preload("res://core/workbench.gd").new()
var motion:=preload("res://actors/technique.gd").new()
var footfall:=0.
var bridge_wake:=0.
const Encore=preload("res://core/encore.gd")
const Yard=preload("res://world/outpost.gd")
var cover:=preload("res://world/cover.gd").new()
var backcountry:=preload("res://core/backcountry.gd").new()
var builder=preload("res://core/construction.gd").new()
var trail=preload("res://actors/trail.gd").new()
var watch=preload("res://actors/watch.gd").new()
var nav=preload("res://core/orbit.gd").new()
var show_time:=0.
var autosave_time:=0.
var fixed_points: Dictionary
var forage: Dictionary
var camp_nodes := []
var destination := ""
var route_index := 0
const Sound = preload("res://core/sound.gd")
var overheard:=preload("res://core/overheard.gd").new()
var transcript:Array=[]
var blocking:=preload("res://core/blocking.gd").new()
var journey := Quest.new()
var closing:=false
var settings:=preload("res://core/preferences.gd").new()
var sentry := Sentry.new()
var hud := Overlay.new()
var audio := Sound.new()
var poi: Dictionary = {}
var nearby := ""
var targets:Array[String]=[]
var picked:=""
var picked_at:=Vector3.ZERO
var target_id := ""
var pages: Array = []
var action := ""
var panel := ""
var health := 5
var invincible := 0.
var dash := 0.
var dash_cool := 0.
var dash_vector := Vector3.ZERO
var strike_cool := 0.
var strike_dir := 1.
var anim_time := 0.
var flood := 0.
var notice := ""
var notice_life := 0.
var cinematic := false
var transit := 0.
var transition_loaded := false
var view_mode := 0
var wide_frame := false
var use_focus := true
var cat_goal := Vector3.ZERO

var site: Site
var hero: Actor
var cat: Actor
var drone: Actor
var cast := {}
var on_planet := false
var cam_target := Vector3(0, 0, .38)
var zoom := 12.5
@onready var camera: Camera3D = $Camera3D
var waylights:=preload("res://world/waylights.gd").new()
var survey:=preload("res://ui/survey.gd").new()
var sky := Sprite3D.new()
var orbit:=preload("res://world/orbit.gd").new()


func _ready() -> void:
	add_child(survey)
	add_child(waylights)
	sky.layers=survey.SKY_LAYER
	camera.add_child(sky)
	sky.transparent = false
	sky.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sky.material_override = ShaderMaterial.new()
	sky.material_override.shader = preload("res://world/horizon.gdshader")
	sky.region_enabled = true
	sky.modulate = Color("d1ddef")
	orbit.install(self)
	game_start()


func _add_actor(who: String, x: float, z: float) -> Actor:
	var actor := Actor.new()
	site.add_child(actor)
	actor.setup(who, at(Vector2(x,z)))
	cast[who] = actor
	return actor


func at(p: Vector2) -> Vector3:
	return site.ground(Vector3(p.x,0.,p.y))


func _load_site(zone: String) -> void:
	if site:
		remove_child(site)
		site.queue_free()
	cast.clear()
	cat = null
	drone = null
	on_planet = journey.wet
	site = Site.new()
	add_child(site)
	site.build(zone,journey)
	hero = _add_actor("hero",Atlas.ARRIVALS[zone].x, Atlas.ARRIVALS[zone].y)
	if zone=="pump" and not journey.won:
		drone = _add_actor("drone", -3., -2.5)
	var residents := Places.people(zone,journey)
	for id in residents:
		_add_actor(id,residents[id].x,residents[id].y)
	cat = cast.get("cat")
	for id in cast:
		if id not in ["cat","drone"]:
			site.illuminate(cast[id].sprite.material_override)
			site.illuminate(cast[id].shade.material_override)
			cast[id].shade.material_override.set_shader_parameter("walker",true)
	sky.texture = preload("res://assets/horizons.png") if zone in ["port","pump","dam"] else preload("res://assets/routes.png")
	if zone in ["forest","ridge","vault"]: sky.texture=preload("res://assets/hollows.png")
	if zone in ["bank","sanctum"]:sky.texture=preload("res://assets/delta.png")
	if zone in ["wild","summer","gate"]:sky.texture=preload("res://assets/ring.png")
	if zone=="ark": sky.texture=preload("res://assets/convoy.png")
	sky.region_rect = Atlas.photo(zone)
	sky.material_override.set_shader_parameter("panorama",sky.texture)
	sky.material_override.set_shader_parameter("orbital",zone=="port")
	fixed_points=Places.points(zone,journey)
	forage=Site.Frontier.resources() if zone=="wild" else Places.FORAGE[zone]
	camp_nodes.clear()
	_rebuild_camp()
	rebuild_yard()
	blocking.reset(self)
	if zone in ["port","pump"]:
		preload("res://actors/grounding.gd").install(self)
	ecology.load_area(self)
	encounters.spawn(self)
	_camera(1., true)


func rebuild_yard()->void:
	Yard.yard(self)
	cover.rebuild(self)
	if cat and journey.freight.following and not site.can_stand(cat.position):
		place_cat()


func _rebuild_camp() -> void:
	for n in camp_nodes:
		n.queue_free()
	camp_nodes.clear()
	if journey.zone!="haven": return
	for key in journey.field.builds:
		var kind: String = journey.field.builds[key]
		var pos := at(journey.field.SITES[int(key)])
		var group:=Node3D.new()
		site.add_child(group)
		group.position=pos
		camp_nodes.append(group)
		Props.place(group,kind,Vector3.ZERO,{"stove":.87,"garden":1.41,"tent":1.86}[kind])
	fixed_points=Places.points("haven",journey)


func refresh_scenery()->void:
	var spot:=hero.position
	var direction:=hero.face
	var pet_place:=cat.position if cat else Vector3.ZERO
	var robot:=drone.position if drone else Vector3.ZERO
	_load_site(journey.zone)
	if drone:
		drone.position=robot
		sentry.lane=null
	hero.position=site.ground(spot)
	hero.face=direction
	if journey.freight.following and not cat:place_cat()
	if cat:
		cat.position=pet_place
		trail.reset(cat.position)
		cat_goal=cat.position
	environment(0.)
	_update_targets()
	_camera(1.,true)


func refresh_forage()->void:
	ecology.refresh(self)


func _camera(dt: float, snap: bool = false) -> void:
	# The deck axes stay aligned with the screen in every zoom mode.
	var pitch:=Scale.DECK_PITCH if journey.zone in ["port","pump","haven"] else Scale.PITCH
	camera.rotation=Vector3(deg_to_rad(-pitch),0.,0.)
	for actor in cast.values():
		if is_instance_valid(actor) and not is_equal_approx(actor.sprite.rotation.x,camera.rotation.x):
			actor.sprite.rotation.x=camera.rotation.x
			if actor==hero:
				hero.light.blade.rotation.x=camera.rotation.x
				hero.light.blade.position=-camera.basis.z*.022
				for ghost in hero.light.after:ghost.rotation.x=camera.rotation.x
	cover.update(self,dt,snap)
	var p := hero.position
	var span: Vector2 = Atlas.EDGES[journey.zone]
	var target := Vector3(p.x,0.,.33 + (p.z - 2.) * .26)
	if panel=="plan":
		target=Vector3(0.,0.,1.85)
		if journey.zone=="wild":
			var selected:Vector2=journey.wilderness.location(builder.cell)
			target=at(selected)+Vector3(0.,0.,-.32)
	elif journey.zone=="wild":
		target.z=clampf(p.z-1.53,-29.,27.) if zoom>=10. else p.z-1.21
		target.y=p.y*.77
	elif journey.zone=="summer":
		target.z=clampf(-1.98+(.43*(p.z-1.35)),-3.86,-.25) if zoom>=10. else p.z-1.44
	elif journey.zone=="bank" and zoom>=10.:
		target.z=clampf(p.z-1.46,-4.,5.69)
	elif journey.zone=="pump" and zoom>=10.:
		target.z=clampf(p.z-1.05,-13.17,18.82)
		if p.z>4.1:target.z-=minf(1.,(p.z-4.1)*.83)
		target.y=p.y*.74
	elif journey.zone=="forest" and zoom>=10.:
		target.z=clampf(p.z-1.12,-6.4,6.52)
		target.y=p.y*.62
	elif zoom < 10.:
		target = p + Vector3(0, 0, -1.19)
	elif journey.zone=="port":
		target.z = clampf(p.z-1.42,-14.82,3.64)
		target.y = p.y*.76

	elif journey.zone=="haven":
		target.z = clampf(p.z-1.5,-6.38,1.27)
		target.y = p.y*.76
	var desired:=zoom
	if panel=="chat":
		desired=blocking.shot_size
		target=blocking.anchor
	if panel=="tuner":
		desired=7.26
		target=Vector3(10.31,.49,-.25)
	if panel=="ignition":
		desired=site.mechanism.frame()
		target=site.mechanism.shot()
	# Let the rail and outer hull enter the frame as we approach a deck end.
	var border := desired * .887
	if journey.zone=="port":
		border*=.48
		if zoom>=10. and panel!="chat" and not wide_frame:
			desired=10.62-.71*smoothstep(2.,6.,-p.z)
	elif journey.zone=="pump" and zoom>=10. and panel not in ["tuner","ignition","chat"] and not wide_frame:
		desired=10.95
		border=desired*.887
	target.x = clampf(target.x, span.x+border,span.y-border)
	var rate := 1. if snap else 1. - exp(-dt * (5.2 if panel=="chat" else 6.))
	cam_target = cam_target.lerp(target, rate)
	camera.size = lerpf(camera.size, desired, rate)
	$Lens/Focus.material.set_shader_parameter("wide_view", smoothstep(5.7, 12.5, camera.size))
	# Snap the camera on its own projection plane so all static scenery
	# travels in whole screen pixels. Actor movement and collisions stay smooth.
	var scale_px := minf(float(get_window().size.y), float(get_window().size.x) * 9. / 16.)
	var step := camera.size / maxf(1.,scale_px)
	var frame := camera.basis.inverse() * cam_target
	frame.x = snappedf(frame.x,step)
	frame.y = snappedf(frame.y,step)
	camera.position = camera.basis * (frame + Vector3.BACK * 30.)
	# The sky sits at fixed angular size and moves more slowly than the deck.
	var wide := journey.zone in ["port","pump","dam"]
	sky.pixel_size = camera.size / 810. * (1.14 if wide else 1.53)
	sky.position = Vector3(snappedf(-cam_target.x * .004 * camera.size,step), .206*camera.size, -60.)
	if journey.zone=="summer":
		sky.pixel_size=camera.size/810.*1.093
		sky.position.y=.285*camera.size
	if journey.zone=="bank" and journey.log.done("farewell"):
		var crop:=Rect2(2,687,1532,332) if journey.field.night() else Atlas.photo("bank")
		if sky.region_rect!=crop:sky.region_rect=crop
	orbit.frame(self)
	if journey.zone=="port":
		sky.modulate=Color("bbc7ee").lerp(Color("fff7f0"),journey.field.sunlight())
	elif journey.zone=="summer":
		sky.modulate=Color("fff1d6")
	elif journey.zone=="sanctum":
		sky.modulate=Color("fff0dc")
	elif journey.zone=="vault":
		sky.modulate = Color("9ba5cd")
	elif journey.wet:
		sky.modulate = Color("626daa").lerp(Color("eaf4ff"),journey.field.sunlight())
	else:
		sky.modulate = Color("dce4f4")



func game_start() -> void:
	journey.test_mode = has_meta("check") or "--demo" in OS.get_cmdline_user_args()
	journey.restore()
	if not journey.test_mode:
		get_tree().auto_accept_quit=false
		settings.read()
		settings.apply(self,false)
	$HUD.add_child(hud)
	hud.game = self
	add_child(audio)
	_visit(journey.zone,Vector2.INF,true)
	if journey.recovered:_note("已从备用档恢复进度。")
	if journey.test_mode and not has_meta("check"):
		var driver:="screens"
		for mode in ["movie","places","exhibits","arkview","fieldview","echoes","nature","dojo","wildview","rackview","lakeview","accordview"]:
			if "--"+mode in OS.get_cmdline_user_args():
				driver=mode
		var demo=load("res://tests/"+driver+".gd").new()
		add_child(demo)
		demo.run(self)


func _enter(wet: bool) -> void:
	_visit("pump" if wet else "port",Vector2.INF,true)


func _visit(zone: String, door := Vector2.INF, recover := false, checkpoint:=true) -> void:
	overheard.quiet(2.)
	menu.focus=""
	picked=""
	tracker.clear()
	watch.clear()
	backcountry.reset()
	motion.clear()
	fieldcraft.echo=false
	dash_cool=0.
	remains.clear()
	menu.series=""
	show_time=0.
	journey.zone = zone
	journey.log.visits[zone]=true
	_load_site(zone)
	if door!=Vector2.INF:
		hero.position=at(door)
		_camera(1.,true)
	if recover or not on_planet:
		health=journey.field.max_hp()
	anim_time = 0.
	flood = 0.
	invincible = 1.
	sentry = Sentry.new()
	panel = ""
	nearby = ""
	notice_life = 0.
	dash = 0.
	strike_cool = 0.
	if journey.freight.following:
		place_cat()
	if cat:
		cat_goal = cat.position
		trail.reset(cat.position)
	_update_targets()
	audio.arrive(zone in ["pump","dam","haven","forest","ridge","wild","bank"])
	environment(0.)
	if checkpoint:journey.save()


func place_cat()->void:
	if not cat:
		cat=_add_actor("cat",hero.position.x,hero.position.z)
	cat.position=hero.position
	for offset in [Vector3.RIGHT,Vector3.LEFT,Vector3.BACK,Vector3.FORWARD]:
		var p:Vector3=hero.position+offset*.87
		if site.can_stand(p):
			cat.position=site.ground(p)
			break
	cat_goal=cat.position
	trail.reset(cat.position)


func toggle_pet()->void:
	if not journey.log.done("snack") or not journey.pet:
		_note("先在灯塔七号摸摸螺帽，再去洄游号领取小鱼干。")
		return
	if not journey.freight.following and journey.zone!="port":
		_note("回灯塔七号邀请螺帽同行。")
		return
	journey.freight.following=not journey.freight.following
	if journey.freight.following:
		journey.log.mark("cat_trip")
		place_cat()
		_note("螺帽加入航程。野外可以帮你发现附近的资源。")
	else:
		if journey.zone!="port" and cat:
			cat.queue_free()
			cat=null
			cast.erase("cat")
		elif cat:
			cat_goal=cat.position
			cat.moving=false
		_note("螺帽回七号泊位休息了。")
	audio.chime("cat")
	_update_targets()
	journey.save()


func _update_targets() -> void:
	poi.clear()
	for who in cast:
		if who not in ["hero","drone"]:
			poi[who] = cast[who].position
	ecology.fauna.include_points(poi)
	for key in fixed_points:
		poi[key] = at(fixed_points[key])
	for key in forage:
		if journey.field.ready_in(key)==0 and (forage[key][0]!="bloom" or journey.field.night()):
			poi[key]=at(forage[key][1])
	match journey.zone:
		"port":
			target_id="ship" if journey.stage in [1,2] else "aya"
			if journey.stage==4:
				target_id="" if journey.log.done("report") else ("aya" if journey.log.done("reply") else "ship")
		"pump":
			target_id=["","wreck","bridge","ship","to_haven"][journey.stage]
		"haven":
			target_id="sana" if not journey.log.done("sana") or (journey.log.done("guardian") and not journey.log.done("beacon")) else ("to_dam" if not journey.log.done("beacon") else "lift")
		"dam": target_id="hatch" if journey.log.done("guardian") else ""
		"wild":
			target_id=Site.Frontier.start(self)
			if not journey.kit.has("lens"):poi.erase("buried")
		"bank":target_id="kit" if not journey.base.first_kit else ""
		"ark":
			target_id="fish" if not journey.log.done("snack") else ("singer" if not journey.log.done("recital") else "board")
			if journey.log.done("tea_party") and not journey.log.done("date"):target_id="lookout"
		"tower": target_id="ship" if journey.log.done("address") else "post"
		"zero": target_id="ship" if journey.log.done("reply") else ("console" if journey.log.done("garden") else "green")
		"sanctum":target_id=encounters.keeper.target(self)
		"vault":
			if journey.log.done("vault"):
				target_id=("exit" if journey.log.done("oracle") else "inner") if journey.log.done("seed") else "cache_vault"
			else:
				target_id={"":"tone_high","3":"tone_low","31":"basin"}.get(menu.series,"basin")
		"forest":
			target_id="to_ridge"
			for key in ["survey","wheel","roost"]:
				if not journey.log.done(key):
					target_id=key
					break
			if journey.log.done("garden_ledge"): target_id="forest_town"
		"ridge": target_id="ruin" if not journey.log.done("ruin") else ("from_ridge" if journey.log.done("garden_ledge") else "sprout")
	if watch.active:
		poi.repair=watch.target
		target_id=""
	elif journey.zone=="dam" and journey.log.done("guardian") and journey.log.done("recital") and journey.log.done("lift") and journey.log.done("convoy") and not journey.log.done("defense"):
		target_id="dispatch_panel"
	if journey.zone=="port" and hero.position.x < -12. and hero.position.z >= -3.75:
		target_id="stage" if journey.log.done("baili") and journey.log.done("lizi") else ("lizi" if journey.log.done("baili") else "baili")
		if journey.log.done("show"): target_id="" if journey.log.done("air") else "xiaoye"
	if journey.zone=="port" and journey.log.done("report") and not journey.log.done("farewell") and (hero.position.x> -12. or hero.position.z< -3.75):
		target_id="captain" if not journey.log.done("convoy") or journey.log.done("defense") else "ship"
	if journey.zone in ["summer","gate"]:target_id=accord.suggested(journey)
	if journey.zone=="tower" and journey.log.done("report") and not journey.log.done("manifest"):target_id="ledger"
	if journey.zone=="zero" and journey.log.done("stored"):target_id="gate_link"
	if journey.zone=="port" and journey.log.done("farewell") and hero.position.x>=-12. and not journey.log.done("return_beacon"):target_id="ship"
	var errand:=gigs.target(journey)
	if errand in poi:target_id=errand
	tracker.refresh(self)
	if tracker.waypoint in poi and not watch.active:target_id=tracker.waypoint
	if menu.focus!="":
		if menu.focus in poi: target_id=menu.focus
		else: menu.focus=""
	nearby=nearest_target(hero.position,true)
	if picked!="" and picked in targets and picked_at.distance_to(hero.position)<.75:
		nearby=picked
	else:
		picked=""
		if menu.focus in targets:nearby=menu.focus
	waylights.follow(self,errand)


func nearest_target(pos:Vector3,record:=false)->String:
	if record:targets.clear()
	var best:=INF
	var found:=""
	for key in poi:
		var d:float=pos.distance_to(poi[key])
		var reach := 1.13 if key in forage else 1.48
		if key.begins_with("plot"):reach=.98
		if key=="cat" and journey.freight.following:
			d+=.46
			reach=1.74
		if d>=reach:continue
		if record:targets.append(key)
		if key in forage:d+=.19
		if d<best:
			best=d
			found=key
	return found


func select_next(dir:int)->void:
	if targets.size()<2:return
	picked=targets[posmod(targets.find(nearby)+dir,targets.size())]
	picked_at=hero.position
	nearby=picked
	audio.chime("tick")


func point_name(id: String) -> String:
	if id=="river_stove" and not journey.shift.stove:return "旧炉架"
	if id.begins_with("base_"): return journey.settlement.LABEL[journey.settlement.plots[id.substr(5)].kind]
	if forage.has(id): return Places.SOURCE[forage[id][0]]
	if id.begins_with("plot"): return journey.field.NAMES[journey.field.builds[id.substr(4)]]
	return Story.NAME.get(id,id)


func objective() -> String:
	if watch.active:return "守住信标，靠近后按 E 用合金修补"
	if menu.focus in poi:return "追踪    /    "+point_name(menu.focus)
	if tracker.caption!="":return tracker.caption
	var task:=gigs.caption(self)
	if task!="":return task
	if journey.zone=="dam" and target_id=="dispatch_panel":return "在东侧调度台点亮归航灯"
	if journey.zone=="port" and hero.position.x < -12. and hero.position.z >= -3.75:
		return journey.log.theatre_step()
	return journey.objective()



func neighborhood() -> String:
	var p:=hero.position
	match journey.zone:
		"port":
			if p.x>=4.84 and p.z<Site.Quay.JOIN:return "东侧货运栈桥" if p.z<Site.Quay.LANDING else "货运东梯"
			if p.z<Site.Quay.LANDING:return "夜航电台" if p.x < -11.36 else ("观景廊" if p.x> -5.68 else "空中连廊")
			if p.z<Site.Quay.JOIN:return "西梯" if p.x< -6. else "观景廊入口"
			if p.x< -12.:return "星灯小剧场"
			if p.x< -4.38:return "阿禾面摊"
		"pump":
			if p.z>=Site.Strand.LANDING:return "芦湾小屋" if p.x<0. else "东岸苗圃"
			if p.z>=Site.Strand.JOIN:return "芦湾石阶"
			if p.z<Site.Intake.LANDING:return "旧滤池"
			if p.z<Site.Intake.JOIN:return "滤池木梯"
			if p.x>11.:return "搁浅的渡船"
			if p.x < -10.:return "西岸停机坪"
			if absf(p.x)<7.25:return "巡检栈道" if p.z< -.95 else ("泄洪渠" if p.z>=2.62 else "折叠桥")
	return Atlas.PLACES[journey.zone][1]


func _note(text: String) -> void:
	notice = text
	notice_life = 3.3


func _interact(id: String) -> void:
	hero.moving = false
	overheard.quiet(4.)
	if menu.focus==id: menu.focus=""
	if watch.intercept(self,id):return
	if id in ["dispatch_panel","patrol"]:
		watch.request(self)
		return
	if id=="chapel":
		chapel.enter(self)
		return
	if gigs.use(self,id):return
	if journey.shift.use(self,id):return
	if id in lens.SITES:
		lens.begin(self,id)
		return
	if accord.open(self,id):return
	if backcountry.use(self,id):return
	if ecology.fauna.use(self,id):return
	if encounters.keeper.use(self,id):return
	if builder.use(self,id):return
	if journey.freight.deliver(self,id):return
	if Encore.open(self,id):return
	if menu.use(self,id): return
	match id:
		"cat":
			cat.happy = 2.65
			cat.moving = false
			cat_goal = Vector3(1.5, .022, 3.5) if cat.position.x < 1 else Vector3(.02, .022, 2.7)
			journey.pet = true
			journey.save()
			audio.chime("cat")
			_note("螺帽蹭了蹭你的手。" if not journey.log.done("snack") else ("螺帽终于吃到了鱼肚子。按 P 邀请它同行。" if not journey.freight.following else "小副驾驶在值班。"))
			return
		"ship":
			if journey.stage == Quest.Stage.PORT:
				_note("出发前，先去左边找绫。")
				return
			tracker.refresh(self)
			route_index=Atlas.CHART.find(tracker.flight if tracker.flight!="" else Atlas.default_route(journey))
			destination = Atlas.CHART[route_index]
			panel = "travel"
		"wreck":
			salvage.begin(self)
			return
		"bridge", "roof":
			if journey.stage<2:
				_note("灯座是空的。东边那艘渡船上或许还有灯芯。")
				return
			if journey.lamp != "":
				_note("这盏灯还亮着。" if journey.lamp == id else "只有一枚灯芯，另一处已经点亮。")
				return
			panel = id
		"aya", "ahe", "pilot", "note", "lin", "su", "captain", "clock", "eve", "tang", "mian", "mia", "courier", "singer":
			_dialog(Story.talk(id, journey), id)
		_:
			_note(journey.objective())
			return
	audio.chime("ui")


func _dialog(lines: Array, id: String) -> void:
	overheard.quiet(4.)
	transcript.clear()
	pages = lines.duplicate(true)
	action = id
	panel = "chat"
	blocking.begin(self)
	nod_speaker()


func nod_speaker()->void:
	blocking.beat(self)


func _advance() -> void:
	audio.chime("ui")
	if panel=="watch":
		watch.start(self)
		return
	if panel == "chat":
		transcript.append(pages.pop_front())
		if not pages.is_empty():
			nod_speaker()
			return
		gigs.after(self,action)
		if accord.after(self,action):return
		if Episodes.after(self,action): return
		Ecology.after(self,action)
		backcountry.after(self,action)
		Encore.after(self,action)
		if action == "tang" and journey.rocket == 0:
			journey.rocket = 1
			journey.save()
			_note("去飞船旁找棉棉，问她借兔子船长")
		elif action == "mian" and journey.rocket == 1:
			journey.rocket = 2
			journey.save()
			_note("得到一张兔子船长的画像，拿回去给阿棠")
		elif action == "tang" and journey.rocket == 2:
			journey.rocket = 3
			site.mobile.wind(journey)
			journey.save()
			_note("阿棠给你别上了火箭徽章。去看看她旁边的星系仪吧。")
			audio.chime("found")
		elif action == "lin" and journey.boat == 0:
			journey.boat = 1
			journey.save()
			_note("把纸船拿给苏遥，她就在观景廊")
		elif action == "su" and journey.boat == 1:
			journey.boat = 2
			journey.save()
			_note("苏遥画好了星图    /    把纸船带回给小铃")
		elif action == "lin" and journey.boat == 2:
			journey.boat = 3
			site.mobile.wind(journey)
			journey.save()
			audio.chime("found")
			_note("收好小铃的纸星星。她把船挂在了阿棠旁边的星系仪上。")
		elif action == "aya":
			match journey.stage:
				Quest.Stage.PORT:
					journey.accept()
					_note("获得感应扳手   /   迟星号已准备好")
				Quest.Stage.LIT:
					journey.finish()
					panel = "ending"
					audio.chime("found")
					return
				_:
					journey.memory = true
					journey.save()
	elif panel == "travel":
		destination=Atlas.CHART[route_index]
		if Atlas.locked(destination,journey)!="":
			menu.tip=Atlas.locked(destination,journey)
			return
		transit = 2.3
		transition_loaded = false
		audio.chime("travel")
		panel = "flight"
		return
	elif panel == "flight":
		transit = .01
		return
	elif panel in ["bridge", "roof"]:
		if journey.build(panel):
			refresh_scenery()
			site.mechanism.flood(flood)
			site.mechanism.start(self)
			return
	elif panel=="ignition":
		site.mechanism.finish(self)
		return
	elif panel == "reset":
		var test_mode := journey.test_mode
		var last_save:=journey.serial
		var fresh:=Quest.new()
		fresh.test_mode=test_mode
		fresh.serial=last_save
		fresh.primary_ok=journey.primary_ok
		fresh.log.visits.port=true
		if not test_mode:fresh.write_failed=not fresh.Store.restart(fresh,fresh.PATH)
		if fresh.write_failed:
			journey.write_failed=true
			return
		journey=fresh
		overheard=preload("res://core/overheard.gd").new()
		menu=Expedition.new()
		accord=preload("res://core/accord.gd").new()
		workbench=preload("res://core/workbench.gd").new()
		encounters=Encounters.new()
		view_mode = 0
		zoom = 12.5
		_visit("port",Vector2.INF,true,false)
	elif panel == "down":
		journey.shift.soak=0.
		journey.field.heat=85.
		journey.field.food=maxf(50.,journey.field.food)
		_visit(journey.zone,Vector2.INF,true)
	panel = ""
	_update_targets()


func _unhandled_input(event: InputEvent) -> void:
	var key := 0
	if panel=="tidelens" and event is InputEventMouseMotion and not lens.developed:
		lens.aim(event.position)
		return
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.keycode
	elif event is InputEventMouseButton and event.pressed:
		if panel=="" and event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			select_next(-1 if event.button_index==MOUSE_BUTTON_WHEEL_UP else 1)
			return
		if event.button_index in [MOUSE_BUTTON_WHEEL_UP,MOUSE_BUTTON_WHEEL_DOWN]:
			key=KEY_UP if event.button_index==MOUSE_BUTTON_WHEEL_UP else KEY_DOWN
		elif event.button_index == MOUSE_BUTTON_LEFT:
			if panel=="tidelens" and not lens.developed:lens.aim(event.position)
			key=preload("res://ui/pointer.gd").press(self,event.position) if panel!="" else (KEY_E if nearby!="" else KEY_J)
			if key==0:return
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			key = KEY_ESCAPE if panel != "" else KEY_SPACE
	else:
		return
	if panel=="down" and motion.down>0.:return
	if key == KEY_F3:
		settings.change(self,3,1)
		_note("景深已开启" if use_focus else "景深已关闭")
		return
	if key == KEY_F11:
		var full := DisplayServer.window_get_mode() == DisplayServer.WINDOW_MODE_FULLSCREEN
		DisplayServer.window_set_mode(
			DisplayServer.WINDOW_MODE_WINDOWED if full else DisplayServer.WINDOW_MODE_FULLSCREEN
		)
		return
	if key == KEY_M:
		AudioServer.set_bus_mute(0, not AudioServer.is_bus_mute(0))
		_note("已静音" if AudioServer.is_bus_mute(0) else "声音已恢复")
		return
	if panel=="ending" and key in [KEY_F,KEY_B]:
		menu.focus="ahe" if key==KEY_F else "night_board"
		panel=""
		_update_targets()
		audio.chime("tick")
		return
	if panel=="options":
		settings.key(self,key)
		return
	if panel=="pause" and key==KEY_F4:
		settings.cursor=0
		panel="options"
		return
	if panel=="chapel":
		chapel.key(self,key)
		return
	if panel in ["jobs","window"]:
		gigs.key(self,key)
		return
	if panel=="shore":
		journey.shift.key(self,key)
		return
	if panel=="tuner":
		salvage.key(self,key)
		return
	if panel=="ignition":
		if key in salvage.ACCEPT or key==KEY_ESCAPE:site.mechanism.finish(self)
		return
	if panel=="species" and key==KEY_F:
		lens.album_page(journey,0)
		panel="album"
		audio.chime("ui")
		return
	if panel=="album":
		lens.browse(self,key)
		return
	if panel=="tidelens":
		lens.handle(self,key)
		return
	if key==KEY_F1 and panel=="":
		menu.open_page(self,"guide")
		return
	if watch.active and panel=="pause" and key==KEY_Y:
		watch.end(self,false)
		return
	if panel in accord.PANELS:
		accord.steer(self,key)
		return
	if panel=="rack":
		workbench.handle(self,key)
		return
	if key==KEY_R and panel in ["","pack","log","species","chart","map","freight","build","shop"]:
		workbench.open(self)
		return
	var field_menu:bool=panel in ["","pack","log","species","chart","map","freight","build"]
	if watch.active and field_menu and key in [KEY_B,KEY_P]:
		_note("值守中无法施工或切换同行状态。")
		return
	if panel=="plan":
		builder.edit(self,key)
		return
	if field_menu and key==KEY_B and journey.zone=="pump":
		journey.shift.page(self)
		return
	if field_menu and key==KEY_B and journey.zone in ["bank","wild"]:
		builder.enter(self)
		return
	if panel=="" and key==KEY_T:
		journey.base.drink(self)
		return
	if panel=="helm":
		if key==KEY_SPACE:nav.guard(self)
		if key==KEY_ESCAPE:
			panel="travel"
			_advance()
		return
	if panel=="travel" and key==KEY_F:
		destination=Atlas.CHART[route_index]
		if Atlas.locked(destination,journey)=="": nav.begin(self)
		return
	if panel=="chat" and gigs.Air.clip(self)!="" and key==KEY_R:
		gigs.Air.rewind(self)
		return
	if panel=="chat" and key==KEY_UP:
		if not transcript.is_empty():
			pages.push_front(transcript.pop_back())
			nod_speaker()
		return
	if menu.handle(self,key): return
	if panel != "":
		if panel=="pause" and key==KEY_R and not watch.active:
			panel = "reset"
		elif panel=="pause" and key==KEY_Q:
			if journey.write_failed and event is InputEventKey and event.shift_pressed and not journey.test_mode:
				_finish_exit()
				return
			request_exit()
		elif key == KEY_ESCAPE and panel not in ["down", "flight"]:
			panel = ""
		elif key in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER] or (key == KEY_TAB and panel == "log"):
			_advance()
		return
	match key:
		KEY_E, KEY_ENTER:
			_interact(nearby)
		KEY_Y:select_next(1)
		KEY_P:toggle_pet()
		KEY_Z:fieldcraft.use_quick(self)
		KEY_X:fieldcraft.support(self)
		KEY_G:encounters.keeper.burst(self)
		KEY_Q:motion.raise_guard(self)
		KEY_K:
			encounters.fire(self)
		KEY_ESCAPE:
			panel = "pause"
		KEY_F6:
			if journey.zone not in ["port","pump"]:return
			wide_frame=not wide_frame
			view_mode=0
			zoom=Scale.CAMERA[0]
			_note("开阔视野" if wide_frame else "跟随视野")
		KEY_F2:
			cinematic = not cinematic
		KEY_C:
			view_mode = (view_mode + 1) % 3
			zoom = Scale.CAMERA[view_mode]
		KEY_SPACE, KEY_SHIFT:
			var second:bool=journey.kit.has("boots") and motion.step_window>0. and dash<=0.
			if dash_cool <= 0 or second:
				var move := _direction()
				if move == Vector3.ZERO:
					move = Vector3(hero.face.x, 0, hero.face.y)
				dash_vector = move.normalized()
				dash = .18
				invincible = .3
				dash_cool = .54 if journey.log.done("race") else .74
				if second:
					dash_cool=.96
					motion.step_window=0.
				elif journey.kit.has("boots"):motion.step_window=.67
				motion.dodge(self)
		KEY_J, KEY_F:
			_strike()


func _strike() -> void:
	motion.request(self,"slash")


func _sheltered() -> bool:
	if journey.zone=="port" or not journey.wet: return true
	var p:=hero.position
	if journey.zone=="wild" and p.distance_to(at(Site.Frontier.LOGS.wild_home))<3.5:return true
	if journey.zone in ["bank","wild"]:return journey.settlement.protected_at(p)
	if journey.zone=="pump": return journey.shift.inside(p) or (p.x < -11.6 and p.z<2.15) or (p.z < -13.7 and p.x > 1.)
	if journey.zone=="forest" and p.x < -11.1 and (p.z < -6.11 or absf(p.z-3.2)<1.21): return true
	if journey.zone=="ridge" and p.x < -9.1: return true
	if journey.zone!="haven": return false
	if p.z< -3.18 and (p.x< -7.52 or absf(p.x+1.33)<3.2 or absf(p.x-7.13)<2.12): return true
	for slot in journey.field.builds:
		var key: String=journey.field.builds[slot]
		if key=="garden": continue
		if at(journey.field.SITES[int(slot)]).distance_to(p)<(2.48 if key=="stove" else 1.29): return true
	return false


func environment(dt:float)->void:
	var f=journey.field
	f.insulated=journey.log.done("sightings")
	var protected:=_sheltered()
	var damage:=f.climate(dt,journey.zone,protected)
	journey.shift.update(self,dt,protected)
	if damage:
		_hurt(false)
		_note("饥饿或失温    /    H 吃热饭，去树下、旅店或暖炉边保温")
	var underground:=journey.zone in ["vault","sanctum"]
	var outdoors:bool=on_planet and not underground
	var light:float=f.sunlight() if outdoors else 1.
	var rain:float=[.58,1.,0.,.28][f.weather()] if outdoors else 0.
	orbit.update(journey)
	if journey.zone=="pump" and site.has_meta("brook"):
		bridge_wake=move_toward(bridge_wake,0.,dt*.65)
		site.get_meta("brook").set_shader_parameter("wake",bridge_wake)
	site.environment_sky(light,rain,fmod(f.seconds,4096.))
	var lens:ShaderMaterial=$Lens/Focus.material
	lens.set_shader_parameter("night",1.-light)
	lens.set_shader_parameter("cave",underground)
	lens.set_shader_parameter("lamp",f.gear.has("lantern"))
	lens.set_shader_parameter("dusk",4.*light*(1.-light))
	var pos:=camera.unproject_position(hero.position+Vector3.UP*.61)
	lens.set_shader_parameter("center",pos/Vector2(1440.,810.))
	if is_instance_valid(audio): audio.set_air(journey.zone,rain)
	ecology.update(self,dt)
	autosave_time+=dt
	if autosave_time>=18.:
		autosave_time=0.
		journey.save()


func request_exit()->void:
	if closing:return
	journey.save()
	if journey.write_failed:
		if panel=="":panel="pause"
		_note("存档写入失败，游戏仍在运行。")
		return
	if not journey.test_mode:_finish_exit()


func _finish_exit()->void:
	if closing:return
	closing=true
	set_process_unhandled_input(false)
	set_physics_process(false)
	audio.shutdown()
	# AudioServer releases Vorbis playbacks on the following mixer ticks.
	await get_tree().create_timer(.12,true,false,true).timeout
	get_tree().quit()


func _notification(what:int)->void:
	if what==NOTIFICATION_WM_CLOSE_REQUEST and is_node_ready() and not journey.test_mode:
		request_exit()


func _direction() -> Vector3:
	return (
		Vector3(
			(
				Input.get_axis("ui_left", "ui_right")
				+ int(Input.is_key_pressed(KEY_D))
				- int(Input.is_key_pressed(KEY_A))
			),
			0,
			(
				Input.get_axis("ui_up", "ui_down")
				+ int(Input.is_key_pressed(KEY_S))
				- int(Input.is_key_pressed(KEY_W))
			)
		)
		. normalized()
	)


func _move(distance: Vector3) -> void:
	var steps := maxi(1, ceili(distance.length() / .12))
	for step in range(steps):
		for axis in [Vector3.RIGHT, Vector3.BACK]:
			var p: Vector3 = hero.position + distance * axis / steps
			if site.can_stand(p):
				hero.position = site.ground(p)


# Only a new perfect guard can break a charge. An existing riposte, a
# shield or an invulnerability window shouldn't trigger a second counter.
func _hurt(blockable:=true) -> bool:
	if invincible>0 or health<=0:return false
	if blockable:
		var perfect:=motion.counter>0.
		if motion.block(self):return perfect
		var lesson:bool=journey.kit.timers.lesson>0.
		if fieldcraft.shield(self):return lesson
	health -= 1
	invincible = 1.22
	hero.flash = .28
	motion.stagger(self)
	if health <= 0:
		panel = "down"
	return false


func _physics_process(dt: float) -> void:
	if panel=="chapel":
		chapel.tick(self,dt)
		return
	blocking.tick(self,dt)
	if journey.zone=="port" and panel in ["","chat"] and site.mobile.step(dt):
		if hero.position.distance_to(site.mobile.center)<4.:audio.foley("paper",1.25,-16.)
	if panel=="chat":_camera(dt)
	if panel in ["","down"]:remains.update(dt)
	if panel=="down":motion.update(self,dt)
	if panel != "":
		if panel!="chat" or blocking.step_to==Vector3.INF:hero.moving = false
		if panel=="window" and gigs.sky.active:gigs.sky.advance(self,dt)
		if panel=="tuner":salvage.tick(self,dt)
		if panel=="ignition":site.mechanism.tick(self,dt)
		if panel=="tidelens":lens.update(self,dt)
		if panel=="helm":nav.update(self,dt,_direction().z)
		if panel == "flight":
			transit -= dt
			if transit < 1.1 and not transition_loaded:
				transition_loaded = true
				_visit(destination)
				panel = "flight"
			if transit <= 0:
				panel = ""
				_note("已抵达    /    "+Atlas.PLACES[journey.zone][0])
		return
	fieldcraft.update(self,dt)
	anim_time += dt
	overheard.update(self,dt)
	backcountry.swing=maxf(0.,backcountry.swing-dt)
	show_time=maxf(0.,show_time-dt)
	if journey.zone=="port":
		for actor in ["baili","lizi"]:
			cast[actor].acting=show_time>0.
	dash -= dt
	dash_cool -= dt
	strike_cool -= dt
	invincible -= dt
	notice_life -= dt
	var move := _direction()
	if dash > 0:
		move = dash_vector
	var prev := hero.position
	hero.moving = not move.is_zero_approx()
	if hero.moving:
		hero.face = Vector2(move.x, move.z)
		var speed:float=journey.settlement.speed(hero.position) if journey.zone in ["bank","wild"] else 1.
		if journey.kit.timers.speed>0.:speed*=1.45
		_move(move * dt * (12. if dash > 0 else 2.22*speed))
	var walked:=prev.distance_to(hero.position)
	hero.advance_step(walked)
	footfall+=walked
	if footfall>=.55 and dash<=0.:
		footfall=0.
		ecology.tracks.tread(self,hero.position-prev)
		if journey.zone=="pump" and Site.Strand.on_board(hero.position.x,hero.position.z):
			bridge_wake=1.
		if is_instance_valid(audio):audio.tread(journey.zone, hero.position)
	motion.update(self,dt)
	encounters.update(self,dt)
	watch.update(self,dt)
	if panel!="":return
	if journey.zone=="pump":
		var previous_mode := sentry.mode
		if drone:
			if sentry.update(dt,drone,hero) and _hurt() and drone:
				sentry.repel(drone,hero)
			if drone:Encounters.Puppet.sentry(drone,sentry)
		if drone and sentry.mode != previous_mode:
			if sentry.mode == Sentry.Mode.LOCK: audio.chime("alert")
			elif sentry.mode == Sentry.Mode.CHARGE: audio.foley("swing", .78)
			elif sentry.mode == Sentry.Mode.COOL: audio.foley("relay", 1.15, -15.)
		var last_level := flood
		flood = fmod(anim_time, 7.)
		site.mechanism.flood(flood)
		site.mechanism.sweep(anim_time)
		if absf(hero.position.x)<8. and 1.<hero.position.z and hero.position.z<8.:
			if flood>=4.92 and last_level<4.92:audio.foley("horn",1.25,-15.)
			if flood>=5.74 and last_level<5.74:audio.foley("surge",1.,-9.)
		if flood > 6. and Site.Intake.floodway(Vector2(hero.position.x,hero.position.z)) and invincible <= 0:
			_hurt(false)
			journey.shift.drench(self)
			hero.position.x = -2.56 if hero.position.x < 0 else 2.56
			_note("被水冲湿了。H 吃饭回温，南岸小屋能烘干。")
	if cat and journey.freight.following:
		trail.advance(cat,hero,dt)
	elif cat and cat.happy < 1.35:
		var before := cat.position
		cat.position = cat.position.move_toward(cat_goal, dt * 1.03)
		cat.advance_step(before.distance_to(cat.position))
		if cat.moving: cat.sprite.flip_h=cat_goal.x>before.x
	_camera(dt)
	environment(dt)
	_update_targets()
