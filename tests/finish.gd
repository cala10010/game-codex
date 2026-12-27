extends SceneTree
## Final desktop preview of the planning cursor and contextual map.
var g
func _initialize()->void:call_deferred("run")
func key(k:int)->void:
	var e:=InputEventKey.new()
	e.keycode=k
	e.pressed=true
	g._unhandled_input(e)
func snap(id:String)->void:
	for i in range(3):await process_frame
	await RenderingServer.frame_post_draw
	var out:=OS.get_environment("BEACON_SHOTS")
	if out.is_empty():out=OS.get_user_data_dir()+"/previews"
	DirAccess.make_dir_recursive_absolute(out)
	var status:=root.get_texture().get_image().save_png(out+"/"+id+".png")
	if status!=OK:push_error("capture failed")
func run()->void:
	g=load("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	var q=g.journey
	q.stage=4
	q.lamp="bridge"
	q.log.mark("field_kit")
	q.field.seconds=180.
	q.track="home"
	g._visit("wild")
	key(KEY_V)
	await snap("route")
	key(KEY_ESCAPE)
	g._visit("bank")
	g.hero.position=g.at(Vector2(3.,4.))
	g._camera(1.,true)
	q.field.give({"alloy":42,"fiber":38,"cell":19,"fruit":6})
	for i in [1,2,3,12,15,21,22,28,29,30,31,32,34,44,45]:
		var kind:String={1:"hut",2:"solar",3:"solar",12:"benchkit",15:"catcher",21:"turret",22:"light",34:"nursery",44:"fence",45:"fence"}.get(i,"stone")
		q.base.place(q.field,i,kind,g.hero.position)
	g.rebuild_yard()
	g._update_targets()
	key(KEY_B)
	key(KEY_6)
	g.builder.cell=26
	await snap("blueprint")
	key(KEY_TAB)
	key(KEY_3)
	await snap("materials")
	key(KEY_B)
	key(KEY_TAB)
	g.menu.index=19
	await snap("itinerary")
	g.queue_free()
	await process_frame
	quit()

