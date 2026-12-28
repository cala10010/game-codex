extends RefCounted
const Jobs=preload("res://core/jobs.gd")
const Fleet=preload("res://ui/fleet.gd")
const SIGHT:=Rect2(178,179,1084,356)
const REPLAY:=Rect2(868,550,380,73)
const SWITCH:=Rect2(960,106,298,58)
const ROW:=Rect2(202,265,387,62)


static func board(h,g)->void:
	var s=g.journey.shift
	var j=g.gigs
	var i:int=j.index
	var active:bool=s.work>=0
	h.draw_rect(Rect2(0,0,1440,810),Color("04091496"))
	h.Trim.frame(h,Rect2(152,100,1136,610))
	h._txt(Vector2(203,165),"灯塔七号     /     夜班泊位",18,h.ICE)
	h._txt(Vector2(201,219),"夹在值班簿里的便条",36)
	h._txt(Vector2(1021,165),"已交班   %02d   次"%s.rotations,18,h.GOLD)
	var line:="回执   %d / 4     ·     集齐后听泊位短波"%s.signatures()
	if s.stamps==15:line="短波机有你的留言" if s.tape=="" else "芦湾长椅上有一台收音机"
	if s.listened:
		line="回信已播完   ·   "+j.Air.name_of(s) if s.aired==3 else ("短波机等着播你的回信" if s.aired!=s.recorded else "到芦湾的小屋和暖炉录一段回信")
	h._txt(Vector2(889,217),line,18,h.ICE)
	h.draw_rect(Rect2(201,241,1031,2),Color("3c5063"))
	for n in range(4):
		var p:=ROW.position+Vector2(0,n*77)
		var on:bool=n==i
		if on:h.Trim.focus(h,Rect2(p,ROW.size))
		h._txt(p+Vector2(23,40),g.point_name(Jobs.CLIENT[n]),19,h.GOLD if on else h.MUTED)
		h._txt(p+Vector2(121,41),Jobs.TITLE[n],21,h.PEARL if on else h.MUTED)
		if s.stamped(n):h.Trim.star(h,p+Vector2(354,30),h.GOLD)
		if active and not on:h.draw_rect(Rect2(p,ROW.size),Color("0b192caa"))
	h.draw_rect(Rect2(630,269,2,285),Color("304858"))
	h.objects.icon(Jobs.ICON[i],Vector2(950,346+roundf(2.*sin(h.t*2.))),Vector2(300,166))
	for text in range(2):h._txt(Vector2(950,483+text*38),Jobs.LETTER[i].split("\n")[text],21,h.PEARL,true)
	h.draw_rect(Rect2(201,583,1031,2),Color("3c5063"))
	h._txt(Vector2(203,622),("手头的事    /    "+j.caption(g)) if active else "%s    /    %d 港币"%[Jobs.TASK[i],Jobs.PRICE[i]],19,h.GOLD)
	var help:="E   继续差事       V   出门后查看路线       Y   放回便条" if active else "W  S   翻看便条       E   接下这趟差事       Esc   离开"
	if j.returning:help="再按 Y 放弃进度并放回便条。Esc 保留差事。"
	h._txt(Vector2(203,670),help,18,h.GOLD if j.returning else h.MUTED)
	h._txt(Vector2(980,671),"交给    "+g.point_name(Jobs.CLIENT[i]),19,h.ICE)


static func window(h,g)->void:
	var i:int=g.gigs.index
	h.draw_rect(Rect2(0,0,1440,810),Color("051020b3"))
	h.Trim.frame(h,Rect2(146,85,1148,640))
	h.Trim.focus(h,SWITCH,h.ICE)
	if g.gigs.sky.active:
		stars(h,g)
		return
	h._txt(Vector2(198,149),"近轨巡航    /    镜位  0%d"%(i+1),30)
	h._txt(Vector2(1109,143),"F     转向星空",21,h.ICE,true)
	h.Trim.plaque(h,SIGHT.grow(4.),Color("8b937f"))
	var y:int=[3,346,687][i]
	h.draw_texture_rect_region(Fleet.SKY,SIGHT,Rect2(216+41.*sin(h.t*.12),y,1076,330),Color("c2d1ed"))
	h.draw_texture_rect(h.grad,Rect2(178,535,1084,-137),false,Color("021024dd"))
	h._txt(Vector2(214,505),Jobs.SHIPS[i],22,h.GOLD)
	h._txt(Vector2(720,584),Jobs.LETTERS[i],21,h.PEARL,true)
	var label:String=g.gigs.tip
	if label=="":label="来电已录在泊位短波机上。" if g.journey.shift.sighting==Jobs.SIGNALS[i] else "按 E 发出两声短讯。"
	h._txt(Vector2(720,625),label,18,h.ICE,true)
	h._txt(Vector2(720,681),"←  →    切换镜位       E    呼叫这艘船       Esc    收起望远镜",19,h.GOLD,true)


const STAY:=Rect2(260,563,200,57)
const SUPPER:=Rect2(484,563,235,57)
const BOARD:=Rect2(741,563,235,57)
const Buttons=preload("res://ui/inventory.gd")


static func ending_key(p:Vector2)->int:
	if STAY.has_point(p):return KEY_E
	if SUPPER.has_point(p):return KEY_F
	if BOARD.has_point(p):return KEY_B
	return 0


static func ending(h,g)->void:
	var roof:bool=g.journey.lamp=="roof"
	var ate:bool=g.journey.log.done("late_meal")
	h.draw_rect(Rect2(0,0,1440,810),Color("060b18a6"))
	h.Trim.frame(h,Rect2(199,146,1042,515))
	h._txt(Vector2(262,212),"灯塔七号    /    交班前的留言",19,h.ICE)
	h._txt(Vector2(260,279),"乔音留的半个蛋" if roof else "邻港来的电报",36)
	h.objects.icon("ramen" if roof else "radio",Vector2(1012,331+roundf(2.*sin(h.t*2.))),Vector2(269,220))
	var lines:=["岑野，我在云上就看见那盏灯了。","蛋给你留了一半，在碗底。","快来，我可没答应阿禾不动筷子。"] if roof else ["岑野，我到邻港了。","刚才从上头看，桥上那队车里，","就何伯一辆给我闪了两下车灯。"]
	if ate:
		lines=["我就说忘了点什么。","手套没摘就捧着碗吃了半天。","难怪阿禾一直盯着我的手笑。"] if roof else ["阿禾发了张照片，饭盒上贴了张纸。","我放大一看，他把昨天的日期划了，","又写了个「明天」。"]
	for i in lines.size():h._txt(Vector2(263,341+40*i),lines[i],22,h.PEARL)
	h.draw_rect(Rect2(261,464,915,2),Color("395568"))
	h._txt(Vector2(263,518),"旧信的邮戳得去白塔中央站查。出发前，还能在七号歇一会儿。",20,h.MUTED)
	Buttons.button(h,STAY,"E","先走走",h.MUTED)
	Buttons.button(h,SUPPER,"F","找阿禾" if ate else "去面摊",h.GOLD)
	Buttons.button(h,BOARD,"B","找值班簿",h.ICE)


static func stars(h,g)->void:
	var sky=g.gigs.sky
	var n:int=sky.next(g.journey.log)
	h._txt(Vector2(198,149),"观星手记    /    %d 颗已辨认"%n,29)
	h._txt(Vector2(1109,143),"F     转回近轨",21,h.ICE,true)
	h.Trim.plaque(h,SIGHT.grow(4.),Color("8b937f"))
	h.draw_texture_rect_region(Fleet.SKY,SIGHT,Rect2(305,352,1076,325))
	h.draw_texture_rect(h.grad,Rect2(178,535,1084,-137),false,Color("021024ee"))
	for i in sky.STARS.size():
		var p:Vector2=sky.STARS[i]
		var c:=Color(sky.COLORS[i])
		if sky.flashing()==i:
			h.Trim.star(h,p,h.GOLD,7)
			h.Trim.star(h,p,h.PEARL,4)
			continue
		if i==sky.cursor and (sky.pattern.is_empty() or sky.elapsed>=sky.BEAT*4.):
			h.Trim.star(h,p+Vector2(0,-42),h.GOLD,1)
			h._txt(p+Vector2(0,54),"对焦",17,h.GOLD,true)
		h.Trim.star(h,p,Color(c,.83+.17*sin(h.t*3.+i)),3)
		if sky.PAIRS[i]:h.Trim.star(h,p+Vector2(26,-11),Color(c,.71+.29*sin(h.t*3.+i-1.)),2)
		var j:int=sky.TARGETS.find(i)
		if j>=0 and j<n:h._txt(p+Vector2(0,76),sky.NAMES[j],17,h.ICE,true)
	if n==3:
		var challenge:bool=not sky.pattern.is_empty()
		h._txt(Vector2(720,510),"引航灯    /    %d 颗已点亮"%sky.matched if challenge else "已解锁双星铳    /    收起望远镜后按 R 改装",21,h.GOLD,true)
		h.Trim.focus(h,REPLAY,h.GOLD)
		var label:="重放灯序" if challenge else ("再接一轮" if g.journey.log.done("star_chime") else "接引航灯    /    回声晶 × 2")
		h._txt(REPLAY.get_center()+Vector2(0,7),"R    "+label,20,h.GOLD,true)
		h._txt(Vector2(205,595),sky.message if sky.message!="" else "看星光的次序，试试能不能接上引航员的暗号。",18,h.PEARL)
		h._txt(Vector2(720,678),"←  →    选星      E    确认      F    近轨      Esc    收起望远镜",19,h.ICE,true)
		return
	h._txt(Vector2(720,510),sky.CLUES[n],21,h.GOLD,true)
	h._txt(Vector2(720,596),sky.message if sky.message!="" else "按 E 辨认星光。对准记过的星，就能重读那一页。",20,h.PEARL,true)
	h._txt(Vector2(720,678),"←  →    选择星点      E    辨认      F    近轨      Esc    收起望远镜",19,h.ICE,true)
