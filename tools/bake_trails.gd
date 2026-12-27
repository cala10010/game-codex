extends SceneTree
## Offline. Run with --script res://tools/bake_trails.gd using a graphics
## driver. No copies of the character art are baked into the light atlas.
const P=preload("res://actors/poses.gd")
const RIG=preload("res://tools/action_rig.gd")
const CELL:=Vector2i(192,192)
const CENTER:=Vector2(96,146)
const COUNT:=9
var strokes:=Image.create_empty(CELL.x*COUNT*2,CELL.y*12,false,Image.FORMAT_RGBA8)
var points:=PackedVector2Array()
var frames:=0

func _initialize()->void:call_deferred("bake")

func bake()->void:
	var stage:=SubViewport.new()
	stage.size=Vector2i(32,32)
	stage.render_target_update_mode=SubViewport.UPDATE_ONCE
	root.add_child(stage)
	var rig:=RIG.new()
	rig.blade_frame.connect(ribbon)
	stage.add_child(rig)
	await process_frame
	await RenderingServer.frame_post_draw
	print("Blade frames ",frames," bounds ",strokes.get_used_rect())
	if frames!=3*8*P.FRAMES or strokes.get_used_rect().end.x<=17*CELL.x:
		push_error("Missing blade frames")
		quit(1)
		return
	quit(int(strokes.save_png("res://assets/swordlight.png")!=OK))

func stamp(tile:Vector2i,point:Vector2,b:int,alpha:float)->void:
	var p:=Vector2i((point+CENTER).round())
	if p.x<1 or p.x>=191 or p.y<1 or p.y>=191:return
	p+=tile
	var light:=Color.WHITE
	light.a=alpha
	if strokes.get_pixelv(p).a<alpha:strokes.set_pixelv(p,light)
	if b==0:return
	for d in [Vector2i.RIGHT,Vector2i.DOWN,Vector2i.ONE]:
		if strokes.get_pixelv(p+d).a<alpha:strokes.set_pixelv(p+d,light)

func ribbon(index:int,row:int,tick:int,hilt:Vector2,edge:Vector2)->void:
	frames+=1
	if tick==0:points.clear()
	points.append(hilt)
	points.append(edge)
	if tick<4 or tick>12:return
	var tile:=Vector2i((tick-4+row%2*COUNT)*CELL.x,(index*4+int(row/2))*CELL.y)
	var fade:=1.-smoothstep(9.,14.5,tick)
	# Sweep over the last four poses. The tip leaves two hot strands,
	# the fuller a transparent fan, the grip no light at all.
	for j in range(maxi(3,tick-4),mini(tick,9)):
		var prev:=points[j*2+1]
		var now:=points[j*2+3]
		var steps:=ceili(prev.distance_to(now)*1.8)
		for n in steps:
			var t:=float(n)/steps
			var age:=clampf((tick-j-t)/4.,0.,1.)
			var grip:=points[j*2].lerp(points[j*2+2],t)
			var tip:=prev.cubic_interpolate(now,points[j*2-1],points[mini(tick,j+2)*2+1],t)
			var alpha:=fade*(1.-age*.83)
			for i in range(20,53):
				var reach:=float(i)/50.
				if reach<.41+age*.51:continue
				var power:=.23
				if i>45:power=.94
				elif i>=43:power=.55
				elif i in [36,37]:power=.45
				stamp(tile,grip.lerp(tip,reach),1,alpha*power)
			if age<.62:
				stamp(tile,grip.lerp(tip,1.143),1,.68*alpha)
				if index==2:stamp(tile,grip.lerp(tip,1.24),0,.72*alpha)
