extends RefCounted
## A wind-up model on the upper deck. Only the two quest states persist.
## The toy coasts when wound, the rest of the world can stay paused.
const ATLAS=preload("res://assets/keepsakes.png")
const Props=preload("res://world/props.gd")
const Scale=preload("res://world/scale.gd")
const WIND:=6.4
var toys:Array[Sprite3D]=[]
var center:=Vector3.ZERO
var phase:=.64
var coasting:=0.
var time:=0.
var turns:=0

static func tile(i:int)->Rect2:
	return Rect2(i*24,0,24,24)

func build(h,q)->void:
	var model:Sprite3D=h.landmarks["star_model"]
	center=model.position+Vector3.UP*1.87
	for i in 2:
		var toy:=Sprite3D.new()
		toy.name="PaperSkiff" if i==0 else "CaptainRabbit"
		toy.texture=ATLAS
		toy.region_enabled=true
		toy.region_rect=tile(i)
		toy.rotation_degrees.x=-Scale.PITCH
		toy.pixel_size=.022 if i==0 else .018
		Props.cutout(toy,ATLAS)
		toy.material_override.set_shader_parameter("clean_alpha",true)
		h.add_child(toy)
		toys.append(toy)
	sync(q)
	step(0.)

func sync(q)->void:
	toys[0].visible=q.boat==3
	toys[1].visible=q.rocket==3

func wind(q)->void:
	sync(q)
	turns+=1
	coasting=WIND

func step(dt:float)->bool:
	var before:=phase
	var t:=minf(dt,coasting)
	# Integral of a linear spring slowdown. One extra revolution per wind.
	phase=fposmod(phase+dt*.18+TAU*t*(2.*coasting-t)/(WIND*WIND),TAU)
	coasting-=t
	time+=dt
	for i in 2:
		var angle:=phase+i*PI
		var sprite:=toys[i]
		var arm:=Vector3(1.02*cos(angle),.19*sin(2.*angle)+.074*sin(2.72*time+i),.75*sin(angle))
		sprite.modulate=Color("87b1c2").lerp(Color("ffe2b1"),.5+.5*sin(angle))
		sprite.position=center+arm+Vector3.UP*(.27 if i==1 else 0.)
		sprite.rotation.z=.069*sin(time*3.1+i)+.11*cos(angle)
	return before<PI*1.5 and phase>=PI*1.5 and coasting>0. and toys[0].visible and toys[1].visible
