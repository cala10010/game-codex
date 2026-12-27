extends "res://tests/exhibits.gd"
func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/ark"
	DirAccess.make_dir_recursive_absolute(out)
	var q=g.journey
	q.stage=4
	q.lamp="roof"
	g._visit("port")
	go(4.67,1.69,0)
	g._interact("ship")
	g.route_index=g.Atlas.CHART.find("ark")
	await snap("49-route")
	key(KEY_F)
	g.nav.clock=1.43
	await snap("50-helm")
	key(KEY_ESCAPE)
	g.transit=1.66
	await snap("51-cruise")
	key(KEY_E)
	for i in range(6):await get_tree().process_frame
	go(-.97,2.49,0)
	await snap("52-bazaar")
	g.cinematic=true
	go(-1.21,1.91,1)
	await snap("53-supper")
	go(7.34,2.49,0)
	await snap("54-market")
	g.cinematic=false
	await lines("55-clock","clock")
	await take("56-trade","freight",1)
	g._interact("fish")
	while g.panel=="chat": key(KEY_E)
	q.pet=true
	g._visit("port")
	go(.6,3.,1)
	key(KEY_P)
	go(1.34,3.,1)
	await snap("57-tabby")
	q.log.mark("lamp_walk")
	q.log.choose("aya","love")
	q.log.mark("tea_party")
	g._visit("ark")
	go(11.19,4.28,1)
	await lines("58-date","lookout")
	go(2.74,2.14,1)
	await lines("59-song","singer")
	g.audio.queue_free()
	await get_tree().create_timer(.55).timeout
	get_tree().quit()

