extends RefCounted
## Handles interactions and menu actions. Paused panels never tick the climate,
## the tide, foraging, projectiles or enemies. Escape is always non-committing.
const Atlas = preload("res://core/atlas.gd")
const Places = preload("res://core/landmarks.gd")
const Episodes = preload("res://core/episodes.gd")
const Field = preload("res://core/field.gd")
const COMMANDS={KEY_O:"species",KEY_L:"freight",KEY_I:"pack", KEY_B:"build", KEY_TAB:"log", KEY_N:"chart", KEY_V:"map"}
const CONFIRM=[KEY_SPACE,KEY_ENTER,KEY_KP_ENTER,KEY_E]
const PAGES=["species","freight","pack","build","slot","shop","choice","score","sleep","rest","plot","map","log","chart","travel","pass","lift","guide"]
var subject := ""
var index := 0
# Retain the viewport on pointer selection. Only move a list when the
# selection leaves it, or when explicitly recentering on a map marker.
var first_row:=-1
var slot := 0
var tip := ""
var sequence := ""
var series := ""
var journal := 0
var focus := ""
var locators := []
var lab_notes := 0
var path:=preload("res://core/footpath.gd").new()

func use(g, id: String) -> bool:
	var q=g.journey
	var f=q.field
	var log=q.log
	tip=""
	if id in g.forage or id.begins_with("plot") and f.builds.get(id.substr(4))=="garden":
		if f.ready_in(id)>0:
			g._note("灯果将在 %d 秒后成熟。"%f.ready_in(id))
			if id.begins_with("plot"): site_menu(g,id)
			return true
		var kind:String=g.forage[id][0] if id in g.forage else "berry"
		var items:Dictionary=f.gather(id,kind)
		if items.is_empty():
			g._note("还没到采摘的时候。")
			return true
		if kind=="bloom" and log.done("tea"): log.mark("fig")
		g._note("收获    /    "+f.describe(items))
		g.audio.chime("leaf" if kind in ["reed","berry","bloom"] else "found")
		q.save()
		g.refresh_forage()
		g._update_targets()
		return true
	if id in Places.LINKS:
		if id=="gate_link" and not log.done("stored"):
			g._note("廊桥缺少存信人的许可。回信后到白塔东侧查档案。")
			return true
		if id=="inner" and not log.done("seed"):
			g._note("石门锁住了。打开秘库东侧的古种箱，看看有没有钥匙。")
			return true
		if id=="hatch" and not log.done("guardian"):
			g._note("闸门连锁中。先拉动两侧制动阀，或击退闸蟹。")
			return true
		if id in ["lift","downlift"] and not log.done("lift"):
			if id=="downlift":
				g._note("请先在滴水镇的地表端修复电梯。")
			elif not log.done("beacon"):
				g._note("缺少稳压器。去北岸的工坊找萨娜。")
			elif q.stage<4:
				g._note("试机待授权。把旧船的信交给灯塔七号的绫。")
			else:
				g.panel="lift"
				subject=id
			return true
		subject=id
		g.panel="pass"
		g.audio.chime("ui")
		return true
	if id.begins_with("plot"):
		site_menu(g,id)
		return true
	match id:
		"stage":
			if not log.done("baili") or not log.done("lizi"):
				g._note(log.theatre_step())
			else:
				g.panel="score"
				sequence=""
				index=0
		"brake1","brake2":
			if log.done("guardian"):
				g._note("水闸已经停机，检修锁正常。")
			elif log.done(id):
				g._note("制动阀已锁。去另一边看看。")
			else:
				log.mark(id)
				if log.done("brake1") and log.done("brake2"):
					g.encounters.stop_guardian(g,true)
				else:
					g._note("已拉下一个制动阀。另一个在"+("东南角。" if id=="brake1" else "西北角。"))
				q.save()
		"tone_low","tone_high","basin":
			ring(g,id)
		"camp":
			open_page(g,"build")
		"supply":
			open_page(g,"rest")
		"vendor":
			open_page(g,"shop")
		"survey","wheel","roost","ruin","sprout":
			return g.ecology.use(g,id)
		_:
			return Episodes.open(g,id)
	if g.panel!="chat": g.audio.chime("ui")
	return true


func ring(g, id:String) -> void:
	var log=g.journey.log
	if log.done("vault"):
		g._note("音锁已开。到东侧的古种箱查看。")
		return
	var next:String={"tone_low":"1","basin":"2","tone_high":"3"}[id]
	series+=next
	g.audio.chime("tone"+next)
	if series=="312":
		log.mark("vault")
		g.journey.save()
		g.refresh_scenery()
		g.show_time=5.8
		g.audio.chime("chord")
		g._note("潮下秘库    /    古种箱的锁扣松开了")
	elif not "312".begins_with(series):
		series="3" if next=="3" else ""
		g._note("音锁熄灭。先敲东边的高音，再去最西边，最后回中央。")
	else:
		g._note("高音响起    /    接着敲西侧的低音" if series=="3" else "高、低    /    回到中央敲响中音")
	g._update_targets()


func site_menu(g,id:String) -> void:
	slot=int(id.substr(4))
	subject=g.journey.field.builds[str(slot)]
	open_page(g,"plot")


func eat(g) -> void:
	var f=g.journey.field
	if f.bag.meal>0 and g.health>=f.max_hp() and f.food>=100. and f.heat>=100.:
		g._note("已经吃饱了，热饭留着路上吃吧。")
		return
	if not f.eat():
		g._note("没有热饭。用两枚灯果烹饪，或回港找阿禾。")
		return
	if g.journey.log.done("kettle"): f.heat=minf(100.,f.heat+20.)
	g.health=mini(g.health+3,f.max_hp())
	g.audio.foley("bowl",1.12,-16.)
	g._note("吃下热饭，恢复生命、饱腹和体温。")
	g.audio.chime("leaf")
	g.journey.save()


func list_start(count:int,rows:int,recenter:=false)->int:
	if recenter or first_row<0:
		first_row=index-floori(rows*.5)
	first_row=clampi(first_row,index-rows+1,index)
	first_row=clampi(first_row,0,maxi(0,count-rows))
	return first_row


func open_page(g,mode:String) -> void:
	if mode=="guide":subject=g.panel
	first_row=-1
	index=0
	tip=""
	g.panel=mode
	if mode=="log":
		var count:int=g.journal.entries(g).size()
		index=clampi(journal,0,count-1)
		list_start(count,11)
	if mode=="map": prepare_map(g)
	if mode=="species":index=lab_notes
	if mode=="freight": index=maxi(0,g.journey.freight.current)
	if mode=="chart": g.route_index=maxi(0,Atlas.CHART.find(g.tracker.flight if g.tracker.flight!="" else ("pump" if g.journey.wet else ("zero" if g.journey.zone=="gate" else g.journey.zone))))
	if mode=="build" and g.journey.zone!="haven": tip="定居点位于滴水镇南岸，当前可查看图纸。"
	g.audio.chime("ui")


func prepare_map(g) -> void:
	g.survey.expose(g)
	locators.clear()
	for key in g.poi:
		locators.append(key)
	locators.sort_custom(func(a,b):return g.poi[a].x < g.poi[b].x)
	var initial:String=g.nearby if g.nearby!="" else g.target_id
	if g.journey.track!="" or focus!="" or g.gigs.target(g.journey)!="":initial=g.target_id
	index=maxi(0,locators.find(initial))
	list_start(locators.size(),13,true)
	path.ensure(g)
	if not locators.is_empty():path.preview(g,locators[index])


func handle(g,key:int) -> bool:
	if g.panel=="":
		if key in COMMANDS:
			open_page(g,COMMANDS[key])
			return true
		if key==KEY_H:
			eat(g)
			return true
		return false
	if g.panel=="pause" and key==KEY_F1:
		open_page(g,"guide")
		return true
	if g.panel not in PAGES: return false
	if key==KEY_ESCAPE or (key in COMMANDS and COMMANDS[key]==g.panel):
		if g.panel=="slot":
			g.panel="build"
			index=Field.STRUCTURES.find(subject)
		elif g.panel=="guide" and g.menu.subject=="pause":
			g.panel="pause"
		else:
			g.panel=""
		tip=""
		return true
	if key in COMMANDS and g.panel in ["species","log","map","chart","pack","build","freight"]:
		open_page(g,COMMANDS[key])
		return true
	if key in [KEY_PAGEUP,KEY_PAGEDOWN] and g.panel in ["map","log"]:
		var map_open:bool=g.panel=="map"
		var size:int=locators.size() if map_open else g.tracker.IDS.size()
		if size<1:return true
		var rows:=13 if map_open else 11
		index=clampi(index+(-rows if key==KEY_PAGEUP else rows),0,size-1)
		list_start(size,rows,true)
		if map_open:path.preview(g,locators[index])
		else:journal=index
		g.audio.chime("tick")
		return true
	if key==KEY_F and g.panel=="map" and not locators.is_empty():
		index=maxi(0,locators.find(g.target_id))
		list_start(locators.size(),13,true)
		path.preview(g,locators[index])
		g.audio.chime("tick")
		return true
	var dir:=0
	if key in [KEY_A,KEY_W,KEY_UP,KEY_LEFT]: dir=-1
	if key in [KEY_D,KEY_S,KEY_DOWN,KEY_RIGHT]: dir=1
	if g.panel=="score" and key in [KEY_1,KEY_2,KEY_3,KEY_KP_1,KEY_KP_2,KEY_KP_3]:
		index=key-KEY_1 if key<=KEY_3 else key-KEY_KP_1
		play_note(g)
		return true
	if key==KEY_H and g.panel=="pack":
		eat(g)
		tip=g.notice
		g.notice_life=0
		return true
	if dir!=0:
		if g.panel=="slot":
			var col:=slot%3
			var row:=int(slot/3)
			if key in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]: row=1-row
			else: col=posmod(col+dir,3)
			slot=col+3*row
		elif g.panel in ["travel","chart"]:
			g.route_index=posmod(g.route_index+dir,Atlas.CHART.size())
			g.destination=Atlas.CHART[g.route_index]
		else:
			var count:=1
			match g.panel:
				"species": count=g.ecology.fauna.DATA.size()
				"log": count=g.journal.entries(g).size()
				"map": count=locators.size()
				"freight":count=g.journey.freight.LIST.size()
				"shop": count=Field.SHOP.size()
				"pack": count=Field.GEAR.size()
				"build","rest","score": count=3
				"guide":count=7
				"choice","sleep","plot": count=2
			index=posmod(index+dir,maxi(1,count))
			if g.panel=="map" and not locators.is_empty():
				list_start(count,13)
				path.preview(g,locators[index])
			if g.panel=="log":
				list_start(count,11)
				journal=index
			if g.panel=="species":lab_notes=index
		tip=""
		g.audio.chime("tick")
		return true
	if key in CONFIRM:
		if g.panel=="travel":
			return false
		confirm(g)
	return true


func confirm(g) -> void:
	var q=g.journey
	var f=q.field
	tip=""
	match g.panel:
		"freight": q.freight.select(g,index)
		"choice": Episodes.confirm(g,subject,index)
		"score": play_note(g)
		"pass","lift":
			if g.panel=="lift":
				if not q.log.done("beacon") or q.stage<4: return
				q.log.mark("lift")
			if subject=="hatch" and not f.low_tide(): f.seconds+=f.wait_for_ebb()
			var gate:Array=Places.LINKS[subject]
			g._visit(gate[0],gate[1])
			g._note("抵达    /    "+Atlas.PLACES[q.zone][1])
		"rest":
			match index:
				0: open_page(g,"shop")
				1: open_page(g,"sleep")
				2:
					f.heat=100.
					g.health=f.max_hp()
					g.panel=""
					g._note("躲过一阵雨。生命与体温已恢复。")
		"sleep":
			f.rest(index==1)
			g.health=f.max_hp()
			g._note("休息至 "+f.clock_text()+"    /    "+Field.WEATHER[f.weather()])
			g.panel=""
			g.environment(0.)
			g.refresh_forage()
		"shop":
			var item: String=Field.SHOP[index]
			tip=f.trade_issue(item)
			if tip!="":return
			if not f.trade(item):return
			if item in Field.SALES:
				var deal:Array=Field.SALES[item]
				tip="售出%s × 1，收到 %d 港币。"%[Field.MATERIALS[deal[0]],deal[1]]
			else:
				tip="买入%s × 1，花了 %d 港币。"%[Field.MATERIALS[item],Field.PRICES[item]]
			g.audio.foley("relay",1.31,-17.)
		"pack":
			var recipe: String=Field.GEAR[index]
			if f.craft(recipe):
				if recipe=="shell": g.health=mini(g.health+2,f.max_hp())
				tip="已烹饪一份热饭。" if recipe=="meal" else "制作完成，已自动装备。"
				g.audio.chime("found")
			else:
				tip=f.shortage(recipe)
				return
		"build":
			if q.zone!="haven":
				tip="请到弥雨星的滴水镇再施工。"
				return
			subject=Field.STRUCTURES[index]
			slot=0
			for i in range(6):
				if not f.builds.has(str(i)):
					slot=i
					break
			g.panel="slot"
		"slot":
			if f.builds.has(str(slot)):
				tip="这里已经有建筑。靠近建筑按 E 可回收。"
				return
			if q.zone!="haven" or not f.craft(subject,slot):
				tip=f.shortage(subject) if q.zone=="haven" else "到滴水镇才能施工。"
				return
			g._rebuild_camp()
			g.panel=""
			g._note("营地  %02d    /    已建好%s"%[slot+1,Field.NAMES[subject]])
			g.audio.chime("found")
		"plot":
			if index==1:
				if not f.dismantle(slot):
					tip="建材放不下，设施还在原处。"
					return
				g._rebuild_camp()
				g._note("已回收全部建材。")
				g.panel=""
			elif subject=="tent": open_page(g,"sleep")
			elif subject=="stove":
				f.heat=100.
				open_page(g,"pack")
				index=2
			else:
				g.panel=""
				g._note("距离灯果成熟还有 %d 秒。"%f.ready_in("plot"+str(slot)))
		"map":
			if locators.is_empty(): return
			if locators[index]==g.tracker.waypoint and g.journey.track!="":
				g.journey.track=""
				g.tracker.clear()
				focus=""
				g.journey.save()
			else:focus="" if focus==locators[index] else locators[index]
			g.picked=""
			g._note("已结束追踪" if focus=="" else "正在追踪    /    "+g.point_name(focus))
			g.panel=""
			g._update_targets()
			return
		"log":
			g.tracker.toggle(g,index)
			return
		_:
			g.panel=""
			return
	g._update_targets()
	q.save()


func play_note(g) -> void:
	sequence+=str(index+1)
	g.audio.chime("tone"+str(index+1))
	if not "213".begins_with(sequence):
		tip="刚刚那盏灯亮早了。先月亮，再星星，最后翅膀。"
		sequence=""
		return
	tip=""
	if sequence!="213": return
	g.panel=""
	if g.journey.log.mark("show"):
		g.journey.field.give({"coin":8,"meal":1})
		g.journey.save()
		g.refresh_scenery()
	g.show_time=10.
	g.audio.chime("show")
	g._note("星灯小剧场    /    《谁把夜色带回来》")

