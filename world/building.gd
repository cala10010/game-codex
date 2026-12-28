extends RefCounted
## The art atlas supplies the shop front. Eaves and roofs sit behind its
## sign and chimney, within the footprint already reserved by the site.
static func build(h,face:Sprite3D,id:String,depth:float)->void:
	var width:=face.region_rect.size.x*face.pixel_size
	var height:float=(face.region_rect.size.y*.5+face.offset.y)*face.pixel_size
	var p:=face.position
	var x:=p.x
	var z:=p.z-.085
	var y:=p.y-.018
	var timber:=id in ["shelter","inn","villa","parlor"]
	var cornice:float={"ramen":.62,"chapel":.79,"shelter":.70,"booth":.66,"forge":.52}.get(id,.63)
	var eave:=height*cornice
	if timber:eave-=.24
	if id=="booth":eave-=.42
	var wall:=width*(.81 if id=="chapel" else .84)
	var span:=wall+.27
	var center:=z-depth*.5
	var base:=Color("604036") if timber else Color("28394e")
	var roof:=Color("52635d") if timber else Color("475068")
	var trim:=Color("ab673e") if timber or id=="ramen" else Color("a5774e")
	if id=="ramen":roof=Color("6c4943")
	if id=="chapel":roof=Color("335876")
	face.rotation=Vector3.ZERO
	face.scale.y=1.08
	# Build a separate mesh so the player cutaway never hides another house.
	var previous:SurfaceTool=h.mesh
	h.mesh=SurfaceTool.new()
	h.mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	h.box(x,y,center,wall,eave,depth,base)
	h.box(x,y+.03,center,wall+.12,.16,depth+.1,h.DARK)
	for side in [-1.,1.]:
		var post:float=x+side*(wall*.5-.035)
		h.box(post,y,z-.055,.16,eave,.23,base.lightened(.05))
		for level in [.13,eave-.23]:
			h.box(post,y+level,z-.055,.19,.065,.26,trim)
	var top:=y+eave
	h.box(x,top-.13,center,span,.145,depth+.12,h.DARK)
	h.box(x,top-.055,z,.96*span,.041,.09,trim)
	var rise:=minf(depth*.26,.62) if timber else .18
	var ridge:=top+rise
	var back:=z-depth
	# Hipped ends follow the painted roof outline. Each corrugation runs
	# from the full eave to the shorter ridge. Rear slopes are darker.
	var hip:=span*(.22 if timber else .135)
	var front:=Vector3(x-span*.5,top,z)
	var rear:=Vector3(x-span*.5,top,back)
	var peak:=Vector3(x-span*.5+hip,ridge,center)
	var across:=Vector3.RIGHT*span
	var spine:=Vector3.RIGHT*(span-hip*2.)
	for side in range(2):
		var a:=front if side==0 else rear
		var hue:=roof.darkened(.13 if side==0 else .49)
		h._face(a,a+across,peak+spine,peak,hue)
		var n:=ceili(span/(.18 if timber else .33))
		for i in range(n+1):
			var t:=float(i)/n
			var u:=a+across*t+Vector3.UP*.012
			var v:=peak+spine*t+Vector3.UP*.012
			var thick:=Vector3.RIGHT*(.048 if i==0 or i==n else .023)
			h._face(u,u+thick,v+thick,v,hue.lightened(.09))
		var left:=front+across*side
		var right:=rear+across*side
		var tip:=peak+spine*side
		h._face(left,right,tip,tip,roof.darkened(.32))
	h.box(x,ridge,center,span-2.*hip+.15,.066,.11,trim.darkened(.28))
	if not timber and id!="booth":
		# Twin ducts and a slatted exhaust, offset from the painted sign.
		for i in 2:
			h.box(x,top+.04+i*.083,back+.14,wall*.68,.051,.075,trim.darkened(.28) if i else h.DARK)
		var vent:=x-wall*.18
		h.box(vent,ridge,center,wall*.31,.2,depth*.43,h.DARK)
		for j in 5:
			h.box(vent,ridge+.19,center+depth*.078*(j-2),wall*.29,.044,.045,roof.lightened(.17))
	if id=="ramen":
		# The serving ledge projects out from the front wall.
		h.box(x,y+.83,z+.19,2.13,.076,.32,Color("492624"))
		h.box(x,y+.845,z+.35,2.16,.019,.034,trim.darkened(.54))
	var shell:=MeshInstance3D.new()
	shell.name=id+"_shell"
	shell.mesh=h.mesh.commit()
	h.mesh=previous
	var mat:=ShaderMaterial.new()
	mat.shader=preload("res://world/structure.gdshader")
	mat.set_shader_parameter("terrain",h.TERRAIN)
	mat.set_shader_parameter("architecture",true)
	shell.material_override=mat
	h.add_child(shell)
	face.set_meta("shell",shell)
	if not face.is_in_group("foreground"):face.add_to_group("foreground")
