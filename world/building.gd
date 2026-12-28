extends RefCounted
## The art atlas supplies the shop front. Eaves and roofs sit behind its
## sign and chimney, within the footprint already reserved by the site.
static func build(h,face:Sprite3D,id:String,depth:float)->void:
	var width:=face.region_rect.size.x*face.pixel_size
	var height:float=(face.region_rect.size.y*.5+face.offset.y)*face.pixel_size
	var p:=face.position
	var x:=p.x
	var z:=p.z-(.24 if id=="chapel" else .085)
	var y:=p.y-.018
	var timber:=id in ["shelter","inn","villa","parlor"]
	var cornice:float={"ramen":.62,"chapel":.79,"shelter":.70,"booth":.66,"forge":.52}.get(id,.63)
	var eave:=height*cornice
	if timber:eave-=.24
	if id=="booth":eave-=.42
	var wall:=width*(.81 if id=="chapel" else .84)
	var span:=wall+(.04 if id=="ramen" else .27)
	# Keep the footprint, but drop the far wall below the ridge in projection.
	var drop:=depth*.46 if id in ["ramen","shelter"] else 0.
	var center:=z-depth*.5
	var base:=Color("604036") if timber else Color("28394e")
	var roof:=Color("52635d") if timber else Color("475068")
	var trim:=Color("ab673e") if timber or id=="ramen" else Color("a5774e")
	if id=="ramen":
		roof=Color("6c4943")
		eave-=.46
	if id=="chapel":roof=Color("335876")
	face.rotation=Vector3.ZERO
	face.scale.y=1.08
	# Build a separate mesh so the player cutaway never hides another house.
	var previous:SurfaceTool=h.mesh
	h.mesh=SurfaceTool.new()
	h.mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	h.box(x,y,center,wall,eave-drop,depth,base)
	if drop>0.:
		for sign_x in [-1.,1.]:
			var edge:=Vector3(x+sign_x*wall*.5,y+eave,z)
			var low:=edge+Vector3.FORWARD*depth+Vector3.DOWN*drop
			h._face(edge,low,low,edge+Vector3.DOWN*drop,base)
		h.box(x,y,z-.04,wall,eave,.08,base)
	h.box(x,y+.03,center,wall+.12,.16,depth+.1,h.DARK)
	for side in [-1.,1.]:
		var post:float=x+side*(wall*.5-.035)
		h.box(post,y,z-.055,.16,eave,.23,base.lightened(.05))
		for level in [.13,eave-.23]:
			h.box(post,y+level,z-.055,.19,.065,.26,trim)
	var top:=y+eave
	if drop>0.:
		h.box(x,top-.13,z,span,.145,.12,h.DARK)
		h.box(x,top-drop-.13,z-depth,span,.145,.12,h.DARK)
	else:h.box(x,top-.13,center,span,.145,depth+.12,h.DARK)
	h.box(x,top-.055,z,.96*span,.041,.09,trim)
	var rise:=minf(depth*.26,.62) if timber else (.42 if id=="ramen" else .18)
	var ridge:=top+rise
	var back:=z-depth
	# Hipped ends follow the painted roof outline. Each corrugation runs
	# from the full eave to the shorter ridge. Rear slopes are darker.
	var hip:=span*(.22 if timber else .135)
	var front:=Vector3(x-span*.5,top,z)
	var rear:=Vector3(x-span*.5,top-drop,back)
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
			h.box(x,top-drop+.04+i*.083,back+.14,wall*.68,.051,.075,trim.darkened(.28) if i else h.DARK)
		var vent:=x-wall*.18
		h.box(vent,ridge,center,wall*.31,.2,depth*.43,h.DARK)
		for j in 5:
			h.box(vent,ridge+.19,center+depth*.078*(j-2),wall*.29,.044,.045,roof.lightened(.17))
	if id in PROFILES:relief(face,id)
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

# Each horizontal seam follows the painted atlas. Rows encode normalized
# height from the top, projection in metres and ambient light under the lip.
const PROFILES:={
	"ramen":[[0,0,1],[.35,0,1],[.37,.06,1],[.448,.41,1],[.462,.41,.94],
		[.47,.28,.64],[.51,.3,.96],[.516,.15,.74],[.64,.15,.98],[.7,0,.85],
		[.77,0,.95],[.79,.21,1],[.81,.21,.8],[.88,0,.84],[1,0,1]],
	"shelter":[[0,0,1],[.13,0,1],[.337,.48,1],[.38,.48,.92],[.405,.14,.56],
		[.53,.11,.92],[.69,.04,.9],[.73,.23,1],[.765,.23,.83],[.86,0,.85],[1,0,1]],
	"chapel":[[0,0,1],[.15,.07,1],[.27,.12,.98],[.32,.12,.93],[.34,-.16,.6],
		[.51,-.16,.95],[.89,-.16,.89],[.94,.04,1],[1,0,.79]]
}

static func relief(face:Sprite3D,id:String)->void:
	var rows:Array=PROFILES[id]
	var columns:PackedFloat32Array=[0,.1,.16,.24,.32,.36,.64,.68,.76,.84,.9,1]
	var area:=face.region_rect
	var sheet:=Vector2(face.texture.get_size())
	var mesh:=SurfaceTool.new()
	mesh.begin(Mesh.PRIMITIVE_TRIANGLES)
	for j in rows.size():
		var row:Array=rows[j]
		for i in columns.size():
			var u:=columns[i]
			var edge:=minf(u,1.-u)
			var weight:=smoothstep(.1,.16,edge)
			if id=="chapel":weight=smoothstep(.24,.32,edge)
			elif id=="shelter" and row[0]<.41:weight=1.
			var uv:=Vector2(u,row[0])
			var local:=((uv-Vector2(.5,.5))*area.size*Vector2(1,-1)+face.offset)*face.pixel_size
			var light:=lerpf(1.,row[2],weight)
			mesh.set_uv((area.position+uv*area.size)/sheet)
			mesh.set_color(face.modulate*Color(light,light,light))
			mesh.add_vertex(Vector3(local.x,local.y,row[1]*weight))
			if i==0 or j==0:continue
			var k:=j*columns.size()+i
			var up:=k-columns.size()
			for index in [up-1,up,k,k,k-1,up-1]:mesh.add_index(index)
	var skin:=MeshInstance3D.new()
	skin.mesh=mesh.commit()
	skin.layers=face.layers
	skin.material_override=face.material_override
	face.layers=0
	face.set_meta("skin",skin)
	face.add_child(skin)
