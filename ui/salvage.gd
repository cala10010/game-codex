extends RefCounted
## The wreck fills the right of the shot. The toolbox is at the player's left.
const BRASS := Color("df9c54")
const NIGHT := Color("081421ed")


static func bench(d,g)->void:
	var u=g.salvage
	d.draw_texture_rect(d.grad,Rect2(0,0,1440,171),false,Color("030918bc"))
	d.Trim.frame(d,Rect2(70,106,745,602))
	d.draw_rect(Rect2(98,230,689,1),Color("324254"))
	d._txt(Vector2(114,161),"弥雨河运     /     旧渡船    ·    灯室",18,d.ICE)
	d._txt(Vector2(111,211),"松开保险扣",35,d.PEARL)
	d._txt(Vector2(740,202),"%s  /  2"%u.closed.count(true),22,d.GOLD,true)
	d.objects.icon("case",Vector2(231,369),Vector2(187,205))
	d._txt(Vector2(224,521),"渡船应急箱",18,d.MUTED,true)
	d._txt(Vector2(377,270),"将铜扣推到白线，再拧动扳手。",21)
	for j in range(2):
		var active:bool=u.row==j
		var tint:Color=d.ICE if u.closed[j] else d.GOLD if active else d.MUTED
		var y:=337.+j*107
		var start:=438.
		d._txt(Vector2(381,y+7),"上" if j==0 else "下",19,tint,true)
		d.draw_rect(Rect2(start-24,y-18,320,37),Color("344052") if active else Color("1b2939"))
		d.draw_rect(Rect2(start-16,y-5,304,11),Color("07111f"))
		for slot in range(7):
			var x:=start+slot*45.
			if slot==u.MARKS[j]:
				d.draw_rect(Rect2(x-2,y-37,4,74),Color("faf2d9") if not u.closed[j] else tint)
			else:
				d.draw_rect(Rect2(x-1,y-10,3,21),Color("6d8290"))
		var jiggle:float=roundf(u.bump*sin(u.time*85.)*6.) if active else 0.
		var cx:float=start+45.*u.position[j]+jiggle
		d.objects.icon("clamp",Vector2(cx,y),Vector2(71,45),Color.WHITE if active or u.closed[j] else Color("95a5ae"))
		if u.closed[j]:
			d._txt(Vector2(739,y+6),"开",22,d.ICE,true)
			d.draw_rect(Rect2(start-16,y+24,302,2),Color(d.ICE,.64))
	var ready:bool=u.aligned()
	var line:="就这儿。拧一下。" if ready else "往右推。" if u.position[u.row]<u.MARKS[u.row] else "往左推。"
	if u.bump>0.:line="卡住了。"+line
	if u.latch>0. and not ready:line="咔哒。还差一个。"
	d._txt(Vector2(379,521),line,20,d.ICE if ready else d.GOLD)
	d.draw_rect(Rect2(98,561,689,1),Color("34475b"))
	d._txt(Vector2(113,608),"A  D    推动铜扣         W  S    换一只         E    拧开",20)
	d._txt(Vector2(113,664),"F    自动对齐并拧开一只               Esc    放手",18,d.MUTED)


const INSTALL:=Rect2(241,578,183,56)
const CANCEL:=Rect2(449,578,192,56)

static func choice(d,g)->void:
	var bridge:bool=g.panel=="bridge"
	d.draw_rect(Rect2(0,0,1440,810),Color("0309187d"))
	d.Trim.frame(d,Rect2(192,140,1056,530))
	d._txt(Vector2(245,205),"泵站遗址     /     旧渡船上拆下的灯芯",20,d.ICE)
	d._txt(Vector2(245,272),"接通桥头绞盘" if bridge else "点亮高台雾灯",39)
	d._txt(Vector2(245,341),"天亮前，何伯的菜车就能过桥。" if bridge else "乔音能在雾里找到七号泊位。",24,d.PEARL)
	d._txt(Vector2(245,384),"乔音得去邻港过夜，明早再回。" if bridge else "桥得收着。何伯要绕远路，菜会晚到。",22,d.MUTED)
	d.draw_rect(Rect2(245,439,950,1),Color("3c5060"))
	d.objects.icon("lever" if bridge else "beacon",Vector2(1041,307+roundf(1.6*sin(d.t*2.7))),Vector2(218,209))
	d.objects.icon("wick",Vector2(271,511),Vector2(58,84))
	d._txt(Vector2(329,503),"灯芯 × 1     合金 × 2",20,d.GOLD)
	d._txt(Vector2(329,539),"只有这一枚。接上电，就拆不下来了。",20,d.MUTED)
	var buttons=preload("res://ui/inventory.gd")
	buttons.button(d,INSTALL,"E","装上灯芯",d.GOLD)
	buttons.button(d,CANCEL,"Esc","再想想",d.MUTED)


static func cut(d,g)->void:
	var m=g.site.mechanism
	var a:float=smoothstep(0.,.42,m.time)
	var line:String=m.caption()
	d.draw_texture_rect(d.grad,Rect2(0,812,1440,-246),false,Color(.009,.026,.061,.92*a))
	d.draw_rect(Rect2(0,0,1440,49*a),Color("030913"))
	d.draw_rect(Rect2(0,810.-49.*a,1440,50*a),Color("030913"))
	if g.cinematic:return
	if line!="":
		d._txt(Vector2(720,700),line,26,d.PEARL,true)
	d._txt(Vector2(1282,745),"E    跳过",16,d.MUTED)
