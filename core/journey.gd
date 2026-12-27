extends RefCounted
## Save facts only. All map and inventory consequences are derived from these facts.
enum Stage { PORT, HIRED, SALVAGED, LIT, HOME }
const PATH := "user://journey.json"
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
var zone := "port"
var wet: bool:
	get: return zone in Atlas.SURFACE
	set(value): zone = "pump" if value else "port"
var pet := false
var memory := false
var boat := 0
var rocket := 0
var won := false
var test_mode := false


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
			return "星门核心  ×  1    /    引航灯已安装"


func objective() -> String:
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
			return "沿栈桥或下层通道前往东侧旧舰"
		if stage == Stage.SALVAGED:
			return "选一处装灯    /    桥头或高台"
		return "回到西侧的迟星号" if stage==3 else "北栈道往萤川林，东侧往滴水镇"
	match stage:
		Stage.PORT:
			return "和面摊旁的绫聊聊"
		Stage.HIRED:
			return "前往右侧泊位，登上迟星号"
		Stage.SALVAGED:
			return "搭乘迟星号，返回弥雨星装灯"
		Stage.LIT:
			return "告诉绫你在泵站的发现"
		_:
			return Encore.chapter(self) if log.done("report") else log.next_step()


func facts() -> Dictionary:
	return {
		"version":2,"kit":kit.facts(), "habitat":base.facts(),"wild":wilderness.facts(),"freight":freight.facts(),
		"zone":zone, "field":field.facts(),"journal":log.facts(),
		"rocket": rocket,
		"boat": boat,
		"stage": stage,
		"lamp": lamp,
		"wet": wet,
		"pet": pet,
		"memory": memory,
		"won": won
	}


func save() -> void:
	if test_mode:
		return
	var out := FileAccess.open(PATH + ".new", FileAccess.WRITE)
	if not out:
		return
	out.store_string(JSON.stringify(facts()))
	out.close()
	if FileAccess.file_exists(PATH):
		DirAccess.rename_absolute(PATH, PATH + ".bak")
	if DirAccess.rename_absolute(PATH + ".new", PATH) != OK:
		push_warning("写入存档失败")


func restore() -> bool:
	if test_mode:
		return false
	for p in [PATH, PATH + ".bak"]:
		if not FileAccess.file_exists(p):
			continue
		var obj = JSON.parse_string(FileAccess.get_file_as_string(p))
		if read_facts(obj):
			return true
	return false


func read_facts(data: Variant) -> bool:
	if not data is Dictionary or (data.get("version", 0) != 1 and data.get("version", 0) != 2):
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
	if typeof(data.get("boat", 0)) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	if typeof(data.get("rocket", 0)) not in [TYPE_INT, TYPE_FLOAT]:
		return false
	var new_field := Field.new()
	var journal := Chronicle.new()
	var new_freight:=Freight.new()
	if not new_freight.read_facts(data.get("freight",{})): return false
	var area = data.get("zone","pump" if data.get("wet", false) and s>0 else "port")
	if not area is String or area not in Atlas.ARRIVALS: return false
	if s == 0 and area != "port": return false
	if not new_field.read_facts(data.get("field",{})) or not journal.read_facts(data.get("journal",{})): return false
	if area == "zero" and not journal.done("address"): return false
	if area in ["tower","ark"] and s<4:return false
	if new_freight.following and not journal.done("cat_trip"):return false
	var gear:=Loadout.new()
	if not gear.read_facts(data.get("kit",{}),journal):return false
	var new_base:=Habitat.new()
	if not new_base.read_facts(data.get("habitat",{}),new_field):return false
	var land:=Habitat.new(true)
	if not land.read_facts(data.get("wild",{}),new_field):return false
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
	pet = data.get("pet", false)
	memory = data.get("memory", false)
	won = data.get("won", false)
	return true
