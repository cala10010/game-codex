extends RefCounted
const H=preload("res://core/habitat.gd")

static func grid(h,g)->void:
	var q=g.journey
	var f=q.field
	var base=q.settlement
	var tool=g.builder
	var id:String=H.KINDS[tool.blueprint]
	var selected:String=str(tool.cell)
	for i in range(base.columns*base.rows):
		if base.wild and (absi(i%base.columns-tool.cell%base.columns)>10 or absi(int(i/base.columns)-int(tool.cell/base.columns))>10):continue
		var center:Vector2=base.location(i)
		var top:Vector2=h._pos(g.at(center-Vector2(.99,1.05)))
		var end:Vector2=h._pos(g.at(center+Vector2(.99,1.05)))
		var occupied:bool=base.plots.has(str(i))
		var active:bool=i==tool.cell
		var hue:Color=(h.GOLD if occupied else h.ICE) if active else Color("cfefdf69")
		if i in tool.blocked:hue=Color("cd73527d") if not active else Color("ff956b")
		if active:
			if not occupied and (tool.clearance(g,id)!="" or (tool.moving<0 and not f.can_pay(H.COST[id]))):hue=Color("ff956b")
			if tool.moving>=0 and occupied and tool.moving!=i:hue=Color("ff956b")
			h.draw_rect(Rect2(top,end-top),Color(hue,.27))
			if occupied or id in ["stone","floor"]:h._diamond((top+end)*.5,9,hue)
			for corner in [top,end,Vector2(top.x,end.y),Vector2(end.x,top.y)]:
				var u:Vector2=((top+end)*.5-corner).sign()
				h.draw_line(corner,corner+Vector2(17*u.x,0),hue,5.)
				h.draw_line(corner,corner+Vector2(0,13*u.y),hue,5.)
			if id in ["wall","fence"]:
				var delta:=Vector2(0,26) if tool.turn else Vector2(56,0)
				h.draw_line((top+end)*.5-delta,(top+end)*.5+delta,hue,6.)
		h.draw_rect(Rect2(top,end-top),hue,false,3. if active else 1.)
		if occupied:
			var t:Dictionary=base.plots[str(i)]
			var p:Vector2=Vector2(top.x+6,end.y-8)
			h._txt(p,H.LABEL[t.kind]+(" II" if t.level==2 else ""),14,h.PEARL)
	h.draw_rect(Rect2(0,0,1440,134),Color("061427ef"))
	h._txt(Vector2(42,42),("风息原" if base.wild else "南滩工地")+"    /    %02d · %02d"%[tool.cell%base.columns+1,int(tool.cell/base.columns)+1],21,h.PEARL)
	h._txt(Vector2(410,42),"供电   %d   /   负载   %d"%[base.supply(),base.demand()],20,h.ICE if base.powered() else Color("ff866a"))
	h._txt(Vector2(747,42),"合金 %d     纤维 %d     电池 %d     灯果 %d     回声晶 %d"%[f.bag.alloy,f.bag.fiber,f.bag.cell,f.bag.fruit,f.bag.glass],18,h.MUTED)
	var page:int=9 if tool.blueprint>=9 else 0
	for i in range(page,mini(page+9,H.KINDS.size())):
		var x:float=35+(i-page)*152
		if tool.blueprint==i:h.draw_rect(Rect2(x,68,149,47),Color("305261"))
		h._txt(Vector2(x+73,99),str(i-page+1)+"  "+H.LABEL[H.KINDS[i]],17,h.GOLD if i==tool.blueprint else h.MUTED,true)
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
	var help:String=tool.status if tool.status!="" else H.TIP[name_id]
	if tool.moving>=0 and tool.status=="":help="搬迁 "+H.LABEL[id]+"    /    E 落下，Esc 原地保留"
	if tool.status=="" and plot.is_empty() and tool.clearance(g,id)!="":help=tool.clearance(g,id)
	if tool.status=="" and not plot.is_empty() and tool.moving>=0 and tool.moving!=tool.cell:
		help="目的地已有设施。按 Esc 可保留原来的位置。"
	if tool.status=="" and plot.is_empty() and tool.moving<0 and tool.clearance(g,id)=="":
		var shortage:={}
		for k in H.COST[id]:
			var lack:int=H.COST[id][k]-f.bag[k]
			if lack>0:shortage[k]=lack
		if not shortage.is_empty():help="还缺    /    "+f.describe(shortage)
		else:
			var load_after:int=base.demand()+{"turret":2,"benchkit":1,"relay_pad":1,"press":2,"dome":1}.get(id,0)
			if load_after>base.supply() and load_after>base.demand():help="建好后还缺 %d 格电力。先建日光电池板，或升级已有电池板。"%(load_after-base.supply())
	if page==9:h._txt(Vector2(993,99),"铜矿 %d      树脂 %d       Tab 返回"%[f.bag.ore,f.bag.resin],17,h.ICE)
	h._txt(Vector2(44,744),help,20,h.GOLD)
	h._txt(Vector2(44,786),"方向键  选格     1–9  选图     Tab  换页     E  安放     Y  移动     Z  旋转墙或护栏     R  升级     X  回收     B  离开",17,h.MUTED)

