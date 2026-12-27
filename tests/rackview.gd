extends "res://tests/fieldview.gd"

func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/rack"
	DirAccess.make_dir_recursive_absolute(out)
	provision()
	var q=g.journey
	q.field.give({"ore":18,"motor":6,"resin":8,"plate":10,"spore":12,"core":2,"glass":8})
	for label in ["lamp_walk","air","oracle","mill","alpha","botany","relay"]:q.log.mark(label)
	g._visit("wild")
	g.invincible=100.
	go(-46.5,20.52,0)
	key(KEY_R)
	key(KEY_E)
	key(KEY_S)
	key(KEY_S)
	key(KEY_E)
	await snap("96-blades")
	key(KEY_S)
	key(KEY_E)
	key(KEY_S)
	key(KEY_S)
	await snap("97-rail")
	key(KEY_D)
	key(KEY_S)
	key(KEY_S)
	key(KEY_E)
	await snap("98-lens")
	key(KEY_D)
	key(KEY_E)
	await snap("99-aid")
	key(KEY_S)
	await snap("100-soup")
	key(KEY_D)
	key(KEY_S)
	key(KEY_E)
	await snap("101-cast")
	key(KEY_R)
	g.notice_life=0.
	await snap("102-gear")
	key(KEY_X)
	await snap("103-radio")
	key(KEY_F1)
	key(KEY_UP)
	await snap("104-help")
	g.set_physics_process(false)
	g.audio.queue_free()
	await get_tree().create_timer(.35).timeout
	get_tree().quit()

