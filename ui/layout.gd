extends RefCounted
const H=preload("res://core/habitat.gd")

static func grid(h,g)->void:
	var q=g.journey
	var f=q.field
	var base=q.base
	var tool=g.builder
	var id:String=H.KINDS[tool.blueprint]
	var selected:String=str(tool.cell)
	for i in range(H.COUNT):
		var center:Vector2=H.location(i)
		var top:Vector2=h._pos(g.at(center-Vector2(.99,1.05)))
		var end:Vector2=h._pos(g.at(center+Vector2(.99,1.05)))
		var occupied:bool=base.plots.has(str(i))
		var active:bool=i==tool.cell
		var hue:Color=(h.GOLD if occupied else h.ICE) if active else Color("cfefdf69")
		if active:
			h.draw_rect(Rect2(top,end-top),Color(hue,.27))
			h._diamond((top+end)*.5,11,hue)
		h.draw_rect(Rect2(top,end-top),hue,false,3. if active else 1.)
		if occupied:
			var t:Dictionary=base.plots[str(i)]
			var p:Vector2=Vector2(top.x+6,end.y-8)
			h._txt(p,H.LABEL[t.kind]+(" II" if t.level==2 else ""),14,h.PEARL)
	h.draw_rect(Rect2(0,0,1440,134),Color("061427ef"))
	h._txt(Vector2(42,42),"南滩工地    /    %02d · %02d"%[tool.cell%H.WIDTH+1,int(tool.cell/H.WIDTH)+1],21,h.PEARL)
	h._txt(Vector2(410,42),"供电   %d   /   负载   %d"%[base.supply(),base.demand()],20,h.ICE if base.powered() else Color("ff866a"))
	h._txt(Vector2(747,42),"合金 %d     纤维 %d     电池 %d     灯果 %d     回声晶 %d"%[f.bag.alloy,f.bag.fiber,f.bag.cell,f.bag.fruit,f.bag.glass],18,h.MUTED)
	for i in range(H.KINDS.size()):
		var x:float=35+i*152
		if tool.blueprint==i:h.draw_rect(Rect2(x,68,149,47),Color("305261"))
		h._txt(Vector2(x+73,99),str(i+1)+"  "+H.LABEL[H.KINDS[i]],17,h.GOLD if i==tool.blueprint else h.MUTED,true)
	h.draw_rect(Rect2(0,666,1440,144),Color("061427f6"))
	var plot:Dictionary=base.plots.get(selected,{})
	var name_id:String=plot.get("kind",id)
	var instruction:String="图纸    /    "+H.LABEL[id]+"      "+f.describe(H.COST[id])
	if not plot.is_empty():
		instruction="已建    /    "+H.LABEL[name_id]+"  "+("II" if plot.level>1 else "I")
		if H.upgradable(name_id) and plot.level<2: instruction+="        升级     "+f.describe(H.UPGRADE)
		if base.cycle(tool.cell)>0:
			instruction+="        产出倒计时    %d 秒"%base.remaining(tool.cell,f)
	h._txt(Vector2(44,702),instruction,20,h.ICE)
	h._txt(Vector2(44,744),tool.status if tool.status!="" else H.TIP[name_id],20,h.GOLD)
	h._txt(Vector2(44,786),"方向键   选格      1–9 或 Q / F   图纸      E   安放        R   升级        X   回收        B   离开        建造模式时间暂停",17,h.MUTED)

