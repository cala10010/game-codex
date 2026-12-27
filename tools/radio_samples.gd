extends SceneTree
## Input for tools/mix_radio.sh. Never synthesize the long clips at runtime.
func _initialize()->void:
	var folder:=OS.get_environment("RADIO_MIX")
	if folder.is_empty():
		quit(1)
		return
	for sound in ["supper","rain","radio","relay","croak","bowl","splash","paper"]:
		var source=preload("res://core/foley.gd")
		var file:=FileAccess.open(folder.path_join(sound+".raw"),FileAccess.WRITE)
		file.store_buffer(source.make(sound))
		file.close()
	quit()
