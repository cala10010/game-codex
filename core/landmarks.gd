extends RefCounted
## Coordinates on the walkable XZ plane. Elevation always comes from the active
## site, including the stairs in town and stage risers in the station.
const TideLens=preload("res://core/tidelens.gd")
const CAST = {
	"summer":{"selene":Vector2(-2.1,1.09),"lumi":Vector2(4.23,.44),"rian":Vector2(9.21,2.84)},"gate":{},
	"wild":{},
	"sanctum":{},
	"bank":{},
	"ark":{"mia":Vector2(-4.16,3.42),"clock":Vector2(7.71,1.12),"singer":Vector2(2.12,2.11)},
	"port":{
		"aya":Vector2(-3.42,1.42),"ahe":Vector2(-7.95,1.37),"cat":Vector2(.25,2.84),
		"lin":Vector2(-2.27,-12.71),"su":Vector2(-.23,-13.56),"tang":Vector2(2.39,-11.14),
		"mian":Vector2(5.67,3.5),"captain":Vector2(8.34,1.46),"baili":Vector2(-22.40,.02),
		"lizi":Vector2(-19.60,.02),"xiaoye":Vector2(-18.21,-13.95),"yun":Vector2(-14.,.87),
		"zhixia":Vector2(-13.46,-13.63)
	},
	"pump":{},
	"haven":{"ferryman":Vector2(-9.48,-4.41),"sana":Vector2(-1.26,-4.4)},
	"dam":{}, "vault":{},"forest":{},"ridge":{},
	"tower":{"post":Vector2(-1.42,.37),"courier":Vector2(4.,1.84)},
	"zero":{}
}
const GATES = {
	"summer":{"ship":Vector2(-13.12,.79),"lobby":Vector2(-8.86,1.94),"sun_pool":Vector2(1.13,1.36),
		"lake_soda":Vector2(8.6,.13),"apartment":Vector2(14.48,.13),"orange":Vector2(4.71,4.75)},
	"gate":{"return_zero":Vector2(-12.4,1.43),"scope":Vector2(-5.05,1.84),"ballot":Vector2(2.05,.48),"switchboard":Vector2(10.66,1.46)},
	"wild":preload("res://core/frontier.gd").LOGS,
	"sanctum":{"reverse":Vector2(-12.46,1.34),"moon_dial":Vector2(-5.22,-1.72),"sun_dial":Vector2(9.63,-1.64),
		"star_dial":Vector2(1.96,5.11),"heart":Vector2(2.55,.99)},
	"bank":{"to_wild":Vector2(13.24,8.51),"back_town":Vector2(-14.13,4.36),"kit":Vector2(-13.2,.72),"patrol":Vector2(13.84,2.71)},
	"ark":{"ship":Vector2(-9.71,.75),"fish":Vector2(-1.26,.86),"trader":Vector2(10.61,1.16),
		"board":Vector2(4.17,-1.4),"lookout":Vector2(11.52,4.89)},
	"forest":{"forest_pump":Vector2(-16.5,8.88),"forest_town":Vector2(17.28,7.47),
		"wheel":Vector2(2.9,-5.21),"survey":Vector2(-6.7,6.3),"roost":Vector2(-14.42,-7.17),
		"to_ridge":Vector2(15.13,-9.72)},
	"ridge":{"ridge_wild":Vector2(12.7,5.04),"from_ridge":Vector2(-12.,2.62),"ruin":Vector2(6.84,-.8),"sprout":Vector2(11.13,3.31)},
	"port":{"chapel":Vector2(-11.54,-2.86),"night_board":Vector2(1.97,-1.53),"receiver":Vector2(-2.56,-.36),
		"quay_scope":Vector2(-3.52,-14.),"star_model":Vector2(3.54,-11.91),"ship":Vector2(4.63,1.38),"stage":Vector2(-21.,.83),"notice":Vector2(-10.23,1.4)},
	"pump":{"river_hut":Vector2(-7.29,14.12),"river_stove":Vector2(-4.75,14.94),
		"rain_tank":Vector2(10.27,14.85),"steps_garden":Vector2(6.85,12.21),
		"intake_book":Vector2(2.7,-14.71),"to_forest":Vector2(-9.27,-2.84),"ship":Vector2(-13.5,.5),"wreck":Vector2(13.58,.71),"note":Vector2(-7.55,2.98),
		"to_haven":Vector2(18.3,2.23)},
	"haven":{"to_bank":Vector2(7.29,5.25),"town_forest":Vector2(-13.85,-4.07),"to_pump":Vector2(-12.5,1.47),"to_dam":Vector2(12.84,3.12),
		"lift":Vector2(9.18,1.99),"rainwell":Vector2(7.1,-4.65),"supply":Vector2(-11.34,-4.77),
		"camp":Vector2(-6.74,2.14)},
	"dam":{"dispatch_panel":Vector2(12.06,.45),"to_town":Vector2(-12.31,1.01),"hatch":Vector2(3.8,5.02),
		"brake1":Vector2(-5.3,-2.63),"brake2":Vector2(8.7,5.07)},
	"vault":{"inner":Vector2(7.77,-1.95),"tone_low":Vector2(-4.7,.16),"tone_high":Vector2(5.74,.19),"exit":Vector2(-11.25,1.19),"basin":Vector2(.54,-.83),
		"cache_vault":Vector2(10.4,1.)},
	"tower":{"ship":Vector2(-9.67,.8),"downlift":Vector2(7.90,.04),"vendor":Vector2(-3.27,.15)},
	"zero":{"ship":Vector2(-9.67,.8),"green":Vector2(.68,.94),"console":Vector2(9.37,.12),
		"bench":Vector2(-3.81,.32)}
}
# id: resource type, position. The same id remains depleted after a round trip.
const FORAGE = {
	"summer":{},"gate":{},
	"wild":{},
	"sanctum":{"s1":["crystal",Vector2(11.38,3.67)],"s2":["cache",Vector2(-8.49,4.15)]},
	"bank":{"b1":["berry",Vector2(13.82,5.44)],"b2":["reed",Vector2(-12.81,7.51)],"b3":["scrap",Vector2(12.83,-2.16)]},
	"ark":{},
	"port":{},
	"forest":{"f1":["reed",Vector2(-12.27,5.42)],"f2":["berry",Vector2(-8.1,2.35)],
		"f3":["berry",Vector2(8.37,9.42)],"f4":["bloom",Vector2(-16.42,-5.1)],
		"f5":["scrap",Vector2(-6.86,-9.12)],"f6":["cache",Vector2(6.62,-4.4)],
		"f7":["crystal",Vector2(16.76,-6.05)],"f8":["reed",Vector2(.8,4.38)],
		"f9":["bloom",Vector2(6.,1.25)],"f10":["reed",Vector2(14.21,3.74)]},
	"ridge":{"r1":["scrap",Vector2(-6.33,4.63)],"r2":["bloom",Vector2(2.76,4.05)],
		"r3":["cache",Vector2(9.8,-2.58)],"r4":["crystal",Vector2(-4.32,-2.12)]},
	"pump":{"p1":["scrap",Vector2(-8.9,1.25)],"p2":["cache",Vector2(-5.4,4.42)],
		"p3":["reed",Vector2(-3.12,5.38)],"p4":["berry",Vector2(4.89,3.57)],
		"p5":["reed",Vector2(6.29,-3.09)],"p6":["scrap",Vector2(15.6,4.31)],
		"p7":["bloom",Vector2(-1.4,-3.22)],"p8":["cache",Vector2(-4.66,-14.67)],
		"p9":["reed",Vector2(5.41,-11.06)],"p10":["berry",Vector2(-6.31,-10.01)],
		"p11":["berry",Vector2(-11.69,17.33)],"p12":["reed",Vector2(-4.08,17.81)],
		"p13":["scrap",Vector2(-12.43,11.27)],"p14":["cache",Vector2(-7.17,19.38)],
		"p15":["berry",Vector2(4.35,13.68)],"p16":["bloom",Vector2(14.34,15.67)],
		"p17":["reed",Vector2(4.72,18.51)],"p18":["scrap",Vector2(13.62,11.87)]},
	"haven":{"t1":["reed",Vector2(-8.34,4.7)],"t2":["berry",Vector2(-10.6,4.32)],
		"t3":["scrap",Vector2(.55,-4.38)],"t4":["cache",Vector2(5.54,1.4)],
		"t5":["bloom",Vector2(-5.32,-7.66)],"t6":["berry",Vector2(11.98,-5.38)],
		"t7":["reed",Vector2(4.28,-8.23)]},
	"dam":{"d1":["cache",Vector2(-9.1,4.54)],"d2":["scrap",Vector2(6.62,-3.08)],
		"d3":["bloom",Vector2(10.84,4.63)],"d4":["reed",Vector2(-7.76,-1.26)]},
	"tower":{}, "zero":{"z1":["bloom",Vector2(4.,.78)],"z2":["cache",Vector2(7.13,3.28)]},
	"vault":{"v1":["crystal",Vector2(4.9,3.58)],"v2":["crystal",Vector2(-6.64,3.44)],
		"v3":["berry",Vector2(-3.04,1.64)]}
}
const LINKS = {
	"gate_link":["gate",Vector2(-11.3,2.33)],"return_zero":["zero",Vector2(11.52,3.38)],
	"back_bank":["bank",Vector2(12.94,7.43)],"to_wild":["wild",Vector2(-50.26,22.48)],
	"ridge_wild":["wild",Vector2(-49.83,-23.51)],"to_ridge_path":["ridge",Vector2(12.36,4.55)],
	"inner":["sanctum",Vector2(-11.31,2.34)],"reverse":["vault",Vector2(7.66,-.57)],
	"back_town":["haven",Vector2(6.82,4.19)],"to_bank":["bank",Vector2(-13.21,4.21)],
	"to_forest":["forest",Vector2(-15.36,8.48)],"forest_pump":["pump",Vector2(-8.53,-2.08)],
	"to_ridge":["ridge",Vector2(-11.14,3.15)],"from_ridge":["forest",Vector2(13.62,-8.93)],
	"town_forest":["forest",Vector2(15.92,7.22)],"forest_town":["haven",Vector2(-13.17,-3.63)],
	"to_haven":["haven",Vector2(-10.1,2.05)],"to_pump":["pump",Vector2(16.72,2.2)],
	"to_dam":["dam",Vector2(-11.39,2.28)],"to_town":["haven",Vector2(11.22,3.26)],
	"hatch":["vault",Vector2(-9.78,2.35)],"exit":["dam",Vector2(3.52,3.95)],
	"lift":["tower",Vector2(7.91,1.72)],"downlift":["haven",Vector2(8.99,3.43)]
}
const SOURCE := {"ore":"辉铜矿脉","resin":"树脂","spore":"青光孢子","scrap":"废金属","cache":"电源箱","reed":"雨苇","berry":"灯果","crystal":"回声晶","bloom":"夜光蕨"}


static func people(zone: String, q) -> Dictionary:
	var list: Dictionary = CAST[zone].duplicate()
	if zone == "port":
		var here: bool = q.lamp==""
		list["clock" if here else "eve"] = Vector2(-8.97,3.65)
		list["courier" if here else "mia"] = Vector2(10.98,2.73)
		if not here:
			list.singer=Vector2(-19.78,-10.09)
			list.cat=Vector2(-4.61,2.65) if q.lamp=="roof" else Vector2(-2.52,1.73)
		if q.lamp=="roof":
			list.pilot=Vector2(-5.44,1.57)
	if zone=="ark" and q.log.done("tea_party") and q.log.partner()!="":
		list[q.log.partner()]=Vector2(10.14,4.42)
	if zone=="haven" and not q.lamp:
		list.eve=Vector2(5.26,-4.2)
	return list


static func points(zone:String, q) -> Dictionary:
	var list: Dictionary = GATES[zone].duplicate()
	var lens:=TideLens.ZONES.find(zone)
	if lens>=0:list[TideLens.SITES[lens]]=TideLens.SPOTS[lens]
	if zone in ["bank","wild"]:
		for k in q.settlement.plots:
			var kind:String=q.settlement.plots[k].kind
			if kind not in ["stone","fence","light","floor","wall"]:
				list["base_"+k]=q.settlement.location(int(k))+Vector2(.0,.28)
	if zone=="tower":list.ledger=Vector2(6.15,4.22)
	if zone=="zero":list.gate_link=Vector2(11.92,2.55)
	if zone=="haven" and q.log.done("writ"):list.arrival_book=Vector2(-7.25,-4.54)
	if zone=="port" and q.log.done("empty_bowl"):list.spare_bowl=Vector2(-7.26,3.71)
	if zone=="bank" and q.log.answers.get("mandate","")=="open":list.gate_harbor=Vector2(9.36,-5.74)
	if zone=="pump" and q.shift.tape!="":
		list.shore_radio=Vector2(-12.46,14.56)
	if zone=="pump" and q.stage>=2:
		list["bridge"]=Vector2(7.78,.57)
		list["roof"]=Vector2(10.28,-2.66)
	if zone=="haven":
		for key in q.field.builds:
			list["plot"+key] = q.field.SITES[int(key)]
	return list

