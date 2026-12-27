extends RefCounted
## A persistent task id, one suggested leg at a time. Route planning considers
## actual open exits, elevators, clearances and prerequisite quest steps.
const Atlas=preload("res://core/atlas.gd")
const Places=preload("res://core/landmarks.gd")
const Accord=preload("res://core/accord.gd")
const IDS=[
	"lamp","letter","lift","twelfth","botany","theatre","broadcaster","engineer","tea","paper","rabbit","pet",
	"convoy","recital","pilot","forecast","date","wildlife","oracle","home","bridge","cargo",
	"custodian","escort","bowls","tenancy","door","envelope","shoal"]
var waypoint:=""
var caption:=""
var flight:=""
var last:=[]
var itinerary:=[]
var next_check:=0.

static func place(zone:String)->String:
	return Atlas.PLACES[zone][1] if zone in Atlas.SURFACE or zone=="gate" else Atlas.PLACES[zone][0]

static func exits(q,zone:String)->Dictionary:
	var links:={}
	for key in Places.GATES[zone]:
		if key not in Places.LINKS:continue
		if key=="inner" and not q.log.done("seed"):continue
		if key=="hatch" and not q.log.done("guardian"):continue
		if key=="lift" and not q.log.done("lift") and not (q.stage>=4 and q.log.done("beacon")):continue
		if key=="downlift" and not q.log.done("lift"):continue
		links[Places.LINKS[key][0]]=key
	if zone=="zero" and q.log.done("stored"):links.gate="gate_link"
	if "ship" in Places.GATES[zone] and q.stage>0:
		for dest in Atlas.CHART:
			if dest!=zone and (dest==q.zone or Atlas.locked(dest,q)==""):links[dest]="ship"
	return links

static func plan(q,to:String)->Array:
	if to==q.zone:return []
	var todo:=[q.zone]
	var paths:Dictionary={q.zone:[]}
	while not todo.is_empty():
		var zone:String=todo.pop_front()
		var gates:=exits(q,zone)
		for dest in gates:
			if dest in paths:continue
			paths[dest]=paths[zone]+[[gates[dest],dest]]
			if dest==to:return paths[dest]
			todo.append(dest)
	return []

static func opening(q)->Array:
	return [["port","aya"],["pump","wreck"],["pump","bridge"],["port","aya"],["port","aya"]][q.stage]

static func letter(q)->Array:
	if q.stage<4:return opening(q)
	if not q.log.done("address"):return ["tower","post"]
	if not q.log.done("garden"):
		if not q.log.done("seed") and q.field.bag.fruit<2 and not q.log.done("soil"):return ["zero","bench"]
		if not q.log.done("seed") and q.field.bag.fruit<2:return ["tower","vendor","购买灯果"]
		return ["zero","green"]
	if not q.log.done("reply"):return ["zero","console"]
	return ["port","aya"]

static func guard(q)->Array:
	return ["dam","brake2" if q.log.done("brake1") else "brake1","也可以迎战闸蟹"]

static func lift(q)->Array:
	var log=q.log
	if not log.done("sana"):return ["haven","sana"]
	if not log.done("guardian"):return guard(q)
	if not log.done("beacon"):return ["haven","sana"]
	return ["haven","lift"] if q.stage>=4 else opening(q)

static func seed_route(g)->Array:
	var q=g.journey
	if not q.log.done("tide"):return ["haven","ferryman"]
	if not q.log.done("guardian"):return guard(q)
	if not q.log.done("vault"):
		return ["vault",{"3":"tone_low","31":"basin"}.get(g.menu.series,"tone_high")]
	if not q.log.done("seed"):return ["vault","cache_vault"]
	return ["haven","ferryman"]

static func show(q)->Array:
	for id in ["baili","lizi"]:
		if not q.log.done(id):return ["port",id]
	return ["port","stage"]

static func radio(q)->Array:
	var log=q.log
	if not log.done("radio"):return ["port","xiaoye"]
	if not log.done("microphone"):return ["port","zhixia"]
	if not log.done("rain_song"):return ["haven","rainwell"]
	if not log.answers.has("archive"):return ["port","zhixia"]
	if not log.done("show"):return show(q)
	return ["port","xiaoye"]

static func recital(q)->Array:
	if q.stage<4:return opening(q)
	if not q.log.done("songbook"):return ["ark","singer"]
	if not q.log.done("tide"):return ["haven","ferryman"]
	if not q.log.done("air"):return radio(q)
	return ["ark","singer"]

static func ecosystem(q)->Array:
	for id in ["survey","wheel","roost"]:
		if not q.log.done(id):return ["forest",id]
	if not q.log.done("ruin"):return ["ridge","ruin"]
	if not q.log.done("garden_ledge"):return ["ridge","sprout"]
	return ["port" if q.lamp!="" else "haven","eve"]

static func summer(q)->Array:
	if not q.log.done("report"):return letter(q)
	return Accord.step(q)

static func goal(g,key:String)->Array:
	var q=g.journey
	var log=q.log
	var f=q.field
	if q.stage==0 and key not in ["theatre","broadcaster","tea","paper","rabbit","cargo"]:return opening(q)
	match key:
		"shoal":return g.lens.goal(q)
		"lamp":return opening(q)
		"letter":return letter(q)
		"lift":return lift(q)
		"twelfth":return seed_route(g)
		"botany":return ecosystem(q)
		"theatre":return show(q)
		"broadcaster":return radio(q)
		"engineer":
			if q.stage<4:return opening(q)
			if log.done("gift") and not log.done("model"):return ["pump","note"]
			return ["port","ahe" if log.answers.has("aya") else "aya"]
		"tea":
			if not log.done("tea") or log.done("fig"):return ["port","yun"]
			if not f.night():return ["haven","supply","休息到黄昏"]
			for zone in [q.zone,"pump","forest","dam","haven","ridge"]:
				for id in Places.FORAGE[zone]:
					if Places.FORAGE[zone][id][0]=="bloom" and f.ready_in(id)==0:return [zone,id]
			return ["haven","supply","等下一次开花"]
		"paper":return ["port","su" if q.boat==1 else "lin"]
		"rabbit":return ["port","mian" if q.rocket==1 else "tang"]
		"pet":
			if q.stage<4:return opening(q)
			return ["port","cat","摸摸它再按 P"] if log.done("snack") else ["ark","fish"]
		"convoy":
			if not log.done("report"):return letter(q)
			if not log.done("convoy") or log.done("defense"):return ["port","captain"]
			if not log.done("lift"):return lift(q)
			if not log.done("recital"):return recital(q)
			return ["dam","dispatch_panel"]
		"recital":return recital(q)
		"pilot":
			if q.stage<4:return opening(q)
			if log.done("lead") and not log.done("courier_run"):
				return [q.zone if "ship" in g.poi else "pump","ship","按 F 亲自领航"]
			return ["ark","mia"]
		"forecast":
			if q.stage<4:return opening(q)
			if log.done("repair_watch") and not log.done("vault"):return seed_route(g)
			return ["ark","clock"]
		"date":
			if log.partner()=="":
				if log.answers.size()>0 and log.answers.get("aya","")=="friend" and log.answers.get("xiaoye","")=="friend":return ["port","yun","已与两人结为挚友"]
				return goal(g,"engineer") if "aya" not in log.answers else radio(q)
			if log.partner()=="aya" and not log.done("dinner"):return goal(g,"engineer")
			if not log.done("tea_party"):return ["port","yun"]
			return ["ark","lookout"]
		"wildlife":
			if not log.done("roost"):return ecosystem(q)
			if not log.done("axolotl"):return ["forest","axolotl"]
			if not log.done("guardian"):return guard(q)
			if not log.done("otter"):return ["dam","otter"]
			if not log.done("garden_ledge"):return ecosystem(q)
			if not log.done("goldwing"):return ["ridge","goldwing"] if f.night() else ["haven","supply","等到夜蝶出现"]
			return ecosystem(q)
		"oracle":
			if not log.done("seed"):return seed_route(g)
			if not log.done("oracle"):return ["sanctum",g.encounters.keeper.SEALS[mini(2,g.encounters.keeper.synced)]]
			if not log.done("second_hand"):return ["sanctum","heart"]
			return ["haven","ferryman"]
		"home":return ["wild",g.Site.Frontier.start(g)]
		"bridge":return ["wild","north_boards" if q.zone=="wild" and g.hero.position.z< -4. else "wild_boards"]
		"cargo":
			if q.freight.current<0:return ["ark","board","按 L 也能接单"]
			var job:Array=q.freight.LIST[q.freight.current]
			return [job[2],job[3]]
		"custodian","door":return summer(q)
		"escort":
			if not log.done("awakened"):return summer(q)
			return ["haven","arrival_book"] if log.done("writ") and not log.done("signatures") else ["summer","selene"]
		"bowls":
			if not log.done("awakened"):return summer(q)
			return ["port","spare_bowl"] if log.done("empty_bowl") and not log.done("takeaway") else ["summer","rian"]
		"tenancy":
			if not log.done("manifest") or (log.done("room") and log.partner()=="" and not log.done("stored")):return summer(q)
			return ["summer","apartment"]
		"envelope":return ["summer","apartment"] if log.done("return_beacon") else summer(q)
	return opening(q)

static func resolve(g,id:String)->Array:
	var q=g.journey
	var to:=goal(g,id)
	if q.stage<1 and to[0]!="port":to=opening(q)
	if to[0] in ["tower","zero","ark","summer","gate"] and q.stage<4:to=opening(q)
	return to

static func preview(g,i:int)->String:
	if i<0 or i>=IDS.size():return ""
	var to:=resolve(g,IDS[i])
	var via:=plan(g.journey,to[0])
	var path:=PackedStringArray([place(g.journey.zone)])
	for edge in via:path.append(place(edge[1]))
	if via.is_empty():return "本区    /    "+g.point_name(to[1]) if to[1] in g.poi else place(to[0])
	return "  →  ".join(path)

func clear()->void:
	caption=""
	flight=""
	waypoint=""
	last=[]
	itinerary=[]

func toggle(g,index:int)->void:
	if index<0 or index>=IDS.size():return
	var q=g.journey
	var row:Array=g.journal.entries(g)[index]
	if row[1] and q.track!=IDS[index]:
		g.menu.tip="已经完成，可随时在这里回顾。"
		return
	q.track="" if q.track==IDS[index] else IDS[index]
	g.menu.focus=""
	g.panel=""
	clear()
	g._update_targets()
	g._note("已结束追踪" if q.track=="" else "追踪    /    "+row[0]+"    ·    "+caption)
	q.save()

func refresh(g)->void:
	var q=g.journey
	if q.track=="":
		if not last.is_empty():clear()
		return
	var state:=[q.track,q.zone,q.stage,q.lamp,q.boat,q.rocket,q.log.marked.size(),q.log.answers.size(),q.freight.current,q.freight.total,
		g.menu.series,g.encounters.keeper.synced,q.field.night(),q.field.bag.fruit,g.hero.position.z< -4. if q.zone=="wild" else false]
	if state==last and q.field.seconds<next_check:return
	last=state
	next_check=q.field.seconds+.85
	var i:=IDS.find(q.track)
	var logs:Array=g.journal.entries(g)
	if i<0 or i>=logs.size() or logs[i][1]:
		q.track=""
		clear()
		return
	var to:=resolve(g,q.track)
	itinerary=plan(q,to[0])
	flight=""
	if itinerary.is_empty():
		waypoint=to[1]
		caption=g.point_name(waypoint)
		if to.size()>2 and to[2].length()<=11:caption+="    ·    "+to[2]
	else:
		waypoint=itinerary[0][0]
		if waypoint=="ship":
			flight=itinerary[0][1]
			caption="登船前往"+place(flight)
		else:caption=g.point_name(waypoint)+"    →    "+place(itinerary[0][1])
	caption=logs[i][0]+"    /    "+caption

