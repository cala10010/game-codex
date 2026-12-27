extends "res://tests/fieldview.gd"
func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/nature"
	DirAccess.make_dir_recursive_absolute(out)
	provision()
	var q=g.journey
	for k in ["wheel","roost","moth","garden_ledge","ruin","oracle","seed","vault"]:q.log.mark(k)
	for id in g.ecology.fauna.HOME:
		if id=="goldwing":q.field.seconds=403.
		var d:Array=g.ecology.fauna.HOME[id]
		g._visit(d[0])
		var p:Vector3=g.poi[id]
		go(p.x-.94,p.z+.26,2)
		g.cinematic=true
		await snap("78-"+id)
		g.cinematic=false
		g._interact(id)
		await snap("79-"+id)
		key(KEY_ESCAPE)
	key(KEY_O)
	for idx in [0,4,6,7,9]:
		g.menu.index=idx
		await snap("80-animal"+str(idx))
	key(KEY_ESCAPE)
	g.audio.queue_free()
	await get_tree().create_timer(.45).timeout
	get_tree().quit()
