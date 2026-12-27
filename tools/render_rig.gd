extends SceneTree


func _initialize() -> void:
	call_deferred("bake")


func bake() -> void:
	var stage := SubViewport.new()
	stage.size = Vector2i(2600, 1024)
	stage.transparent_bg = true
	stage.disable_3d = true
	stage.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(stage)
	var rig := preload("res://tools/rig.gd").new()
	stage.add_child(rig)
	await process_frame
	await RenderingServer.frame_post_draw
	var img := stage.get_texture().get_image()
	var status := img.save_png("res://assets/pilot_steps.png")
	quit(status)
