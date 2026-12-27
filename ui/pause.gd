extends RefCounted
## Draw from the exact same hit rectangles used by the pointer.
const ROW:=Rect2(308,212,824,59)
const TRACK:=Rect2(622,222,390,39)
const BACK:=Rect2(844,628,288,56)
const RESET:=Rect2(770,536,305,56)
const CANCEL:=Rect2(365,536,281,56)
const CARDS:=[
	[KEY_ESCAPE,"Esc","继续游戏"],[KEY_F4,"F4","声音和画面"],[KEY_F1,"F1","船员手册"],
	[KEY_R,"R","重新开始"],[KEY_Q,"Q","保存并退出"]]

static func item(g,i:int)->Array:
	if i==3 and g.watch.active:return [KEY_Y,"Y","撤离值守"]
	return CARDS[i]

static func card(i:int)->Rect2:
	return Rect2(718,204+76*i,427,61)

static func button(h,box:Rect2,code:String,title:String,colour:Color)->void:
	h.Trim.plaque(h,box,colour,Color("13273a"))
	var x:=box.position.x+20
	var y:=box.get_center().y+7
	h.Trim.cap(h,Vector2(x,y),code,colour)
	h._txt(Vector2(x+75,y),title,20,h.PEARL)

static func pause(h,g)->void:
	var pref=g.settings
	var q=g.journey
	h.Trim.frame(h,Rect2(218,90,1004,630))
	h._txt(Vector2(282,156),"BEACON   /   07      ·      航行暂停",19,h.ICE)
	h._txt(Vector2(280,211),g.Atlas.PLACES[q.zone][0],35)
	h._txt(Vector2(282,247),g.neighborhood()+"     /     "+q.field.clock_text(),19,h.MUTED)
	h.objects.icon("wick" if q.lamp!="" else "rescue",Vector2(469,390+roundf(3*sin(h.t*1.8))),Vector2(320,190))
	h._txt(Vector2(283,525),"当前目标",17,h.ICE)
	h.Pages.Maps.paragraph(h,Vector2(283,563),g.objective(),380,19,h.GOLD)
	h.draw_rect(Rect2(276,610,889,2),Color("345062"))
	for i in CARDS.size():
		var entry:=item(g,i)
		button(h,card(i),entry[1],entry[2],h.GOLD if i==0 else h.ICE if i<3 else h.MUTED)
	var text:="进度自动保存。读档从本区入口出发。"
	if AudioServer.is_bus_mute(0):text="声音已关闭。按 M 恢复。"
	if pref.failed:text="设置未能写入。本次游戏仍可使用。"
	if q.write_failed:text="存档写入失败。请检查磁盘空间，再按 Q 重试。按住 Shift 再按 Q 可放弃本次保存并退出。"
	h._txt(Vector2(282,664),text,17 if q.write_failed else 19,Color("ffa177") if q.write_failed or pref.failed else h.MUTED)

static func reset(h,g)->void:
	h.Trim.frame(h,Rect2(292,193,856,461))
	h._txt(Vector2(366,263),"迟星号    /    新航程",18,h.ICE)
	h._txt(Vector2(365,321),"要从头开始吗？",35)
	h._txt(Vector2(365,383),"新航程会替换当前进度，灯位、委托和营地也会重置。",21)
	h._txt(Vector2(365,435),"声音和画面设置会保留。",18,h.MUTED)
	if g.journey.write_failed:h._txt(Vector2(365,489),"新进度未写入，仍保留原航程。",18,Color("ffb690"))
	button(h,CANCEL,"Esc","保留原航程",h.ICE)
	button(h,RESET,"E","确认重新开始",Color("ffa477"))

static func options(h,g)->void:
	var pref=g.settings
	h.Trim.frame(h,Rect2(241,72,958,672))
	h._txt(Vector2(309,139),"迟星号    /    终端设置",18,h.ICE)
	h._txt(Vector2(308,189),"声音和画面",34)
	for i in range(pref.NAMES.size()):
		var box:=ROW
		box.position.y+=i*66.
		var selected:bool=pref.cursor==i
		var colour:Color=h.GOLD if selected else h.ICE
		if selected:h.Trim.focus(h,box)
		h._txt(box.position+Vector2(24,37),pref.NAMES[i],21,colour if selected else h.PEARL)
		if i<3:
			for j in range(10):
				var seg:=Rect2(TRACK.position.x+j*39+2,box.position.y+20,33,20)
				h.draw_rect(seg,colour.darkened(.45) if j<pref.values[i] else Color("30475a"))
				if j<pref.values[i]:
					seg.size.y-=4
					h.draw_rect(seg,colour)
			h._txt(box.position+Vector2(744,37),"%d%%"%(pref.values[i]*10),18,h.PEARL)
		else:
			h._txt(box.position+Vector2(742,37),"开启" if pref.values[i] else "关闭",19,colour)
	h._txt(Vector2(314,667),"W S  选择      A D  调整      M  静音" if not AudioServer.is_bus_mute(0) else "当前静音，按 M 恢复声音。",18,h.MUTED)
	button(h,BACK,"Esc","返回暂停菜单",h.ICE)

static func press(g,p:Vector2)->int:
	if g.panel=="pause":
		for i in CARDS.size():
			if card(i).has_point(p):return item(g,i)[0]
	elif g.panel=="reset":
		if CANCEL.has_point(p):return KEY_ESCAPE
		if RESET.has_point(p):return KEY_E
	else:
		if BACK.has_point(p):return KEY_ESCAPE
		var pref=g.settings
		for i in range(pref.NAMES.size()):
			var box:=ROW
			box.position.y+=i*66.
			if not box.has_point(p):continue
			pref.cursor=i
			if i>=3:pref.change(g,i,1)
			elif p.x>=TRACK.position.x-9. and p.x<=TRACK.end.x+9.:
				var value:=clampi(roundi((p.x-TRACK.position.x)/39.),0,10)
				pref.change(g,i,value-pref.values[i])
	return 0
