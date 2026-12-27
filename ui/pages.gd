extends RefCounted
const Maps=preload("res://ui/maps.gd")
const Atlas=preload("res://core/atlas.gd")
const Story=preload("res://core/story.gd")
const Field=preload("res://core/field.gd")
const Episodes=preload("res://core/episodes.gd")
const Expedition=preload("res://core/expedition.gd")
const Places=preload("res://core/landmarks.gd")
const NIGHT:=Color("081629f8")
const ACCENT:=Color("244556")
const LINE:=Color("6592a166")
const BAIZE:=Color("88afa9")
const GREY:=Color("adbecb")
const WARN:=Color("ff9871")
const GROUPS={
	"rest":["滴水镇旅店","一炉微火","购买物资","休息到指定时刻","烤火和包扎"],
	"sleep":["安排休息","弥雨星  /  营地与旅店","睡到清晨  06:42","睡到入夜  19:00"],
	"guide":["船员手册","迟星号  /  随身终端","移动与界面","野外与战斗","生存与建造","格挡与特殊技能","原野与设施","改装和协作","水下相机与潮纹"]
}
const HELP=[
	[["WASD  /  方向键","移动或切换菜单选项"],["E  /  回车","互动或确认，Y 或滚轮切换身旁的目标"],["C","切换远、中、近三档镜头"],["Tab   V   N   O","委托、本区地图、星图、野外手记"],["F2   F3   F11","隐藏提示、景深、全屏。暂停后按 F4 调整声音和画面"],["L   P   F","货运、宠物、在航线页手动驾驶"]],
	[["J  /  左键","近距离挥刀，自动朝向敌人"],["K","脉冲射击，停火后回充"],["空格","沿移动方向冲刺，短暂无敌"],["预警","避开栈道上的箭头带和闸蟹身边的橙圈"],["南渠","地面开始闪烁就撤出泄洪口"],["救援","回到本区入口，保留已获物品"]],
	[["I   H","制作装备和热饭、直接进食"],["B","泵站找芦湾营地，滴水镇南岸可选地建造"],["取暖","进芦湾小屋烘干，修暖炉可煮汤和烧热水"],["温室","东岸接水，浇灌后等 55 秒收果，过夜也算"],["雷暴","失温更快，雨苇产量提高"],["驻地","靠近建筑按 E 使用或回收"]],
	[["J  连击","连续命中三次，第三下会横扫"],["Q  格挡","举盾初段挡下攻击可返还能量、强化反击"],["普通格挡","消耗 22 点脉冲。不能抵挡失温或泄洪"],["完美闪避","穿过弹幕可充能并暂时强化近战"],["G  回潮","在秘库深处解锁，清除近身弹幕"],["值守","保卫信标，靠近按 E 用合金抢修"]],
	[["南滩、风息原","按 B 进入建设。按 Tab 在两页图纸间切换"],["施工","方向键选地，数字选图纸，按 E 落成"],["改造","Y 搬迁，Z 转向，R 升级，X 回收"],["供电","为工作台、炮台等设施配备日光板"],["开采","对着辉铜矿按三次 E，修好井架可炼板"],["架桥","西桥常通。在东桥一侧使用合金和树脂"]],
	[["I  基础制作","衬层、线圈、护板与灯具直接生效"],["R  改装","A D 分栏，W S 选择，E 制造或装卸"],["装备槽","近战、脉冲、外装各一件。工具常驻"],["Z  快捷物品","制作消耗品自动选用，也可在面板按 F"],["X  通信","完成个人任务并在改装台接通同伴"],["O  生物手记","观察四种野生动物后向伊芙汇报"]],
	[["岸边蓝灯","泵站西岸、萤川林南岸、南滩都有相机"],["拍摄","鼠标或 WASD 移动，光圈变青时按 E 或左键"],["相册","按 O 再按 F，左右翻看每种对焦最佳的影像"],["追踪","相册按 E，拍摄结果页按 F，可追踪调查"],["伊芙","装灯前在滴水镇北岸，装灯后回七号面摊西南"],["潮纹内衬","集齐交给伊芙，精准格挡可清弹和回温"]]
]

static func draw(h,g)->bool:
	if g.panel not in Expedition.PAGES: return false
	h.draw_rect(Rect2(0,0,1440,810),Color("02071786"))
	match g.panel:
		"species":preload("res://ui/naturalist.gd").page(h,g)
		"freight":freight(h,g)
		"chart","travel": Maps.chart(h,g)
		"map": Maps.local(h,g)
		"log": logbook(h,g)
		"choice": choice(h,g)
		"score": score(h,g)
		"pass","lift": passage(h,g)
		"slot": plots(h,g)
		"pack","shop","build": inventory(h,g)
		"plot","sleep","rest","guide": common(h,g)
	return true

static func frame(h,r:Rect2,caption:String,title:String)->void:
	h.Trim.frame(h,r)
	var origin:=r.position+Vector2(46,43)
	h._txt(origin,caption,16,h.ICE)
	h._txt(origin+Vector2(-2,52),title,33)
	h.draw_line(origin+Vector2(-3,77),Vector2(r.end.x-43,origin.y+77),LINE,1.)

static func row(h,p:Vector2,s:String,suffix:String,w:float,active:bool,height:=50.,number:="")->void:
	var col:Color=h.GOLD if active else h.PEARL
	if active:
		h.Trim.focus(h,Rect2(p,Vector2(w,height)))
	var anchor:=p+Vector2(23,height*.5+7.)
	if number!="":
		h._txt(anchor,number,15,h.GOLD if active else h.MUTED)
		anchor.x+=44
	h._txt(anchor,s,20,col)
	if suffix!="":
		var width:float=h.FONT.get_string_size(suffix,HORIZONTAL_ALIGNMENT_LEFT,-1,17).x
		h._txt(Vector2(p.x+w-width-21,anchor.y),suffix,17,h.GOLD if active else h.MUTED)

static func footer(h,g,x:int,y:int,text:String)->void:
	h._txt(Vector2(x,y),text,17,h.MUTED)
	if g.menu.tip!="": h._txt(Vector2(x,y-43),g.menu.tip,19,h.GOLD)

static func logbook(h,g)->void:
	var q=g.journey
	var m=g.menu
	var logs:Array=g.journal.entries(g)
	var active:Array=logs[m.index]
	var count:=0
	for chapter in logs:
		if chapter[1]: count+=1
	frame(h,Rect2(112,42,1216,722),"BEACON    /    07        PERSONAL    LOG","航行日志")
	h._txt(Vector2(1111,131),"已完成    %02d / %02d"%[count,logs.size()],19,h.ICE)
	var top:int=m.list_start(logs.size(),11)
	h.Trim.scrollbar(h,Rect2(545,184,6,482),top,11,logs.size())
	for i in range(top,mini(top+11,logs.size())):
		var item:Array=logs[i]
		row(h,Vector2(153,184+(i-top)*44),item[0],"完成" if item[1] else ("追踪中" if g.tracker.IDS[i]==q.track else ("主线" if i in [0,1,22,26] else "委托")),379,m.index==i,42,"%02d"%(i+1))
	h.draw_line(Vector2(567,188),Vector2(567,663),LINE,1.)
	h._txt(Vector2(617,221),"航行记录     /     %02d"%(m.index+1),16,h.ICE)
	var art:=["wick","logbook","tool_cart","hull","bloom","orrery","radio","case","thermos","telescope","rescue","cat","beacon","radio","rescue","lever","ramen","otter","oracle","stove","hoist","cargo","logbook","rescue","lunch","villa","gate","logbook","camera"]
	if m.index<art.size():h.objects.icon(art[m.index],Vector2(1193,244),Vector2(126,107))
	h._txt(Vector2(615,282),active[0],35)
	h._diamond(Vector2(624,338),8.,h.GOLD)
	Maps.paragraph(h,Vector2(650,346),active[2],595,21,h.GOLD)
	Maps.paragraph(h,Vector2(617,437),active[3],614,21,h.PEARL)
	h.draw_line(Vector2(617,555),Vector2(1263,555),LINE)
	var who:String=q.log.partner()
	var memory:="阿禾在面摊给乔音留了座。"
	if q.stage>0:memory="还欠乔音一碗面。"
	if q.log.done("late_meal"):
		memory="阿禾给乔音另留了一碗面。" if q.lamp=="bridge" else "在面摊陪乔音吃过夜宵。"
	h._txt(Vector2(617,597),memory if who=="" else "同行    /    "+Story.NAME[who]+"   ·   恋人"+("    ·    夜市合照" if q.log.done("date") else ""),18,h.MUTED)
	if q.shift.work>=0:
		var errand:String=g.gigs.caption(g)
		if errand=="":errand="搭船去灯塔七号" if q.shift.step else "搭船去泵站"
		h._txt(Vector2(617,633),"便条   /   "+g.gigs.TITLE[q.shift.work]+"   ·   "+errand,18,h.GOLD)
	elif q.shift.stamps==15 and not q.shift.listened:
		h._txt(Vector2(617,633),"夜班    /    "+g.gigs.Air.caption(q),18,h.GOLD)
	else:h._txt(Vector2(617,633),q.inventory(),18,h.MUTED)
	if not active[1] and m.tip=="":
		h._txt(Vector2(617,679),g.tracker.preview(g,m.index),17,h.ICE)
	h._txt(Vector2(158,723),"方向键    选择委托       E    跨区追踪或取消       Tab    返回       V    步行路线       L    货运",17,h.MUTED)
	if g.menu.tip!="":
		h.draw_rect(Rect2(127,653,1180,40),NIGHT)
		h._txt(Vector2(616,681),g.menu.tip,18,h.GOLD)

static func inventory(h,g)->void:
	var f=g.journey.field
	var m=g.menu
	var mode:String=g.panel
	var index:int=m.index
	var shop:bool=mode=="shop"
	var build:bool=mode=="build"
	var entries:Array=Field.SHOP if shop else (Field.STRUCTURES if build else Field.GEAR)
	var title:String="物资交易" if shop else ("开拓营地" if build else "背包与制作")
	frame(h,Rect2(134,72,1172,666),"MIYU    /    FIELD KIT",title)
	h._txt(Vector2(1054,156),"港币    %d"%f.bag.coin,21,h.GOLD)
	var left:=176
	for i in range(entries.size()):
		var id:String=entries[i]
		var name_id:String=Field.NAMES.get(id,"")
		var suffix:=""
		if shop:
			if id in ["sell","sell_glass"]:
				name_id="卖出"+("废合金" if id=="sell" else "回声晶")
				suffix="+ 1 港币" if id=="sell" else "+ 10 港币"
			else:
				name_id="买入"+Field.MATERIALS[id]
				suffix="%d 港币"%Field.PRICES[id]
		else:
			suffix="已装备" if id in f.gear else ("可制作" if f.can_pay(Field.RECIPES[id]) else "缺材料")
		row(h,Vector2(left,220+i*52),name_id,suffix,418,i==index,50,"%02d"%(i+1))
	if not shop:
		var id:String=entries[index]
		Maps.paragraph(h,Vector2(left+18,513 if not build else 430),Field.TIPS[id],403,20,h.ICE)
		var y:=475 if build else 591
		h._txt(Vector2(left+18,y),f.describe(Field.RECIPES[id]),18,h.GOLD)
	h.draw_line(Vector2(644,226),Vector2(644,628),LINE,1.)
	h._txt(Vector2(697,252),"随身物资",22)
	var n:=0
	for k in Field.MATERIALS:
		if k=="coin" or n>=6:continue
		var p:=Vector2(694+(n%2)*276,287+int(n/2)*72)
		h.draw_rect(Rect2(p,Vector2(239,58)),Color("142d41"))
		h.objects.icon(["scrap","reed","cache","berry","crystal","ramen"][n],p+Vector2(28,29),Vector2(44,44))
		h._txt(p+Vector2(52,36),Field.MATERIALS[k],18,h.MUTED)
		h._txt(p+Vector2(175,37),str(f.bag[k]),22,h.PEARL)
		n+=1
	h._txt(Vector2(695,539),"生命    %d / %d         体温    %d         饱腹    %d"%[g.health,f.max_hp(),f.heat,f.food],19,h.ICE)
	h._txt(Vector2(695,634),"R   改装工具、特殊物资与药剂",17,h.ICE)
	h._txt(Vector2(695,587),"芦湾   %s       净水   %d / 3       装备   %d / 4"%["已生火" if g.journey.shift.stove else "未生火",g.journey.shift.flask,f.gear.size()] if g.journey.zone=="pump" else "营地    %d / 6         装备    %d / 4"%[f.builds.size(),f.gear.size()],19,h.MUTED)
	footer(h,g,183,696,"方向键    选择        E    "+("交易" if shop else ("选择地块" if build else "制作        H    进食"))+"        Esc    返回")

static func plots(h,g)->void:
	var f=g.journey.field
	var m=g.menu
	frame(h,Rect2(248,118,944,575),"滴水镇    /    南岸营地","安放"+Field.NAMES[m.subject])
	for i in range(6):
		var anchor:=Vector2(302.+(i%3)*282,271.+int(i/3)*104)
		var active:bool=m.slot==i
		var id:String=f.builds.get(str(i),"")
		var tint:Color=h.GOLD if active else (GREY if id!="" else h.ICE)
		h.draw_rect(Rect2(anchor,Vector2(264,84)),ACCENT if active else Color("0e2636"))
		h.draw_rect(Rect2(anchor,Vector2(264,84)),tint,false,2. if active else 1.)
		h._txt(anchor+Vector2(18,30),"%02d"%(i+1),15,tint)
		var label:String=Field.NAMES.get(id,Field.NAMES[m.subject]+"  ·  预览" if active else "空地")
		h._txt(anchor+Vector2(132,57),label,20,tint,true)
	h._txt(Vector2(305,521),"建材     "+f.describe(Field.RECIPES[m.subject]),20,h.ICE)
	h._txt(Vector2(305,563),"靠近已建成的设施按 E，可以使用或回收全部材料。",18,GREY)
	footer(h,g,304,651,"方向键    移动预览        E    施工        Esc    返回图纸")

static func choice(h,g)->void:
	var m=g.menu
	var info:Array=Episodes.CHOICES[m.subject]
	frame(h,Rect2(257,136,926,536),info[1]+"     /     选择后将自动保存",info[0])
	for i in range(2):
		var locked:bool=i==0 and m.subject in ["aya","xiaoye"] and g.journey.log.partner()!=""
		row(h,Vector2(303,281+i*74),info[2+i],"已有恋人" if locked else "",831,i==m.index,60,"0%d"%(i+1))
	Maps.paragraph(h,Vector2(323,490),info[4+m.index],765,21,h.ICE)
	footer(h,g,304,627,"方向键    选择        E    确认        Esc    以后再说")

static func score(h,g)->void:
	var m=g.menu
	frame(h,Rect2(276,155,888,500),"星灯小剧场     /     候场","谁把夜色带回来")
	for i in range(3):
		var anchor:=Vector2(476+i*245,390)
		var active:bool=i==m.index
		var tint:=Color(["ffdc87","9adefa","e4a3e5"][i])
		h.draw_circle(anchor,60.,Color(tint,.18))
		h.draw_arc(anchor,59.,0.,TAU,40,tint if active else Color(tint,.37),2.6 if active else 1.,true)
		h._txt(anchor+Vector2(0,0),str(i+1),31,tint,true)
		h._txt(anchor+Vector2(0,30),["星星","月亮","翅膀"][i],17,h.PEARL,true)
	var notes:PackedStringArray=[]
	for i in range(3):
		notes.append(["星星","月亮","翅膀"][int(m.sequence[i])-1] if i<m.sequence.length() else "◇")
	h._txt(Vector2(720,520),"    ·    ".join(notes),23,h.GOLD,true)
	footer(h,g,324,614,"1   2   3    直接点灯        方向键 + E    逐个选择        Esc    离开")

static func passage(h,g)->void:
	var m=g.menu
	var f=g.journey.field
	var gate:Array=Places.LINKS[m.subject]
	var location:Array=Atlas.PLACES[gate[0]]
	var summary:String=Maps.CALLOUTS[gate[0]]
	var title:String=location[0]+"   ·   "+location[1]
	var button:="出发"
	if g.panel=="lift":
		title="重联轨道电梯"
		summary="接入萨娜修好的稳压器。今后可从滴水镇直达白塔中央站，也能随时乘电梯返回。"
		button="通电并上行"
	elif m.subject=="hatch":
		if f.low_tide():
			summary="格栅露出水面了。秘库里温度很低，带上热饭或探洞灯。"
		else:
			button="等到退潮并进入"
			summary="水位太高。约 %d 秒后进入低潮，可以在安全平台上等到那时。"%f.wait_for_ebb()
	frame(h,Rect2(284,193,872,427),location[2]+"    /    区域通行",title)
	Maps.paragraph(h,Vector2(334,390),summary,748,23,h.PEARL)
	footer(h,g,334,572,"E    "+button+"            Esc    留在原地")

static func common(h,g)->void:
	var m=g.menu
	var f=g.journey.field
	if g.panel=="guide":
		frame(h,Rect2(178,106,1084,593),"迟星号   /   船员手册    %02d  /  %02d"%[m.index+1,HELP.size()],GROUPS.guide[2+m.index])
		for i in range(6):
			var p:=Vector2(251,286+i*53)
			h._txt(p,HELP[m.index][i][0],21,h.ICE)
			h._txt(p+Vector2(335,0),HELP[m.index][i][1],21)
		h.Trim.controls(h,Vector2(252,650),[["A","上一页"]])
		h.Trim.controls(h,Vector2(510,650),[["D","下一页"]])
		h.Trim.controls(h,Vector2(973,650),[["Esc","返回"]])
		return
	var info:Array
	var explanation:=""
	if g.panel=="plot":
		info=[Field.NAMES[m.subject],"滴水镇    /    营地 %02d"%(m.slot+1),{"tent":"安排休息","stove":"烹饪与取暖","garden":"查看生长"}[m.subject],"回收这座设施"]
		explanation=Field.TIPS[m.subject] if m.index==0 else "退还    /    "+f.describe(Field.RECIPES[m.subject])
		if m.subject=="garden" and m.index==0: explanation="距离成熟还有 %d 秒。"%f.ready_in("plot"+str(m.slot))
	else:
		info=GROUPS[g.panel]
		explanation="休息免费，消耗 12 饱腹。生命和体温完全恢复。" if g.panel=="sleep" else "休息和取暖免费。旅店收购回声晶和废合金。"
	frame(h,Rect2(252,136,936,538),info[1],info[0])
	for i in range(info.size()-2):
		row(h,Vector2(302,287+i*57),info[2+i],"",832,m.index==i,55)
	h._txt(Vector2(323,526),explanation,20,h.ICE)
	footer(h,g,305,624,"方向键    选择        E    确认        Esc    返回")


static func freight(h,g)->void:
	var q=g.journey
	var box=q.freight
	var m=g.menu
	var job:Array=box.LIST[m.index]
	frame(h,Rect2(123,75,1194,662),"EXPRESS    /    迟星号货运台","沿途捎件")
	h._txt(Vector2(935,164),"完成 %d 单      穿环纪录  %d / 7"%[box.total,box.best],20,h.ICE)
	for i in range(box.LIST.size()):
		var sub:String=box.available(i,q)
		row(h,Vector2(163,221+i*61),box.LIST[i][0],"可接单" if sub=="" else sub,425,m.index==i,56,"%02d"%(i+1))
	h.draw_line(Vector2(619,234),Vector2(619,616),LINE)
	h._txt(Vector2(668,262),Atlas.PLACES[job[2]][1]+"    /    "+Story.NAME[job[3]],27,h.GOLD)
	Maps.paragraph(h,Vector2(668,324),job[1],553,20,h.PEARL)
	h._txt(Vector2(668,421),"交付     "+q.field.describe(job[4]),20,h.ICE)
	var what:String=job[4].keys()[0]
	h._txt(Vector2(668,466),"现有     "+str(q.field.bag[what])+"   "+Field.MATERIALS[what],18,h.PEARL)
	h._txt(Vector2(668,528),"酬劳     "+q.field.describe(job[5]),20,h.GOLD)
	h._txt(Vector2(668,590),"一次只接一单。交货前可取消，次日清晨补单。",18,h.MUTED)
	footer(h,g,175,692,"方向键    切换委托       E    接单 / 取消当前单       L    返回")
