extends Node3D
## Local lights belong to the main camera only. Steps stay planted on the
## actual A* cells as the player walks. No paths are computed in idle scenes.
const Scale=preload("res://world/scale.gd")
const Intake=preload("res://world/intake.gd")
const MARKS:=7
const STRIDE:=1.02
const GLINT:=[
	"....1....",
	"...121...",
	"...131...",
	".1123211.",
	"123343321",
	".1123211.",
	"...131...",
	"...121...",
	"....1...."
]
const PALETTE:=[Color.TRANSPARENT,Color("482b1dbf"),Color("c96e26"),Color("ffcf61"),Color("ffffdf")]
var sparks:Array[Sprite3D]=[]
var target:=""
var remaining:=0.
var route:=PackedVector2Array()
var distance:=PackedFloat32Array()
var cursor:=0
var revision:=-1
var destination:=Vector2.INF
var start:=Vector2.INF
var last_place:=Vector2.INF
var last_step:=-1
const CROSS_TIME:=4.7/2.22+.28
var waiting:=false

func _ready()->void:
	visible=false
	var img:=Image.create_empty(9,9,false,Image.FORMAT_RGBA8)
	for y in range(9):
		for x in range(9):img.set_pixel(x,y,PALETTE[int(GLINT[y][x])])
	var texture:=ImageTexture.create_from_image(img)
	for i in MARKS:
		var star:=Sprite3D.new()
		star.texture=texture
		star.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		star.layers=2
		star.rotation_degrees.x=-Scale.PITCH
		star.pixel_size=.024
		star.shaded=false
		star.visible=false
		add_child(star)
		sparks.append(star)


func _process(_dt:float)->void:
	var g=get_parent()
	visible=target!="" and remaining>.6 and g.panel=="" and not g.cinematic and g.settings.values[5]==1


func clear()->void:
	visible=false
	target=""
	remaining=0.
	waiting=false
	last_step=-1


func recalculate(g,id:String,from:Vector2,to:Vector2)->void:
	var path=g.menu.path
	path.ensure(g)
	# Closing the survey on a different preview must not change the active pin.
	if path.destination!=id or path.points.is_empty() or path.points[0]!=from or (id==target and to!=destination):
		path.preview(g,id)
	target=id
	destination=to
	start=from
	route=path.points
	revision=path.revision
	distance.resize(route.size())
	cursor=0
	last_step=-1
	remaining=0.
	if route.size()<2:return
	distance[0]=0.
	for i in range(1,route.size()):
		distance[i]=distance[i-1]+route[i-1].distance_to(route[i])
	remaining=distance[-1]


func follow(g,errand:String)->void:
	var id:String=g.target_id
	if g.journey.zone not in g.survey.AREAS or id=="" or id not in g.poi or id==g.nearby or g.watch.active or id not in [g.menu.focus,g.tracker.waypoint,errand]:
		if target!="":clear()
		return
	if g.panel!="":return
	var pos:=Vector2(g.hero.position.x,g.hero.position.z)
	var to:=Vector2(g.poi[id].x,g.poi[id].z)
	var path=g.menu.path
	if target!=id or revision!=path.revision or path.site_id!=g.site.get_instance_id() or destination.distance_to(to)>.54:
		recalculate(g,id,pos,to)
	elif route.size()<2:
		if start.distance_to(pos)<.36:return
		recalculate(g,id,pos,to)
	elif pos!=last_place:
		var best:=INF
		var pick:=cursor
		for i in range(maxi(0,cursor-6),mini(route.size(),cursor+12)):
			var d:=route[i].distance_squared_to(pos)
			if d<best:
				best=d
				pick=i
		if best>.55:recalculate(g,id,pos,to)
		else:cursor=pick
	last_place=pos
	if route.size()<2:return
	remaining=distance[-1]-distance[cursor]+pos.distance_to(route[cursor])
	var t:=int(g.anim_time*12.)
	if last_step==t:return
	last_step=t
	waiting=false
	var index:=cursor
	var ahead:=distance[cursor]+.76
	var mark:=ceili(ahead/STRIDE)
	# A walker needs over two seconds to clear both gates. Do not cue
	# another crossing right before the machine sounds its warning.
	var before:bool=g.journey.zone=="pump" and g.flood>6.-CROSS_TIME and not Intake.floodway(pos)
	for i in MARKS:
		var star:=sparks[i]
		var next:float=(mark+i)*STRIDE
		while index<route.size()-1 and distance[index]<next:index+=1
		star.visible=next<distance[-1]-.15
		if not star.visible:continue
		var point:=route[index]
		if before and Intake.floodway(point):
			star.visible=false
			waiting=true
			continue
		if waiting:
			star.visible=false
			continue
		star.position=g.at(point)+Vector3.UP*.17
		var pulse:=pow(maxf(0.,cos(t*.38-(mark+i)*.96)),3.)
		star.pixel_size=(.021+.008*pulse)*clampf(g.camera.size/10.,.72,1.13)
		star.modulate=Color.WHITE
		star.modulate.a=(.59+.41*pulse)*(1.-smoothstep(4.,7.,i))
