extends RefCounted
## Short-lived footprints and droplets use the walkable deck, not the camera.
## The pool is owned by the current scene. No frame history enters the save.
const LIMIT:=16
const BOOT:=[
	".111.",
	"12222",
	"13332",
	"12222",
	"13332",
	".122.",
	".....",
	".122.",
	".133.",
	".122."]
const HUES:=[Color.TRANSPARENT,Color("0d28358a"),Color("051725ab"),Color("6ca0a19c")]
var marks:Array[Sprite3D]=[]
var age:=PackedFloat32Array()
var frames:Array[Texture2D]=[]
var boot:Texture2D
var cursor:=0
var left:=false
var enabled:=false
var rain:=0.

func prepare(g)->void:
	enabled=g.journey.zone=="pump"
	marks.clear()
	cursor=0
	left=false
	rain=0.
	if not enabled:return
	if not boot:
		var im:=Image.create(5,10,false,Image.FORMAT_RGBA8)
		for y in 10:
			for x in 5:im.set_pixel(x,y,HUES[int(BOOT[y][x])])
		boot=ImageTexture.create_from_image(im)
		for i in 7:frames.append(spray(i))
	age.resize(LIMIT)
	age.fill(0.)
	for i in LIMIT:
		var patch:=Sprite3D.new()
		patch.rotation_degrees.x=-90.
		patch.layers=2
		patch.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		patch.shaded=false
		patch.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		patch.hide()
		g.site.add_child(patch)
		marks.append(patch)


static func spray(frame:int)->Texture2D:
	var tex:=Image.create(33,33,false,Image.FORMAT_RGBA8)
	var life:=float(frame)/7.
	for i in 8:
		var d:=Vector2.from_angle(i*2.4)
		var dist:float=2.+life*(11.+(i%3)*2.)
		var at:=Vector2i((Vector2(16,16)+d*dist).round())
		tex.set_pixelv(at,Color("bdf7f4"))
		tex.set_pixelv(at+Vector2i(1,0),Color("73c3df"))
		if i%2==0:tex.set_pixelv(at+Vector2i(0,1),Color("4c9eac"))
	return ImageTexture.create_from_image(tex)


func stamp(g,spot:Vector3,drops:bool,direction:=Vector2.UP)->void:
	if not enabled or not g.site.can_stand(spot):return
	var ground:Vector3=g.site.ground(spot)
	if absf(ground.y-spot.y)>.05:return
	var patch:=marks[cursor]
	patch.position=ground+Vector3.UP*.006
	patch.rotation=Vector3(-PI*.5,-direction.angle()-PI*.5,0.)
	patch.texture=frames[0] if drops else boot
	patch.pixel_size=.024 if drops else .027
	patch.modulate=Color(1.,1.,1.,.73)
	age[cursor]=.34 if drops else 3.25
	patch.show()
	cursor=(cursor+1)%LIMIT


func tread(g,travel:Vector3)->void:
	if not enabled or travel.length_squared()<.000001:return
	var p:Vector3=g.hero.position
	var soaked:bool=g.journey.shift.soak>43.
	var rain_here:bool=rain>.16 and not g.journey.field.safe
	var floodway:bool=g.Site.Intake.floodway(Vector2(p.x,p.z))
	if not (soaked or rain_here or floodway):return
	var heading:=Vector2(travel.x,travel.z).normalized()
	var boot_at:=p+Vector3(-heading.y,0.,heading.x)*(.095 if left else -.095)
	left=not left
	stamp(g,boot_at,false,heading)
	if rain_here or floodway:stamp(g,boot_at,true)


func tick(g,dt:float)->void:
	if not enabled:return
	rain=[.58,1.,0.,.28][g.journey.field.weather()]
	for i in LIMIT:
		if age[i]<=0.:continue
		var mark:=marks[i]
		age[i]=maxf(0.,age[i]-dt)
		if age[i]<=0.:
			mark.hide()
			continue
		if mark.texture==boot:
			mark.modulate.a=.82*smoothstep(0.,2.9,age[i])
		else:
			mark.texture=frames[clampi(floori((1.-age[i]/.34)*7.),0,6)]
			mark.modulate.a=.76*smoothstep(0.,.26,age[i])
