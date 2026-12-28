extends RefCounted
## Effects are anchored to map coordinates, not to the HUD. Screen weather
## is a different layer and can be reduced independently.
const Sparks=preload("res://ui/sparks.gd")
const Atlas=preload("res://core/atlas.gd")
const Places=preload("res://core/landmarks.gd")
const Maps=preload("res://ui/maps.gd")
const MOON:=Color("89edf2")
const ORANGE:=Color("ff9666")
const GOLD:=Color("ffd27a")

static func steam(h,p:Vector2,n:int,t:float)->void:
	for i in range(n):
		var phase:=fposmod(t*.43+i*.079,1.)
		var drift:=sin(t*2.+i*.7)*7.*phase
		var anchor:=(p+Vector2(drift,-phase*54.)).snapped(Vector2(2,2))
		var tint:=Color(.94,.9,.82,.20*sin(PI*phase))
		for j in 4:
			var x:=roundf(sin(t*2.+i+j*.7)*(.6+phase))*2.
			h.draw_rect(Rect2(anchor+Vector2(x,-j*2),Vector2(4,2)),tint)

static func weather(h,g)->void:
	var f=g.journey.field
	var zone:String=g.journey.zone
	var t:float=h.t
	if zone=="summer":
		var pool:Vector2=h._pos(g.at(Vector2(1.19,.09)))
		var scale:float=h.camera_scale()
		for i in range(12):
			var stage:=fposmod(t*.97+.791*i,1.)
			var angle:=i*TAU/12.
			var pos:=pool+Vector2(cos(angle)*(.58+.51*stage),-1.36+.99*stage*stage+sin(angle)*.21)*scale
			h.draw_rect(Rect2(pos,Vector2(2.,3.)),Color(.92,.98,1.,.7*(1.-stage)))
		if g.journey.log.done("sunlight"):
			for i in range(3):ellipse(h,pool,scale*(1.11+.27*sin(t*.8+2.1*i)),Color(GOLD,.68),1.4)
		if g.journey.log.done("ring_home"):
			var heart:Vector2=h._pos(g.at(Vector2(13.68,-.56))+Vector3.UP*1.98)
			h._diamond(heart+Vector2(0,sin(t)*3.),6.,GOLD)
	if zone=="gate":
		var center:Vector2=h._pos(g.at(Vector2(2.05,-.29))+Vector3.UP*1.94)
		var scale:float=h.camera_scale()
		var glow:Color={"open":GOLD,"consent":MOON,"mail":Color("cc97ff")}.get(g.journey.log.answers.get("mandate",""),MOON)
		for i in range(3):
			var x:float=t*.58+TAU*i/3.
			h._diamond(center+Vector2(cos(x),sin(x)*.43)*scale*1.17,4.2,glow)
		if g.show_time>0.:
			for i in range(58):
				var d:=Vector2.from_angle(i*TAU*.381966)
				var k:=fposmod(t*.49+i*.618,1.)
				h.draw_line(center+d*k*752,center+d*(k*752+24.*k),Color(glow,.8*sin(k*PI)),2.,true)
	if zone in ["pump","haven","forest","ridge","dam","bank","wild"]:
		var state:int=f.weather()
		t=g.anim_time
		var haze:float=[.086,.14,.025,.32][state]
		h.draw_texture_rect(h.grad,Rect2(0,0,1440,620),false,Color(.14,.34,.42,haze))
		if state==3:
			for i in range(4):
				var level:=255.+39.*i+sin(t*.17+i)*33.
				h.draw_texture_rect(h.grad,Rect2(0,level,1440,209.),false,Color(.47,.64,.71,.057))
				h.draw_texture_rect(h.grad,Rect2(0,level,1440,-170.),false,Color(.47,.64,.71,.057))
		if state==1 and g.settings.values[4]==1:
			var flash:=maxf(0.,1.-absf(fposmod(t,12.7)-.37)*3.6)
			h.draw_rect(Rect2(0,0,1440,810),Color(.68,.79,1.,flash*.13))
		var count:int=[146,323,0,68][state]
		var gale:=state==1
		var cover:bool=zone=="pump" and f.safe
		var shelter:Vector2=h._pos(g.hero.position+Vector3.UP*.72) if cover else Vector2.ZERO
		for i in range(count):
			var v:float=(.72+fmod(i*3.32,.84))*(1.44 if gale else 1.)
			var l:float=(3.+float(i%5)*3.)*v
			var p:=Vector2(fposmod(i*91.129-t*(308. if gale else 68.)*v,1450.),fposmod(i*i*1.919+t*593.*v,851.)-24.)
			var c:=Color(.68,.87,1.,(.043+float(i%4)*.032) * (1.15 if gale else .77))
			if cover:
				var clearance:float=p.distance_to(shelter)/h.camera_scale()
				c.a*=smoothstep(.96,2.08,clearance)
			h.draw_line(p,p+Vector2(l*(-.50 if gale else -.15),l),c,1.,true)
		if zone=="haven":
			steam(h,h._pos(Vector3(-1.82,5.26,-5.52)),14,t)
			for key in f.builds:
				if f.builds[key]=="stove": steam(h,h._pos(g.at(f.SITES[int(key)])+Vector3.UP*.93),10,t)
	elif zone=="port":
		steam(h,h._pos(Vector3(-7.18,1.25,.79)),17,t)
	if zone=="pump":
		var s=g.journey.shift
		if s.soak>50. and g.panel=="":
			var p:Vector2=h._pos(g.hero.position)
			for i in range(4):
				var u:=fposmod(t*1.16+.236*i,1.)
				h.draw_rect(Rect2((p+Vector2((i%2*2-1)*.18,-.68+.67*u*u)*h.camera_scale()).round(),Vector2(2.,4.)),Color(MOON,.5*sin(u*PI)))
		if s.sparks>0.:
			var p:Vector2=h._pos(g.at(g.Site.Strand.FIRE)+Vector3.UP*.64)
			for i in range(19):
				var u:float=fposmod(s.sparks*.89+i*.37,1.)
				var r:=Vector2.from_angle(3.5+i*.135)
				h.draw_rect(Rect2(p+r*81.*(1.-u),Vector2(3.,3.)),Color(GOLD,maxf(.0,sin(u*PI))*minf(s.sparks,1.)))
	if zone=="port" and g.journey.lamp=="roof" and not g.journey.log.done("late_meal"):
		var supper=g.site.get_node_or_null("NightSupper")
		if supper and supper.visible:steam(h,h._pos(supper.position)-Vector2(0,h.camera_scale()*.42),5,t)
	if zone=="pump" and g.journey.shift.stove:
		var stove:Vector3=g.at(g.Site.Strand.FIRE)
		steam(h,h._pos(stove+Vector3.UP*1.05),9,t)
	if zone in ["forest","vault","zero","port","ridge","sanctum"] or (f.night() and zone!="pump"):
		var tint:=MOON if zone in ["zero","vault","forest"] else GOLD
		var speed:=.42 if zone=="zero" else .86
		for i in range(39 if zone!="forest" else 60):
			var p:=Vector2(fposmod(i*317.12+sin(t*.5+i)*24.,1440.),fposmod(i*179.62-t*(6.+i%8)*speed,805.))
			var a:float=.23+.21*sin(t+i*2.71)
			if zone=="forest" and f.night(): a*=1.95
			h.draw_rect(Rect2(p.round(),Vector2.ONE*(1+i%3)),Color(tint,a))
	if g.show_time>0. or (zone=="port" and g.journey.log.done("show")):
		constellation(h,g)
	if zone=="ark":
		steam(h,h._pos(Vector3(-1.19,1.08,.19)),16,t)
		if g.journey.log.done("recital"):
			for i in range(17):
				var w:=fposmod(t*.29+i*.351,1.)
				var p:Vector2=h._pos(Vector3(2.11+sin(i*91.2+w*2.)*(.6+w),1.06+w*3.1,1.89))
				Maps.star(h,p,3.4,Color(GOLD,sin(w*PI)))

static func constellation(h,g)->void:
	var t:float=h.t
	var zone:String=g.journey.zone
	if zone not in ["port","vault"]:return
	var c:=Vector3(-21.,2.53,-1.36) if zone=="port" else Vector3(.5,2.89,-1.33)
	var center:Vector2=h._pos(c)
	if center.x< -270 or center.x>1800: return
	var amp:=clampf(g.show_time/1.8,.24,1.)
	var color:=GOLD if zone=="port" else MOON
	var last:=Vector2.ZERO
	for k in range(11):
		var a:=k*.82+t*.37
		var p:Vector2=center+h.camera_scale()*Vector2((k-5)*.39,.22*sin(a)+.06*cos(t*2.73+k*.6))
		if k>0: h.draw_line(last,p,Color(color,.38*amp),1.45,true)
		Maps.star(h,p,(4.+2.*cos(t*1.6+k*.76))*amp,Color(color,amp))
		last=p
	if g.show_time<=0: return
	for i in range(47):
		var u:=fposmod(t*.30+i*.37,1.)
		var p:Vector2=center+h.camera_scale()*Vector2(sin(i*17.+u)*(1.+u*2.6),u*3.05-1.56)
		h.draw_rect(Rect2(p.round(),Vector2(3,5)),Color(color,sin(u*PI)*amp))

static func activity(h,g)->void:
	var zone:String=g.journey.zone
	var f=g.journey.field
	for id in g.forage:
		if not g.poi.has(id) or id==g.target_id or id==g.nearby: continue
		var kind:String=g.forage[id][0]
		var y:float={"berry":1.15,"reed":1.25,"bloom":1.22}.get(kind,.95)
		var p:Vector2=h._pos(g.poi[id]+Vector3.UP*y)
		if not h.signs.clear(Rect2(p-Vector2(6,6),Vector2(12,12))):continue
		var a:float=sin(h.t*2.45+g.poi[id].x)
		Maps.star(h,p+Vector2(0,a*2.),3.8+a*1.2,Color(MOON,.69+a*.20))
	if zone in ["bank","wild"]:
		for k in g.journey.settlement.plots:
			if g.journey.settlement.cycle(int(k))<=0. or g.journey.settlement.remaining(int(k),f)>0:continue
			var anchor:Vector3=g.at(g.journey.settlement.location(int(k)))
			Maps.star(h,h._pos(anchor+Vector3.UP*1.99),6.,GOLD)
	if g.cat and g.journey.freight.following and g.cat.happy<.2:
		for key in g.forage:
			if key in g.poi and g.cat.position.distance_to(g.poi[key])<2.5:
				var p:Vector2=h._pos(g.cat.position+Vector3.UP*.94)
				h._txt(p,g.point_name(key)+"！",15,h.GOLD,true)
				break
	if zone=="vault" and (f.gear.has("lantern") or g.journey.log.done("tide")):
		for id in ["tone_high","tone_low","basin"]:
			h._txt(h._pos(g.poi[id])+Vector2(0,25),{"tone_high":"I    高","tone_low":"II    低","basin":"III    中"}[id],17,MOON,true)

static func ellipse(h,where:Vector2,r:float,c:Color,w:=2.)->void:
	var pts:=PackedVector2Array()
	for i in range(57):
		pts.append(where+Vector2.from_angle(TAU*i/56.)*Vector2(r,absf(h.game.camera.basis.z.y)*r))
	h.draw_polyline(pts,c,w,true)

static func encounters(h,g)->void:
	var battle=g.encounters
	var scale:float=h.camera_scale()
	if battle.surge>0.:
		var center:Vector2=h._pos(battle.surge_origin)
		var radius:float=battle.wave_radius()*scale
		var a:float=minf(1.,battle.surge*6.)
		ellipse(h,center,radius,Color(h.ICE,a),3.)
		ellipse(h,center,radius*.84,Color(h.PEARL,a*.65),1.5)
		for j in range(21):
			var v:=Vector2.from_angle(j*TAU/21.+.42-battle.surge)*Vector2(radius,radius*absf(g.camera.basis.z.y))
			h._diamond(center+v,2.+3.*a,Color(h.GOLD if j%3==0 else h.ICE,a))
	if battle.drone_mark>0. and is_instance_valid(g.drone):
		h.Trim.star(h,h._pos(g.drone.position+Vector3.UP*1.9),Color("babaff"),2)
	for mon in battle.mobs:
		if mon.get("star",0.)>0.:
			var at:Vector2=h._pos(mon.body.position+Vector3.UP*1.44)+Vector2(48,0)
			h.Trim.star(h,at,Color("babaff"),2)
			h.Trim.star(h,at+Vector2.from_angle(mon.star*5.)*16.,h.GOLD,1)
		var from:Vector2=h._pos(mon.body.position)
		if mon.get("chill",0.)>0.:
			ellipse(h,from,scale*.87,Color("91d3ff"),2.)
			for j in range(5):h._diamond(from+Vector2.from_angle(j*1.256+g.anim_time)*Vector2(scale*.89,scale*.44)-Vector2.UP*(-scale*.21),3.,Color("c3f5ff"))
		if mon.windup>0.:
			var phase:float=1.-mon.windup/mon.period
			if mon.id=="comet" and mon.phase%2==0:
				var aim:Vector3=mon.target-mon.body.position
				var heading:=atan2(-aim.z,aim.x)
				for i in 6:
					var v:=Vector2.from_angle(heading+TAU*i/6.)*(.8+phase*1.6)
					h.Trim.star(h,h._pos(mon.body.position+Vector3(v.x,.94,v.y)),ORANGE,1)
			elif mon.attack==4 or mon.attack==5:
				var ring:bool=mon.attack==5
				var p:Vector2=from if ring else h._pos(mon.target)
				var r:float=scale*(1.94 if ring else battle.keeper.RADIUS)
				ellipse(h,p,r,ORANGE,3.)
				ellipse(h,p,r*phase,Color(ORANGE,.72),5.)
				if ring:
					for j in range(12):
						var v:=Vector2.from_angle(TAU*j/12.)*Vector2(r,r*absf(g.camera.basis.z.y))
						h.draw_line(p+v*.98,p+v*1.22,ORANGE,2.)
				if not g.cinematic:h._txt(p+Vector2(0,32),"环射" if ring else "离开潮圈",17,ORANGE,true)
			elif mon.attack==3:
				var hit:Vector2=h._pos(mon.target)
				h.draw_line(from,hit,Color(1.,.25,.15,.35),30.)
				h.draw_line(from,hit,ORANGE,3.)
				h.draw_circle(hit,11.+phase*10.,ORANGE,false,2.)
			elif mon.attack==1:
				ellipse(h,from,battle.DAMAGE_RADIUS*scale,ORANGE,3.)
				ellipse(h,from,battle.DAMAGE_RADIUS*phase*scale,Color(ORANGE,.66),4.)
				if not g.cinematic: h._txt(from+Vector2(0,44),"重钳    /    闪避",17,ORANGE,true)
			else:
				var source:Vector2=from-Vector2(0,scale*(.94 if mon.boss else 1.14))
				var end:Vector2=h._pos(mon.target+Vector3.UP*.73)
				h.draw_dashed_line(source,end,Color(ORANGE,.81),2.1,10.)
				h.draw_arc(end,12.+phase*9.,0.,TAU,30,ORANGE,2.)
		if g.cinematic: continue
		if mon.awake or mon.boss:
			var width:=127. if mon.boss else 74.
			var anchor:Vector2=from-Vector2(0,scale*(4.68 if mon.id=="oracle" else (3.08 if mon.boss else 1.98)))
			h.draw_rect(Rect2(anchor-Vector2(width*.5+2.,2.),Vector2(width+4.,9.)),h.INK)
			if mon.get("trail_hp",0.)>mon.hp:
				h.draw_rect(Rect2(anchor-Vector2(width*.5,0.),Vector2(width*mon.trail_hp/mon.max,5.)),h.PEARL)
			h.draw_rect(Rect2(anchor-Vector2(width*.5,0.),Vector2(width*float(mon.hp)/mon.max,5.)),ORANGE)
			if mon.boss:
				for tick in range(1,4):
					h.draw_rect(Rect2(anchor+Vector2(width*(tick*.25-.5),0.),Vector2(1.5,5.)),h.INK)
			var title:String={"ram":"机械角兽","jelly":"浮游电母","oracle":"潮汐守望者","guardian":"沉钟闸蟹"}.get(mon.id,"织电蛾")
			h._txt(anchor-Vector2(0,10),mon.get("name",title),17,h.PEARL,true)
	for shot in battle.shots:
		var at:Vector2=h._pos(shot.pos)
		if shot.get("lunar",false):
			h.draw_line(at,h._pos(shot.pos-shot.velocity*.135),Color("71e4ffc8"),6.,true)
			h.draw_circle(at,10.,Color("8771ffa9"))
			h._diamond(at,6.,h.PEARL)
			continue
		h.draw_line(at,h._pos(shot.pos-shot.velocity*.091),Color("ff683ed1"),5.,true)
		h.draw_circle(at,8.,Color("fc5824a6"))
		h.draw_circle(at,4.,Color("ffeba1"))
	for beam in battle.beams:
		var a:Vector2=h._pos(beam.start)
		var b:Vector2=h._pos(beam.end)
		if beam.get("twin",false):
			var off:Vector2=(b-a).orthogonal().normalized()*4.
			for j in range(1,24):
				var p:=a.lerp(b,j/24.)
				for side in [-1,1]:
					var v:Vector2=p+off*side*sin(PI*j/24.)*2.5
					h.Trim.star(h,v,Color("acb6ff") if side<0 else GOLD,1)
			continue
		h.draw_line(a,b,Color(beam.get("tint",MOON),beam.life*3.8),18. if beam.get("rail",false) else 10.,true)
		h.draw_line(a,b,Color(.86,1.,1.,beam.life*5.5),2.5,true)
	for impact in battle.hits:
		var p:Vector2=h._pos(impact.pos)
		if impact.type=="heal":
			var rise:float=.66-impact.life
			h._txt(p-Vector2(0,42.+rise*76.),"+%d"%impact.amount,23,Color(Color("adffab"),minf(1.,impact.life*3.)),true)
		elif impact.type=="emp":
			var radius:float=impact.radius*scale*(1.-impact.life/.46)
			ellipse(h,p,radius,Color(impact.tint,impact.life*2.1),4.)
			ellipse(h,p,radius*.82,Color(h.PEARL,impact.life*1.8),2.)
		elif impact.type=="radio":
			for j in range(3):
				ellipse(h,p-Vector2.UP*(-scale*(.8-impact.life)*2.8+j*scale*.23),scale*.75,Color(MOON,impact.life),2.)
		elif impact.type=="block":
			Sparks.strike(h,p,impact.life/impact.get("span",.24),GOLD if impact.get("perfect",false) else MOON,impact.get("perfect",false))
		elif impact.type=="burst":
			var r:float=scale*battle.keeper.BURST_RANGE*(1.-impact.life/.52)
			ellipse(h,p,r,Color(MOON,impact.life*1.84),5.)
			ellipse(h,p,r*.93,Color(h.PEARL,impact.life*1.57),2.)
		elif impact.type=="combo":
			ellipse(h,p,scale*2.54*(1.-impact.life),Color(MOON,impact.life*2.),4.)
		elif impact.type=="wave":
			ellipse(h,p,scale*battle.DAMAGE_RADIUS*(1.-impact.life),Color(ORANGE,impact.life*2.),6.)
		else:
			var tone:Color=ORANGE if impact.type=="injury" else impact.get("tint",GOLD)
			if not g.cinematic and impact.has("amount"):
				h._txt(p-Vector2(-18.,27.+(.34-impact.life)*89.),str(impact.amount),25 if impact.amount>=2 else 20,Color(h.PEARL,minf(1.,impact.life*6.)),true)
			Sparks.strike(h,p,impact.life/.34,tone,impact.get("amount",0)>=3)

static func status(h,g)->void:
	var q=g.journey
	var f=q.field
	var txt:String="地底" if q.zone in ["vault","sanctum"] else f.WEATHER[f.weather()]
	var height:=142 if q.zone=="pump" else 109
	h.Trim.box(h,Rect2(29,98,473,height),Color("071626c9"))
	h._txt(Vector2(46,123),f.clock_text()+"     "+txt+"    "+("避风" if f.safe else ("夜间" if f.night() else "野外")),17,h.ICE)
	for i in range(f.max_hp()):
		h.draw_rect(Rect2(46+24*i,142,20,7),Color("ff9669") if g.health>i else Color("344054"))
	var list:=[["体温",f.heat,Color("ffb46f")],["饱腹",f.food,Color("b8e59e")],["脉冲",g.encounters.energy,MOON]]
	for i in range(3):
		var p:=Vector2(46+i*151,183)
		var fraction:float=list[i][1]*.01
		h._txt(p,list[i][0],15,h.MUTED)
		h.draw_rect(Rect2(p+Vector2(40,-9),Vector2(89,5)),Color("193046dc"))
		h.draw_rect(Rect2(p+Vector2(40,-9),Vector2(89*fraction,5)),list[i][2] if fraction>.22 or i==2 else Color("ff6749"))
	if q.zone=="pump":preload("res://ui/shore.gd").state(h,g)
	if g.motion.guard_cool>0. or g.dash_cool>0. or g.encounters.combo>0 or g.watch.active:
		for i in range(2):
			var time:float=g.motion.guard_cool if i==0 else g.dash_cool
			var ratio:float=1.-clampf(time/(.79 if i==0 else (.54 if q.log.done("race") else .74)),0.,1.)
			if i==1 and q.kit.has("boots") and g.motion.step_window>0. and g.dash<=0.:ratio=1.
			var left:=Vector2(234+i*112,147)
			h._txt(left+Vector2(0,4),"Q" if i==0 else "闪避",14,h.ICE if ratio>=1. else h.MUTED)
			h.draw_rect(Rect2(left+Vector2(35,-5),Vector2(62,4)),h.INK)
			h.draw_rect(Rect2(left+Vector2(35,-5),Vector2(62*ratio,4)),h.ICE if ratio>=1. else h.GOLD)
	if q.log.done("watch") and q.zone not in ["vault","sanctum"]:
		h._txt(Vector2(310,123),"下一阵  %s  ·  %d 秒"%[f.WEATHER[(f.weather()+1)%4],ceili(68.-fposmod(f.seconds,68.))],16,h.GOLD)
	if g.watch.active:
		var w=g.watch
		var target:Vector2=h._pos(w.target)
		ellipse(h,target,h.camera_scale()*.97,h.ICE,1.9)
		h.draw_rect(Rect2(546,20,350,87),h.INK)
		h._txt(Vector2(574,55),"值守   %d / 3      信标   %d / %d"%[w.wave,w.hp,w.cap],19,h.GOLD)
		h.draw_rect(Rect2(574,76,289,7),Color("283644"))
		h.draw_rect(Rect2(574,76,289.*w.hp/maxf(1.,w.cap),7),h.ICE)
	if g.encounters.combo>0 or g.encounters.overdrive>0:
		h._txt(Vector2(52,250 if q.zone=="pump" else 215),"强化反击" if g.encounters.overdrive>0 else "%d 连击"%g.encounters.combo,17,h.GOLD)
	var kit=q.kit
	var timers:Dictionary=kit.timers
	var badges:=[]
	if kit.stock[kit.quick]>0:badges.append("Z  "+kit.DATA[kit.quick][0]+" × %d"%kit.stock[kit.quick])
	if kit.ally!="":badges.append("X  "+g.Story.NAME[kit.ally]+("  %d 秒"%ceili(timers.support) if timers.support>0 else ""))
	for item in ["shield","tonic","speed","lesson"]:
		if timers[item]>0.:badges.append({"shield":"日环","tonic":"赤焰","speed":"风叶","lesson":"格挡"}[item]+" %d 秒"%ceili(timers[item]))
	if g.motion.step_window>0. and kit.has("boots"):badges.append("燕返")
	if not badges.is_empty():h._txt(Vector2(46,728),"     ".join(badges),17,h.ICE)
	if q.zone=="wild" and kit.has("lens"):
		var distance:=INF
		var bearing:=Vector2.ZERO
		for k in g.poi:
			if not k.begins_with("field_ore"):continue
			var delta:Vector3=g.poi[k]-g.hero.position
			var dir:=Vector2(delta.x,delta.z)
			if dir.length()<distance:
				distance=dir.length()
				bearing=dir.normalized()
		if distance<INF:
			h._txt(Vector2(1195,143),"铜矿  %.1f 米"%distance,17,h.ICE)
			var origin:=Vector2(1162,136)
			h.draw_circle(origin,16,Color("123047cc"))
			h.draw_line(origin,origin+bearing*11,h.ICE,3.,true)
			h._diamond(origin+bearing*11,3.,h.GOLD)
	if q.zone=="wild":h._txt(Vector2(1194,106),g.Site.Frontier.subregion(g.hero.position),18,h.ICE)
	if q.zone=="dam":
		h._txt(Vector2(1219,104),"低潮   ·   入口显露" if f.low_tide() else "距退潮   %02d 秒"%f.wait_for_ebb(),17,MOON)
	if q.zone=="sanctum" and not q.log.done("oracle"):
		h._txt(Vector2(1137,104),"钟盘    %d / 3       %s"%[g.encounters.keeper.synced,g.encounters.keeper.NAMES[g.encounters.keeper.synced]],17,MOON)
	if q.log.done("oracle"):
		var rest:float=g.encounters.keeper.cooldown
		h._txt(Vector2(631,773),"G    回潮"+("   %.1f 秒"%rest if rest>0. else ""),18,h.ICE)
	h.Trim.controls(h,Vector2(42,773),[["J","刀击"],["K","脉冲"],["Q","格挡"],["Space","闪避"],["H","进食"]])

