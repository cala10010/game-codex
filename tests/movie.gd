extends Node
## Drive the game with a timed input track at 60 physics ticks/second.
var g
var ticks := 0


func run(game: Node) -> void:
	g = game


func key(k: int) -> void:
	var e := InputEventKey.new()
	e.keycode = k
	e.pressed = true
	g._unhandled_input(e)


func _physics_process(_dt: float) -> void:
	if g == null:
		return
	ticks += 1
	# Let the audio server finish releasing voices before Movie Maker closes.
	if ticks == 1038 and "--full" not in OS.get_cmdline_user_args():
		g.audio.queue_free()
	if ticks >= 941 and "--full" in OS.get_cmdline_user_args():
		play_through()
		return
	match ticks:
		22:
			key(KEY_E)
		58:
			Input.action_press("ui_left")
		98:
			Input.action_press("ui_up")
		132:
			Input.action_release("ui_up")
			Input.action_release("ui_left")
		141:
			key(KEY_E)
		180, 211, 246, 281, 313, 347:
			key(KEY_E)
		354:
			Input.action_press("ui_down")
		395:
			Input.action_release("ui_down")
			Input.action_press("ui_right")
		435:
			key(KEY_C)
		481:
			key(KEY_C)
		592:
			Input.action_release("ui_right")
			Input.action_press("ui_up")
		618:
			Input.action_release("ui_up")
		629:
			key(KEY_E)
		678:
			key(KEY_E)
		704:
			key(KEY_E)
		720:
			key(KEY_C)
		735:
			Input.action_press("ui_right")
		749:
			Input.action_press("ui_up")
		841:
			Input.action_release("ui_up")
		842:
			Input.action_release("ui_right")
		851:
			Input.action_press("ui_up")
		897:
			Input.action_release("ui_up")
			Input.action_press("ui_right")
		942:
			key(KEY_SPACE)
		959, 983, 1007:
			key(KEY_J)
		1025:
			Input.action_release("ui_right")
		1058:
			get_tree().quit()


# Optional complete tour. Actor position and quest state are never assigned here.
var phase := 0
var wait_until := 0
var want := ""
var tour := [
	Vector2(10.5, -2.48),
	Vector2(10.5, .64),
	Vector2(12.81, .64),
	"wreck",
	Vector2(10.38, .64),
	Vector2(10.38, -2.5),
	"roof",
	Vector2(-10., -2.47),
	Vector2(-10., .63),
	Vector2(-13.13, .63),
	"ship",
	Vector2(-2.48, 2.05),
	"aya",
	"done"
]


func stop() -> void:
	for dir in ["ui_left", "ui_right", "ui_up", "ui_down"]:
		Input.action_release(dir)


func play_through() -> void:
	if ticks > 5900:
		push_error("Route failed at " + str(phase))
		get_tree().quit(2)
		return
	if g.has_meta("finished_demo") and ticks == wait_until - 20:
		g.audio.queue_free()
	if ticks < wait_until:
		return
	if g.has_meta("finished_demo"):
		get_tree().quit()
		return
	if g.panel != "":
		stop()
		if g.panel == "ending":
			print("Full trip: ", ticks, " ticks. ", g.journey.facts())
			wait_until = ticks + 136
			phase = tour.size() - 1
			tour[phase] = "end"
			g.set_meta("finished_demo", true)
			return
		if g.panel == "ignition":
			return
		if g.panel=="tuner":
			var lock=g.salvage
			key(KEY_E if lock.aligned() else (KEY_D if lock.row==0 else KEY_A))
			wait_until=ticks+21
			return
		if g.panel == "flight":
			return
		key(KEY_E)
		wait_until = ticks + 103 if g.panel != "" else ticks + 18
		return
	var to = tour[phase]
	if phase == 0 and g.drone and g.sentry.mode == 1:
		stop()
		return
	if to is Vector2:
		var delta: Vector2 = to - Vector2(g.hero.position.x, g.hero.position.z)
		if delta.length() < .138:
			stop()
			phase += 1
			return
		if g.drone != null and g.hero.position.distance_to(g.drone.position) < 1.82:
			stop()
			if g.strike_cool <= 0:
				key(KEY_J)
			return
		if absf(delta.x) > .088:
			Input.action_press("ui_right" if delta.x > 0 else "ui_left")
		else:
			Input.action_release("ui_right")
			Input.action_release("ui_left")
		if absf(delta.y) > .088:
			Input.action_press("ui_down" if delta.y > 0 else "ui_up")
		else:
			Input.action_release("ui_down")
			Input.action_release("ui_up")
	else:
		stop()
		if to == "done" or to != g.nearby:
			push_error("Input target mismatch at " + str(phase) + " " + g.nearby)
			get_tree().quit(2)
			return
		key(KEY_E)
		wait_until = ticks + 96
		phase += 1
