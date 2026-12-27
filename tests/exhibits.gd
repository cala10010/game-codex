extends "res://tests/places.gd"
## Isolated art-direction captures, never used for the input-driven demo.
func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)

func take(id:String,mode:String,index:=0)->void:
	g.menu.open_page(g,mode)
	g.menu.index=index
	await snap(id)
	g.panel=""

func lines(id:String,name_id:String)->void:
	g._interact(name_id)
	await snap(id)
	while g.panel=="chat": key(KEY_E)

func run(game:Node)->void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty(): out=OS.get_user_data_dir()+"/exhibits"
	DirAccess.make_dir_recursive_absolute(out)
	var q=g.journey
	var f=q.field
	await snap("01-port")
	g._interact("cat")
	await snap("02-tabby")
	go(-3.41,2.14,1)
	await lines("03-aya","aya")
	go(-21.,1.68,1)
	await lines("04-baili","baili")
	await lines("05-lizi","lizi")
	g._interact("stage")
	key(KEY_2)
	await snap("06-lights")
	key(KEY_1)
	key(KEY_3)
	g.cinematic=true
	go(-21.,2.01,0)
	await snap("07-play")
	g.cinematic=false
	go(-25.42,1.59,1)
	await lines("08-night","xiaoye")
	go(-13.5,2.,1)
	await lines("09-yun","yun")
	go(-4.97,4.54,1)
	await lines("10-studio","zhixia")
	await take("11-log","log",5)
	go(4.95,1.67,0)
	await take("12-map","map",4)
	g._interact("ship")
	await snap("13-chart")
	g.panel=""
	await take("14-pack","pack",2)
	await take("15-tutorial","guide",1)
	if "--short" in OS.get_cmdline_user_args():
		g.audio.queue_free()
		await get_tree().create_timer(.4).timeout
		get_tree().quit()
		return
	f.seconds=354.
	g._visit("pump")
	go(-9.51,2.1,0)
	await snap("16-pump")
	go(-4.,-2.28,0)
	g.sentry.update(.1,g.drone,g.hero)
	await snap("17-attack")
	g._visit("forest")
	f.seconds=169.
	go(-9.5,3.46,0)
	await snap("18-forest")
	await take("19-forest-map","map",4)
	go(2.64,-5.24,0)
	await snap("20-wheel")
	g.cinematic=true
	go(-10.31,-6.91,0)
	await snap("21-trees")
	f.seconds=403.
	go(2.43,-5.18,0)
	await snap("22-nightfall")
	g._visit("ridge")
	f.seconds=325.
	go(1.34,1.38,0)
	await snap("23-ridge")
	g.cinematic=false
	g._visit("haven")
	go(-2.85,-3.6,0)
	await snap("24-town")
	go(-1.12,-3.76,1)
	await lines("25-sana","sana")
	go(-10.28,-3.61,1)
	await lines("26-ferry","ferryman")
	await take("27-lodge","rest")
	await take("28-shop","shop",5)
	await take("29-sleep","sleep",1)
	f.give({"cell":11,"alloy":21,"fiber":14})
	go(-3.54,2.39,1)
	await take("30-build","build",1)
	g.menu.open_page(g,"build")
	key(KEY_E)
	await snap("31-plots")
	key(KEY_E)
	f.craft("tent",1)
	f.craft("garden",2)
	g._rebuild_camp()
	go(-3.9,4.71,1)
	f.seconds=387.
	await snap("32-camp")
	g._interact("plot1")
	await snap("33-rest")
	g.panel=""
	await take("34-town-map","map",4)
	g._visit("dam")
	f.seconds=242.
	go(-1.29,2.,0)
	g.encounters.mobs[0].timer=.11
	for i in range(21): await get_tree().process_frame
	await snap("35-crab")
	key(KEY_K)
	await snap("36-beam")
	g._interact("brake1")
	g._interact("brake2")
	go(3.69,4.19,1)
	f.seconds=317.
	g._interact("hatch")
	await snap("37-hatch")
	key(KEY_E)
	go(.91,2.03,0)
	f.craft("lantern")
	await snap("38-vault")
	g._interact("tone_high")
	g._interact("tone_low")
	g._interact("basin")
	g.cinematic=true
	go(1.31,2.28,0)
	await snap("39-chord")
	g.cinematic=false
	go(9.17,1.38,1)
	await lines("40-seeds","cache_vault")
	q.stage=4
	q.lamp="roof"
	g._visit("tower")
	go(-.37,2.05,0)
	await snap("41-post")
	await lines("42-postmaster","post")
	g._visit("zero")
	go(-2.29,2.04,0)
	await snap("43-echo")
	go(.15,2.04,1)
	await lines("44-greenhouse","green")
	go(9.69,1.35,1)
	g._interact("console")
	key(KEY_E)
	key(KEY_E)
	await snap("45-reply")
	key(KEY_E)
	while g.panel=="chat": key(KEY_E)
	g._visit("port")
	go(-3.81,2.37,1)
	await lines("46-return","aya")
	q.log.mark("lamp_walk")
	g.menu.subject="aya"
	await take("47-promise","choice",1)
	g._interact("ship")
	g.route_index=5
	await snap("48-locked")
	g.audio.queue_free()
	await get_tree().create_timer(.43).timeout
	get_tree().quit()

