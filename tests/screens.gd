extends Node
var g
var out: String


func snap(id: String) -> void:
	for i in range(5):
		await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	img.save_png(out + "/" + id + ".png")


func run(game: Node) -> void:
	g = game
	out = OS.get_environment("BEACON_SHOTS")
	if out.is_empty():
		out = OS.get_user_data_dir() + "/shots"
	DirAccess.make_dir_recursive_absolute(out)
	await snap("01-port")
	var focus_key := InputEventKey.new()
	focus_key.pressed = true
	focus_key.keycode = KEY_F3
	g._unhandled_input(focus_key)
	g.notice_life = 0.
	await snap("16-clear")
	g._unhandled_input(focus_key)
	g.notice_life = 0.
	g.hero.position = Vector3(-2, .022, -1.25)
	g._camera(1., true)
	g._interact("tang")
	await snap("11-rocket")
	g._advance()
	g.hero.position = Vector3(3.08, .022, 3.73)
	g._camera(1., true)
	g._interact("mian")
	await snap("12-rabbit")
	g._advance()
	g._interact("tang")
	g._advance()
	g.hero.position = Vector3(-2.04, .022, 2.15)
	g.hero.face = Vector2(-.71, .71)
	g.zoom = 5.7
	g._camera(1., true)
	g.cinematic = true
	await snap("13-close")
	g.cinematic = false
	g.zoom = 12.5
	g.notice_life = 0
	g.hero.position = Vector3(-2.04, .022, 1.62)
	g.hero.face = Vector2(-.71, .71)
	g._camera(1., true)
	g._interact("aya")
	await snap("02-aya")
	while g.panel != "":
		g._advance()
	g._enter(true)
	g.hero.position = Vector3(-5.5, .022, -2.6)
	g._camera(1., true)
	await snap("03-rain")
	g.hero.position = Vector3(11.92, .022, 1.18)
	g._camera(1., true)
	g._interact("wreck")
	await snap("04-salvage")
	g.salvage.key(g,KEY_F)
	g.salvage.key(g,KEY_F)
	while g.panel=="chat":g._advance()
	g._interact("roof")
	await snap("05-choice")
	g._advance()
	g._advance()
	g.notice_life = 0
	g.hero.position = Vector3(8.78, .022, -.74)
	g._camera(1., true)
	await snap("06-lamp")
	g._enter(false)
	g.hero.position = Vector3(-2.08, .022, 2.54)
	g.hero.face = Vector2(-.71, .71)
	g.zoom = 8.8
	g._camera(1., true)
	await snap("07-home")
	g.hero.position = Vector3(-4.57, .022, 1.75)
	g._camera(1., true)
	g._interact("pilot")
	await snap("08-pilot")
	g._advance()
	g._interact("lin")
	await snap("09-boat")
	g._advance()
	g._interact("aya")
	while g.panel == "chat":
		g._advance()
	await snap("10-ending")
	g._advance()
	g._interact("mia")
	await snap("14-mia")
	g._advance()
	g._interact("eve")
	await snap("15-eve")
	get_tree().quit()
