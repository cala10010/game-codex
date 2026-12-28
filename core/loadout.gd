extends RefCounted
## Workshop inventory is independent from the original passive upgrades.
## Only identifiers and cooldowns survive travel. A tool needs no free slot.
const Field=preload("res://core/field.gd")
const PAGES=[
	["ember","leech","wave","twin","arc","frost","rail"],
	["capacitor","boots","guard","lens","solar","drill"],
	["aid","soup","emp","tonic","speed"],
	["aya","xiaoye","eve","mia","sana","selene","rian","lumi"]
]
const IDS=["ember","leech","wave","arc","frost","rail","boots","guard","lens","solar","drill","aid","soup","emp","tonic","speed","twin","capacitor"]
const SLOTS={"blade":"近战","gun":"脉冲","suit":"外装","tool":"常驻","flask":"消耗","ally":"支援"}
# Display name, socket, recipe, characteristic, schematic condition.
const DATA={
	"twin":["双星铳","gun",{"glass":2,"cell":1,"alloy":2},"射击留下 3 秒星印。近战击碎星印，追加 2 点伤害，回充 12 点脉冲。","starfall"],
	"capacitor":["回声腕甲","suit",{"motor":1,"resin":2,"cell":2},"精准格挡后，下一次近战反击命中会清掉身旁 3 米内的弹幕。每枚回充 6 点脉冲。",""],
	"ember":["熔灯刃","blade",{"alloy":4,"cell":2},"每刀消耗 8 点脉冲，追加 1 点灼伤。能量耗尽时仍然可以出刀。",""],
	"leech":["栖叶镰","blade",{"spore":3,"resin":2,"fiber":3},"三连击的最后一刀命中时，回复一格生命。适合在雨里赶路。","botany"],
	"wave":["朔潮弯刀","blade",{"glass":3,"plate":2,"cell":2},"每刀拨开身边 2.8 米的弹幕。第三刀的横扫和主击各追加 1 点伤害。","oracle"],
	"arc":["蜂群感应器","gun",{"motor":1,"cell":2,"alloy":2},"闪电会从目标弹向 4.5 米内的另一只敌人，造成同等伤害。",""],
	"frost":["冻泉短铳","gun",{"glass":2,"cell":1,"resin":2},"冻结目标的动作节奏 1.7 秒。精英会更快挣脱。",""],
	"rail":["双轨磁炮","gun",{"core":1,"plate":3,"motor":2},"射程增至 10 米，单发追加 3 点伤害。每发消耗 49 点能量，冷却 0.86 秒。","relay"],
	"boots":["燕返靴","suit",{"motor":1,"alloy":3,"fiber":1},"闪避结束后半秒内可再冲一次。连闪后要休息 0.96 秒。",""],
	"guard":["偏转盾","suit",{"glass":1,"alloy":4},"精准格挡窗口延至 0.24 秒。普通格挡只消耗 10 点脉冲。",""],
	"lens":["探脉镜","suit",{"plate":1,"glass":1,"resin":1},"显露原野深埋的地下厨房。在区域地图上可以选中它，还能看到最近的矿脉。","mill"],
	"solar":["日冕胸甲","suit",{"core":1,"plate":3,"glass":2},"白昼或避风处每 12 秒回复一格生命。饱腹低于 25 时停止。","alpha"],
	"drill":["黄蜂钻","tool",{"plate":2,"motor":1},"按一次 E 采完一整条矿脉。完成后常驻工具袋，无须换装。","mill"],
	"aid":["急救包","flask",{"fiber":2,"fruit":1},"立即恢复三格生命。满血时不会浪费。",""],
	"soup":["树脂暖汤","flask",{"fruit":1,"resin":1},"体温和饱腹全部回满。",""],
	"emp":["熄雷弹","flask",{"cell":1,"ore":1},"驱散 6 米内的弹幕，并对范围内敌人造成 2 点伤害。",""],
	"tonic":["赤焰剂","flask",{"fruit":1,"spore":1},"12 秒内近战和脉冲主击都追加 1 点伤害。",""],
	"speed":["风叶露","flask",{"fiber":1,"resin":1},"40 秒内步速提高 45%，可与营地步道叠加。",""]
}
const NOTES={
	"starfall":"在七号观景廊用望远镜辨认三颗星",
	"botany":"修复风息原南岸的温室","oracle":"击退守望者或让三座钟盘归位","mill":"在原野西北井架投入辉铜矿",
	"relay":"启动原野东北的气象塔","alpha":"在东南落雷荒台战胜铸角"
}
const SOURCE={
	"alloy":"残骸、阿禾的摊位","cell":"补给箱、巡检机","fiber":"采集雨苇","fruit":"灯果树、营地种植","glass":"矿晶、雷电母",
	"motor":"巡检机、巡林蜂、铜背角兽","plate":"井架或压板机","resin":"原野南岸树脂","spore":"原野北岸发光菌","ore":"原野铜矿脉",
	"core":"铸角、钟心、地下厨房"
}
# Name, condition, hint, effect, cooldown, radio line. A friendship is sufficient.
const CREW={
	"aya":["留一盏灯","lamp_walk","陪绫走完引航灯的夜路","修复两格生命，减缓附近敌人并给予 2 秒保护。",28.,"不许把自己落在那里。信号灯给你留着。"],
	"xiaoye":["静音一拍","air","让小夜的雨声节目播出","清除场上弹幕，让附近的敌人减速 4 秒。",24.,"下一个小节，留给你。"],
	"eve":["温室效应","samples","替伊芙完成云苔样本调查","恢复全部体温和 45 点饱腹，回复一格生命。",64.,"绿盒子，先喝水。别把种子也吃了。"],
	"mia":["尾焰借道","race","完成米娅的领航挑战","充满脉冲，10 秒内步速提高 45%，闪避立即就绪。",22.,"三，二，走！剩那一秒我替你数。"],
	"sana":["引航工班","beacon","帮萨娜重启引航设备","在值守时修复三格信标。平时获得 6 秒近战强化与反击机会。",26.,"左手边的扳手给我。好，开工。"],
	"lumi":["无名寄件人","stored","把折光池的记忆还给露弥","回收全场弹幕。每枚转为 12 点脉冲，至少回充 35 点。",19.,"每一束光，都有一段想走完的路。"],
	"rian":["看肩膀","table_for_two","替莱恩带回七号的旧食盒","获得一次长效精准格挡。4 秒内第一次遭到攻击时自动反击。",23.,"盯住肩膀。好！你已经看清了。"],
	"selene":["日环偏折","ring_trust","在长夏号完成塞琳的独立委托","抵消一次伤害，持续 15 秒。破盾时释放一圈反冲。",32.,"别怕。我把太阳转过来了一点。"]
}
var owned:={}
var slots:={"blade":"","gun":"","suit":""}
var stock:={"aid":0,"soup":0,"emp":0,"tonic":0,"speed":0}
var quick:="aid"
var ally:=""
var timers:={"support":0.,"tonic":0.,"speed":0.,"shield":0.,"lesson":0.}
var regen:=0.

func has(id:String)->bool:
	if id not in owned:return false
	var slot:String=DATA[id][1]
	return slot=="tool" or slots.get(slot,"")==id

func unlocked(id:String,log)->bool:
	var flag:String=CREW[id][1] if id in CREW else DATA[id][4]
	return flag=="" or log.done(flag)

func equip(id:String,q)->String:
	if id in CREW:
		if not unlocked(id,q.log):return "等待联络    /    "+CREW[id][2]
		ally="" if ally==id else id
		return "已关闭通信" if ally=="" else "通信已接通    /    X 呼叫"+CREW[id][0]
	if not id in DATA:return ""
	var entry:Array=DATA[id]
	if not unlocked(id,q.log):return "缺少图纸    /    "+NOTES[entry[4]]
	var slot:String=entry[1]
	if id in owned:
		if slot=="tool":return "已收进工具袋"
		slots[slot]="" if has(id) else id
		return ("已装配    /    " if has(id) else "已卸下    /    ")+entry[0]
	if slot=="flask" and stock[id]>=99:return "随身最多携带 99 份"
	if not q.field.can_pay(entry[2]):
		for key in entry[2]:
			if q.field.bag[key]<entry[2][key]:return Field.MATERIALS[key]+"不足    /    "+SOURCE[key]
	q.field.give(entry[2],-1)
	if slot=="flask":
		stock[id]+=1
		quick=id
		return "制作完毕，按 Z 使用    /    "+entry[0]
	owned[id]=true
	if slot!="tool":slots[slot]=id
	return "制作完成    /    "+entry[0]+("已归入工具袋" if slot=="tool" else "已装配")

func update(g,dt:float)->void:
	for tag in timers:timers[tag]=maxf(0.,timers[tag]-dt)
	var f=g.journey.field
	if has("solar") and (not f.night() or f.safe) and f.food>=25 and g.health<f.max_hp():
		regen+=dt
		if regen>=12.:
			heal(g,1)
			regen=0.
	else:regen=0.

static func heal(g,amount:int)->void:
	var old:int=g.health
	g.health=mini(g.journey.field.max_hp(),old+amount)
	if old!=g.health:g.encounters.hits.append({"type":"heal","life":.66,"pos":g.hero.position+Vector3.UP*1.38,"amount":g.health-old})

func facts()->Dictionary:
	return {"owned":owned.keys(),"slots":slots.duplicate(),"stock":stock.duplicate(),"quick":quick,
		"ally":ally,"timers":timers.duplicate()}

func read_facts(data:Variant,log)->bool:
	if not data is Dictionary or not data.get("owned",[]) is Array:return false
	for key in ["slots","stock","timers"]:
		if not data.get(key,{}) is Dictionary:return false
	for id in data.get("owned",[]):
		if not id is String or id not in DATA or id in stock or not unlocked(id,log):return false
		owned[id]=true
	for slot in data.get("slots",{}):
		var id=data.slots[slot]
		if slot not in slots or not id is String:return false
		if id!="" and (id not in owned or slot!=DATA[id][1]):return false
		slots[slot]=id
	for id in data.get("stock",{}):
		var n=data.stock[id]
		if id not in stock or not Field.number(n,0.,99.) or floor(n)!=n:return false
		stock[id]=int(n)
	for id in data.get("timers",{}):
		var t=data.timers[id]
		if id not in timers or not Field.number(t,0.,64.):return false
		timers[id]=float(t)
	var selected=data.get("quick","aid")
	var crew=data.get("ally","")
	if not selected is String or selected not in stock or not crew is String:return false
	if crew!="" and (crew not in CREW or not unlocked(crew,log)):return false
	quick=selected
	ally=crew
	return true
