extends RefCounted
## Shared planet clock, player supplies and persistent settlement structures.
## Quest parts (the lamp and its alloy) never enter this inventory.
const DAY := 480.
const WEATHER := ["细雨", "雷暴", "雨歇", "雾雨"]
const MATERIALS := {"alloy":"废合金", "fiber":"苇纤维", "cell":"电池", "fruit":"灯果", "glass":"回声晶", "meal":"热饭", "coin":"港币","ore":"辉铜矿","motor":"回收电机","resin":"树脂","spore":"青光孢子","core":"雷核","plate":"精炼铜板"}
const GEAR := ["coat","coil","meal","shell","lantern"]
const STRUCTURES := ["stove","tent","garden"]
const NAMES := {"stove":"暖炉","tent":"帐篷","garden":"培育箱","coat":"防雨衬层","coil":"脉冲线圈","meal":"热饭","shell":"甲壳护板","lantern":"探洞灯"}
const RECIPES := {
	"stove":{"alloy":3,"cell":1}, "tent":{"fiber":3,"alloy":2}, "garden":{"alloy":2,"fiber":2,"cell":1},
	"coat":{"fiber":3,"alloy":1},"coil":{"cell":2,"alloy":3},"meal":{"fruit":2},
	"shell":{"glass":1,"alloy":3},"lantern":{"cell":1,"fiber":1}
}
const TIPS := {
	"stove":"站在火边回温。靠近后可以煮饭。", "tent":"睡到清晨或黄昏，恢复生命和体温。",
	"garden":"每 80 秒结出两枚灯果。", "coat":"湿冷速度下降一半，自动穿戴。", "coil":"脉冲枪伤害翻倍，自动安装。",
	"meal":"按 H 进食，补 3 点生命并恢复热量和饱腹。", "shell":"最大生命增加两格，自动穿戴。", "lantern":"照亮秘境的暗纹，夜间扩大光圈。"
}
const YIELDS := {
	"ore":{"ore":2,"alloy":1},"spore":{"spore":2,"fiber":1},"resin":{"resin":2,"fiber":1},
	"scrap":{"alloy":3}, "reed":{"fiber":2}, "cache":{"cell":1,"alloy":1},
	"berry":{"fruit":2}, "crystal":{"glass":1}, "bloom":{"fiber":3,"fruit":1}
}
const SALES:={"sell":["alloy",1],"sell_glass":["glass",10]}
const STOCK_LIMIT:=99
const BAG_LIMIT:=99999
const PRICES := {"meal":4,"alloy":2,"cell":4,"fiber":2,"fruit":2}
const SHOP := ["meal","alloy","cell","fiber","fruit","sell","sell_glass"]
const SITES := [Vector2(-5.6,3.55), Vector2(-3.45,3.55), Vector2(-1.3,3.55),
	Vector2(-5.6,5.43), Vector2(-3.45,5.43), Vector2(-1.3,5.43)]
var hunted:=0
var bag := {"ore":0,"motor":0,"resin":0,"spore":0,"core":0,"plate":0,"alloy":2,"fiber":1,"cell":1,"fruit":0,"glass":0,"meal":2,"coin":12}
var gear := {}
var builds := {}
var next_harvest := {}
var seconds := 334.
var heat := 100.
var food := 100.
var hurt_timer := 0.
var safe := true
var insulated:=false


func clock_text() -> String:
	var mins := int(fposmod(seconds,DAY)*1440./DAY)
	return "%02d:%02d" % [mins/60,mins%60]


func night() -> bool:
	var fraction := fposmod(seconds,DAY)/DAY
	return fraction >= .76 or fraction < .23


func sunlight() -> float:
	return smoothstep(-.35,.31,-cos(TAU*seconds/DAY))


func weather() -> int:
	# Rain follows a shifting, but replayable, 4-front cycle on this world.
	return posmod(floori(seconds/68.)-4,4)


func low_tide() -> bool:
	return fposmod(seconds,32.) < 13.


func wait_for_ebb() -> int:
	return 0 if low_tide() else ceili(32.-fposmod(seconds,32.))


func rest(dusk: bool) -> void:
	var goal := 380. if dusk else 134.
	var span := fposmod(goal - seconds, DAY)
	seconds += span if span > .1 else DAY
	heat = 100.
	food = maxf(30., food-12.)
	hurt_timer = 0.


func max_hp() -> int:
	return 7 if gear.has("shell") else 5


func climate(dt: float, zone: String, sheltered: bool) -> bool:
	seconds += dt
	var outdoors := zone in preload("res://core/atlas.gd").SURFACE
	safe = not outdoors or sheltered
	if outdoors:
		food = maxf(0.,food - dt * (.045 if safe else .20))
	if safe:
		heat = minf(100.,heat+dt*7.)
		hurt_timer = 0.
		return false
	var rate: float = [.61,1.25,-.38,.34][weather()]
	if zone=="ridge": rate+=.23
	if zone in ["vault","sanctum"]:
		rate = .68 if not gear.has("lantern") else .18
	elif night():
		rate += .24
	if gear.has("coat") and rate > 0.:
		rate *= .32 if insulated else .5
	if food < 25.:
		rate += .35
	heat = clampf(heat-dt*rate,0.,100.)
	if heat <= 0. or food <= 0.:
		hurt_timer += dt
		if hurt_timer >= 9.:
			hurt_timer = 0.
			return true
	else:
		hurt_timer = 0.
	return false


func can_pay(cost: Dictionary) -> bool:
	for id in cost:
		if bag.get(id,0) < cost[id]:
			return false
	return true


func give(items: Dictionary, factor := 1) -> void:
	for id in items:
		bag[id] = clampi(bag[id] + items[id]*factor,0,BAG_LIMIT)


func describe(items: Dictionary) -> String:
	var parts: PackedStringArray = []
	for id in items:
		parts.append("%s × %d" % [MATERIALS[id],items[id]])
	return "    ".join(parts)


func shortage(id:String)->String:
	if id not in RECIPES:return "找不到这张图纸。"
	if gear.has(id):return "已经装备。"
	if id=="meal" and bag.meal>=STOCK_LIMIT:return "饭盒满了，先按 H 吃一份。"
	var parts:=PackedStringArray()
	for k in RECIPES[id]:
		var due:int=RECIPES[id][k]-bag[k]
		if due>0:parts.append(MATERIALS[k]+" × "+str(due))
	return "还差 "+"、".join(parts)+"。" if not parts.is_empty() else ""


func craft(id: String, slot := -1) -> bool:
	if shortage(id)!="":
		return false
	if id in STRUCTURES:
		if slot < 0 or slot >= SITES.size() or builds.has(str(slot)):
			return false
		builds[str(slot)] = id
		if id == "garden":
			next_harvest["plot"+str(slot)] = seconds + 80.
	elif id == "meal":
		give({"meal":1})
	else:
		gear[id] = true
	give(RECIPES[id],-1)
	return true


func dismantle(slot: int) -> bool:
	var key := str(slot)
	if not builds.has(key):
		return false
	var refund:Dictionary=RECIPES[builds[key]]
	for k in refund:
		if bag[k]+refund[k]>BAG_LIMIT:return false
	give(refund)
	next_harvest.erase("plot"+key)
	builds.erase(key)
	return true


func trade_issue(id:String)->String:
	if id in SALES:
		var stock:String=SALES[id][0]
		if bag[stock]<=0:return "包里没有"+MATERIALS[stock]+"。"
		if bag.coin+SALES[id][1]>BAG_LIMIT:return "港币放不下，东西还在包里。"
	elif id in PRICES:
		if bag[id]>=STOCK_LIMIT:return MATERIALS[id]+"已达限购数量，先用掉一些吧。"
		if bag.coin<PRICES[id]:return "还差 %d 港币。"%(PRICES[id]-bag.coin)
	else:return "这件东西不在货单里。"
	return ""


func trade(id: String) -> bool:
	if trade_issue(id)!="":return false
	if id in SALES:
		bag[SALES[id][0]]-=1
		bag.coin+=SALES[id][1]
	else:
		bag.coin-=PRICES[id]
		bag[id]+=1
	return true


func ready_in(id: String) -> int:
	return maxi(0,ceili(next_harvest.get(id,0.) - seconds))


func gather(id: String, kind: String) -> Dictionary:
	if kind not in YIELDS or ready_in(id)>0:
		return {}
	if kind == "bloom" and not night():
		return {}
	var reward: Dictionary = YIELDS[kind].duplicate()
	if kind=="spore" and night():reward.spore+=1
	if kind == "reed" and weather() == 1:
		reward.fiber += 2
	give(reward)
	next_harvest[id] = seconds + (137. if kind=="ore" else (80. if id.begins_with("plot") else 64.))
	return reward


func eat() -> bool:
	if bag.meal <= 0:
		return false
	bag.meal -= 1
	food = minf(100.,food+55.)
	heat = minf(100.,heat+46.)
	hurt_timer = 0.
	return true


func facts() -> Dictionary:
	return {"hunted":hunted,"bag":bag.duplicate(),"gear":gear.duplicate(),"builds":builds.duplicate(),
		"clock":seconds,"heat":heat,"food":food,"next":next_harvest.duplicate()}


static func number(value, floor_value := 0., cap := 1.e9) -> bool:
	return typeof(value) in [TYPE_FLOAT,TYPE_INT] and is_finite(float(value)) and value>=floor_value and value<=cap


func read_facts(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	if not number(data.get("hunted",0),0.,1.e8) or int(data.get("hunted",0))!=data.get("hunted",0):return false
	hunted=int(data.get("hunted",0))
	for key in ["bag","gear","builds","next"]:
		if not data.get(key,{}) is Dictionary:
			return false
	for k in ["clock","heat","food"]:
		if not number(data.get(k,0),0.,1.e9 if k=="clock" else 100.):
			return false
	for id in data.get("bag",{}):
		if not MATERIALS.has(id) or not number(data.bag[id],0.,BAG_LIMIT) or data.bag[id]!=floor(data.bag[id]):
			return false
		bag[id] = int(data.bag[id])
	for id in data.get("gear",{}):
		if id not in GEAR or id == "meal" or not data.gear[id] is bool or not data.gear[id]:
			return false
		gear[id] = true
	for key in data.get("builds",{}):
		if key not in ["0","1","2","3","4","5"] or data.builds[key] not in STRUCTURES:
			return false
		builds[key] = data.builds[key]
	for id in data.get("next",{}):
		if not id is String or not number(data.next[id]):
			return false
		next_harvest[id] = float(data.next[id])
	seconds = data.get("clock",334.)
	heat = data.get("heat",100.)
	food = data.get("food",100.)
	return true
