extends Node3D

const Site = preload("res://world/hangar.gd")
const Actor = preload("res://actors/actor.gd")
const Quest = preload("res://core/journey.gd")
const Story = preload("res://core/story.gd")
const Sentry = preload("res://actors/sentry.gd")
const Overlay = preload("res://ui/display.gd")
const Sound = preload("res://core/sound.gd")
var journey := Quest.new()
var sentry := Sentry.new()
var hud := Overlay.new()
var audio := Sound.new()
var poi: Dictionary = {}
var nearby := ""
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
var sky := Sprite3D.new()


func _ready() -> void:
	camera.add_child(sky)
	sky.transparent = false
	sky.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR
	sky.region_enabled = true
	sky.modulate = Color("d1ddef")
	game_start()


func _add_actor(who: String, x: float, z: float) -> Actor:
	var actor := Actor.new()
	site.add_child(actor)
	actor.setup(who, Vector3(x, .022, z))
	cast[who] = actor
	return actor


func _load_site(wet: bool, lamp: String) -> void:
	if site:
		remove_child(site)
		site.queue_free()
	cast.clear()
	cat = null
	drone = null
	on_planet = wet
	site = Site.new()
	add_child(site)
	site.build(wet, lamp)
	if wet:
		hero = _add_actor("hero", -11., 2.1)
		if not journey.won:
			drone = _add_actor("drone", -3., -2.5)
	else:
		hero = _add_actor("hero", -.95, 2.85)
		_add_actor("aya", -3.42, 1.42)
		_add_actor("ahe", -7.88, 1.31)
		cat = _add_actor("cat", .35, 2.8)
		_add_actor("lin", 1.37, -1.29)
		_add_actor("su", -.51, -1.35)
		_add_actor("tang", -2.88, -1.41)
		_add_actor("mian", 4.01, 3.88 if lamp == "" else 4.51)
		_add_actor("captain", 8.42, 2.31)
		_add_actor("clock" if lamp == "" else "eve", -9.06, 3.54)
		_add_actor("courier" if lamp == "" else "mia", 9.74, 3.98)
		if lamp != "":
			_add_actor("singer", 2.5, 4.22)
		if lamp == "roof":
			_add_actor("pilot", -5.44, 1.57)
	sky.texture = preload("res://assets/horizons.png")
	sky.region_rect = Rect2(1, 514 if wet else 1, 1534, 508)
	if not on_planet and lamp != "":
		cat.position = Vector3(-4.61, .022, 2.65) if lamp == "roof" else Vector3(-2.52, .022, 1.73)
	_camera(1, true)


func _camera(dt: float, snap: bool = false) -> void:
	var p := hero.position
	var target := Vector3(clampf(p.x, -9.1, 9.1) if on_planet else p.x * .32, 0, .33 + (p.z - 2.) * .26)
	if zoom < 10.:
		target = p + Vector3(0, 0, -1.19)
		target.x = clampf(
			target.x,
			-(19.88 if on_planet else 13.9) + zoom * .889,
			(19.88 if on_planet else 13.9) - zoom * .889
		)
	elif not on_planet:
		target.x = clampf(p.x * .44, -maxf(2.64, 13.7 - zoom * .889), maxf(2.64, 13.7 - zoom * .889))
	else:
		target.x = clampf(p.x, -maxf(8.8, 19.8 - zoom * .889), maxf(8.8, 19.8 - zoom * .889))
	var rate := 1. if snap else 1. - exp(-dt * 6.)
	cam_target = cam_target.lerp(target, rate)
	camera.size = lerpf(camera.size, zoom, rate)
	$Lens/Focus.material.set_shader_parameter("wide_view", smoothstep(5.7, 12.5, camera.size))
	camera.position = cam_target + camera.basis.z * 30.
	sky.pixel_size = camera.size / 810. * 1.14
	sky.position = Vector3(
		-cam_target.x * .005 * camera.size, 2.77 * camera.size / 12.5 + cam_target.z * .04, -60
	)


func game_start() -> void:
	journey.test_mode = has_meta("check") or "--demo" in OS.get_cmdline_user_args()
	journey.restore()
	$HUD.add_child(hud)
	hud.game = self
	add_child(audio)
	_enter(journey.wet)
	if journey.test_mode and not has_meta("check"):
		var demo = (
			load(
				(
					"res://tests/movie.gd"
					if "--movie" in OS.get_cmdline_user_args()
					else "res://tests/screens.gd"
				)
			)
			. new()
		)
		add_child(demo)
		demo.run(self)


func _enter(wet: bool) -> void:
	journey.wet = wet
	journey.save()
	_load_site(wet, journey.lamp)
	health = 5
	anim_time = 0.
	flood = 0.
	invincible = 1.
	sentry = Sentry.new()
	panel = ""
	nearby = ""
	notice_life = 0.
	dash = 0.
	strike_cool = 0.
	if cat:
		cat_goal = cat.position
	_update_targets()
	audio.arrive(wet)


func _update_targets() -> void:
	poi.clear()
	if on_planet:
		poi = {
			"ship": Vector3(-13.5, 0, .5),
			"wreck": Vector3(13.58, 0, .71),
			"note": Vector3(-7.55, 0, 2.98)
		}
		if journey.stage >= Quest.Stage.SALVAGED:
			poi["bridge"] = Vector3(7.78, 0, .57)
			poi["roof"] = Vector3(10.28, 0, -2.66)
		target_id = "wreck" if journey.stage == Quest.Stage.HIRED else "ship"
		if journey.stage == Quest.Stage.SALVAGED:
			target_id = "bridge"
	else:
		for who in [
			"aya",
			"cat",
			"ahe",
			"pilot",
			"su",
			"lin",
			"captain",
			"clock",
			"eve",
			"tang",
			"mian",
			"mia",
			"courier",
			"singer"
		]:
			if cast.has(who):
				poi[who] = cast[who].position
		poi["ship"] = Vector3(4.63, 0, 1.38)
		target_id = "ship" if journey.stage in [1, 2] else "aya"
		if journey.stage == Quest.Stage.HOME:
			target_id = ""
	var dist := 1.48
	nearby = ""
	for key in poi:
		var d := hero.position.distance_to(poi[key])
		if d < dist:
			dist = d
			nearby = key


func _note(text: String) -> void:
	notice = text
	notice_life = 3.3


func _interact(id: String) -> void:
	hero.moving = false
	match id:
		"cat":
			cat.happy = 2.65
			cat_goal = Vector3(1.5, .022, 3.5) if cat.position.x < 1 else Vector3(.02, .022, 2.7)
			journey.pet = true
			journey.save()
			audio.chime("cat")
			_note("螺帽蹭了蹭你的手。")
			return
		"ship":
			if journey.stage == Quest.Stage.PORT:
				_note("出发前，先去左边找绫。")
				return
			panel = "travel"
		"wreck":
			if not journey.salvage():
				_note("应急箱已经空了。")
				return
			audio.chime("found")
			_update_targets()
			_dialog(Story.talk(id, journey), id)
		"bridge", "roof":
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
	pages = lines.duplicate(true)
	action = id
	panel = "chat"


func _advance() -> void:
	audio.chime("ui")
	if panel == "chat":
		pages.pop_front()
		if not pages.is_empty():
			return
		if action == "tang" and journey.rocket == 0:
			journey.rocket = 1
			journey.save()
			_note("小小委托    /    向飞船边的棉棉借一位宇航员")
		elif action == "mian" and journey.rocket == 1:
			journey.rocket = 2
			journey.save()
			_note("得到一张兔子船长的画像，拿回去给阿棠")
		elif action == "tang" and journey.rocket == 2:
			journey.rocket = 3
			journey.save()
			_note("完成「兔子船长」    /    获得玩具火箭徽章")
			audio.chime("found")
		elif action == "lin" and journey.boat == 0:
			journey.boat = 1
			journey.save()
			_note("小小委托    /    把纸船交给观星的苏遥")
		elif action == "su" and journey.boat == 1:
			journey.boat = 2
			journey.save()
			_note("苏遥画好了星图    /    把纸船带回给小铃")
		elif action == "lin" and journey.boat == 2:
			journey.boat = 3
			journey.save()
			audio.chime("found")
			_note("完成「纸船也能航行」    /    获得纸星星")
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
			var spot := hero.position
			_load_site(true, journey.lamp)
			hero.position = spot
			_camera(1, true)
			sentry = Sentry.new()
			_note("桥面已展开，可沿中央通道返回。" if panel == "bridge" else "雾里传来两声短笛。巡检艇看见灯了。")
			audio.chime("found")
	elif panel == "reset":
		var test_mode := journey.test_mode
		journey = Quest.new()
		journey.test_mode = test_mode
		view_mode = 0
		zoom = 12.5
		_enter(false)
	elif panel == "down":
		_enter(on_planet)
	panel = ""
	_update_targets()


func _unhandled_input(event: InputEvent) -> void:
	var key := 0
	if event is InputEventKey and event.pressed and not event.echo:
		key = event.keycode
	elif event is InputEventMouseButton and event.pressed:
		if event.button_index == MOUSE_BUTTON_LEFT:
			key = KEY_E if panel != "" or nearby != "" else KEY_J
		elif event.button_index == MOUSE_BUTTON_RIGHT:
			key = KEY_ESCAPE if panel != "" else KEY_SPACE
	else:
		return
	if key == KEY_F3:
		use_focus = not use_focus
		$Lens/Focus.material.set_shader_parameter("use_focus", use_focus)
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
	if panel != "":
		if panel == "pause" and key == KEY_R:
			panel = "reset"
		elif panel == "pause" and key == KEY_Q:
			get_tree().quit()
		elif key == KEY_ESCAPE and panel not in ["down", "flight"]:
			panel = ""
		elif key in [KEY_E, KEY_ENTER, KEY_SPACE, KEY_KP_ENTER] or (key == KEY_TAB and panel == "log"):
			_advance()
		return
	match key:
		KEY_E, KEY_ENTER:
			_interact(nearby)
		KEY_TAB:
			panel = "log"
		KEY_ESCAPE:
			panel = "pause"
		KEY_F2:
			cinematic = not cinematic
		KEY_C:
			view_mode = (view_mode + 1) % 3
			zoom = [12.5, 8.8, 5.7][view_mode]
		KEY_SPACE, KEY_SHIFT:
			if dash_cool <= 0:
				var move := _direction()
				if move == Vector3.ZERO:
					move = Vector3(hero.face.x, 0, hero.face.y)
				dash_vector = move.normalized()
				dash = .18
				invincible = .3
				dash_cool = .74
				audio.chime("dash")
		KEY_J, KEY_F:
			_strike()


func _strike() -> void:
	if strike_cool > 0:
		return
	strike_cool = .37
	hero.attack = .32
	strike_dir = 1. if hero.face.x >= 0 else -1.
	audio.chime("swing")
	if drone and drone.position.distance_to(hero.position) < 2.34:
		strike_dir = signf(drone.position.x - hero.position.x)
		hero.face = Vector2(strike_dir, .12).normalized()
		drone.flash = .17
		sentry.hp -= 1
		if sentry.hp <= 0:
			drone.queue_free()
			drone = null
			journey.won = true
			journey.save()
			_note("巡检机停止运转")
			audio.chime("found")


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
				hero.position = p


func _hurt() -> void:
	if invincible > 0:
		return
	health -= 1
	invincible = 1.22
	hero.flash = .28
	audio.chime("hit")
	if health <= 0:
		panel = "down"


func _physics_process(dt: float) -> void:
	if panel != "":
		hero.moving = false
		if panel == "flight":
			transit -= dt
			if transit < 1.1 and not transition_loaded:
				transition_loaded = true
				_enter(not on_planet)
				panel = "flight"
			if transit <= 0:
				panel = ""
				_note("抵达弥雨星    /    留意巡检机和泄洪预警" if on_planet else "已在灯塔七号靠港")
		return
	anim_time += dt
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
		_move(move * dt * (12. if dash > 0 else 2.22))
	hero.advance_step(prev.distance_to(hero.position))
	if on_planet:
		if drone and sentry.update(dt, drone, hero):
			_hurt()
		flood = fmod(anim_time, 7.)
		if flood > 6. and absf(hero.position.x) < 2.35 and hero.position.z > 2.55 and invincible <= 0:
			_hurt()
			hero.position.x = -2.56 if hero.position.x < 0 else 2.56
			_note("排水渠泄洪！等水退去，或用空格闪避。")
	elif cat and cat.happy < 1.35:
		cat.position = cat.position.move_toward(cat_goal, dt * 1.2)
	_update_targets()
	_camera(dt)
