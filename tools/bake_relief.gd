extends SceneTree
## Rebuild tangent-space detail from the two original painted atlases.
## Run with Godot --headless --script res://tools/bake_relief.gd
func _initialize()->void:
	for page in ["fixtures","port"]:
		var img:=Image.load_from_file("res://assets/"+page+".png")
		var size:=img.get_size()/3
		var heights:=Image.create(size.x,size.y,false,Image.FORMAT_RF)
		for y in size.y:
			for x in size.x:
				var sum:=0.
				var count:=0
				for j in 3:
					for i in 3:
						var c:=img.get_pixel(x*3+i,y*3+j)
						if c.a<.6 or minf(c.r,c.b)-c.g>.23:continue
						sum+=c.get_luminance()
						count+=1
				heights.set_pixel(x,y,Color(sum/count if count>4 else -1.,0,0))
		var relief:=Image.create(size.x,size.y,false,Image.FORMAT_RGB8)
		relief.fill(Color(.5,.5,1.))
		for y in range(2,size.y-2):
			for x in range(2,size.x-2):
				var h:=heights.get_pixel(x,y).r
				if h<0.:continue
				var slope:=Vector3(0,0,1)
				for dir in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					for step in [1,2]:
						var sample:=heights.get_pixel(x+dir.x*step,y+dir.y*step).r
						if sample>=0.:
							slope+=Vector3(-dir.x,dir.y,0)*clampf(sample-h,-.32,.32)*(.86 if step==1 else .48)
				var n:=slope.normalized()*.5+Vector3.ONE*.5
				relief.set_pixel(x,y,Color(n.x,n.y,n.z))
		if relief.save_png("res://assets/"+page+"_relief.png")!=OK:
			quit(1)
			return
	quit()
