extends RefCounted
## A single point-sampled quad per rig. Frames share the same planted foot.
const Layout=preload("res://actors/kinetics.gd")
const SHEETS=[preload("res://assets/giants.png"),preload("res://assets/airborne.png"),preload("res://assets/river.png")]

static func make(parent:Node3D,kind:String,width:float)->Sprite3D:
	var sprite:=Sprite3D.new()
	parent.add_child(sprite)
	bind(sprite,kind,width)
	return sprite

static func bind(s:Sprite3D,kind:String,width:float)->void:
	var k:=Layout.IDS.find(kind)
	var group:=int(k/3)
	s.name=kind+"_rig"
	s.set_meta("kinetic",k)
	s.set_meta("width",width)
	s.texture=SHEETS[group]
	s.region_enabled=true
	s.region_rect=Layout.tile(k,0,0)
	s.pixel_size=width*Layout.WIDTH/(Layout.SIZE[group]*Layout.SPAN[k])
	s.offset.y=(Layout.FEET[k]-125.)*Layout.SIZE[group]/Layout.WIDTH
	s.rotation_degrees.x=-32.
	s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	s.alpha_scissor_threshold=.57
	s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.material_override=ShaderMaterial.new()
	s.material_override.shader=preload("res://actors/spark.gdshader")
	s.material_override.set_shader_parameter("sheet",s.texture)

static func set_frame(s:Sprite3D,mode:int,progress:float)->void:
	var frame:=clampi(floori(progress*16.),0,15)
	var next:=Layout.tile(s.get_meta("kinetic"),mode,frame)
	if next!=s.region_rect:s.region_rect=next

static func enemy(mon:Dictionary,dt:float)->void:
	var s:Sprite3D=mon.sprite
	mon.release=maxf(0.,mon.release-dt)
	if mon.primed and mon.windup<=0.:mon.release=.38
	mon.primed=mon.windup>0.
	var pulse:float=mon.phase_time*{"ram":1.85,"moth":3.18,"oracle":.97,"jelly":1.14,"guardian":1.05}.get(mon.id,1.31)
	if mon.hit>0. and mon.windup<=0. and mon.release<=0.:
		set_frame(s,Layout.Mode.STAGGER,1.-mon.hit/.17)
	elif mon.windup>0.:
		set_frame(s,Layout.Mode.PREPARE,1.-mon.windup/maxf(.001,mon.period))
	elif mon.release>0.:
		set_frame(s,Layout.Mode.ATTACK,1.-mon.release/.38)
	else:
		set_frame(s,Layout.Mode.STEP,fposmod(pulse,1.))
	s.material_override.set_shader_parameter("flash",clampf((mon.hit-.047)*5.4,0.,.63))
	if mon.hue!=Color.WHITE and mon.hit<=0. and mon.windup<=0.:s.modulate=mon.hue

static func sentry(actor,ai)->void:
	var s:Sprite3D=actor.sprite
	if ai.mode==ai.Mode.LOCK:set_frame(s,Layout.Mode.PREPARE,1.-ai.timer/ai.WINDUP)
	elif ai.mode==ai.Mode.CHARGE:set_frame(s,Layout.Mode.ATTACK,1.-ai.timer/ai.TRAVEL)
	elif ai.repelled and ai.timer>ai.RECOVER-.4:set_frame(s,Layout.Mode.STAGGER,(ai.RECOVER-ai.timer)/.4)
	elif actor.flash>0.:set_frame(s,Layout.Mode.STAGGER,1.-actor.flash/.17)
	else:set_frame(s,Layout.Mode.STEP,fposmod(actor.age,1.))
	s.material_override.set_shader_parameter("flash",clampf((actor.flash-.04)*4.,0.,.6))

