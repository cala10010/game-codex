extends RefCounted
## Conversation rewards and story changes only commit on the final page.
## Named, independent facts let each side story survive changes to the main route.
const FLAGS := [
	"star_chime","sky_pair","sky_wick","sky_rain","starfall",
	"scope_pump","scope_forest","scope_bank","tidecoat",
	"manifest","awakened","writ","empty_bowl","sunlight","stored","scope","return_beacon",
	"room","signatures","ring_trust","takeaway","table_for_two","docked","final_post","ring_home",
	"sign_haven","sign_summer","sign_port","sign_forest","sign_zero","sign_wild","sign_convoy","sign_bank",
	"field_kit","mill","planks","botany","relay","alpha","homeland","survey_ore","dig","substation",
	"axolotl","otter","goldwing","sightings","ticket",
	"oracle","chorus","second_hand",
	"snack","lead","race","songbook","recital","repair_watch","watch","date","convoy","farewell","tea_party","defense","courier_run","cat_trip",
	"brake1","brake2","survey","wheel","roost","ruin","garden_ledge","samples","canopy","return_mail","encore",
	"baili","lizi","show","tea","radio","record","microphone","rain_song","sound","air",
	"tide","note","town","sana","guardian","bypass","beacon","lift","address","seed",
	"postmark","vault","garden","reply","report","gift","model","lamp_walk","dinner",
	"moth","moth2","moth3","kettle","soil","stamp","photo","shuttle","bridge_story","broadcast",
	"fig","board","restored","clinic","uncle","dispatch","home_visit"
]
const PARTNERS := ["aya","xiaoye"]
# Keep optional flavour separate. The 0.2.2 reader rejects unknown quest flags.
const MEMORIES:=["late_meal","intake_book","chapel_lit","chapel_reply"]
var memories:={}
var marked := {}
var photos := {}
var answers := {}
var visits := {}


func done(key: String) -> bool:
	return memories.has(key) if key in MEMORIES else marked.has(key)


func mark(key: String) -> bool:
	assert(key in FLAGS or key in MEMORIES, "Unknown tale " + key)
	if done(key):
		return false
	if key in MEMORIES:memories[key]=true
	else:marked[key] = true
	return true


func partner() -> String:
	for who in PARTNERS:
		if answers.get(who,"") == "love":
			return who
	return ""


func choose(who: String, value: String) -> bool:
	if answers.has(who):
		return false
	if who in PARTNERS:
		if value not in ["love","friend"] or (value == "love" and partner() != ""):
			return false
		if not done("lamp_walk" if who == "aya" else "air"):
			return false
	elif who=="memory":
		if not done("sunlight") or value not in ["signed","sealed"]:return false
	elif who=="mandate":
		if not done("scope") or value not in ["open","consent","mail"]:return false
	elif who == "letter":
		if not done("garden") or value not in ["public","family"]:
			return false
	elif who == "archive":
		if not done("rain_song") or value not in ["raw","quiet"]:
			return false
	else:
		return false
	answers[who] = value
	return true


func facts() -> Dictionary:
	return {"memories":memories.duplicate(),"photos":photos.duplicate(true),"marked":marked.duplicate(),"answers":answers.duplicate(),"visits":visits.duplicate()}


func read_facts(data: Variant) -> bool:
	if not data is Dictionary:
		return false
	for key in ["marked","answers","visits"]:
		if not data.get(key,{}) is Dictionary:
			return false
	var events=data.get("memories",{})
	if not events is Dictionary:return false
	for id in events:
		if id not in MEMORIES or not events[id] is bool or not events[id]:return false
		memories[id]=true
	for id in data.get("marked",{}):
		if id not in FLAGS or not data.marked[id] is bool or not data.marked[id]:
			return false
		marked[id] = true
	for id in data.get("answers",{}):
		if not data.answers[id] is String or not choose(id,data.answers[id]):
			return false
	for pair in [["reply","letter"],["stored","memory"],["return_beacon","mandate"]]:
		if done(pair[0])!=answers.has(pair[1]):return false
	if done("tidecoat") and not (done("scope_pump") and done("scope_forest") and done("scope_bank")):return false
	if done("air") and not answers.has("archive"):return false
	if done("dinner") and not answers.has("aya"):return false
	if done("tea_party") and partner()=="":return false
	# Rebuild the original shot from its frame time instead of serializing pixel data.
	var album=data.get("photos",{})
	if not album is Dictionary:return false
	for id in album:
		if id not in ["scope_pump","scope_forest","scope_bank"] or not done(id):return false
		var frame=album[id]
		if not frame is Array or frame.size()!=3:return false
		if not frame[2] is bool:return false
		for i in [0,1]:
			if typeof(frame[i]) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(frame[i]):return false
			if frame[i]<0 or frame[i]>(1.e9 if i==0 else 100.):return false
		if int(frame[1])!=frame[1]:return false
		photos[id]=[float(frame[0]),int(frame[1]),frame[2]]
	for id in data.get("visits",{}):
		if not id is String or not data.visits[id] is bool:
			return false
		visits[id] = data.visits[id]
	return true


func next_step() -> String:
	if not done("address"):
		return "去白塔中央站，查一查旧邮戳"
	if not done("garden"):
		return "在零号观测站唤醒温室"
	if not done("reply"):
		return "在观测站发出回信"
	if not done("report"):
		return "回灯塔七号，给绫听回信"
	return "回信已寄出    /    自由探索"


func town_step() -> String:
	if not done("sana"):
		return "在滴水镇找工匠萨娜"
	if not done("guardian"):
		return "前往东侧水闸，回收稳压器"
	if not done("beacon"):
		return "把稳压器带回给萨娜"
	if not done("lift"):
		return "在镇东重联轨道电梯"
	return "电梯已通    /    可直达白塔"


func theatre_step() -> String:
	if done("show"):
		return "演出完成，舞台可重放"
	if not done("baili"):
		return "面摊往西，和白梨对台词"
	if not done("lizi"):
		return "问问栗子该点哪盏灯"
	return "在舞台正中替她们打灯"


func audio_step() -> String:
	if done("air"):
		return "节目已播出，再和小夜聊聊"
	if not done("radio"):
		return "西梯上楼，去电台找小夜"
	if not done("microphone"):
		return "向电台右边的知夏借录音机"
	if not done("rain_song"):
		return "在滴水镇的雨水塔下录音"
	if not answers.has("archive"):
		return "把雨声交给知夏，商量剪辑"
	if not done("show"):
		return "完成星灯剧场的演出"
	return "到楼上电台找小夜播出节目"


func mechanic_step() -> String:
	if not done("gift"):
		return "回港交信后再找绫聊聊"
	if not done("model"):
		return "从泵站值班簿找回旧船图"
	if not done("lamp_walk"):
		return "把旧船图带给绫"
	if not answers.has("aya"):
		return "听听绫的想法"
	return "和绫去面摊吃夜宵" if not done("dinner") else "夜宵吃完了，下次轮到你洗碗"
