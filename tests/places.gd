extends Node
## Optional viewport captures on an isolated save, including a scale check at each zoom.
var g
var out: String

func snap(id:String) -> void:
	for i in range(3): await get_tree().process_frame
	await RenderingServer.frame_post_draw
	var status := get_viewport().get_texture().get_image().save_png(out+"/"+id+".png")
	if status!=OK: push_error("Bad render output: "+id)

func go(x:float,z:float,v:int) -> void:
	g.hero.position=g.at(Vector2(x,z))
	g.hero.face=Vector2(-.71,.71)
	g.view_mode=v
	g.zoom=g.Scale.CAMERA[v]
	g._camera(1.,true)
	g._update_targets()

func run(game:Node) -> void:
	g=game
	out=OS.get_environment("BEACON_SHOTS")
	if out.is_empty(): out=OS.get_user_data_dir()+"/places"
	DirAccess.make_dir_recursive_absolute(out)
	g.cinematic=true
	await snap("01-port")
	go(-21.,2.2,0)
	await snap("02-west")
	go(-21.,1.73,2)
	await snap("03-twins")
	go(-6.3,1.68,2)
	await snap("04-cafe")
	go(-.58,2.79,2)
	g.cat.age=3.8
	await snap("05-cat")
	go(4.53,1.84,1)
	await snap("06-ship")
	if "--port-only" in OS.get_cmdline_user_args():
		get_tree().quit()
		return
	g.journey.stage=1
	g._visit("pump")
	await snap("07-miyu")
	g._visit("haven")
	go(-2.31,-3.44,0)
	await snap("08-haven")
	go(-1.44,1.77,0)
	await snap("09-camp")
	g._visit("dam")
	go(-3.3,2.17,0)
	await snap("10-dam")
	g._visit("forest")
	go(-8.5,4.5,0)
	await snap("14-forest")
	go(1.7,-4.37,0)
	await snap("15-wheel")
	g._visit("ridge")
	go(-.17,2.4,0)
	await snap("16-ridge")
	g._visit("vault")
	go(.51,1.,0)
	await snap("11-vault")
	g.journey.stage=4
	g.journey.lamp="roof"
	g._visit("tower")
	go(-1.79,1.8,0)
	await snap("12-tower")
	g.journey.log.mark("address")
	g._visit("zero")
	go(-1.9,1.8,0)
	await snap("13-zero")
	get_tree().quit()
