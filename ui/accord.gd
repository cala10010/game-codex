extends RefCounted
const Maps=preload("res://ui/maps.gd")
const Pages=preload("res://ui/pages.gd")
const Book=preload("res://core/accord.gd")
const HUES=[Color("ffcc80"),Color("87e7e5"),Color("cfafff")]
const RINGS=["外环","中环","内环"]
const PATIO=["野花","柑橘树","阅读椅","微型温室"]

static func draw(h,g)->void:
	h.draw_rect(Rect2(0,0,1440,810),Color("040e1b9c"))
	var a=g.accord
	var q=g.journey
	match g.panel:
		"prisms":prisms(h,g)
		"assembly":assembly(h,g)
		"steward":
			Pages.frame(h,Rect2(236,115,968,585),"长夏号    /    "+a.segment(q)+"    ·    终年有效","湖畔三号室")
			for i in range(4):
				var option:String=["住一晚","更换门廊摆设","翻看信箱","邀人来喝汽水"][i]
				var extra:String=["清晨或黄昏",PATIO[q.patio],"已读" if q.log.done("final_post") else ("有一封新信" if q.log.done("return_beacon") else "空信箱"),"换一张合照" if q.log.done("ring_home") else "留个纪念"][i]
				Pages.row(h,Vector2(278,262+i*68),option,extra,875,a.cursor==i,60,"0%d"%(i+1))
			h._txt(Vector2(288,588),a.tip if a.tip!="" else "下次换轨    /    "+a.segment(q,true),19,h.GOLD)
			h._txt(Vector2(288,652),"W S    选择          E    确认          Esc    离开",18,h.MUTED)
		"ratify":
			Pages.frame(h,Rect2(240,150,960,520),"回声廊桥    /    确认后将写入本次航行记录","签署「"+Book.NAMES[a.draft]+"」")
			Maps.paragraph(h,Vector2(292,334),Book.EFFECTS[a.draft],830,22,HUES[a.draft])
			Pages.row(h,Vector2(288,418),"先听听其他人","返回表决",856,a.cursor==0,58)
			Pages.row(h,Vector2(288,488),"写入星门核心","签署后无法改选",856,a.cursor==1,58)
			h._txt(Vector2(292,611),"W S    选择          E    确认          Esc    返回",17,h.MUTED)
		"gate_routes":
			Pages.frame(h,Rect2(224,102,992,607),"回声廊桥    /    "+Book.NAMES[Book.CHOICES.find(q.log.answers.mandate)],"接驳航班")
			for i in range(a.stops.size()):
				var station:Array=a.stops[i]
				Pages.row(h,Vector2(267,249+i*58),station[1],Book.Atlas.PLACES[station[0]][1],901,a.cursor==i,52,"%02d"%(i+1))
			h._txt(Vector2(275,658),"方向键    选择          E    立即接驳          Esc    留在原地",18,h.MUTED)

static func prisms(h,g)->void:
	var a=g.accord
	var solved:bool=a.phases==Book.TARGET
	Pages.frame(h,Rect2(152,65,1136,677),"长夏号    /    存信人         01    ·    LIGHT   LOCK","折光池")
	h._txt(Vector2(905,155),"目标刻度     外  4       中  1       内  3",20,h.GOLD)
	var center:=Vector2(422,429)
	for i in range(3):
		var active:bool=a.cursor==i
		var color:Color=Book.COLOURS[i]
		var r:float=186.-i*50.
		var at:=func(n:int)->Vector2:return center+Vector2.from_angle(n*TAU/6.-PI*.5)*r
		h.draw_arc(center,r,0,TAU,112,Color(color,.85 if active else .31),3. if active else 1.5,true)
		h.draw_line(center,at.call(a.phases[i]),Color(color,.56),2.,true)
		for k in range(6):
			var p:Vector2=at.call(k)
			var goal:bool=k==Book.TARGET[i]
			var here:bool=k==a.phases[i]
			if goal:h.draw_arc(p,19.,0.,TAU,24,h.PEARL,2.,true)
			h.draw_circle(p,13. if here else 5.,color if here else Color(color,.7))
			if here:h.draw_string(h.FONT,p+Vector2(-5,6),str(k),HORIZONTAL_ALIGNMENT_LEFT,-1,17,Color("081625"))
		Pages.row(h,Vector2(713,257+67*i),RINGS[i]+"    /    "+str(a.phases[i]),"已对齐" if a.phases[i]==Book.TARGET[i] else "目标  "+str(Book.TARGET[i]),492,active,56)
	h._diamond(center,19. if solved else 11.,h.GOLD if solved else h.ICE)
	Maps.paragraph(h,Vector2(733,517),"每转一格，下一环将反转一格。内环与外环也相连。把色点移入白圈。",461,19,h.MUTED)
	Maps.paragraph(h,Vector2(733,612),"光路重合。按 E 读取记忆。" if solved else a.tip,461,18,h.GOLD)
	h._txt(Vector2(210,698),"A D   选环       W S   调整       E   校验       Q   提示       R   复位       Esc   离开",18,h.MUTED)

static func assembly(h,g)->void:
	var a=g.accord
	var q=g.journey
	var sealed:bool=q.log.done("return_beacon")
	var voices:=Book.signatures(q)
	Pages.frame(h,Rect2(102,39,1236,730),"零号观测站    /    终章     ·     回信","星门的去向" if not sealed else "星门公约    /    "+Book.NAMES[a.cursor])
	h._txt(Vector2(1023,132),"已送达    %d    份意见"%voices.size(),20,h.ICE)
	h._txt(Vector2(149,214),"在场的居民",21,h.GOLD)
	var counts:=[0,0,0]
	for i in range(voices.size()):
		var v:Array=voices[i]
		counts[v[2]]+=1
		var y:=264+i*48
		h._diamond(Vector2(158,y-6),5.,HUES[v[2]])
		h._txt(Vector2(181,y),v[1],18,h.PEARL)
		h._txt(Vector2(296,y),v[3],17,h.MUTED)
	h.draw_line(Vector2(691,190),Vector2(691,660),Pages.LINE)
	h._txt(Vector2(734,214),"代理人签署" if sealed else "你持有最后一枚核心",21,h.GOLD)
	for i in range(3):
		Pages.row(h,Vector2(730,242+i*70),Book.NAMES[i],"赞成   %d"%counts[i],552,a.cursor==i,57,"%02d"%(i+1))
		h._diamond(Vector2(1011,270+i*70),6.,HUES[i])
	Maps.paragraph(h,Vector2(748,510),Book.EFFECTS[a.cursor],509,20,HUES[a.cursor])
	Maps.paragraph(h,Vector2(148,663),"签名归档，东侧引航台已启用。" if sealed else "完成聚落委托后，会有更多意见送达。签署前可随时离开。",1026,17,h.MUTED)
	h._txt(Vector2(148,723),"E    返回" if sealed else "方向键    比较方案          E    核对条款          Esc    稍后再议",18,h.ICE)

