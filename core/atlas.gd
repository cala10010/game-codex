extends RefCounted
## A chart entry can exist before its landing scene. Only entries with a matching
## arrival in ARRIVALS and a satisfied clearance check can start a flight.
const CHART = [
	"port","pump","tower","zero","wind","neon","ice","reef","dusk","moss","ark","summer"
]
const SURFACE = ["wild","pump","haven","dam","vault","forest","ridge","bank","sanctum"]
const PLACES = {
	"summer":["长夏号","湖畔鹊桥","SOLSTICE   /   17"],
	"gate":["零号观测站","回声廊桥","RETURN   /   00"],
	"wild":["弥雨星","风息原","MIYU   /   16"],
	"sanctum":["弥雨星","停摆天穹","MIYU   /   14"],
	"bank":["弥雨星","南滩营地","MIYU   /   15"],
 "ark":["洄游号","鲸背夜市","FLOTILLA   /   12"],
	"forest":["弥雨星","萤川林","MIYU   /   06"],
	"ridge":["弥雨星","云轨断崖","MIYU   /   08"],
	"vault":["弥雨星","潮下秘库","MIYU   /   13"],
	"port":["灯塔七号","夜班泊位","ORBIT   /   07"],
	"pump":["弥雨星","泵站遗址","MIYU   /   04"],
	"haven":["弥雨星","滴水镇","MIYU   /   11"],
	"dam":["弥雨星","沉钟水闸","MIYU   /   12"],
	"tower":["白塔中央站","邮务大厅","TRANSIT   /   01"],
	"zero":["零号观测站","失温花园","ECHO   /   00"]
}
const ARRIVALS = {
	"summer":Vector2(-12.84,2.17),"gate":Vector2(-11.04,2.45),
	"wild":Vector2(-50.26,22.48),
	"sanctum":Vector2(-11.31,2.34),
	"bank":Vector2(-13.11,4.41),
 "ark":Vector2(-8.84,2.79),
	"forest":Vector2(-15.4,8.45),"ridge":Vector2(-11.,3.26),
	"vault":Vector2(-9.8,2.5),
	"port":Vector2(-.95,2.85), "pump":Vector2(-11.,2.1),
	"haven":Vector2(-10.1,2.2), "dam":Vector2(-11.6,2.2),
	"tower":Vector2(-8.5,2.4), "zero":Vector2(-9.,2.45)
}
const EDGES = {
	"summer":Vector2(-18.,18.),"gate":Vector2(-15.,15.),
	"wild":Vector2(-54.,54.),
	"sanctum":Vector2(-15.,15.),
	"bank":Vector2(-17.,17.),
 "ark":Vector2(-14.,14.),
	"forest":Vector2(-20.,20.),"ridge":Vector2(-15.,15.),
	"vault":Vector2(-14.,14.),
	"port":Vector2(-32.,14.), "pump":Vector2(-20.,20.),
	"haven":Vector2(-15.,15.), "dam":Vector2(-15.,15.),
	"tower":Vector2(-14.,14.), "zero":Vector2(-14.,14.)
}
# Name, settlement, terrain rule, local hook, map tint, coordinates.
const WORLDS = {
	"summer":["长夏号","移动殖民城 · 人工湖","季节轮换，湖畔公寓可租住","从船尾望去，下一个清晨就挂在湖水对面。","ffd166",Vector2(704,398)],
 "ark":["洄游号","迁徙母舰 · 鲸背夜市","巡回商船、货运和飞行挑战","一个移动的家。集市里的窗口能望见十二条船的灯。","f4bb9c",Vector2(468,357)],
	"port":["灯塔七号","边港空间站","生活区安全，补给免费","往西穿过面摊，是剧场和夜间电台。","ffbc70",Vector2(290,345)],
	"pump":["弥雨星","开拓聚落 · 滴水镇","雨天失温，水闸定时泄洪","穿过泵站东闸可到镇上。备好干粮和暖炉。","51dfcc",Vector2(541,492)],
	"tower":["白塔中央站","高轨枢纽 · 轨道电梯","邮务中转，合金交易","邮路恢复后，电梯能直达弥雨星地表。","c1e8ff",Vector2(607,334)],
	"zero":["零号观测站","失联设施 · 封存区","断电温室，漂流信号","厨房已无人值守四十七年。花盆的土却是湿的。","c899ff",Vector2(398,206)],
	"wind":["苍庭星","边陲 · 风车镇","横风携种，背风处可耕作","风向转西那天，全镇放出种子风筝。","b7db78",Vector2(198,202)],
	"neon":["霓虹星","繁荣城邦 · 悬街","近地电梯连接轨道城与下层夜市","城邦高空港接驳星际电梯。末班车后，桥下才开市。","ed88bd",Vector2(740,215)],
	"ice":["白寂星","科考前哨 · 西岭","雪暴会截断热管网","锅炉启动后，冻土下会露出一整层旧苗圃。","bfdefa",Vector2(766,507)],
	"reef":["绛海星","海上商埠 · 红湾","潮位决定能否进入海底城","潮汐交易所用发光藻为船只计时。","ff8969",Vector2(352,585)],
	"dusk":["永暮星","废都 · 逐日者营地","太阳贴着地平线，光线可被转向","开拓者用镜塔读出废城墙上的求救信。","c5855e",Vector2(148,474)],
	"moss":["萤森星","共生林 · 菌灯村","菌丝会记录最后经过的脚步","这里的人倒着走过家门，免得惊动巢穴。","98ffca",Vector2(625,631)]
}


static func locked(id: String, q) -> String:
	if id not in CHART or id not in ARRIVALS:
		return "仅有星图资料    /    航线筹备中"
	if id == q.zone:
		return "当前停靠"
	if id == "pump" and q.stage == 0:
		return "先去面摊旁找绫"
	if id in ["tower","ark"] and q.stage < 4:
		return "向绫交付旧信后通航"
	if id=="summer" and not q.log.done("manifest"):return "回信后去白塔核查未投递档案"
	if id == "zero" and not q.log.done("address"):
		return "在白塔查出失效邮戳"
	return ""


static func default_route(q) -> String:
	if q.zone=="port":
		if q.shift.work>=0 and q.shift.step==0:return "pump"
		if q.shift.work<0 and q.shift.tape!="" and not q.shift.listened:return "pump"
	if q.zone=="summer" and q.log.done("stored"):return "zero"
	if q.zone=="tower" and q.log.done("manifest"):return "summer"
	if q.zone=="port" and q.log.done("report") and not q.log.done("manifest"):return "tower"
	if q.zone == "pump":
		return "port"
	if q.zone == "tower" and q.log.done("address") and not q.log.done("reply"):
		return "zero"
	if q.zone == "port":
		if q.stage == 4 and not q.log.done("address"):
			return "tower"
		return "pump"
	return "port"


static func photo(id: String) -> Rect2:
	match id:
		"summer":return Rect2(2,3,1532,331)
		"gate":return Rect2(2,346,1532,329)
		"wild":return Rect2(2,685,1532,337)
		"sanctum":return Rect2(2,346,1532,331)
		"bank":return Rect2(2,2,1532,333)
		"ark": return Rect2(2,2,1532,334)
		"forest": return Rect2(1,2,1534,335)
		"vault": return Rect2(1,346,1534,331)
		"ridge": return Rect2(1,687,1534,334)
		"port": return Rect2(1,1,1534,508)
		"pump","dam": return Rect2(1,514,1534,508)
		"haven": return Rect2(1,1,1534,337)
		"tower": return Rect2(1,342,1534,337)
		_: return Rect2(1,684,1534,337)


static func bounds(id: String) -> Vector2:
	var span: Vector2 = EDGES[id]
	if id == "pump":
		return span + Vector2(.70,-.70)
	return span + Vector2(1.,-1.)
