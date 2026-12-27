extends SubViewport
## A real second camera sharing the active World3D. Render once on opening V.
## Keep the lens, HUD and sky from the main camera out of the chart.
const FRAME:=Rect2(110,171,838,424)
const AREAS:=["pump","port"]
const SKY_LAYER:=1<<18
var camera:=Camera3D.new()
var zone:=""
var mid:Vector3
var scale_per_metre:=0.
var pitch:=0.


func _ready()->void:
	render_target_update_mode=SubViewport.UPDATE_DISABLED
	transparent_bg=true
	size=Vector2i(FRAME.size)
	handle_input_locally=false
	camera.projection=Camera3D.PROJECTION_ORTHOGONAL
	camera.cull_mask=1
	camera.near=.1
	camera.far=138.
	add_child(camera)


func expose(g)->void:
	zone=g.journey.zone
	if zone not in AREAS:return
	var wet:=zone=="pump"
	pitch=deg_to_rad(28. if wet else 49.)
	mid=Vector3(0.,.76,2.6) if wet else Vector3(-9.,1.56,-5.12)
	scale_per_metre=FRAME.size.x/(46. if wet else 49.)
	camera.size=FRAME.size.y/scale_per_metre
	camera.rotation.x=-pitch
	camera.position=mid+camera.basis.z*65.
	if DisplayServer.get_name()!="headless":render_target_update_mode=SubViewport.UPDATE_ONCE


func project(world_pos:Vector3)->Vector2:
	var local:=world_pos-mid
	return FRAME.get_center()+Vector2(local.x,local.z*sin(pitch)-local.y*cos(pitch))*scale_per_metre


func draw_map(h,g)->void:
	h.Trim.plaque(h,FRAME.grow(5.),Color("6c8180"))
	h.draw_texture_rect(get_texture(),FRAME,false,Color("b9c7d1"))
	h.draw_rect(FRAME,Color("03173128"))
	h.draw_texture_rect(h.grad,Rect2(FRAME.position,Vector2(FRAME.size.x,52)),false,Color("041427a6"))
	h.draw_texture_rect(h.grad,Rect2(FRAME.position+Vector2(0,FRAME.size.y),Vector2(FRAME.size.x,-46)),false,Color("06172bb3"))
	var label:="旧滤池" if zone=="pump" else "夜航电台       ·       观景廊"
	var bottom:="芦湾小屋    ·    东岸苗圃" if zone=="pump" else "星灯小剧场    ·    面摊    ·    泊位"
	h._txt(FRAME.position+Vector2(13,25),label,16,h.PEARL)
	h._txt(FRAME.position+Vector2(13,FRAME.size.y-11),bottom,16,h.PEARL)
	h._txt(FRAME.position+Vector2(FRAME.size.x-64,26),"↑ 北",17,h.ICE)
	if zone=="pump":
		if g.drone:
			var d:=project(g.drone.position)
			h.draw_arc(d,12,0.,TAU,22,Color("ff9575"),2.)
		var centre:=project(Vector3(0.,0.,4.18))
		var alert:="正在泄洪" if g.flood>6. else "临近泄洪" if g.flood>4.48 else "泄洪口"
		h._txt(centre+Vector2(0.,6.),alert,15,Color("ffb99a"),true)
