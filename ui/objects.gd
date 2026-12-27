extends Control
## A keyed sprite pass shared by the physical objects in the HUD. Keep text,
## margins and indicators on the regular canvas so white type stays crisp.
const Props=preload("res://world/props.gd")
var queue:=[]


func _init(pixel_art:=false)->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	if pixel_art:
		texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
		return
	material=ShaderMaterial.new()
	material.shader=preload("res://ui/fleet.gdshader")
	texture_filter=CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS


func icon(id:String,at:Vector2,size:Vector2,tint:=Color.WHITE,turn:=0.)->void:
	var sheet:Texture2D
	var rect:Rect2
	if Props.FRAMES.has(id):
		sheet=Props.ATLAS
		rect=Props.FRAMES[id]
	else:
		sheet=Props.sheet_for(id)
		rect=Props.PIECES[id][0]
	region(sheet,rect,at,size,tint,turn)


func region(sheet:Texture2D,rect:Rect2,at:Vector2,size:Vector2,tint:=Color.WHITE,turn:=0.)->void:
	var ratio:=minf(size.x/rect.size.x,size.y/rect.size.y)
	queue.append([sheet,rect,at.round(),(rect.size*ratio).round(),tint,turn])


func start()->void:
	queue.clear()
	queue_redraw()


func _draw()->void:
	for item in queue:
		draw_set_transform(item[2],item[5])
		var span:Vector2=item[3]
		draw_texture_rect_region(item[0],Rect2((-span*.5).round(),span),item[1],item[4])
	draw_set_transform(Vector2.ZERO)
