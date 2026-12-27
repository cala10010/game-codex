extends "res://tests/fieldview.gd"
func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/lake"
	DirAccess.make_dir_recursive_absolute(out)
	provision()
	var q=g.journey
	for flag in ["address","garden","manifest","farewell","room"]:q.log.mark(flag)
	g._visit("summer")
	g.cinematic=true
	go(-11.92,2.56,0)
	await snap("105-canal")
	go(-1.15,2.03,0)
	await snap("106-lake")
	go(11.2,2.11,0)
	await snap("107-parlor")
	go(4.82,1.58,1)
	await snap("108-lumi")
	go(-.65,1.06,2)
	await snap("109-selene")
	go(8.65,3.12,1)
	await snap("110-kitchen")
	g.cinematic=false
	key(KEY_N)
	await snap("111-sectors")
	key(KEY_ESCAPE)
	g._visit("gate")
	g.cinematic=true
	go(.13,1.19,0)
	await snap("112-rotunda")
	go(-4.18,2.08,1)
	await snap("113-scope")
	g.cinematic=false
	g._visit("summer")
	go(2.28,1.25,1)
	for who in ["lumi","selene","rian"]:
		g._dialog([[who,"湖边风大，先喝杯橘子水吧。"]],"idle")
		await snap("114-"+who)
		g.panel=""
	key(KEY_R)
	key(KEY_A)
	key(KEY_UP)
	await snap("115-workshop")
	key(KEY_ESCAPE)
	g.set_physics_process(false)
	g.audio.queue_free()
	await get_tree().create_timer(.35).timeout
	get_tree().quit()

