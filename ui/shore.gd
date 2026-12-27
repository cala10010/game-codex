extends RefCounted
const FIELD=preload("res://core/field.gd")
const SUPPLY:=Rect2(654,601,237,48)
const EAT:=Rect2(971,131,177,48)
const EXIT:=Rect2(1155,131,87,48)

static func gauge(d,p:Vector2,amount:float)->void:
	for i in 3:
		var box:=Rect2(p+Vector2(59*i,0),Vector2(53,12))
		d.draw_rect(box,Color("354558"))
		var level:=clampf(amount-i,0.,1.)
		var fill:=51. if level>=1.-.0000001 else minf(49.,floorf(51.*level))
		if fill<1.:continue
		d.draw_rect(Rect2(box.position+Vector2.ONE,Vector2(fill,10)),d.ICE if fill==51. else Color("39829c"))
		d.draw_rect(Rect2(box.position+Vector2.ONE,Vector2(fill,2)),Color("ccf8f3"))

static func need(g)->String:
	var s=g.journey.shift
	return s.Kitchen.missing(g.journey,s.rows(g)[s.choice][3])


static func panel(d,g)->void:
	var s=g.journey.shift
	var f=g.journey.field
	var names:={"river_hut":"屋檐下","river_stove":"芦湾暖炉" if s.stove else "熄了火的炉架",
		"rain_tank":"雨水罐","steps_garden":"河边的玻璃房","plan":"芦湾营地"}
	d.draw_rect(Rect2(0,0,1440,810),Color("03091372"))
	d.Trim.frame(d,Rect2(165,96,1110,618))
	d._txt(Vector2(213,163),"弥雨星    /    泵站南岸        "+f.clock_text()+"    "+f.WEATHER[f.weather()],18,d.ICE)
	d._txt(Vector2(210,223),names[s.desk],36)
	var food:Color=d.GOLD if f.food<25. or f.heat<25. else d.ICE
	d.Trim.plaque(d,EAT,food)
	d.Trim.cap(d,Vector2(985,162),"H",food)
	d._txt(Vector2(1025,162),"热饭 × %d"%f.bag.meal,18,d.PEARL)
	d.Trim.plaque(d,EXIT,d.MUTED)
	d._txt(Vector2(1198,162),"返回",18,d.PEARL,true)
	gauge(d,Vector2(815,207),s.flask)
	d._txt(Vector2(693,220),"水壶  %d / 3"%s.flask,18,d.PEARL)
	d._txt(Vector2(1024,220),"灯果  %d"%f.bag.fruit,18,d.PEARL)
	d.draw_rect(Rect2(210,247,1020,2),Color("47505c"))
	var rows:Array=s.rows(g)
	for j in range(rows.size()):
		var chosen:bool=j==s.choice
		var y:=291.+64*j
		if chosen:d.Trim.focus(d,Rect2(211,y-29,391,57))
		d._txt(Vector2(237,y+7),"0%d"%(j+1),16,d.GOLD if chosen else d.MUTED)
		d._txt(Vector2(298,y+8),rows[j][1],21,d.PEARL if chosen else d.MUTED)
	var item:Array=rows[s.choice]
	d.objects.icon(item[0],Vector2(920,363+roundf(sin(d.t*2.5)*2.)),Vector2(367,187))
	var stat:="饱腹 %d     体温 %d     湿度 %d%%"%[roundi(f.food),roundi(f.heat),roundi(s.soak)]
	if s.desk=="rain_tank" or item[3]=="find_water":
		gauge(d,Vector2(761,487),s.tank)
		d._txt(Vector2(966,500),"罐中可取 %d 杯"%s.available(),19,d.ICE)
	elif s.desk=="steps_garden" or item[3]=="find_pots":
		d._txt(Vector2(920,500),s.crop_text(f.seconds),19,d.GOLD,true)
	elif item[3] in ["build","salvage","find_fire"] and not s.stove:
		d._txt(Vector2(920,500),"废合金   %d / 3       电池   %d / 1"%[f.bag.alloy,f.bag.cell],19,d.GOLD,true)
	else:d._txt(Vector2(920,500),stat,19,d.ICE,true)
	d._txt(Vector2(920,546),item[2],19,d.PEARL,true)
	d.draw_rect(Rect2(210,584,1020,2),Color("34475b"))
	d.Trim.controls(d,Vector2(213,658),[["W S","选择"],["E","确定"],["Esc","离开"]])
	var target:=need(g)
	if target!="":
		d.Trim.plaque(d,SUPPLY,d.ICE)
		d.Trim.cap(d,Vector2(678,633),"F",d.ICE)
		d._txt(Vector2(731,633),s.Kitchen.label(target),19,d.PEARL)
		d._txt(Vector2(912,632),"沿地灯走，V 查看地图" if g.settings.values[5]==1 else "按 V 可查看地图路线",16,d.MUTED)
		var text:String=s.hint if s.hint!="" else "时间暂停，离开菜单后继续。"
		d._txt(Vector2(917,680),text,18,d.GOLD if s.hint!="" else d.MUTED,true)
	elif not s.hint.is_empty():d._txt(Vector2(922,651),s.hint,18,d.GOLD,true)
	else:
		var to:int=ceili(68.-fposmod(f.seconds,68.))
		d._txt(Vector2(920,643),"时间暂停    /    离开后约 %d 秒转%s"%[to,f.WEATHER[(f.weather()+1)%4]],18,d.MUTED,true)
		d._txt(Vector2(920,674),"选好地点后按 V 看路线" if s.desk=="plan" else "鼠标再点选中项即可确认",16,d.MUTED,true)


static func state(d,g)->void:
	var f=g.journey.field
	var shift=g.journey.shift
	var protect:String="  ·  防湿 %d 秒"%ceili(shift.dry) if shift.dry>0. else ""
	var status:String="衣服干爽" if shift.soak<12. else "潮湿 %d%%"%roundi(shift.soak)
	if shift.soak>=74.:status="湿透，容易失温"
	var ink:Color=d.GOLD if shift.soak>=74. else d.ICE if f.safe or shift.dry>0. else d.MUTED
	if f.safe and shift.soak>2.:status="烘干中  %d%%"%roundi(shift.soak)
	d._txt(Vector2(47,218),status+protect,16,ink)
	d._txt(Vector2(281,218),"H  热饭 × %d      B  营地"%f.bag.meal,16,d.GOLD if f.food<25. or f.heat<25. else d.MUTED)
	if g.hero.position.z>9.2 and g.menu.focus=="" and g.notice_life<=0.:
		var p:Vector2=d._pos(g.at(g.Site.Strand.FIRE)+Vector3.UP*1.74)
		if not shift.stove and g.nearby!="river_stove" and g.target_id!="river_stove" and Rect2(220,220,980,333).has_point(p):
			d.draw_rect(Rect2(p-Vector2(58,24),Vector2(116,33)),d.INK)
			d._txt(p,"可修暖炉",16,d.GOLD,true)
		var t:int=shift.growth(f.seconds)
		if t>=0:
			p=d._pos(g.at(shift.POTS)+Vector3.UP*3.21)
			if Rect2(120,153,1150,385).has_point(p):
				d.draw_rect(Rect2(p-Vector2(63,25),Vector2(126,36)),d.INK)
				d._txt(p,"已成熟" if t==0 else "还要 %d 秒"%t,16,d.GOLD,true)
