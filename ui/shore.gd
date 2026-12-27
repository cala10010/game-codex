extends RefCounted
const FIELD=preload("res://core/field.gd")


static func panel(d,g)->void:
	var s=g.journey.shift
	var f=g.journey.field
	var names:={"river_hut":"屋檐下","river_stove":"芦湾暖炉" if s.stove else "熄了火的炉架",
		"rain_tank":"雨水罐","steps_garden":"河边的玻璃房","plan":"芦湾营地"}
	d.draw_rect(Rect2(0,0,1440,810),Color("03091372"))
	d.draw_rect(Rect2(165,109,1110,592),Color("071521f4"))
	d.draw_rect(Rect2(165,109,1110,3),d.GOLD)
	d._txt(Vector2(213,164),"弥雨星     /     泵站南岸            "+f.clock_text()+"    "+f.WEATHER[f.weather()],18,d.ICE)
	d._txt(Vector2(210,223),names[s.desk],36)
	d._txt(Vector2(976,165),"水壶   %d / 3        热饭   %d"%( [s.flask,f.bag.meal] ),19)
	var stat:String="饱腹  %d     体温  %d     湿度  %d%%"%[roundi(f.food),roundi(f.heat),roundi(s.soak)]
	if s.desk=="rain_tank":stat="罐中   %.1f / 3   杯        水壶   %d / 3   杯"%[s.tank,s.flask]
	elif s.desk=="steps_garden":stat="灯果   %d        收成   %d   次"%[f.bag.fruit,s.harvests]
	elif s.desk=="river_stove" or s.desk=="plan":
		stat="废合金   %d     电池   %d     灯果   %d"%[f.bag.alloy,f.bag.cell,f.bag.fruit]
	d._txt(Vector2(874,219),stat,18,d.MUTED)
	d.draw_rect(Rect2(210,251,1020,1),Color("47505c"))
	var rows:Array=s.rows(g)
	for j in range(rows.size()):
		var chosen:bool=j==s.choice
		var y:=291.+64*j
		if chosen:
			d.draw_rect(Rect2(211,y-29,391,57),Color("1e3548"))
			d.draw_rect(Rect2(211,y-29,3,57),d.GOLD)
		d._txt(Vector2(237,y+7),"0%d"%(j+1),16,d.GOLD if chosen else d.MUTED)
		d._txt(Vector2(298,y+8),rows[j][1],21,d.PEARL if chosen else d.MUTED)
	var item:Array=rows[s.choice]
	d.objects.icon(item[0],Vector2(913,387+roundf(sin(d.t*2.5)*2.)),Vector2(369,213))
	d._txt(Vector2(911,546),item[2],19,d.PEARL,true)
	d.draw_rect(Rect2(210,588,1020,1),Color("34475b"))
	d._txt(Vector2(211,653),"W  S    选择         E    确定         Esc    离开",19,d.MUTED)
	if not s.hint.is_empty():d._txt(Vector2(671,653),s.hint,18,d.GOLD)
	elif s.desk=="plan":d._txt(Vector2(708,653),"选择地点后按 V 查看路线，走到跟前按 E。",18,d.GOLD)
	else:
		var to:int=ceili(68.-fposmod(f.seconds,68.))
		d._txt(Vector2(951,653),"约 %d 秒后转%s"%[to,f.WEATHER[(f.weather()+1)%4]],18,d.ICE)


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
