extends Control
## Only the specimen layer uses chroma keying, preserving typography and HUD colours.
const Fauna=preload("res://world/fauna.gd")
const Props=preload("res://world/props.gd")
const Maps=preload("res://ui/maps.gd")

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	material=ShaderMaterial.new()
	material.shader=preload("res://ui/fleet.gdshader")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_dt:float)->void:
	var g=get_parent().game
	visible=g.panel=="species"
	if visible:queue_redraw()

func _draw()->void:
	var g=get_parent().game
	if g.panel!="species":return
	var id:String=Fauna.DATA[g.menu.index][0]
	var box:Rect2
	var sheet:Texture2D
	if id=="frog":
		sheet=g.ecology.frog_texture("idle")
		box=Rect2(Vector2.ZERO,sheet.get_size())
	elif id=="drone":
		sheet=Props.ATLAS
		box=Props.FRAMES.drone
	else:
		sheet=Props.sheet_for(id)
		box=Props.PIECES[id][0]
	var scale_factor:=minf(288./box.size.x,197./box.size.y)
	var span:=box.size*scale_factor
	var center:=Vector2(920.,316.)
	draw_texture_rect_region(sheet,Rect2(center-span*.5,span),box,Color.WHITE if Fauna.observed(g.journey,id) else Color("31566e"))

static func page(h,g)->void:
	var q=g.journey
	var m=g.menu
	var info:Array=Fauna.DATA[m.index]
	var observed:=Fauna.observed(q,info[0])
	h.draw_rect(Rect2(118,42,1204,722),Color("081b30f9"))
	h.draw_rect(Rect2(118,42,1204,3),h.GOLD)
	h._txt(Vector2(164,93),"弥雨星     /     野外手记        FIELD   NOTES",16,h.ICE)
	h._txt(Vector2(162,145),"生物与旧机械",33)
	h._txt(Vector2(1054,139),"已记录     %02d    /    %02d"%[Fauna.total(q),Fauna.DATA.size()],20,h.GOLD)
	h.draw_line(Vector2(164,174),Vector2(1270,174),Color("335067"))
	h.draw_line(Vector2(554,194),Vector2(554,665),Color("335067"))
	for i in range(Fauna.DATA.size()):
		var p:=Vector2(164,193+i*46)
		var data:Array=Fauna.DATA[i]
		var found:=Fauna.observed(q,data[0])
		if m.index==i:
			h.draw_rect(Rect2(p,Vector2(355,43)),Color("204157"))
			h.draw_rect(Rect2(p,Vector2(4,43)),h.GOLD)
		h._txt(p+Vector2(16,29),"%02d"%(i+1),16,h.ICE if found else h.MUTED)
		h._txt(p+Vector2(66,30),data[1],20,h.PEARL if m.index==i else h.MUTED)
		h._txt(p+Vector2(265,28),"已观察" if found else "待寻访",16,h.GOLD if found else h.MUTED)
	var center:=Vector2(920,316)
	for radius in [88,114]:
		h.draw_arc(center,radius,0.,TAU,64,Color("75c7dc22"),1.5,true)
	for s in [-1.,1.]:
		h.draw_line(center+Vector2(157*s,0),center+Vector2(277*s,0),Color("335067"))
	h._txt(Vector2(602,218),"NO.  %02d"%(m.index+1),16,h.ICE)
	h._txt(Vector2(1235,218),"野生" if m.index<4 else "警戒",16,h.ICE if m.index<4 else h.GOLD,true)
	h._txt(Vector2(602,467),info[1],27)
	h._txt(Vector2(1243-h.FONT.get_string_size(info[2],HORIZONTAL_ALIGNMENT_LEFT,-1,18).x,465),info[2],18,h.ICE)
	Maps.paragraph(h,Vector2(602,519),info[3] if observed else "还没有亲自记录过。看看伊芙夹在纸页里的提示。",644,20,h.PEARL)
	Maps.paragraph(h,Vector2(602,609),info[4],644,20,h.GOLD)
	h._txt(Vector2(164,719),"方向键   翻页     F   水下相册     O   返回     Tab   日志     V   地图",17,h.MUTED)
	h._txt(Vector2(961,719),"野生观察    %d / 4    ·    集齐后找伊芙"%Fauna.total(q,true),17,h.ICE)
