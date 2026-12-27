extends "res://tests/fieldview.gd"
func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/wildview"
	DirAccess.make_dir_recursive_absolute(out)
	provision()
	var q=g.journey
	q.field.give({"ore":72,"resin":52,"plate":10,"spore":12})
	g._visit("wild")
	g.invincible=100.
	g.cinematic=true
	go(-46.5,20.52,0)
	await snap("81-maple")
	g.cinematic=false
	go(-40.73,17.89,1)
	await snap("82-mine")
	go(-38.,g.Site.Frontier.stream(-38.)+.94,0)
	await snap("83-hanging")
	key(KEY_V)
	await snap("84-basin")
	key(KEY_ESCAPE)
	g.cinematic=true
	go(-34.,-18.27,0)
	await snap("85-crane")
	go(-35.04,-27.,0)
	await snap("86-horizon")
	go(41.2,-23.,0)
	await snap("87-scope")
	q.field.seconds=435.
	go(3.08,-23.87,0)
	await snap("88-mushrooms")
	go(-9.62,21.36,0)
	await snap("89-lab")
	g.cinematic=false
	q.field.seconds=170.
	go(-23.5,16.,0)
	key(KEY_B)
	await snap("90-plot")
	var site=q.wilderness
	var center:int=site.nearest(g.hero.position)
	for i in range(site.rows*site.columns):
		if i in g.builder.blocked:continue
		var p:Vector2=site.location(i)
		if p.distance_to(Vector2(-23.,16.))>7.:continue
		var kind:String=["floor","dome","relay_pad","hut","turret","solar","solar","press","floor","floor","wall","floor","store","hut","stone"][i%15]
		site.place(q.field,i,kind,g.hero.position)
	print("YARD occupied ",site.plots.size()," reserves ",g.builder.blocked.size(),"/",site.columns*site.rows)
	g.rebuild_yard()
	g._update_targets()
	g.builder.cell=center
	key(KEY_TAB)
	await snap("91-advanced")
	key(KEY_B)
	g.cinematic=true
	await snap("92-village")
	for k in ["field_kit","planks","mill","botany","relay"]:q.log.mark(k)
	g._visit("wild")
	g.invincible=100.
	go(28.8,-6.,0)
	await snap("93-restored")
	g.cinematic=false
	go(43.11,19.21,1)
	g._interact("nest")
	await snap("94-lure")
	key(KEY_E)
	for i in range(46):await get_tree().process_frame
	await snap("95-hunt")
	g.set_physics_process(false)
	g.audio.queue_free()
	await get_tree().create_timer(.35).timeout
	get_tree().quit()
