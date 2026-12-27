extends RefCounted
## Save facts only. All map and inventory consequences are derived from these facts.
enum Stage { PORT, HIRED, SALVAGED, LIT, HOME }
const PATH := "user://journey.json"
var stage := Stage.PORT
var lamp := ""
var wet := false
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
	if wet and stage == Stage.HIRED:
		stage = Stage.SALVAGED
		save()
		return true
	return false


func build(where: String) -> bool:
	if not wet or stage != Stage.SALVAGED or where not in ["bridge", "roof"]:
		return false
	stage = Stage.LIT
	lamp = where
	save()
	return true


func finish() -> void:
	if not wet and stage == Stage.LIT:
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
	if wet:
		if stage == Stage.HIRED:
			return "沿栈桥或下层通道前往东侧旧舰"
		if stage == Stage.SALVAGED:
			return "选一处装灯    /    桥头或高台"
		return "回到西侧的迟星号"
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
			return "旧信已收录    /    可自由探索"


func facts() -> Dictionary:
	return {
		"version": 1,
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
	if not data is Dictionary or data.get("version", 0) != 1:
		return false
	if typeof(data.get("stage")) not in [TYPE_INT, TYPE_FLOAT]:
		return false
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
	rocket = clampi(int(data.get("rocket", 0)), 0, 3)
	boat = clampi(int(data.get("boat", 0)), 0, 3)
	stage = s
	lamp = l
	wet = data.get("wet", false) and s > 0
	pet = data.get("pet", false)
	memory = data.get("memory", false)
	won = data.get("won", false)
	return true
