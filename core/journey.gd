extends RefCounted
## Save facts only. All map and inventory consequences are derived from these facts.
enum Stage { PORT, HIRED, SALVAGED, LIT, HOME }
const PATH := "user://journey-night.json"
const LEGACY_PATH := "user://journey-tide.json"
const EARLY_PATH := "user://journey.json"
var stage := Stage.PORT
var lamp := ""
const Atlas = preload("res://core/atlas.gd")
const Field = preload("res://core/field.gd")
const Chronicle = preload("res://core/chronicle.gd")
const Freight=preload("res://core/freight.gd")
const Encore=preload("res://core/encore.gd")
const Loadout=preload("res://core/loadout.gd")
var kit:=Loadout.new()
const Habitat=preload("res://core/habitat.gd")
var base:=Habitat.new()
var wilderness:=Habitat.new(true)
var settlement:Habitat:
	get:return wilderness if zone=="wild" else base
var freight:=Freight.new()
var log := Chronicle.new()
var field := Field.new()
var shift := preload("res://core/night_shift.gd").new()
var zone := "port"
var wet: bool:
	get: return zone in Atlas.SURFACE
	set(value): zone = "pump" if value else "port"
var pet := false
var memory := false
var patio:=0
var track:=""
const Tracker=preload("res://core/tracker.gd")
const Accord=preload("res://core/accord.gd")
var boat := 0
var rocket := 0
var won := false
var test_mode := false
var serial:=0
var primary_ok:=false
var recovered:=false
var write_failed:=false
const Store=preload("res://core/save_store.gd")


func accept() -> void:
	if stage == Stage.PORT:
		stage = Stage.HIRED
		save()


func salvage() -> bool:
	if zone == "pump" and stage == Stage.HIRED:
		stage = Stage.SALVAGED
		save()
		return true
	return false


func build(where: String) -> bool:
	if zone != "pump" or stage != Stage.SALVAGED or where not in ["bridge", "roof"]:
		return false
	stage = Stage.LIT
	lamp = where
	save()
	return true


func finish() -> void:
	if zone == "port" and stage == Stage.LIT:
		stage = Stage.HOME
		save()


func inventory() -> String:
	match stage:
		Stage.PORT:
			return "随身物品    /    旧船钥匙"
		Stage.HIRED:
			return "感应扳手    /    迟星号通行证"
		Stage.SALVAGED:
			return "灯芯  ×  1      合金  ×  2      星门核心  ×  1"
		_:
			return "星门核心  ×  1    /    "+("折叠桥已放下" if lamp=="bridge" else "高台雾灯已点亮")


func objective() -> String:
	if zone=="gate" or (zone=="summer" and not log.done("stored")):return Accord.step(self)[2]
	if zone=="summer":return "湖畔公寓可租住    /    下站 "+Accord.segment(self,true) if log.done("return_beacon") else "从西侧泊位登船，前往零号站"
	if zone=="tower" and log.done("report"):return "去东南长椅查阅未投递档案" if not log.done("manifest") else "已找到存信人，西侧可登船"
	if zone=="zero" and log.done("stored"):return "东侧引航台通往回声廊桥"
	if zone=="port" and log.done("farewell"):return Accord.step(self)[2]
	if zone=="wild":return preload("res://core/frontier.gd").objective(self)
	if zone=="bank":
		if not base.first_kit:return "领取西侧补给箱里的建材"
		if base.plots.is_empty():return "按 B 选择地块，建造第一座设施"
		if not base.powered():return "电力不足，建造日光电池板"
		return "南滩营地    /    B 建设，东侧可值守"
	if zone=="ark":
		if log.done("tea_party") and not log.done("date"): return "去东侧观景座赴约"
		if not log.done("snack"):return "到烤鱼铺给螺帽带份礼物"
		return "听黛拉的新曲子，找米娅试飞" if not log.done("recital") else "出港前可接货运委托"
	if zone=="forest":
		if not log.done("survey"): return "到南岸打开观测箱"
		if not log.done("wheel"): return "过木桥，检修北岸的水车"
		if not log.done("roost"): return "去西北老树下观察树蛙"
		return "东北通往云轨断崖，东南通往滴水镇"
	if zone=="ridge":
		return "检查东侧的信号塔" if not log.done("ruin") else ("去东南角种下云苔" if not log.done("garden_ledge") else "崖边的花重新开了")
	if zone == "haven": return log.town_step()
	if zone == "dam": return "寻找低潮时的秘库入口" if log.done("guardian") else "避开钳击，或找两侧的制动阀"
	if zone=="sanctum":
		if not log.done("oracle"):return "击退守望者，或转动月、日、星三盘"
		return "检查钟心" if not log.done("second_hand") else "旧钟已复位    /    G 释放回潮"
	if zone == "vault":
		if not log.done("vault"): return "按回港船笛的顺序敲响三根音柱"
		if not log.done("seed"):return "带走东侧古种"
		return "东北侧石门通往停摆天穹" if not log.done("oracle") else "秘库已解开    /    从西侧离开"
	if zone == "tower": return "找邮务员拾叁核验邮戳" if not log.done("address") else "从西侧登船，选择目的地"
	if zone == "zero": return "返回西侧的迟星号" if log.done("reply") else log.next_step()
	if wet:
		if stage == Stage.HIRED:
			return "去东岸旧渡船，打开应急箱"
		if stage == Stage.SALVAGED:
			return "灯芯只有一枚，修绞盘或点雾灯"
		return "回到西侧的迟星号" if stage==3 else "北栈道往萤川林，东侧往滴水镇"
	match stage:
		Stage.PORT:
			return "和面摊旁的绫聊聊"
		Stage.HIRED:
			return "前往右侧泊位，登上迟星号"
		Stage.SALVAGED:
			return "搭乘迟星号，返回弥雨星装灯"
		Stage.LIT:
			return "把旧渡船的核心拿给绫"
		_:
			return Encore.chapter(self) if log.done("report") else log.next_step()


func facts() -> Dictionary:
	return {
		"version":3,"shift":shift.facts(),"tracking":track,"kit":kit.facts(), "habitat":base.facts(),"wild":wilderness.facts(),"freight":freight.facts(),
		"zone":zone, "field":field.facts(),"journal":log.facts(),
		"rocket": rocket,
		"boat": boat,
		"stage": stage,
		"lamp": lamp,
		"wet": wet,
		"pet": pet,
		"memory": memory, "patio":patio,
		"won": won
	}


func save() -> void:
	if test_mode:return
	write_failed=not Store.write(self,PATH)
	if write_failed:push_warning("写入存档失败")


func restore() -> bool:
	return false if test_mode else Store.load_profile(self,PATH,LEGACY_PATH,EARLY_PATH)


func read_facts(data: Variant) -> bool:
	if not data is Dictionary or not Field.number(data.get("version"),1.,3.) or floor(data.version)!=data.version:
		return false
	if typeof(data.get("stage")) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	if not Field.number(data.stage,0.,4.) or floor(data.stage)!=data.stage: return false
	var s := int(data.stage)
	var l = data.get("lamp", "")
	if s < 0 or s > 4 or l not in ["", "roof", "bridge"] or (s >= 3) != (l != ""):
		return false
	for k in ["wet", "pet", "memory", "won"]:
		if not data.get(k, false) is bool:
			return false
	for part in ["boat","rocket","patio"]:
		var value=data.get(part,0)
		if not Field.number(value,0.,3.) or int(value)!=value:return false
	var new_field := Field.new()
	var journal := Chronicle.new()
	var new_freight:=Freight.new()
	if not new_freight.read_facts(data.get("freight",{})): return false
	var area = data.get("zone","pump" if data.get("wet", false) and s>0 else "port")
	if not area is String or area not in Atlas.ARRIVALS: return false
	if s == 0 and area != "port": return false
	if not new_field.read_facts(data.get("field",{})) or not journal.read_facts(data.get("journal",{})): return false
	if area in ["zero","gate"] and not journal.done("address"): return false
	if area=="gate" and not journal.done("stored"):return false
	if area=="summer" and not journal.done("manifest"):return false
	if area in ["tower","ark","zero","summer","gate"] and s<4:return false
	if new_freight.following and not journal.done("cat_trip"):return false
	var gear:=Loadout.new()
	if not gear.read_facts(data.get("kit",{}),journal):return false
	var new_base:=Habitat.new()
	if not new_base.read_facts(data.get("habitat",{}),new_field):return false
	var land:=Habitat.new(true)
	if not land.read_facts(data.get("wild",{}),new_field):return false
	var task=data.get("tracking","")
	if not task is String or (task!="" and task not in Tracker.IDS):return false
	var next_shift:=preload("res://core/night_shift.gd").new()
	if data.version>=3:
		if not next_shift.read_facts(data.get("shift"),new_field.seconds):return false
		if (next_shift.work>=0 or next_shift.stamps>0) and s<4:return false
	else:
		next_shift.last_rain=new_field.seconds
	shift=next_shift
	track=task
	kit=gear
	wilderness=land
	base=new_base
	freight=new_freight
	log = journal
	field = new_field
	zone = area
	rocket = clampi(int(data.get("rocket", 0)), 0, 3)
	boat = clampi(int(data.get("boat", 0)), 0, 3)
	stage = s
	lamp = l
	patio=int(data.get("patio",0))
	pet = data.get("pet", false)
	memory = data.get("memory", false)
	won = data.get("won", false)
	return true
