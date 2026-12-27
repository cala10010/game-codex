extends RefCounted
## Remains are outside the active site's lifetime. The simulation can remove
## the target and rebuild a repaired area without cancelling the final pose.
const Puppet=preload("res://actors/puppet.gd")
const Props=preload("res://world/props.gd")
var items:=[]

func clear()->void:
	for e in items:
		if is_instance_valid(e.node):e.node.queue_free()
	items.clear()

func end_pose(g,source:Sprite3D,at:Vector3,peace:=false)->void:
	if not source.has_meta("kinetic"):return
	var id:String=Puppet.Layout.IDS[source.get_meta("kinetic")]
	var width:float=source.get_meta("width")
	var body:=Node3D.new()
	g.add_child(body)
	body.position=at
	var s:=Puppet.make(body,id,width)
	s.flip_h=source.flip_h
	s.scale=source.scale
	s.position.y=source.position.y
	s.material_override.set_shader_parameter("release",peace)
	Props.shade(body,Vector3.ZERO,width,.5)
	items.append({"node":body,"sprite":s,"age":0.,"lift":s.position.y,"width":width,
		"peace":peace,"span":1.19 if width>2. else .76})
	g.audio.foley("clang" if peace else "break",.72 if width>2. else 1.07,-12.)

func update(dt:float)->void:
	for i in range(items.size()-1,-1,-1):
		var e:Dictionary=items[i]
		e.age+=dt
		var f:float=e.age/e.span
		if f>=1.:
			e.node.queue_free()
			items.remove_at(i)
			continue
		var sprite:Sprite3D=e.sprite
		if e.peace:
			Puppet.set_frame(sprite,0,f)
			sprite.position.y=e.lift+smoothstep(.1,.93,f)*.89
		else:
			Puppet.set_frame(sprite,4,f*1.48)
			sprite.position.y=lerpf(e.lift,0.,smoothstep(.06,.49,f))
		var mat:ShaderMaterial=sprite.material_override
		mat.set_shader_parameter("flash",maxf(.0,.71-5.*f))
		mat.set_shader_parameter("vanish",smoothstep(.42,.94,f))

func draw(h)->void:
	for e in items:
		var f:float=e.age/e.span
		var base:Vector2=h._pos(e.node.position)
		var size:float=h.camera_scale()*minf(2.43,e.width)
		var col:Color=h.ICE if e.peace else Color("ffac55")
		var fade:=1.-smoothstep(.46,1.,f)
		# A brief spray settles outward from the shattered casing.
		if not e.peace and f>.24 and f<.72:
			var u:=smoothstep(.24,.72,f)
			for j in 9:
				var dir:=Vector2.from_angle(j*2.4)*Vector2(1.,.53)
				var tip:Vector2=base+dir*size*(.2+(.32+.14*(j%3))*u)
				h.draw_rect(Rect2(tip.round(),Vector2(3+j%4,2)),Color(col,1.-u))
		for i in range(18):
			var a:=i*2.39996
			var dt:=maxf(.0,f-fmod(.46*i,.31))
			if dt<=0.:continue
			var v:=Vector2(cos(a),sin(a)*.46)
			var travel:=v*dt*(.35+float(i%6)*.16)
			var y:float=dt*1.3 if e.peace else (.28+dt*(1.27+i%4*.22)-dt*dt*2.32)
			var p:Vector2=base+size*(travel+Vector2.UP*maxf(.0,y))
			var side:=maxf(1.,size*.026*fade)
			h.draw_rect(Rect2(p.round(),Vector2.ONE*ceilf(side)),Color(h.PEARL if i%4==0 else col,fade))
