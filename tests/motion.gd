extends SceneTree
const Light=preload("res://actors/motion_light.gd")
const Actor=preload("res://actors/actor.gd")
var errors:=0
var checks:=0

func test(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	push_error(label)
	errors+=1

func _initialize()->void:call_deferred("run")

func run()->void:
	var player:=Actor.new()
	root.add_child(player)
	player.setup("hero",Vector3.ZERO)
	var light:=player.light
	var sheet:=Light.SHEET.get_image()
	var seen:={}
	for i in 3:
		for row in 8:
			var aim:=Vector2(sin(row*PI/4.),cos(row*PI/4.))
			player.play_pose(i,aim)
			test(not light.blade.visible,"no light during draw")
			for frame in range(4,13):
				player.clip_age=(frame+.1)*player.Poses.TIMING[i]/16.
				player.pose_tick(0.)
				var area:=Rect2i(light.blade.region_rect)
				test(light.blade.visible and not seen.has(area) and Rect2i(Vector2i.ZERO,sheet.get_size()).encloses(area),"sheet bounds and unique cells")
				test(sheet.get_region(area).get_used_rect().has_area(),"visible light")
				seen[area]=true
			player.play_pose(5,aim)
			test(not light.blade.visible,"guard interrupts the arc")
	player.play_pose(4,Vector2.RIGHT)
	for i in 8:
		player.position.x+=.2
		player.pose_tick(1./60.)
		light.step(player,1./60.)
	test(light.after.size()==3 and light.after[0].visible and light.after[2].visible,"three echoes")
	test(light.after[2].global_position.x<light.after[0].global_position.x,"echoes stay in world space")
	player.pose_tick(.3)
	light.step(player,.3)
	test(not light.after[0].visible and not light.after[2].visible,"no stale echo")
	print("MOTION / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
