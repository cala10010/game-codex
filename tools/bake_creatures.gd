extends SceneTree
const Layout=preload("res://actors/kinetics.gd")
func _initialize()->void:call_deferred("bake")
func bake()->void:
	for i in range(3):
		var stage:=SubViewport.new()
		stage.size=Vector2i(16,15)*Layout.SIZE[i]
		stage.transparent_bg=true
		stage.disable_3d=true
		stage.render_target_update_mode=SubViewport.UPDATE_ONCE
		root.add_child(stage)
		var rig:=preload("res://tools/creature_rig.gd").new()
		rig.atlas=i
		stage.add_child(rig)
		await process_frame
		await RenderingServer.frame_post_draw
		var data:=stage.get_texture().get_image()
		if data.save_png(Layout.FILES[i])!=OK:quit(1)
		print("Baked ",Layout.FILES[i]," ",data.get_used_rect())
		stage.queue_free()
		await process_frame
	quit()
