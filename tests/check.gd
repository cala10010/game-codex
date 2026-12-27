extends SceneTree
## Run with --headless --script res://tests/check.gd. No user save is touched.
const Quest = preload("res://core/journey.gd")
const Actor = preload("res://actors/actor.gd")
var count := 0
var failures := 0


func check(value: bool, what: String) -> void:
	count += 1
	if not value:
		failures += 1
		push_error(what)


func _initialize() -> void:
	call_deferred("test_all")


func test_all() -> void:
	var game = load("res://main.tscn").instantiate()
	game.journey.test_mode = true
	game.set_meta("check", true)
	root.add_child(game)
	game.set_physics_process(false)
	var regions := Actor.TOWN.duplicate()
	regions.merge(Actor.NPC)
	for who in regions:
		var eyes: Vector4 = Actor.IRIS.get(who, Vector4(-1, -1, -1, -1))
		var region: Rect2 = regions[who]
		check(
			region.has_point(Vector2(eyes.x, eyes.y))
			and (eyes.z < 0 or region.has_point(Vector2(eyes.z, eyes.w))),
			"Eye landmarks for " + who
		)
	var toggle := InputEventKey.new()
	toggle.pressed = true
	toggle.keycode = KEY_F3
	game._unhandled_input(toggle)
	check(not game.use_focus, "Disable depth of field")
	game._unhandled_input(toggle)
	check(game.use_focus, "Restore depth of field")
	game._interact("ship")
	check(game.panel == "", "No unassigned flight")
	game._interact("cat")
	check(game.journey.pet, "Cat remembers the player")
	for id in ["lin", "su", "lin"]:
		game._interact(id)
		complete(game)
	check(game.journey.boat == 3, "Paper ship side story")
	for id in ["tang", "mian", "tang"]:
		game._interact(id)
		complete(game)
	check(game.journey.rocket == 3, "Rocket side story")
	for branch in ["bridge", "roof"]:
		game.journey = Quest.new()
		game.journey.test_mode = true
		game._enter(false)
		game._interact("aya")
		complete(game)
		check(game.journey.stage == 1, "Talk to mechanic")
		fly(game)
		check(game.on_planet, "Travel")
		fly(game)
		check(not game.on_planet and game.journey.stage == 1, "Return with empty hold")
		fly(game)
		game.hero.position = Vector3(-11., .022, -2.48)
		game._move(Vector3(24., 0., 0.))
		check(
			game.hero.position.x > 11.4 and game.hero.position.x < 11.8, "Upper path stops at wreck hull"
		)
		game._move(Vector3(0, 0, 3.25))
		game._move(Vector3(2, 0, 0))
		game._update_targets()
		check(game.nearby == "wreck", "Approach airlock along hull")
		game.hero.position = Vector3(-11., .022, 4.)
		game._move(Vector3(24., 0., 0.))
		check(game.hero.position.x > 12.5, "Open lower path")
		game._move(Vector3(0., 0., -3.))
		game._update_targets()
		check(game.nearby == "wreck", "Salvage is reachable")
		game._interact("wreck")
		check(game.panel=="tuner" and game.journey.stage==1,"Manual salvage first")
		for k in [KEY_D,KEY_D,KEY_E,KEY_A,KEY_A,KEY_E]:
			game.salvage.key(game,k)
		complete(game)
		check(game.journey.stage == 2 and not game.journey.salvage(), "No duplicate materials")
		game._interact(branch)
		check(game.journey.lamp == "", "Preview is free")
		game._advance()
		check(game.journey.lamp == branch and game.journey.stage == 3, "Commit build")
		check(game.panel=="ignition","Deployment")
		game._advance()
		check(game.panel=="","Skip deployment")
		check(
			game.site.can_stand(Vector3(0, 0, .8)) == (branch == "bridge"),
			"Bridge visibility and collision"
		)
		check(not game.journey.build("bridge") and not game.journey.build("roof"), "Mutually exclusive")
		var restored := Quest.new()
		restored.test_mode = true
		check(
			restored.read_facts(JSON.parse_string(JSON.stringify(game.journey.facts()))),
			"Load serialised progress"
		)
		check(restored.wet and restored.stage == 3 and restored.lamp == branch, "Restore choice")
		game.journey = restored
		game.health = 1
		game.invincible = 0
		game._hurt()
		check(game.panel == "down", "Defeat")
		game._advance()
		check(game.journey.lamp == branch and game.health == 5, "Keep beacon after rescue")
		fly(game)
		check(game.cast.has("pilot") == (branch == "roof"), "Patrol appears on roof branch")
		game._interact("aya")
		complete(game)
		check(game.panel == "ending" and game.journey.stage == 4, "Message received")
		game._advance()
		check(game.panel == "", "Continue after credits")
		fly(game)
		game.hero.position = game.drone.position
		for i in range(3):
			game.strike_cool = 0
			game.motion.recovery=0.
			game._strike()
			game.motion.update(game,.15)
		check(game.journey.won and game.drone == null, "Sentry disabled")
		game._enter(true)
		check(game.drone == null, "Sentry stays offline")
	for data in [
		null,
		{},
		{"version": 1, "stage": 9},
		{"version": 1, "stage": 3, "lamp": ""},
		{"version": 1, "stage": 2, "lamp": "roof"}
	]:
		check(not game.journey.read_facts(data), "Reject invalid save")
	print("BEACON TESTS: %d checks / %d failures" % [count, failures])
	game.queue_free()
	await process_frame
	quit(1 if failures else 0)


func complete(g: Node) -> void:
	var guard := 0
	while g.panel == "chat" and guard < 10:
		g._advance()
		guard += 1


func fly(g: Node) -> void:
	g._interact("ship")
	if not g.on_planet:
		g.route_index=1
		g.destination="pump"
	g._advance()
	g._advance()
	g._physics_process(.02)
