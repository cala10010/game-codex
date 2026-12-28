extends Control
## Foreground ships and rocks are drawn from a single keyed atlas.
const ATLAS=preload("res://assets/flotilla.png")
const SKY=preload("res://assets/convoy.png")
const PIECES={
	"ark":Rect2(5,17,759,292),"shuttle":Rect2(789,44,700,234),
	"ore":Rect2(151,347,464,317),"post":Rect2(781,367,737,262)
}

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	material=ShaderMaterial.new()
	material.shader=preload("res://ui/fleet.gdshader")

func _process(_dt:float)->void:
	var g=get_parent().game
	visible=g.panel in ["helm","flight","window"]
	if visible:queue_redraw()

func craft(id:String,center:Vector2,width:float,col:=Color.WHITE)->void:
	var box:Rect2=PIECES[id]
	var span:=box.size*(width/box.size.x)
	draw_texture_rect_region(ATLAS,Rect2(center-span*.5,span),box,col,false,true)

func _draw()->void:
	var g=get_parent().game
	if g.panel=="window":
		if g.gigs.sky.active:return
		var i:int=g.gigs.index
		var t:float=get_parent().t
		var center:=Vector2(738.+sin(.24*t)*111.,335.+sin(.88*t)*6.)
		craft(["shuttle","ark","post"][i],center,[399.,585.,435.][i])
		return
	if g.panel=="helm":
		var nav=g.nav
		if g.destination=="ark" or g.journey.zone=="ark":
			craft("ark",Vector2(1080.+nav.clock*5.,192.-nav.clock*2.),422.,Color("9ca8bd"))
		else:
			craft("post",Vector2(895.+nav.clock*29.,185.+sin(nav.clock)*8.),215.,Color("8994ab"))
		for i in range(nav.TRACK.size()):
			var x:float=nav.ring_x(i)
			if x> -90. and x<1530.:
				craft("ore",Vector2(x,nav.lane(i,true)),123.)
		var tint:=Color("ff9977") if nav.hit_time>0. else Color.WHITE
		craft("shuttle",Vector2(nav.PILOT_X-12.,nav.height),178.,tint)
	elif g.panel=="flight":
		var u:float=1.-g.transit/2.3
		craft("ark",Vector2(1114.-u*115.,264.+u*15.),615.,Color("a9beee"))
		craft("shuttle",Vector2(49.+u*1382.,501.-u*40.),244.)

static func background(h,g)->void:
	var helm:bool=g.panel=="helm"
	var nav=g.nav
	var s:float=nav.clock if helm else 2.3-g.transit
	var y:=687 if g.destination in ["ark","tower"] else 344
	h.draw_rect(Rect2(0,0,1440,810),Color("041228"))
	h.draw_texture_rect_region(SKY,Rect2(-s*9.,63,1606,675),Rect2(151,y,1156,331),Color("afbade"))
	h.draw_rect(Rect2(0,0,1440,810),Color("050f244a"))
	h.draw_texture_rect(h.grad,Rect2(0,63,1440,210),false,Color("041228d1"))
	h.draw_texture_rect(h.grad,Rect2(0,738,1440,-176),false,Color("041228b6"))
	for i in range(92):
		var p:=Vector2(fposmod(658.317*i-s*(95.+(i%6)*74.),1470.)-30.,100.+fposmod(i*121.78,567.))
		h.draw_line(p,p+Vector2(2.+i%7*(1. if helm else 4.),0.),Color(.8,.94,1.,.29),1.3)
	var city:String=g.Atlas.PLACES[g.destination][0]
	h._txt(Vector2(57,46),("手动领航" if helm else "自动巡航")+"     /     迟星号   →   "+city,23,h.PEARL)
	if not helm:
		h._txt(Vector2(718,781),"E   跳过航行",18,h.ICE,true)
		return
	h._txt(Vector2(1033,44),"穿环    %d  /  7       擦碰    %d"%[nav.tally,nav.missed],21,h.GOLD)
	for i in range(nav.TRACK.size()):
		var x:float=nav.ring_x(i)
		if x>1540. or x< -70.:continue
		var p:=Vector2(x,nav.lane(i))
		var c:=Color("ffce71") if i>nav.last else Color("71bab9")
		h.draw_arc(p,58.,0.,TAU,52,Color(c,.15),24.,true)
		h.draw_arc(p,67.,0.,TAU,52,c,3.,true)
		h.draw_arc(p,53.,0.,TAU,52,Color(c,.53),1.5,true)
		for j in range(4):
			h._diamond(p+Vector2.from_angle(j*PI*.5+s)*65.,5.,c)
		h._txt(p+Vector2(0,6),"%02d"%(i+1),17,c,true)
	if nav.shield>0.:
		h.draw_arc(Vector2(nav.PILOT_X,nav.height),91.,0,TAU,51,h.ICE,3.,true)
	h.draw_rect(Rect2(0,732,1440,5),Color("2b3c58"))
	h.draw_rect(Rect2(0,732,1440*nav.clock/nav.DURATION,5),h.ICE)
	h._txt(Vector2(54,780),"W / S   升降        空格   护盾"+("就绪" if nav.cooldown<=0. else "充能中")+"        Esc   交还自动驾驶",19,h.MUTED)
	h._txt(Vector2(1035,780),"穿过四个金环可获领航签章",19,h.GOLD)

