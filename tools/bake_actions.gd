extends SceneTree
## Run in a graphics session with --script res://tools/bake_actions.gd.
func _initialize()->void:call_deferred("bake")
func bake()->void:
	for i in range(2):
		var stage:=SubViewport.new()
		stage.size=Vector2i(4032,4000)
		stage.transparent_bg=true
		stage.disable_3d=true
		stage.render_target_update_mode=SubViewport.UPDATE_ONCE
		root.add_child(stage)
		var rig:=preload("res://tools/action_rig.gd").new()
		rig.sheet_index=i
		stage.add_child(rig)
		await process_frame
		await RenderingServer.frame_post_draw
		var path:String="res://assets/"+["pilot_weapons","pilot_states"][i]+".png"
		var img:=stage.get_texture().get_image()
		if img.save_png(path)!=OK:
			quit(1)
			return
		print("Baked ",path," ",img.get_used_rect())
		stage.queue_free()
		await process_frame
	quit()
