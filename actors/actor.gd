extends Node3D
## Anchor every pose at the soles. Atlas regions are hand-aligned; row 2 has wider strides.
const PILOT = preload("res://assets/pilot.png")
const CREW = preload("res://assets/friends.png")
const Props = preload("res://world/props.gd")
const WALK = preload("res://assets/walk.png")
# Feet travel 39 atlas pixels in half a cycle. The world-space stride matches that travel.
const CELL:=Vector2(68.,104.)
const LOCALS = preload("res://assets/residents.png")
const VISITORS=preload("res://assets/visitors.png")
const CRAFTERS=preload("res://assets/crafters.png")
const TOWN={"clock":Rect2(8,0,580,1243),"eve":Rect2(645,0,558,1243),
	"mia":Rect2(510,0,457,1019),"courier":Rect2(70,0,421,1019),"singer":Rect2(1009,0,459,1019),"lin":Rect2(55,220,370,803),"su":Rect2(481,2,464,1021),"captain":Rect2(972,0,544,1022)}
const NPC = {"aya":Rect2(78,0,440,1010),"pilot":Rect2(552,0,480,1010),"ahe":Rect2(1048,0,416,1010)}
var kind: String
var sprite: Sprite3D
var age:=0.
var step_phase:=0.
var face:=Vector2(1,1).normalized()
var happy:=0.
var flash:=0.
var moving:=false
var height:=1.40

func setup(who:String,spot:Vector3) -> void:
	kind=who
	position=spot
	sprite=Sprite3D.new()
	sprite.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold=.61
	sprite.rotation_degrees.x=-32
	sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.region_enabled=true
	add_child(sprite)
	if kind=="hero":
		sprite.texture=WALK
		sprite.pixel_size=height/85.
		sprite.texture_filter=BaseMaterial3D.TEXTURE_FILTER_LINEAR
		sprite.offset.y=40
		_pose(0)
	elif kind in TOWN:
		sprite.texture=sheet(kind)
		sprite.region_rect=TOWN[kind]
		sprite.offset.y=sprite.region_rect.size.y*.472
		height={"lin":.91,"su":1.25,"captain":1.51,"clock":1.21,"eve":1.24}.get(kind,1.43)
		sprite.pixel_size=height/(sprite.region_rect.size.y-42.)
		Props.cutout(sprite,sprite.texture)
	elif kind in NPC:
		sprite.texture=CREW
		sprite.region_rect=NPC[kind]
		sprite.offset.y=488
		height=1.40 if kind!="ahe" else 1.35
		sprite.pixel_size=height/990.
	else:
		sprite.texture=Props.ATLAS
		sprite.region_rect=Props.FRAMES[kind]
		Props.cutout(sprite,Props.ATLAS)
		sprite.offset.y=203.
		sprite.pixel_size=.0015 if kind=="cat" else .0032
		height=.68 if kind=="cat" else 1.64
		_small_frame(0)
	_shadow()

func _shadow() -> void:
	var shade:=MeshInstance3D.new()
	var disc:=PlaneMesh.new()
	disc.size=Vector2(1.18,.72) if kind!="cat" else Vector2(.82,.48)
	shade.mesh=disc
	var material:=ShaderMaterial.new()
	material.shader=preload("res://actors/shadow.gdshader")
	material.render_priority=-4
	shade.material_override=material
	shade.position=Vector3(-.06,.043,0)
	add_child(shade)

func _small_frame(frame:int) -> void:
	if kind=="cat":
		sprite.position.y=.024 + (.096*absf(sin(age*8.)) if happy>0 else frame*.001)

func _pose(idx:int)->void:
	var row:=posmod(roundi(atan2(face.x,face.y)*4./PI),8)
	sprite.region_rect=Rect2(CELL*Vector2(idx,row),CELL)

func advance_step(distance:float)->void:
	moving=distance>.0001
	if moving:step_phase=fposmod(step_phase+distance/(78.*sprite.pixel_size),1.)

func _process(dt:float) -> void:
	age+=dt
	happy=maxf(0.,happy-dt)
	flash=maxf(0.,flash-dt)
	sprite.modulate=Color(1.8,1.,.68) if flash>0 else Color.WHITE
	if kind in ["cat","drone"]:
		_small_frame(int(age*6.)%8)
		if kind=="drone": sprite.position.y=.23+sin(age*4.)*.09
	elif kind=="hero":
		_pose(1+int(step_phase*16.) if moving else 0)
		sprite.position.y=.014 if moving else .014+.012*sin(age*3.3)
	else:
		sprite.position.y=.02+.013*sin(age*2.8+position.x)

static func sheet(who:String)->Texture2D:
	if who in ["mia","courier","singer"]:return VISITORS
	if who in ["clock","eve"]:return CRAFTERS
	return LOCALS
