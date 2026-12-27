extends SceneTree
## Input-level survey, save migration, reward and pulse regression.
const Quest = preload("res://core/journey.gd")
var g
var checks := 0
var errors := 0
var shots := false


func _initialize() -> void:
	call_deferred("run")


func verify(value: bool, label: String) -> void:
	checks += 1
	if not value:
		errors += 1
		push_error(label)


func key(k: int) -> void:
	var e := InputEventKey.new()
	e.pressed = true
	e.keycode = k
	g._unhandled_input(e)


func snap(id: String) -> void:
	if not shots:
		return
	for i in range(3):
		await process_frame
	await RenderingServer.frame_post_draw
	var path := OS.get_environment("BEACON_SHOTS")
	if path.is_empty():
		path = OS.get_user_data_dir() + "/survey"
	DirAccess.make_dir_recursive_absolute(path)
	verify(root.get_texture().get_image().save_png(path + "/" + id + ".png") == OK, "snapshot")


func aim() -> void:
	var e := InputEventMouseMotion.new()
	e.position = g.lens.subject()
	g._unhandled_input(e)


func copy_save(q):
	return JSON.parse_string(JSON.stringify(q.facts()))


func run() -> void:
	shots = "--photos" in OS.get_cmdline_user_args() and DisplayServer.get_name() != "headless"
	g = preload("res://main.tscn").instantiate()
	g.set_meta("check", true)
	g.journey.test_mode = true
	root.add_child(g)
	g.set_physics_process(false)
	var q = g.journey
	var s = g.lens
	var b = g.encounters
	verify(q.test_mode, "no player saves")
	key(KEY_F1)
	key(KEY_LEFT)
	verify(g.panel == "guide" and g.menu.index == 6, "camera tutorial")
	await snap("guide")
	key(KEY_ESCAPE)
	q.accept()
	var old_save = copy_save(q)
	old_save.journal.erase("photos")
	verify(Quest.new().read_facts(old_save), "pre-survey save")
	key(KEY_O)
	key(KEY_F)
	verify(g.panel == "album" and s.count(q) == 0, "browse before first shot")
	key(KEY_E)
	verify(g.target_id == "ship" and q.track == "shoal", "album track")
	q.track = ""
	g.tracker.toggle(g, g.tracker.IDS.find("shoal"))
	verify(q.track == "shoal" and g.target_id == "ship", "start in port")
	for i in [0, 2, 1]:
		g._visit(s.ZONES[i])
		var id: String = s.SITES[i]
		g.hero.position = g.poi[id]
		g._camera(1., true)
		g._update_targets()
		verify(g.nearby == id and g.site.can_stand(g.hero.position), "accessible camera " + id)
		if i == 0:
			g.hero.position = g.at(Vector2(-12.93, 2.96))
			g._update_targets()
			g._camera(1., true)
			await snap("west")
			g.hero.position = g.poi[id]
			g._update_targets()
		key(KEY_E)
		verify(g.panel == "tidelens", "open " + id)
		var held: float = q.field.seconds
		g._physics_process(.05)
		verify(q.field.seconds == held, "pause climate")
		var old: Dictionary = q.field.bag.duplicate()
		s.aim(Vector2(1160, 240))
		key(KEY_E)
		verify(s.miss > 0. and not q.log.done(id) and q.field.bag == old, "free miss")
		key(KEY_ESCAPE)
		verify(g.panel == "" and not q.log.done(id), "clean cancel")
		key(KEY_E)
		s.elapsed = [2.52, .22, 1.92][i]
		s.night = i == 2
		aim()
		verify(s.in_focus(), "camera can aim")
		await snap("lens-" + s.ZONES[i])
		if i == 2:
			var click := InputEventMouseButton.new()
			click.position = s.subject()
			click.button_index = MOUSE_BUTTON_LEFT
			click.pressed = true
			s.aim(Vector2.ZERO)
			g._unhandled_input(click)
		else:
			key(KEY_E)
		verify(q.log.done(id) and s.first and s.developed, "photo " + id)
		for material in s.SUPPLIES[i]:
			verify(
				q.field.bag[material] == old[material] + s.SUPPLIES[i][material], "supply " + material
			)
		s.update(g, .4)
		if i == 0:
			await snap("record")
		key(KEY_F)
		verify(g.panel == "" and q.track == "shoal", "advance itinerary")
		old = q.field.bag.duplicate()
		key(KEY_E)
		s.aim(s.subject() + Vector2(32., 0.))
		key(KEY_E)
		verify(not s.first and s.developed and q.field.bag == old, "no duplication")
		key(KEY_ENTER)
		var restored = Quest.new()
		verify(
			(
				restored.read_facts(copy_save(q))
				and s.count(restored) == s.count(q)
				and restored.track == "shoal"
			),
			"persistent photos"
		)
		verify(
			(
				restored.log.photos[s.SITES[i]][1] == 100
				and restored.log.photos[s.SITES[i]][2] == (i == 2)
			),
			"best retained"
		)
	key(KEY_O)
	key(KEY_F)
	key(KEY_LEFT)
	verify(s.species == 2 and is_equal_approx(s.elapsed, 1.92) and s.night, "album phase")
	await snap("album")
	key(KEY_F)
	verify(g.panel == "species", "return from album")
	key(KEY_O)
	verify(s.count(q) == 3 and s.goal(q)[0] == "haven", "before lamp")
	g._visit("haven")
	g.hero.position = g.poi.eve
	g._update_targets()
	key(KEY_E)
	verify(g.action == "tidecoat", "meet Eve")
	key(KEY_ESCAPE)
	verify(not q.log.done("tidecoat"), "cancel turn-in")
	q.stage = 4
	q.lamp = "roof"
	g._visit("port")
	verify(g.target_id == "eve", "after lamp")
	g.hero.position = g.poi.eve
	g._update_targets()
	g._camera(1., true)
	key(KEY_E)
	verify(g.action == "tidecoat", "meet Eve again")
	await snap("eve")
	for page in range(4):
		key(KEY_E)
	g._update_targets()
	verify(q.log.done("tidecoat") and q.track == "" and q.field.bag.core == 1, "turn in once")
	var saved = copy_save(q)
	verify(Quest.new().read_facts(saved), "reward round trip")
	saved.journal.photos.scope_bank[1] = 110
	verify(not Quest.new().read_facts(saved), "reject invalid score")
	saved = copy_save(q)
	saved.journal.photos.erase("scope_bank")
	saved.journal.marked.erase("scope_bank")
	verify(not Quest.new().read_facts(saved), "no invalid reward")
	g._visit("pump")
	g.hero.position = g.at(Vector2(-5.92, -2.43))
	g._camera(1., true)
	g.invincible = 0.
	q.field.heat = 44.
	g.sentry.mode = 1
	g.sentry.timer = .35
	g.sentry.aim = g.hero.position
	await snap("warning")
	g.motion.raise_guard(g)
	for distance in [1.6, 4.5, .05]:
		b.shots.append(
			{"pos": g.hero.position + Vector3.RIGHT * distance, "life": 2., "velocity": Vector3.ZERO}
		)
	b.update(g, .016)
	verify(q.field.heat == 62. and b.shots.size() == 2 and b.surge > 0., "parry in shot loop")
	b.update(g, .17)
	verify(
		b.shots.size() == 1 and b.shots[0].pos.distance_to(g.hero.position) > 4., "limited shockwave"
	)
	await snap("surge")
	g._visit("bank")
	verify(b.surge == 0., "clear wave on arrival")
	g.motion.guard = .1
	g.motion.counter = 0.
	b.energy = 100.
	verify(g.motion.block(g) and b.surge == 0. and q.field.heat == 62., "ordinary guard")
	g.queue_free()
	await process_frame
	print("TIDE LENS / ", checks, " checks / ", errors, " failures")
	quit(1 if errors else 0)
