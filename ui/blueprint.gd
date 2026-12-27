extends Control
## The preview borrows the real build sprite at its final world scale.
const Yard=preload("res://world/outpost.gd")
const Props=preload("res://world/props.gd")
const Kit=preload("res://core/habitat.gd")

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	material=ShaderMaterial.new()
	material.shader=preload("res://ui/fleet.gdshader")

func _process(_dt:float)->void:
	visible=get_parent().game.panel=="plan"
	if visible:queue_redraw()

func _draw()->void:
	var h=get_parent()
	var g=h.game
	if g.panel!="plan":return
	var tool=g.builder
	var yard=g.journey.settlement
	var id:String=Kit.KINDS[tool.blueprint]
	if id not in Yard.FURNISH or yard.plots.has(str(tool.cell)):return
	var ok:bool=tool.clearance(g,id)=="" and (tool.moving>=0 or g.journey.field.can_pay(Kit.COST[id]))
	var kind:=Yard.piece_for(id)
	var p:Vector2=h._pos(g.at(yard.location(tool.cell)))
	var box:Rect2=Props.PIECES[kind][0]
	var ratio:float=h.camera_scale()*Yard.FURNISH[id]/box.size.x
	var v:=Vector2(box.size.x*.5,float(Props.PIECES[kind][1])-box.position.y)
	var dest:=Rect2(p-v*ratio,box.size*ratio)
	var clip:=dest.intersection(Rect2(0,134,1440,532))
	if not clip.has_area():return
	var src:=Rect2(box.position+(clip.position-dest.position)/ratio,clip.size/ratio)
	draw_texture_rect_region(Props.sheet_for(kind),clip,src,Color("a0fffab4") if ok else Color("ff88799c"))

