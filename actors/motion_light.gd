extends Node3D
## The 3D actor already uses the camera plane. Draw light on a second plane
## just behind the blade so the character naturally masks the inner fan.
const SHEET=preload("res://assets/swordlight.png")
const SHADES:={"ember":Color("ff9945"),"leech":Color("b9ff8d"),"wave":Color("55caff")}
var blade:=Sprite3D.new()
var after:Array[Sprite3D]=[]
var last:=Vector3.ZERO
var remaining:=0.

func copy_plane(src:Sprite3D,layer:Sprite3D,depth:float)->void:
	layer.region_enabled=true
	layer.rotation=src.rotation
	layer.position=-src.basis.z*depth
	layer.pixel_size=src.pixel_size
	layer.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	layer.layers=2
	layer.shaded=false
	layer.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	layer.hide()
	add_child(layer)

func prepare(src:Sprite3D)->void:
	copy_plane(src,blade,.022)
	blade.texture=SHEET
	blade.offset.y=50.
	for i in 3:
		var ghost:=Sprite3D.new()
		copy_plane(src,ghost,.048+.012*i)
		after.append(ghost)

func pose(index:int,row:int,tick:int)->void:
	blade.visible=index>=0 and index<3 and tick>=4 and tick<=12
	if blade.visible:
		blade.region_rect=Rect2((tick-4+row%2*9)*192,(index*4+int(row/2))*192,192,192)

func steel(kind:String)->void:
	blade.modulate=SHADES.get(kind,Color("8cfbff"))

func step(hero,dt:float)->void:
	remaining=maxf(0.,remaining-dt)
	var dash:bool=hero.clip_index==4 and hero.clip_age<.18
	if dash and (hero.position.distance_to(last)>.34 or remaining<=0.):
		var ghost:=after.pop_back() as Sprite3D
		after.push_front(ghost)
		ghost.texture=hero.sprite.texture
		ghost.region_rect=hero.sprite.region_rect
		ghost.offset=hero.sprite.offset
		ghost.top_level=true
		ghost.global_transform=hero.sprite.global_transform
		ghost.global_position-=ghost.basis.z*.045
		ghost.show()
		last=hero.position
		remaining=.112
	for i in after.size():
		var ghost:=after[i]
		if not ghost.visible:continue
		var opacity:float=remaining/.112*(.43-.12*i)
		if opacity<=.01 or hero.clip_index in [6,7]:ghost.hide()
		else:ghost.modulate=Color(.42,.91,1.,opacity)
