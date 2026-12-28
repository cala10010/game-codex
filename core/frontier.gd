extends RefCounted
## The outer basin uses world-space metres. River, trails and landmarks also
## drive collision, construction restrictions and the local chart.
const WIDTH:=54.
const DEPTH:=33.
const WEST:=-38.
const EAST:=29.
const LOGS:={
	"back_bank":Vector2(-51.4,22.7),"wild_cache":Vector2(-46.,19.4),
	"derrick":Vector2(-34.,-18.8),"farm_lab":Vector2(-9.,21.5),
	"wild_post":Vector2(41.7,-22.),
	"wild_boards":Vector2(29.,.76),"north_boards":Vector2(29.,-10.21),
	"wild_home":Vector2(-17.2,-25.5),"to_ridge_path":Vector2(-51.,-23.9),
	"buried":Vector2(18.32,24.7),"nest":Vector2(43.77,18.52)
}
const ORES:=[Vector2(-41.,17.4),Vector2(-23.,8.),Vector2(-29.,28.),Vector2(-48.,-18.),
	Vector2(-40.3,-18.3),Vector2(-34.,-24.),Vector2(-30.,-14.3),Vector2(-25.,-25.4),
	Vector2(-13.,-16.),Vector2(-4.,-22.),Vector2(16.,-13.6),Vector2(36.,-21.8),
	Vector2(44.,-29.),Vector2(37.,12.3),Vector2(46.,22.5),Vector2(38.,25.)]
const SPRINGS:=[Vector2(-44.,25.),Vector2(-31.,-21.),Vector2(-19.,-10.),Vector2(-43.,-10.8),
	Vector2(19.,11.),Vector2(32.,28.),Vector2(19.,-26.),Vector2(44.,-13.1)]
const HOMES:=[
	["skitter",Vector2(-31.,12.2)],["skitter",Vector2(-17.6,27.)],
	["ram",Vector2(-36.31,-12.63)],["crone",Vector2(-24.,-16.6)],
	["crone",Vector2(-11.,-22.23)],["skitter",Vector2(11.1,-16.61)],
	["ram",Vector2(20.,-22.56)],["jelly",Vector2(32.,-23.14)],
	["jelly",Vector2(46.,-14.52)],["ram",Vector2(33.,8.8)],
	["skitter",Vector2(20.21,18.27)],["crone",Vector2(26.91,26.22)],
	["ram",Vector2(42.21,13.22)],["jelly",Vector2(49.21,23.22)],
	["comet",Vector2(-40.,23.)],["comet",Vector2(6.,-26.)]]
const SOURCE_TYPES:={
	"ore":"铜金矿脉","resin":"琥珀树脂","spore":"青光孢子"
}
const TRAILS:={
	"scrap":[Vector2(-47.,12.2),Vector2(-36.,26.),Vector2(-39.,4.),Vector2(-29.,-21.2),Vector2(16.,4.),Vector2(44.,8.)],
	"cache":[Vector2(-33.,22.6),Vector2(-27.5,-11.),Vector2(-6.,15.48),Vector2(17.,-16.5),Vector2(35.,-16.),Vector2(49.,27.4)],
	"reed":[Vector2(-49.,6.5),Vector2(-18.,4.4),Vector2(-11.,4.89),Vector2(5.,7.),Vector2(20.,3.),Vector2(48.,5.35),Vector2(-46.,-14.5)],
	"berry":[Vector2(-44.65,16.64),Vector2(-26.,17.2),Vector2(-13.,22.),Vector2(5.,24.),Vector2(35.,11.),Vector2(47.,-26.62),Vector2(-3.,-27.)],
	"bloom":[Vector2(-20.,13.),Vector2(-6.12,-16.2),Vector2(2.,-23.42),Vector2(11.,-22.6),Vector2(18.,-18.62)],
	"crystal":[Vector2(-21.,-28.),Vector2(-33.,-15.2),Vector2(23.,-29.),Vector2(36.,18.)],
	"spore":[Vector2(-7.,-23.),Vector2(-2.85,-14.11),Vector2(4.,-13.),Vector2(4.63,-28.87),Vector2(13.,-26.74)]
}

static func stream(x:float)->float:
	return -3.4+sin(.144*x)*2.5+cos(.235*x)*.9
static func elevation(x:float,z:float)->float:
	var d:=z-stream(x)
	return .05+.45*(1.-smoothstep(-2.91,2.91,d))
static func dry(p:Vector2,bridge:bool)->bool:
	if absf(p.y-stream(p.x))>=2.95:return true
	return absf(p.x-WEST)<1.5 or (bridge and absf(p.x-EAST)<1.41)
static func road(p:Vector2)->bool:
	return absf(p.y-(17.+cos(p.x*.13)*2.5))<1.13 or absf(p.y-(-18.+sin(p.x*.18)*1.9))<1.19 or minf(absf(p.x-WEST),absf(p.x-EAST))<1.62 and absf(p.y)<18.
static func subregion(pos:Vector3)->String:
	if absf(pos.z-stream(pos.x))<4.4:return "细雨河"
	if pos.z>stream(pos.x):return "赤枫南岭" if pos.x<2. else "落雷荒台"
	return "旧铜矿" if pos.x< -16. else ("灯菌湿地" if pos.x<18. else "北部风塔")
static func resources()->Dictionary:
	var tables:Dictionary=TRAILS.duplicate()
	tables.ore=ORES
	tables.resin=SPRINGS
	var nodes:={}
	for key in tables:
		for i in range(tables[key].size()):
			nodes["field_"+key+str(i)]=[key,tables[key][i]]
	return nodes
static func protected(pos:Vector2,margin:=1.69)->bool:
	if absf(pos.y-stream(pos.x))<4.45 or road(pos):return true
	for p in LOGS.values():
		if pos.distance_to(p)<margin+.84:return true
	for table in [ORES,SPRINGS]:
		for p in table:
			if pos.distance_to(p)<margin:return true
	for table in TRAILS.values():
		for p in table:
			if pos.distance_to(p)<margin:return true
	for mob in HOMES:
		if pos.distance_to(mob[1])<margin:return true
	return false

static func start(g)->String:
	var log=g.journey.log
	if not log.done("field_kit"):return "wild_cache"
	if not log.done("mill"):return "derrick"
	if not log.done("botany"):return "farm_lab"
	if not log.done("relay"):return "wild_post"
	if not log.done("alpha"):return "nest"
	return "wild_home" if not log.done("homeland") else ""

static func objective(q)->String:
	var log=q.log
	if not log.done("field_kit"):return "南岸西边的工具箱里留有地图"
	if not log.done("mill"):return "过西桥，带三份铜矿到北岸井架"
	if not log.done("botany"):return "带两份青光孢子和树脂到南岸温室"
	if not log.done("relay"):return "带两块电池到东北气象塔"
	if not log.done("alpha"):return "到东南荒台点亮诱导器，拦下铸角"
	if not log.done("homeland"):return "到北岸营火，看看拓荒队的留言"
	return "原野已安定    /    B 建造，V 查看地图"
