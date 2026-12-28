extends Control
## Draw keyed sprite regions on a separate pass; keep type and chrome unkeyed.
const Kit=preload("res://core/loadout.gd")
const Story=preload("res://core/story.gd")
const Crew=preload("res://actors/actor.gd")
const Icons=preload("res://assets/modules.png")
const Maps=preload("res://ui/maps.gd")
const LINE=Color("385567")
const SOFT=Color("7297a9")
const MATERIALS=["ore","plate","motor","resin","spore","core","glass"]

func _ready()->void:
	mouse_filter=Control.MOUSE_FILTER_IGNORE
	material=ShaderMaterial.new()
	material.shader=preload("res://ui/modules.gdshader")
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST

func _process(_dt:float)->void:
	visible=get_parent().game.panel=="rack"
	if visible:queue_redraw()

func item(id:String,center:Vector2,side:float)->void:
	var i:=Kit.IDS.find(id)
	if id in ["twin","capacitor"]:
		var cell:=Icons.get_size()*.25
		var gun:=id=="twin"
		var region:=Rect2((Vector2(0,1) if gun else Vector2(3,1))*cell+Vector2.ONE*6.,cell-Vector2.ONE*12.)
		for signum in [-1,1]:
			var span:=side*(.74 if gun else .68)
			var p:Vector2=center+Vector2(-.12,.14)*side*signum
			draw_texture_rect_region(Icons,Rect2(p-Vector2.ONE*span*.5,Vector2.ONE*span),region,Color("8899cf") if signum<0 else Color("ffe2a4"))
		return
	if i<0:
		if id not in Crew.NPC and id not in Crew.TOWN:return
		var tex:Texture2D=Crew.CREW if id in Crew.NPC else Crew.sheet(id)
		var r:Rect2=Crew.NPC[id] if id in Crew.NPC else Crew.TOWN[id]
		r.size.y=r.size.x
		draw_texture_rect_region(tex,Rect2(center-Vector2.ONE*side*.5,Vector2.ONE*side),r)
	else:
		var size:Vector2=Icons.get_size()*.25
		var r:=Rect2(Vector2(i%4,floori(i/4.))*size+Vector2.ONE*6.,size-Vector2.ONE*12.)
		draw_texture_rect_region(Icons,Rect2(center-Vector2.ONE*side*.5,Vector2.ONE*side),r)

func _draw()->void:
	var g=get_parent().game
	if g.panel!="rack":return
	var w=g.workbench
	var ids:Array=Kit.PAGES[w.tab]
	for i in range(ids.size()):
		item(ids[i],Vector2(176,202+51*i),40) if w.tab in [0,3] else item(ids[i],Vector2(176,218+68*i),48)
	item(w.selected(),Vector2(687,290),158)

static func page(h,g)->void:
	var q=g.journey
	var k=q.kit
	var w=g.workbench
	var ids:Array=Kit.PAGES[w.tab]
	var id:String=w.selected()
	var ally:=id in Kit.CREW
	var compact:=ids.size()>6
	var unlocked:bool=k.unlocked(id,q.log)
	var info:Array=Kit.CREW[id] if ally else Kit.DATA[id]
	var slot:String="ally" if ally else info[1]
	var accent:Color=[h.GOLD,h.ICE,Color("b0e999"),Color("ffbf9f")][w.tab]
	h.draw_rect(Rect2(0,0,1440,810),Color("030b1882"))
	h.Trim.frame(h,Rect2(96,40,1248,730),accent)
	h._txt(Vector2(140,88),"迟星号     /     FIELD   WORKSHOP",16,h.ICE)
	h._txt(Vector2(138,141),"改装与通信",34)
	for i in range(4):
		var x:=617+i*191
		h._txt(Vector2(x,126),w.TABS[i],21,accent if i==w.tab else h.MUTED,true)
		if i==w.tab:h.draw_rect(Rect2(x-80,159,160,4),accent)
	h.draw_line(Vector2(141,163),Vector2(1297,163),LINE)
	h.draw_line(Vector2(558,188),Vector2(558,581),LINE)
	for i in range(ids.size()):
		var row:String=ids[i]
		var p:=Vector2(138,178+i*51) if compact else Vector2(138,186+i*68)
		var line:Array=Kit.CREW[row] if ally else Kit.DATA[row]
		var active:bool= k.ally==row if ally else k.has(row)
		var status:=""
		if not k.unlocked(row,q.log):status="待联络" if ally else "未解锁"
		elif ally:status="已连接" if active else "可联络"
		elif row in k.stock:status=("快捷   " if k.quick==row else "")+"× %d"%k.stock[row]
		elif active:status="已装配" if line[1]!="tool" else "工具袋"
		elif row in k.owned:status="已持有"
		elif q.field.can_pay(line[2]):status="可制作"
		if i==w.cursor:
			h.Trim.focus(h,Rect2(p,Vector2(386,47 if compact else 62)),accent)
		h._txt(p+Vector2(78,31 if compact else 39),Story.NAME.get(row,"") if ally else line[0],21,h.PEARL if w.cursor==i else h.MUTED)
		h._txt(p+Vector2(319,30 if compact else 38),status,16,accent if active or i==w.cursor else SOFT,true)
	h.draw_circle(Vector2(687,290),91.,Color("102c40"))
	h.draw_arc(Vector2(687,290),92.,0,TAU,72,Color(accent,.44),1.5,true)
	h._txt(Vector2(814,218),Kit.SLOTS[slot]+"     /     "+("支援冷却  %d 秒"%info[4] if ally else "MOD   %02d"%(Kit.IDS.find(id)+1)),16,accent)
	h._txt(Vector2(812,267),info[0],31)
	Maps.paragraph(h,Vector2(815,312),info[3],472,20,h.PEARL)
	h.draw_line(Vector2(600,404),Vector2(1297,404),LINE)
	if ally:
		h._txt(Vector2(601,446),"联络条件     /     "+info[2],19,accent)
		if unlocked:Maps.paragraph(h,Vector2(601,499),"“"+info[5]+"”",680,22,h.PEARL)
		h._txt(Vector2(601,567),"每次可接通一位同伴。切换频道会保留剩余冷却时间。",17,h.MUTED)
	else:
		h._txt(Vector2(601,444),"所需材料     /     持有量与消耗量",17,h.MUTED)
		var j:=0
		for key in info[2]:
			var use:int=info[2][key]
			var n:int=q.field.bag[key]
			h._txt(Vector2(601+j*232,494),Kit.Field.MATERIALS[key]+"   %d / %d"%[n,use],20,h.ICE if n>=use else Color("ffa684"))
			j+=1
		var hint:=""
		if not unlocked:hint="图纸    /    "+Kit.NOTES[info[4]]
		elif slot in k.slots:
			var now:String=k.slots[slot]
			hint="当前"+Kit.SLOTS[slot]+"    /    "+(Kit.DATA[now][0] if now!="" else "基础配置")+"。同类只能装备一件。"
		elif slot=="flask":hint="按 F 设为快捷物品。关闭面板后按 Z 使用。"
		else:hint="专业工具常驻工具袋，与三处装备槽同时生效。"
		h._txt(Vector2(601,557),hint,19,accent)
	h.draw_rect(Rect2(138,612,1160,65),Color("11283d"))
	for i in range(MATERIALS.size()):
		var tag:String=MATERIALS[i]
		h._txt(Vector2(157+164*i,652),Kit.Field.MATERIALS[tag]+"  %d"%q.field.bag[tag],17,h.MUTED)
	h._txt(Vector2(140,733),"A D   分栏      W S   选择      E   "+("接通或断开" if ally else "制作或装卸")+"      R   返回",17,h.MUTED)
	h._txt(Vector2(703,733),w.tip if w.tip!="" else "Z  "+Kit.DATA[k.quick][0]+" × %d      X  "%k.stock[k.quick]+Story.NAME.get(k.ally,"通信待机"),18,accent)

