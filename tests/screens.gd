extends Node
var g
var out:String
func snap(id:String)->void:
	for i in range(5): await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var img = get_viewport().get_texture().get_image()
	img.save_png(out+"/"+id+".png")

func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/shots"
	DirAccess.make_dir_recursive_absolute(out)
	await snap("01-port")
	g.hero.position=Vector3(-2.04,.022,1.62)
	g.hero.face=Vector2(-.71,.71)
	g._camera(1.,true)
	g._interact("aya")
	await snap("02-aya")
	while g.panel!="":g._advance()
	g._enter(true)
	g.hero.position=Vector3(-5.5,.022,-2.6)
	g._camera(1.,true)
	await snap("03-rain")
	g.hero.position=Vector3(11.92,.022,1.18)
	g._camera(1.,true)
	g._interact("wreck")
	g._advance()
	await snap("04-salvage")
	g._advance()
	g._interact("roof")
	await snap("05-choice")
	g._advance()
	g.notice_life=0
	g.hero.position=Vector3(8.78,.022,-.74)
	g._camera(1.,true)
	await snap("06-lamp")
	g._enter(false)
	g.hero.position=Vector3(-2.08,.022,2.54)
	g.hero.face=Vector2(-.71,.71)
	g.zoom=8.8
	g._camera(1.,true)
	await snap("07-home")
	g._interact("pilot")
	await snap("08-pilot")
	g._advance()
	g._interact("lin")
	await snap("09-boat")
	g._advance()
	g._interact("aya")
	while g.panel=="chat": g._advance()
	await snap("10-ending")
	get_tree().quit()
