extends "res://tests/exhibits.gd"
func provision()->void:
	var q=g.journey
	q.stage=4
	q.lamp="bridge"
	for label in ["guardian","show","convoy","sana","beacon","lift","recital","bypass","report"]:q.log.mark(label)
	q.field.give({"alloy":60,"fiber":44,"fruit":8,"cell":24,"glass":4})
	q.field.seconds=180.
	q.field.craft("shell")
	q.field.craft("coil")
func build(i:int,kind:String)->void:
	var msg:String=g.journey.base.place(g.journey.field,i,kind,g.hero.position)
	if msg!="":push_error(msg)
func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/field"
	DirAccess.make_dir_recursive_absolute(out)
	provision()
	var q=g.journey
	g._visit("bank")
	go(-12.27,1.16,0)
	await snap("60-landing")
	for i in [2,3,6]:build(i,"hut")
	for i in [11,12]:build(i,"solar")
	for i in [20,51,54]:build(i,"light")
	for i in [22,36,43,52,64,65]:build(i,"fence")
	for i in range(24,32):build(i,"stone")
	for i in [39,41,49]:build(i,"nursery")
	build(40,"catcher")
	build(18,"benchkit")
	build(16,"turret")
	build(9,"turret")
	q.base.improve(q.field,16)
	g.rebuild_yard()
	go(-.75,2.,0)
	key(KEY_B)
	g.builder.cell=40
	await snap("61-build")
	key(KEY_B)
	g.cinematic=true
	go(.56,1.93,0)
	await snap("62-farm")
	go(3.35,4.24,1)
	await snap("63-crops")
	go(-4.63,-1.19,1)
	await snap("64-hut")
	q.field.seconds=425.
	go(-1.03,-2.93,0)
	q.log.mark("farewell")
	g._visit("bank")
	go(-1.03,-3.4,0)
	await snap("65-feast")
	q.field.seconds=183.
	g.cinematic=false
	g._visit("dam")
	go(11.43,.88,0)
	g._interact("dispatch_panel")
	await snap("66-watch")
	key(KEY_E)
	go(4.14,3.,0)
	for i in range(54):await get_tree().process_frame
	await snap("67-wave")
	for i in range(41):await get_tree().process_frame
	await snap("68-wave")
	key(KEY_K)
	await snap("69-fight")
	g.audio.queue_free()
	await get_tree().create_timer(.4).timeout
	get_tree().quit()

