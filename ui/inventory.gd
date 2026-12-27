extends RefCounted
## State, quantities and prices are read from the same tables as gameplay.
const Field=preload("res://core/field.gd")
const Gear=preload("res://assets/passive.png")
const UPGRADES:=["coat","coil","shell","lantern"]
const STOCK:={"alloy":"scrap","fiber":"reed","cell":"cache","fruit":"berry","glass":"crystal","meal":"ramen"}
const SUBMIT:=Rect2(1027,641,229,60)
const RETURN:=Rect2(1124,113,131,53)
const RACK:=Rect2(182,644,184,55)
const EAT:=Rect2(374,644,182,55)
const SALMON:=Color("ff986b")
const SEAM:=Color("345366")
const DEEP:=Color("102436")

static func press(g,p:Vector2)->int:
	if SUBMIT.has_point(p):return KEY_E
	if RETURN.has_point(p):return KEY_ESCAPE
	if RACK.has_point(p):return KEY_R
	if EAT.has_point(p) and g.panel=="pack":return KEY_H
	return 0


static func image(h,id:String,at:Vector2,w:float)->void:
	var i:=UPGRADES.find(id)
	if i<0:
		h.objects.icon(STOCK.get(id,id),at,Vector2(w,w))
		return
	var span:=Vector2.ONE*w
	h.pixels.region(Gear,Rect2(i*24,0,24,24),at,span)


static func button(h,rect:Rect2,k:String,label:String,c:Color)->void:
	h.Trim.plaque(h,rect,c,DEEP)
	var p:=Vector2(rect.position.x+15.,rect.get_center().y+7.)
	var cap:float=h.Trim.cap(h,p,k,c)
	h._txt(p+Vector2(cap+12.,0.),label,19,h.PEARL)


static func line(h,p:Vector2,id:String,title:String,status:String,selected:bool,ok:bool)->void:
	if selected:h.Trim.focus(h,Rect2(p,Vector2(418,50)))
	image(h,id,p+Vector2(32,25),36)
	h._txt(p+Vector2(66,33),title,20,h.PEARL if selected else h.MUTED)
	var width:float=h.FONT.get_string_size(status,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
	var ink:Color=h.GOLD if selected else h.MUTED
	if ok:ink=h.ICE
	h._txt(p+Vector2(397-width,32),status,17,ink)


static func goods(h,g,items:Array)->void:
	var f=g.journey.field
	var shop:bool=g.panel=="shop"
	for i in items.size():
		var id:String=items[i]
		var name_id:String=Field.NAMES.get(id,"")
		var caption:=""
		var ready:=false
		if shop:
			var sale:=Field.SALES.has(id)
			var price:int=Field.SALES[id][1] if sale else Field.PRICES[id]
			if sale:id=Field.SALES[id][0]
			name_id=("卖出" if sale else "买入")+Field.MATERIALS[id]
			caption=("+ " if sale else "- ")+str(price)+" 港币"
			ready=sale
		else:
			ready=f.gear.has(id) or f.shortage(id)==""
			caption="已装备" if id in f.gear else ("可制作" if ready else "缺材料")
			if id=="meal" and f.bag.meal>=Field.STOCK_LIMIT:caption="饭盒已满"
		line(h,Vector2(176,220+i*52),id,name_id,caption,i==g.menu.index,ready)


static func stock(h,g,selected:String,required:Dictionary)->void:
	var f=g.journey.field
	var n:=0
	h._txt(Vector2(673,402),"随身物资",21,h.PEARL)
	h._txt(Vector2(1030,400),"亮框标出所需物品" if g.panel!="shop" else "亮框标出交易物品",16,h.MUTED)
	for id in STOCK:
		var p:=Vector2(672+(n%3)*199,420+floori(n/3.)*68)
		var active:bool=id in required or selected==id
		var tint:Color=SALMON if f.bag[id]<required.get(id,0) else h.GOLD
		if active:h.Trim.plaque(h,Rect2(p,Vector2(187,58)),tint,DEEP)
		else:h.Trim.box(h,Rect2(p,Vector2(187,58)),DEEP,4)
		image(h,id,p+Vector2(29,29),42)
		h._txt(p+Vector2(54,35),Field.MATERIALS[id],17,h.PEARL if active else h.MUTED)
		var amount:=str(f.bag[id])
		var size:=16 if amount.length()>3 else 20
		var width:float=h.FONT.get_string_size(amount,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
		h._txt(p+Vector2(174-width,36),amount,size,tint if active else h.PEARL)
		n+=1


static func recipe(h,g,id:String)->void:
	var f=g.journey.field
	var required:Dictionary=Field.RECIPES[id]
	var own:bool=id in f.gear
	h._txt(Vector2(832,251),Field.NAMES[id],29,h.PEARL)
	h._txt(Vector2(832,293),Field.TIPS[id],19,h.ICE)
	var x:=832.
	if own:
		h._txt(Vector2(x,342),"已装备，效果常驻",19,h.GOLD)
	else:
		for key in required:
			var can:bool=f.bag[key]>=required[key]
			var label:=" %d / %d"%[f.bag[key],required[key]]
			h._txt(Vector2(x,342),Field.MATERIALS[key]+label,15 if required.size()>2 else 18,h.MUTED if can else SALMON)
			x+=142. if required.size()>2 else 211.
	stock(h,g,"",{} if own else required)


static func offer(h,g,id:String)->void:
	var f=g.journey.field
	var sale:=Field.SALES.has(id)
	var kind:String=Field.SALES[id][0] if sale else id
	var cost:int=Field.SALES[id][1] if sale else Field.PRICES[id]
	h._txt(Vector2(832,252),Field.MATERIALS[kind],29,h.PEARL)
	h._txt(Vector2(832,293),("卖出一件，收到" if sale else "买入一件，花费")+" %d 港币"%cost,19,h.ICE)
	var hint:String=f.trade_issue(id)
	if hint=="":
		var after:int=f.bag.coin+(cost if sale else -cost)
		h._txt(Vector2(832,342),"交易后     港币 %d       库存 %d"%[after,f.bag[kind]+(-1 if sale else 1)],18,h.GOLD)
	else:h._txt(Vector2(832,342),hint,18,SALMON)
	stock(h,g,kind,{})


static func draw(h,g)->void:
	var f=g.journey.field
	var m=g.menu
	var shop:bool=g.panel=="shop"
	var build:bool=g.panel=="build"
	var items:Array=Field.SHOP if shop else (Field.STRUCTURES if build else Field.GEAR)
	var id:String=items[m.index]
	var title:="物资交易" if shop else ("开拓营地" if build else "背包与制作")
	h.Trim.frame(h,Rect2(134,72,1172,666))
	h._txt(Vector2(180,116),"迟星号    /    随身终端",16,h.ICE)
	h._txt(Vector2(178,168),title,34)
	h._txt(Vector2(898,150),"港币    %d"%f.bag.coin,21,h.GOLD)
	button(h,RETURN,"Esc","返回",h.MUTED)
	h.draw_rect(Rect2(178,192,1080,2),SEAM)
	h.draw_rect(Rect2(625,222,2,369),SEAM)
	goods(h,g,items)
	var actual:String=Field.SALES[id][0] if id in Field.SALES else id
	h.Trim.box(h,Rect2(674,220,134,135),DEEP,6)
	image(h,actual,Vector2(741,288+roundf(sin(h.t*2.3)*2.)),96)
	if shop:offer(h,g,id)
	else:recipe(h,g,id)
	if not shop:
		var label:String="生命 %d / %d      体温 %d      饱腹 %d"%[g.health,f.max_hp(),roundi(f.heat),roundi(f.food)]
		h._txt(Vector2(187,534),label,18,h.ICE)
		var desc:String="营地    %d / 6"%f.builds.size()
		if g.journey.zone=="pump":desc="芦湾   %s      净水 %d / 3"%["已生火" if g.journey.shift.stove else "未生火",g.journey.shift.flask]
		h._txt(Vector2(187,577),desc+"      装备 %d / 4"%f.gear.size(),17,h.MUTED)
	h.draw_rect(Rect2(178,611,1080,2),SEAM)
	h.Trim.controls(h,Vector2(679,586),[["W S","选择"]])
	h._txt(Vector2(854,585),"再次点选当前行也可确认",16,h.MUTED)
	button(h,RACK,"R","改装台",h.ICE)
	if g.panel=="pack":button(h,EAT,"H","吃热饭",h.ICE if f.bag.meal>0 else h.MUTED)
	var action:="选择地块" if build else "制作"
	var allowed:bool=f.shortage(id)==""
	if shop:
		action="卖出一件" if id in Field.SALES else "买入一件"
		allowed=f.trade_issue(id)==""
	elif id in f.gear:action="已装备"
	button(h,SUBMIT,"E",action,h.GOLD if allowed else h.MUTED)
	var msg:String=m.tip
	if msg=="" and not shop and id not in f.gear:msg=f.shortage(id)
	if msg!="":
		var x:=790. if g.panel=="pack" else 685.
		h._txt(Vector2(x,680),msg,17,h.GOLD,true)
