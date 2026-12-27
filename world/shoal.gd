extends RefCounted
## A small school under the settling tank and glow-worms along the footbridge.
## Both follow simulation time, including pauses. No random particles in the HUD.
const FIN:=[
	"         oor        ",
	"o     rrrooowoo     ",
	"or  rrooowwwwyoor   ",
	" yooyywwyooooyxwo   ",
	"  orrooooooroyyyoor ",
	" yr  roorrryywwyr   ",
	"o       rrwyyr      ",
	"           ro       "]
const DYE:={"o":"fc7236","r":"a5332d","w":"ffeece","x":"22263c","y":"ffb84d"}
const CENTRE:=Vector3(0.,1.248,-11.06)
const BANKS:=[Vector3(-2.94,-.71,17.84),Vector3(3.21,-.34,13.12),Vector3(5.68,-.17,12.41),Vector3(-9.71,-.48,12.76)]
var poses:=[]
var school:=[]
var lights:=[]
var startle:=0.
var clock:=0.


func pose(beat:int)->Texture2D:
	var im:=Image.create(22,12,false,Image.FORMAT_RGBA8)
	for row in range(FIN.size()):
		for col in range(FIN[row].length()):
			var code:String=FIN[row][col]
			if code==" ":continue
			var beat_offset:=roundi(beat*maxf(0.,1.-col*.11)*2.)
			im.set_pixel(col+1,row+2+beat_offset,Color(DYE[code]))
	return ImageTexture.create_from_image(im)


func load_area(g)->void:
	school.clear()
	lights.clear()
	startle=0.
	clock=0.
	if g.journey.zone!="pump":return
	if poses.is_empty():
		for beat in [0,1,0,-1]:poses.append(pose(beat))
	for i in range(5):
		var s:=Sprite3D.new()
		s.rotation_degrees.x=-90.
		s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
		s.texture=poses[0]
		s.pixel_size=.027 if i<3 else .019
		s.modulate=Color("fffbd5db") if i%2==0 else Color("ffce9dc9")
		g.site.add_child(s)
		school.append(s)
	for i in range(12):
		var sp:=MeshInstance3D.new()
		var disk:=QuadMesh.new()
		disk.size=Vector2(.54,.54)
		sp.mesh=disk
		var mat:=ShaderMaterial.new()
		mat.shader=preload("res://world/lantern_bug.gdshader")
		sp.material_override=mat
		sp.rotation_degrees.x=-32.
		g.site.add_child(sp)
		lights.append(sp)


func update(g,dt:float)->void:
	if school.is_empty():return
	var hero:Vector3=g.hero.position
	var f=g.journey.field
	clock+=dt
	var shy:bool=g.hero.moving and absf(hero.z-CENTRE.z)<2.04 and absf(hero.x)<3.6
	startle=move_toward(startle,1. if shy else 0.,dt*(1.72 if shy else .46))
	for i in range(school.size()):
		var s:Sprite3D=school[i]
		var phase:=clock*(.41+.042*i)+i*2.07
		var x:float=2.31*sin(phase)+.13*sin(phase*3.)
		var z:float=.51*cos(phase*2.+i)+.073*sin(phase*4.)
		var offset:=Vector2(x,z)-Vector2(hero.x,hero.z-CENTRE.z)
		var escape:=offset.normalized()*startle*.86
		var old:=s.position.x
		s.position=CENTRE+Vector3(clampf(x+escape.x,-2.7,2.7),.001*i,clampf(z+escape.y,-.72,.72))
		if absf(s.position.x-old)>.0002:s.flip_h=s.position.x<old
		s.texture=poses[(int(clock*9.+startle*4.)+i)%4]
		s.scale.x=.79+.21*absf(cos(phase))
		s.scale.y=1.+.1*sin(clock*3.6+i)
	var dim:float=(1.-f.sunlight())*(.15 if f.weather()==1 else 1.)
	for i in range(lights.size()):
		var sp:MeshInstance3D=lights[i]
		sp.visible=dim>.055 and hero.z>1.
		if not sp.visible:continue
		var t:=clock*(.64+.042*i)+i*8.98
		var p:Vector3=BANKS[i%4]+Vector3(sin(t)*1.24,.33*sin(t*1.38),cos(.78*t)*.66)
		var distance:=p.distance_to(hero)
		if distance<1.39:p+=Vector3.UP*(1.39-distance)*.53
		sp.position=p
		var glint:=smoothstep(-.81,.96,sin(t*2.1))
		sp.material_override.set_shader_parameter("intensity",dim*(.22+.77*glint))
