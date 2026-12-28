extends RefCounted
## The stepped corners use a common two-pixel grid. Hardware is confined to
## the outer rim, so a frame can safely be resized around Chinese text.
const DARK:=Color("070e19")
const METAL:=Color("43606b")
const DEEP:=Color("0c1b2cf8")
const SEAM:=Color("253a49")
const BRASS:=Color("d89c59")
const GOLD:=Color("ffdb92")
const LIGHT:=Color("b6f1dc")
const PIXEL:=preload("res://assets/FusionPixel.ttf")


static func box(h,r:Rect2,color:Color,cut:=6)->void:
	var left:=r.position.x
	var top:=r.position.y
	var w:=r.size.x
	var tall:=r.size.y
	h.draw_rect(Rect2(left,top+cut,w,tall-cut*2),color)
	for i in range(0,cut,2):
		var edge:=cut-i
		h.draw_rect(Rect2(left+edge,top+i,w-2.*edge,2),color)
		h.draw_rect(Rect2(left+edge,top+tall-2-i,w-2.*edge,2),color)


static func plaque(h,r:Rect2,hue:=METAL,fill:=DEEP)->void:
	box(h,Rect2(r.position+Vector2(0,3),r.size),Color("02071288"))
	box(h,r,DARK)
	box(h,r.grow(-2.),hue,4)
	box(h,r.grow(-4.),fill,4)


static func frame(h,r:Rect2,hue:=GOLD)->void:
	box(h,Rect2(r.position+Vector2(0,9),r.size),Color("030816a6"),12)
	box(h,r,Color("040d19"),12)
	box(h,r.grow(-3),Color("3c586a"),10)
	box(h,r.grow(-5),Color("152639"),10)
	box(h,r.grow(-9),Color("6a5946"),8)
	box(h,r.grow(-11),Color("091729"),8)
	h.draw_texture_rect(h.grad,Rect2(r.position+Vector2(14,14),Vector2(r.size.x-28,minf(176,r.size.y*.56))),false,Color("21415299"))
	for flip in [-1,1]:
		var x:float=r.get_center().x+(r.size.x*.5-18)*flip
		for up in [-1,1]:
			var y:float=r.get_center().y+(r.size.y*.5-18)*up
			var pin:=Vector2(x,y)
			for i in range(5):
				var q:=pin+Vector2(flip*(10-i*3),up*(i*3-2))
				h.draw_rect(Rect2(q-Vector2(2,2),Vector2(4,4)),BRASS)
			h.draw_rect(Rect2(pin+Vector2(-flip*8-2,-2),Vector2(4,4)),hue)
			h.draw_rect(Rect2(pin+Vector2(-2,-up*8-2),Vector2(4,4)),hue)
			for i in range(3):
				h.draw_rect(Rect2(pin+Vector2(-6-flip*(17+i*11),up*14-1),Vector2(10,2)),hue if i==0 else BRASS)
	for y in [r.position.y+9,r.end.y-11]:
		h.draw_rect(Rect2(r.get_center().x-42,y,84,2),BRASS)
		star(h,Vector2(r.get_center().x,y),hue,2)


static func star(h,p:Vector2,c:=GOLD,n:=2)->void:
	p=p.round()
	for i in range(-4,5):
		var w:=4 if i==0 else 2 if abs(i)==1 else 1 if abs(i)==2 else 0
		h.draw_rect(Rect2(p+Vector2(-w*n,i*n),Vector2(n*(w*2+1),n)),c)
	h.draw_rect(Rect2(p,Vector2(n,n)),Color("fff9ce"))


static func focus(h,r:Rect2,hue:=GOLD)->void:
	box(h,r,Color("3a5865"),6)
	box(h,r.grow(-2),Color("1c384d"),4)
	h.draw_rect(Rect2(r.position+Vector2(4,4),Vector2(3,r.size.y-8)),hue)
	h.draw_rect(Rect2(r.position+Vector2(7,1),Vector2(17,2)),hue)
	h.draw_rect(Rect2(r.end-Vector2(24,3),Vector2(17,2)),hue)


static func cap(h,p:Vector2,key:String,accent:=GOLD)->float:
	var w:=maxf(28.,PIXEL.get_string_size(key,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x+14.)
	var rect:=Rect2(Vector2(p.x,p.y-20),Vector2(w,28))
	box(h,rect.grow(2),DARK,4)
	box(h,rect,accent.darkened(.42),4)
	box(h,Rect2(rect.position,rect.size-Vector2(0,4)),accent,4)
	h.draw_string(PIXEL,Vector2(p.x+1,p.y-1),key,HORIZONTAL_ALIGNMENT_CENTER,w-2.,18,Color("0a1626"))
	return w


static func controls(h,p:Vector2,pairs:Array)->void:
	for pair in pairs:
		p.x+=cap(h,p,pair[0],Color("dfdbc3"))+8
		h._txt(p,pair[1],17,h.PEARL)
		p.x+=h.FONT.get_string_size(pair[1],HORIZONTAL_ALIGNMENT_LEFT,-1,17).x+21


static func prompt_title(h,g)->String:
	var who:String=g.nearby
	var verb:String=h.Story.ACTIONS.get(who,"交谈")
	if who in g.forage:verb="采集"
	if who=="river_stove":verb="烹饪" if g.journey.shift.stove else "修复"
	if who=="wreck" and g.journey.stage>1:verb="查看"
	if who in h.Places.LINKS:verb="前往"
	if who.begins_with("plot") or who.begins_with("base_"):verb="管理"
	return verb+"  "+str(g.point_name(who))


static func prompt_rect(h,g)->Rect2:
	var text:=prompt_title(h,g)
	var p:Vector2=h._pos(g.hero.position)+Vector2(0,54)
	var w:float=h.FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+78
	var multi:bool=g.targets.size()>1
	if multi:w+=98.
	p.x=clampf(p.x,23.+w*.5,1417.-w*.5)
	p.y=minf(p.y,623. if g.notice_life>0. else 698.)
	p=(p-Vector2(w*.5,0.)).round()
	return Rect2(p-Vector2(0,33),Vector2(w,55))


static func prompt(h,g)->void:
	var area:=prompt_rect(h,g)
	var p:=area.position+Vector2(0,33)
	var w:=area.size.x
	var multi:bool=g.targets.size()>1
	var text:=prompt_title(h,g)
	h.signs.reserve(area)
	plaque(h,area,Color("ad8355"))
	cap(h,p+Vector2(13,0),"E")
	h._txt(p+Vector2(53,1),text,20)
	if multi:
		cap(h,p+Vector2(w-95,0),"Y",LIGHT)
		h._txt(p+Vector2(w-58,0),"切换",16,h.ICE)


static func zone(h,g)->void:
	var q=g.journey
	var entry:Array=g.Atlas.PLACES[q.zone]
	var title:String=entry[0]
	var label:String=g.neighborhood()
	var width:float=PIXEL.get_string_size(title,HORIZONTAL_ALIGNMENT_LEFT,-1,36).x
	var left:float=44.
	h._txt(Vector2(left,42),entry[2],16,h.ICE)
	h._txt(Vector2(left,85),title,36)
	star(h,Vector2(left+width+19,72),GOLD,2)
	h._txt(Vector2(left+width+41,81),label,19,Color("ebdac0"))
	var goal:String=g.objective()
	var w:float=h.FONT.get_string_size(goal,HORIZONTAL_ALIGNMENT_LEFT,-1,20).x+75
	var origin:=Vector2(roundf(1400.-w),32.)
	plaque(h,Rect2(origin,Vector2(w,52)),Color("8b734d"),Color("101d2b"))
	star(h,origin+Vector2(28,25),GOLD,2)
	h._txt(origin+Vector2(51,33),goal,20)


static func scrollbar(h,r:Rect2,first:int,rows:int,total:int)->void:
	if total<=rows:return
	var length:=maxf(18.,roundf(r.size.y*rows/total))
	var dy:=roundf((r.size.y-length)*first/(total-rows))
	var handle:=Rect2(r.position+Vector2(0.,dy),Vector2(r.size.x,length))
	h.draw_rect(r,SEAM)
	h.draw_rect(handle,BRASS)
	h.draw_rect(handle.grow(-2.),GOLD)
