extends RefCounted
## The chart shows destinations that are still surveys. The local map is
## derived from the walk mesh, current obstacles and actual interactables.
const Atlas=preload("res://core/atlas.gd")
const Strand=preload("res://world/strand.gd")
const Quay=preload("res://world/quay.gd")
const Intake=preload("res://world/intake.gd")
const Grove=preload("res://world/grove.gd")
const Places=preload("res://core/landmarks.gd")
const SEP:=Color("60839a65")
const PATH:=Color("2d5368")
const WATER:=Color("093b59")
const SHADOW:=Color("061526")
const PALE:=Color("8be0dc")
const OUT:=Rect2(126,239,802,326)
const CALLOUTS={
	"summer":"向东过桥到折光池。再往东是柑橘摊和湖畔公寓。西侧可登船。",
	"gate":"西侧回到零号温室。先看望远镜里的记录，再去中央调度盘。",
	"wild":"西桥常通，修东桥需 3 合金、2 树脂。北岸有井架、营火、灯菌和气象塔。",
	"bank":"西边回镇，物资箱旁按 B 建造。东侧可值守，东南角前往风息原。",
 "ark":"西侧停船，中部是烤鱼铺。往东可接货运、买物资，还能在观景座看夜景。",
	"port":"北梯上去是观景廊和电台。西边小剧场，东边停着迟星号。",
	"pump":"北梯通往旧滤池，池后有物资。巡检机守着中间的栈道，南渠会泄洪。",
	"haven":"南岸是开拓营地，北岸有旅店、工坊和水塔。过渠请走两座楼梯。",
	"forest":"西南通泵站，东南进镇。跨过河流，从东北边登上云轨断崖。",
	"dam":"西北和东南各有一只制动阀，南侧格栅通向水下。",
	"ridge":"西侧回树林，东侧有信号塔和荒废的花圃。东南角可前往风息原。",
	"sanctum":"月沉西岸，日出东岸，星落南方。依次转动三盘，或与守望者交战。西门可随时离开。",
	"vault":"西边出去，东边是古种箱。三根音柱由西向东按音高排列。",
	"zero":"从西侧的泊位向东走，经过长椅和温室就能找到发报塔。",
	"tower":"西边登船，东边坐电梯。邮员拾叁在中央大厅。"
}

static func star(h,p:Vector2,s:float,c:Color)->void:
	h.draw_line(p-Vector2(s*.7,0),p+Vector2(s*.7,0),c,1.2)
	h.draw_line(p-Vector2(0,s),p+Vector2(0,s),c,1.2)
	h.draw_circle(p,1.55,Color(c,1.))

static func planet(h,p:Vector2,r:float,id:String,c:Color)->void:
	h.draw_circle(p,r*1.51,Color(c,.055))
	h.draw_circle(p,r*1.21,Color(c,.099))
	if id=="summer":
		for i in [-1.,.0,1.]:
			var mark:=p+Vector2(r*i*.61,0.)
			h.draw_rect(Rect2(mark-Vector2(.16,.68)*r,Vector2(.32,1.36)*r),c)
			h.draw_line(mark-Vector2(.1,.43)*r,mark+Vector2(.1,.43)*r,Color("9c553c"),r*.076)
		h.draw_line(p-Vector2(r,0),p+Vector2(r,0),c,r*.32,true)
		h.draw_circle(p,r*.47,Color("e68035"))
		h.draw_circle(p,r*.31,h.PEARL)
		return
	if id=="ark":
		var hull:=PackedVector2Array()
		for v in [Vector2(-1.18,-.13),Vector2(-.47,-.27),Vector2(-.11,-.59),Vector2(.42,-.52),Vector2(.55,-.29),Vector2(1.17,-.12),Vector2(.88,.3),Vector2(-.61,.37)]:
			hull.append(p+v*r)
		h.draw_colored_polygon(hull,c)
		h.draw_line(p+Vector2(-.82,-.01)*r,p+Vector2(.95,-.01)*r,Color("693443"),r*.105)
		for i in range(6):h.draw_circle(p+Vector2(-.59+i*.228,.178)*r,r*.055,Color("13213b"))
		h.draw_arc(p,r*.86,.48,2.68,38,c,1.8,true)
		return
	if id in ["zero","tower","port"]:
		h.draw_circle(p,r,Color("0b2338"))
		h.draw_arc(p,r*.74,0,TAU,28,c,1.,true)
		for i in range(4):
			var u:=Vector2.from_angle(i*PI*.5+.43)
			h.draw_line(p+u*r*.36,p+u*r*1.12,c,4.,true)
		h._diamond(p,r*.43,c)
		return
	var step:=maxf(2.,r*.082)
	var units:=int(r/step)
	for y in range(-units,units+1):
		var u:=float(y)/units
		var x:=floorf(sqrt(maxf(0.,1.-u*u))*units)*step
		var anchor:=p+Vector2(-x,y*step)
		var shade:=.54 if absf(u)>.86 or y>units*.39 else .20
		h.draw_rect(Rect2(anchor,Vector2(x*2.+step,step+.21)),c.darkened(shade))
		var cloud:float=(.66+.18*sin(y*1.74)+.13*cos(y*.61))
		h.draw_rect(Rect2(anchor,Vector2(maxf(1.,floorf((x*2.+step)*cloud/step))*step,step+.03)),c.lightened(.068 if y%3==0 else .0))
		if absf(u)<.75 and y%4==1:
			h.draw_rect(Rect2(anchor+Vector2(step*3.,0),Vector2(x*.62,step*.86)),c.lightened(.38))
	if id in ["neon","pump","reef"]:
		h.draw_line(p+Vector2(-r*1.52,r*.44),p+Vector2(r*1.56,-r*.32),Color(c,.84),maxf(2.,r*.15),true)
		h.draw_line(p+Vector2(-r*1.3,r*.46),p+Vector2(r*1.33,-r*.18),Color.WHITE,1.,true)


static func chart(h,g)->void:
	var q=g.journey
	var id:String=Atlas.CHART[g.route_index]
	var info:Array=Atlas.WORLDS[id]
	var reason:String=Atlas.locked(id,q)
	var travel:bool=g.panel=="travel"
	h.draw_rect(Rect2(65,45,1310,719),Color("08182bf8"))
	h.draw_rect(Rect2(65,45,1310,3),h.GOLD)
	h.draw_rect(Rect2(899,48,476,716),Color("0b1d32eb"))
	h.draw_line(Vector2(899,48),Vector2(899,763),SEP,1.)
	h._txt(Vector2(110,108),"迟星号   /   "+("选择航线" if travel else "星图总览"),29)
	h._txt(Vector2(664,101),"SECTOR  07      /      %02d   OF   %02d"%[g.route_index+1,Atlas.CHART.size()],15,h.ICE)
	for i in range(228):
		var p:=Vector2(117.+fmod(i*79.442,736.),149.+fmod(i*i*.2682+15051*i,533.))
		var c:=Color(.53,.82,1.,.33+.27*cos(h.t*.63+2.141*i))
		if i%18==0: star(h,p,4.,c)
		else: h.draw_circle(p,1.35 if i%5==0 else .87,c)
	for i in [133,213,296]:
		h.draw_arc(Vector2(458,408),i,-2.65,2.72,96,Color("3c6d862f"),1.,true)
	for pair in [["port","pump"],["tower","pump"],["port","tower"],["port","zero"],["tower","zero"],["port","ark"],["tower","summer"]]:
		var a:Vector2=Atlas.WORLDS[pair[0]][5]
		var b:Vector2=Atlas.WORLDS[pair[1]][5]
		h.draw_dashed_line(a,b,Color("638ea776"),1.66,7.,true)
	var base:String="pump" if q.zone in Atlas.SURFACE else q.zone
	if base=="gate":base="zero"
	var start:Vector2=Atlas.WORLDS[base][5]
	var end:Vector2=info[5]
	if id in Atlas.ARRIVALS and start!=end:
		h.draw_line(start,end,Color(h.GOLD,.81),2.,true)
		h._diamond(start.lerp(end,fmod(h.t*.27,1.)),5.,h.GOLD)
	for dest in Atlas.CHART:
		var entry:Array=Atlas.WORLDS[dest]
		var p:Vector2=entry[5]
		var clr:=Color(entry[4])
		var live:bool=dest in Atlas.ARRIVALS
		var here:bool=dest==id
		if not live and not here: clr=clr.darkened(.32)
		if here:
			var angle:float=fmod(h.t*.39,TAU)
			for j in [0.,PI]:
				h.draw_arc(p,38,angle+j,angle+j+2.65,39,h.GOLD,2.,true)
		planet(h,p,25. if here else (17. if live else 12.),dest,clr)
		if dest==base: h._txt(p-Vector2(0,43),"所在区域",14,h.ICE,true)
		h._txt(p+Vector2(0,55 if here else (43 if live else 36)),entry[0],19 if live else 16,h.GOLD if here else (h.PEARL if live else h.MUTED),true)
	h._txt(Vector2(947,103),"航  线  档  案     /     %02d"%(g.route_index+1),17,h.ICE)
	planet(h,Vector2(1135,228),67.,id,Color(info[4]))
	h._txt(Vector2(1135,367),info[0],38,h.PEARL,true)
	h._txt(Vector2(1135,411),info[1],20,h.MUTED,true)
	h.draw_line(Vector2(954,448),Vector2(1319,448),SEP,1.)
	paragraph(h,Vector2(953,490),"当前航段    /    "+g.accord.segment(q) if id=="summer" else info[2],368,20,h.ICE)
	paragraph(h,Vector2(953,558),info[3],368,20,h.PEARL)
	var action:String=reason if reason!="" else ("E   自动巡航       F   手动领航" if travel else "航线已开放    /    去泊位登船")
	h.draw_rect(Rect2(944,650,390,56),Color("294252") if reason!="" else Color("214d54"))
	h._txt(Vector2(1139,686),action,19,h.GOLD if reason!="" else h.ICE,true)
	h._txt(Vector2(109,724),"方向键  /  WASD    切换目标          Esc    关闭星图" if not travel else "E    自动到达       F    亲自驾驶        方向键    切换目标        Esc    离开",18,h.MUTED)


static func projected(g,v:Vector2)->Vector2:
	var zone:String=g.journey.zone
	var span:Vector2=Atlas.EDGES[zone]
	var yspan:=Vector2(-4.4,6.6)
	if zone=="wild":yspan=Vector2(-33.,33.)
	if zone=="bank": yspan=Vector2(-7.6,10.91)
	if zone=="haven": yspan=Vector2(-10.,6.6)
	if zone=="port": yspan=Vector2(Quay.BACK-.6,6.6)
	if zone=="pump": yspan=Vector2(Intake.BACK-.6,Intake.FRONT+.6)
	if zone=="forest": yspan=Vector2(-12.24,11.49)
	var normalized:=Vector2(inverse_lerp(span.x,span.y,v.x),inverse_lerp(yspan.x,yspan.y,v.y))
	return OUT.position+OUT.size*normalized


static func mask(h,g)->void:
	var zone:String=g.journey.zone
	h.draw_rect(OUT,PATH)
	var x:Vector2=Atlas.EDGES[zone]
	if zone=="wild":
		var river:=PackedVector2Array()
		var f=g.Site.Frontier
		h.draw_rect(OUT,Color("3e484c"))
		h.draw_rect(rect(g,-54.,-33.,-17.,-3.),Color("54535c"))
		h.draw_rect(rect(g,-17.,-33.,16.,-4.),Color("285155"))
		h.draw_rect(rect(g,-54.,-3.,12.,33.),Color("76533d"))
		for i in range(109):
			river.append(projected(g,Vector2(float(i-54),f.stream(float(i-54)))))
		h.draw_polyline(river,Color("227d9b"),29.)
		for x0 in [f.WEST,f.EAST]:
			var at:=projected(g,Vector2(x0,f.stream(x0)))
			h.draw_rect(Rect2(at-Vector2(10,19),Vector2(20,38)),Color("dbb569") if x0<0. or g.journey.log.done("planks") else Color("733e3d"))
		for m in g.encounters.mobs:
			var p:Vector3=m.body.position
			var loc:=projected(g,Vector2(p.x,p.z))
			h.draw_arc(loc,9.,0.,TAU,24,Color("fd816a"),1.6,true)
	if zone=="summer":
		h.draw_rect(rect(g,-7.,-4.35,-4.,6.56),Color("157589"))
		for track in [-1.74,2.49]:
			h.draw_rect(rect(g,-7.,track-1.,-4.,track+1.),Color("e5c788"))
	if zone=="bank":
		h.draw_rect(rect(g,-11.76,-5.,11.76,8.57),Color("416758"))
	if zone=="forest":
		h.draw_rect(OUT,Color("254e4a"))
		var contour:=PackedVector2Array()
		for i in range(100):
			var sx:=lerpf(x.x,x.y,i/99.)
			contour.append(projected(g,Vector2(sx,Grove.stream(sx))))
		h.draw_polyline(contour,Color("167a9f"),42.)
		for crossing in Grove.CROSSINGS:
			var p:=projected(g,Vector2(crossing,Grove.stream(crossing)))
			h.draw_rect(Rect2(p-Vector2(28,34),Vector2(56,68)),Color("ba915e"))
		if g.journey.log.done("wheel"):
			var p:=projected(g,Vector2(2.97,Grove.stream(2.97)))
			h.draw_rect(Rect2(p-Vector2(19,33),Vector2(38,66)),Color("73baba"))
	if zone=="pump":
		h.draw_rect(OUT,SHADOW)
		var stream:=PackedVector2Array()
		var shore:=Strand.SHORE
		h.draw_rect(rect(g,shore.position.x,shore.position.y,shore.end.x,shore.end.y),Color("38594f"))
		for i in range(43):
			var z:=lerpf(Strand.LANDING,Strand.FRONT,i/42.)
			stream.append(projected(g,Vector2(Strand.stream(z),z)))
		h.draw_polyline(stream,WATER,2.*Strand.CHANNEL*OUT.size.x/40.)
		h.draw_rect(rect(g,-2.28,15.61-Strand.SPAN,2.32,15.61+Strand.SPAN),Color("b68958"))
		for x0 in Strand.STAIRS:
			var r:=Strand.stairs(x0)
			h.draw_rect(rect(g,r.position.x,r.position.y,r.end.x,r.end.y),Color("b68958"))
		for r in Intake.DECKS+Intake.TERRACES+[Intake.POOL]:
			h.draw_rect(rect(g,r.position.x,r.position.y,r.end.x,r.end.y),WATER if r==Intake.POOL else (Color("406459") if r.position.y<Intake.JOIN else PATH))
		for x0 in Intake.STAIRS:
			var r:=Intake.stairs(x0)
			h.draw_rect(rect(g,r.position.x,r.position.y,r.end.x,r.end.y),Color("b68958"))
		h.draw_rect(rect(g,-7.26,-1.09,7.26,2.68),WATER)
		if g.site.raised: h.draw_rect(rect(g,-7.26,-.12,7.26,1.68),Color("5d96a0"))
		h.draw_rect(rect(g,-2.35,2.68,2.35,5.98),Color("c65d5488"))
	if zone=="haven":
		h.draw_rect(rect(g,-15.,-3.12,15.,-.84),WATER)
		for center in [-7.2,3.2]:
			h.draw_rect(rect(g,center-1.6,-3.23,center+1.6,-.76),Color("bd9059"))
			for i in range(5):
				h.draw_rect(rect(g,center-1.61,-3.+i*.44,center+1.61,-2.94+i*.44),SHADOW)
		for p in g.journey.field.SITES:
			h.draw_rect(rect(g,p.x-.78,p.y-.79,p.x+.78,p.y+.79),Color("75a68e"),false,1.)
	if zone=="port":
		h.draw_rect(rect(g,-32.,Quay.BACK-.6,14.,Quay.JOIN),SHADOW)
		h.draw_rect(rect(g,-25.48,-2.27,-16.53,1.38),Color("905365"))
		for r in Quay.PARTS:
			h.draw_rect(rect(g,r.position.x,r.position.y,r.end.x,r.end.y),Color("4c5773"))
		for sx in Quay.STAIRS:
			var r:=Quay.step_rect(sx)
			h.draw_rect(rect(g,r.position.x,r.position.y,r.end.x,r.end.y),Color("c09965"))
	for block in g.site.supports:
		var a:Vector2=projected(g,block.position)
		var b:Vector2=projected(g,block.end)
		var box:=Rect2(a,b-a).intersection(OUT)
		h.draw_rect(box,Color("172d42"))
		h.draw_rect(box,Color("67879b84"),false,1.)
	for i in range(1,14):
		h.draw_line(OUT.position+Vector2(i*57.,0),OUT.position+Vector2(i*57.,OUT.size.y),Color("bcd6fa10"))
	for i in range(1,6):
		h.draw_line(OUT.position+Vector2(0,i*57.),OUT.position+Vector2(OUT.size.x,i*57.),Color("bcd6fa10"))
	h.draw_rect(OUT,Color("94b3c9b0"),false,1.5)


static func rect(g,a:float,b:float,c:float,d:float)->Rect2:
	var p:=projected(g,Vector2(a,b))
	return Rect2(p,projected(g,Vector2(c,d))-p)


static func paragraph(h,where:Vector2,s:String,width:int,size:int,c:Color)->int:
	var parts:=preload("res://ui/typeset.gd").lines(s,width,size)
	for i in range(parts.size()):h._txt(where+Vector2(0,i*(size+10)),parts[i],size,c)
	return parts.size()


static func type_color(h,g,id:String)->Color:
	if id in g.forage: return Color("ace57f")
	if id in g.cast: return h.PEARL
	if id in Places.LINKS or id=="ship": return h.GOLD
	return h.ICE


static func local(h,g)->void:
	var q=g.journey
	var m=g.menu
	var items:Array=m.locators
	var selected:String=items[m.index] if items else ""
	h.draw_rect(Rect2(62,49,1316,709),Color("08182bf5"))
	h.draw_rect(Rect2(62,49,1316,3),h.GOLD)
	h._txt(Vector2(121,109),"LOCAL    /    "+Atlas.PLACES[q.zone][2],15,h.ICE)
	h._txt(Vector2(118,166),Atlas.PLACES[q.zone][0]+"   ·   "+Atlas.PLACES[q.zone][1],33)
	h._txt(Vector2(843,210),"↑   北",17,h.MUTED)
	mask(h,g)
	var walk=m.path
	if not walk.points.is_empty():
		var path:=PackedVector2Array()
		for point in walk.points:path.append(projected(g,point))
		if path.size()>=2:
			h.draw_polyline(path,Color("081324ee"),6.,true)
			h.draw_polyline(path,Color("ffd88a"),2.6,true)
			var frames:int=walk.points.size()
			for i in range(posmod(int(h.t*6),10),frames,10):
				h.draw_circle(path[i],3.2,h.PEARL)
	if walk.message!="":h._txt(Vector2(124,211),walk.message,17,h.ICE)
	for id in items:
		var loc:Vector3=g.poi[id]
		var p:=projected(g,Vector2(loc.x,loc.z))
		var c:=type_color(h,g,id)
		h.draw_circle(p,8.,SHADOW)
		if id in g.forage:
			h.draw_rect(Rect2(p-Vector2(4,4),Vector2(8,8)),c)
		elif id in g.cast: h.draw_circle(p,4.8,c)
		else: h._diamond(p,6.6,c)
		if id==selected:
			h.draw_arc(p,15.+sin(h.t*3.),0.,TAU,26,h.GOLD,2.5,true)
			var callout:=p+Vector2(0,-24 if p.y>260 else 44)
			var label:String=g.point_name(id)
			var sz:Vector2=h.FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,18)
			callout.x=clampf(callout.x,118.+sz.x*.5,935.-sz.x*.5)
			h.draw_rect(Rect2(callout-Vector2(sz.x/2.+10,23),Vector2(sz.x+20,31)),SHADOW)
			h._txt(callout,label,18,h.GOLD,true)
	var hero:Vector3=g.hero.position
	var pos:=projected(g,Vector2(hero.x,hero.z))
	h.draw_circle(pos,8,Color("65afff"))
	h.draw_circle(pos,4.6,Color.WHITE)
	h.draw_arc(pos,11.,0,TAU,24,Color("89c7ff"),1.6,true)
	var keys:=[["自己","88bdff"],["航点与出口","ffcf83"],["居民","fff8e5"],["资源","b8ec85"],["设施","8ef4ea"]]
	for i in range(keys.size()):
		var at:=Vector2(143+i*160,609.)
		h.draw_circle(at,5.,Color(keys[i][1]))
		h._txt(at+Vector2(15,6),keys[i][0],17,h.MUTED)
	paragraph(h,Vector2(123,666),CALLOUTS[q.zone],803,19,h.PEARL)
	h._txt(Vector2(122,719),"方向键  选点      PgUp / PgDn  翻页      F  回到目标      E  追踪或取消      V  返回",18,h.GOLD)
	h.draw_line(Vector2(979,94),Vector2(979,705),SEP)
	h._txt(Vector2(1025,117),"分区索引    /    %02d · %02d"%[m.index+1,items.size()],18,h.ICE)
	var top:=clampi(m.index-6,0,maxi(0,items.size()-13))
	for i in range(top,mini(items.size(),top+13)):
		var id:String=items[i]
		var p:=Vector2(1027,171+(i-top)*42)
		if id==selected:
			h.draw_rect(Rect2(p-Vector2(15,27),Vector2(307,38)),Color("30475b"))
		h.draw_circle(p+Vector2(3,-7),4.,type_color(h,g,id))
		h._txt(p+Vector2(22,0),g.point_name(id),18,h.GOLD if id==selected else h.PEARL)
		var distance:float=g.hero.position.distance_to(g.poi[id])
		h._txt(p+Vector2(232,0),"%.0f m"%distance,16,h.MUTED)

