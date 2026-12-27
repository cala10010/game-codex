extends "res://tests/fieldview.gd"
func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/echoes"
	DirAccess.make_dir_recursive_absolute(out)
	provision()
	var q=g.journey
	for k in ["vault","seed","tide","watch"]:q.log.mark(k)
	q.field.craft("lantern")
	g._visit("vault")
	go(7.54,-1.03,0)
	await snap("70-inner")
	g._interact("inner")
	key(KEY_E)
	go(-3.26,2.08,0)
	g.cinematic=true
	await snap("71-clock")
	g.cinematic=false
	g.invincible=100.
	for i in range(55):await get_tree().process_frame
	await snap("72-aim")
	go(-.7,2.62,1)
	for i in range(116):await get_tree().process_frame
	await snap("73-tide")
	go(-5.1,-1.14,0)
	key(KEY_E)
	go(9.21,-.79,0)
	key(KEY_E)
	go(2.13,4.82,0)
	await snap("74-star")
	key(KEY_E)
	go(2.06,2.46,0)
	key(KEY_G)
	await snap("75-ring")
	go(1.37,1.47,1)
	key(KEY_E)
	await snap("76-heart")
	while g.panel=="chat":key(KEY_E)
	g.cinematic=true
	go(-1.26,1.46,0)
	await snap("77-peace")
	g.audio.queue_free()
	await get_tree().create_timer(.45).timeout
	get_tree().quit()
