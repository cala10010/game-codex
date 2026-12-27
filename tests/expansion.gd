extends SceneTree
## Integration tests for chapter and optional-quest order, reloads and cancellations.
## We select real interactables but skip the walk in this test. The input-only
## traversal and the independent reachability flood fill cover the foot paths.
var g
var checks:=0
var failed:=0
var seen:={}
var trips:=0
var read_lines:=0

func check(ok:bool,s:String)->void:
	checks+=1
	if not ok:
		failed+=1
		if failed<25:push_error("CHAPTER "+s+" at "+g.journey.zone+" / "+g.panel+" / "+g.notice)
func key(k:int)->void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=k
	g._unhandled_input(e)
func end_chat()->void:
	for i in range(18):
		if g.panel!="chat":return
		read_lines+=1
		key(KEY_E)
	check(false,"looping chat")
func interact(id:String,cancel:=false)->void:
	if g.panel!="":
		check(false,"unexpected panel before "+id)
		key(KEY_ESCAPE)
	g._update_targets()
	check(id in g.poi,"no visible "+id)
	g._interact(id)
	if cancel:key(KEY_ESCAPE)
	else:end_chat()
func talk(id:String,expected:="")->void:
	interact(id)
	check(g.panel=="","expected closed dialogue "+id)
	if expected!="":check(g.journey.log.done(expected),"missing "+expected)
func choose(subject:String,answer:int)->void:
	check(g.panel=="choice" and g.menu.subject==subject,"choice "+subject)
	if g.menu.index!=answer:key(KEY_DOWN)
	key(KEY_E)
	end_chat()
	check(g.journey.log.answers.has(subject),"answer "+subject)
func gate(id:String,to:String)->void:
	interact(id)
	check(g.panel in ["pass","lift"],"unavailable gate "+id)
	key(KEY_E)
	check(g.journey.zone==to and g.panel=="","arrive "+to)
	seen[g.journey.zone]=true
	trips+=1
func ship(to:String)->void:
	interact("ship")
	check(g.panel=="travel","boarding "+to)
	for i in range(g.Atlas.CHART.size()):
		if g.Atlas.CHART[g.route_index]==to:break
		key(KEY_D)
	key(KEY_E)
	check(g.panel=="flight","clearance "+to)
	key(KEY_E)
	for i in range(150):
		if g.panel!="flight":break
		g._physics_process(1./60.)
	check(g.journey.zone==to and g.panel=="","dock "+to)
	trips+=1
	seen[g.journey.zone]=true
func restore(snapshot:Dictionary)->void:
	var q=g.Quest.new()
	q.test_mode=true
	var ok:bool=q.read_facts(JSON.parse_string(JSON.stringify(snapshot)))
	check(ok,"load "+str(snapshot.get("zone")))
	if not ok:return
	g.journey=q
	g._visit(q.zone)
	check(g.site.can_stand(g.hero.position),"safe arrival "+q.zone)
func saved()->Dictionary:return g.journey.facts().duplicate(true)
func _initialize()->void:call_deferred("run")
func run()->void:
	g=load("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	# Uninterrupted early progression, fully provisioned by the game itself.
	interact("aya",true)
	check(g.journey.stage==0,"early cancel")
	interact("cat")
	talk("lin")
	talk("su")
	talk("lin")
	talk("tang")
	talk("mian")
	talk("tang")
	check(g.journey.boat==3 and g.journey.rocket==3,"keepsakes")
	talk("baili","baili")
	talk("lizi","lizi")
	interact("stage")
	for k in [KEY_1,KEY_2,KEY_1,KEY_3]:key(k)
	end_chat()
	check(g.journey.log.done("show"),"stage score")
	talk("xiaoye","radio")
	talk("zhixia","microphone")
	talk("yun","tea")
	talk("aya")
	ship("pump")
	interact("wreck")
	key(KEY_F)
	key(KEY_F)
	end_chat()
	interact("bridge")
	key(KEY_E)
	check(g.journey.stage==3 and g.journey.lamp=="bridge","lamp")
	key(KEY_E)
	gate("to_haven","haven")
	talk("rainwell","rain_song")
	talk("sana","sana")
	talk("ferryman","tide")
	gate("to_dam","dam")
	talk("brake2")
	talk("brake1","bypass")
	gate("hatch","vault")
	talk("tone_low")
	for x in ["tone_high","tone_low","basin"]:talk(x)
	talk("cache_vault","seed")
	gate("inner","sanctum")
	for x in ["star_dial","moon_dial","sun_dial","star_dial"]:talk(x)
	check(g.journey.log.done("chorus"),"alternative guardian resolution")
	talk("heart","second_hand")
	key(KEY_G)
	check(g.encounters.keeper.cooldown>0.,"burst unlocked")
	gate("reverse","vault")
	gate("exit","dam")
	gate("to_town","haven")
	talk("ferryman","uncle")
	talk("ferryman","ticket")
	talk("sana","beacon")
	interact("lift")
	check(not g.journey.log.done("lift"),"premature lift")
	gate("to_pump","pump")
	ship("port")
	interact("aya")
	check(g.panel=="ending" and g.journey.stage==4,"first chapter")
	key(KEY_E)
	interact("zhixia")
	choose("archive",0)
	talk("xiaoye","air")
	talk("aya","gift")
	ship("pump")
	talk("note","model")
	gate("to_haven","haven")
	gate("lift","tower")
	talk("post","address")
	ship("zero")
	interact("gate_link")
	check(g.panel=="","gate stays shut")
	talk("green","garden")
	check(g.journey.log.done("restored"),"ancient garden")
	interact("console")
	choose("letter",1)
	ship("port")
	talk("aya","report")
	talk("aya","lamp_walk")
	var friends:=saved()
	for romance in ["aya","xiaoye","friends"]:
		restore(friends)
		for person in ["aya","xiaoye"]:
			interact(person)
			if person=="xiaoye" and romance=="aya":
				key(KEY_UP)
				key(KEY_E)
				check(g.panel=="choice" and not g.journey.log.answers.has("xiaoye"),"no second lover")
			choose(person,0 if person==romance else 1)
		talk("ahe","dinner")
		talk("yun")
		check(g.journey.log.partner()==("" if romance=="friends" else romance),"relationship "+romance)
		check(g.journey.log.done("tea_party")==(romance!="friends"),"invitation "+romance)
		if romance!="friends":
			ship("ark")
			talk("lookout","date")
			ship("port")
		await process_frame
	talk("captain","convoy")
	ship("ark")
	for pair in [["clock","repair_watch"],["clock","watch"],["mia","lead"],["singer","songbook"],["singer","recital"],["fish","snack"]]:talk(pair[0],pair[1])
	ship("port")
	interact("cat")
	key(KEY_P)
	check(g.journey.freight.following and g.journey.log.done("cat_trip"),"cat follows")
	ship("tower")
	interact("ledger",true)
	check(not g.journey.log.done("manifest"),"archive cancellation")
	talk("ledger","manifest")
	ship("summer")
	talk("lumi","awakened")
	talk("rian","empty_bowl")
	talk("selene","writ")
	var rent:int=g.journey.field.bag.coin
	interact("apartment",true)
	check(g.journey.field.bag.coin==rent,"rent cancel")
	talk("apartment","room")
	check(g.journey.field.bag.coin==rent-12,"rent")
	interact("apartment")
	key(KEY_DOWN)
	key(KEY_E)
	key(KEY_ESCAPE)
	check(g.journey.patio==1,"patio")
	interact("sun_pool")
	for k in [KEY_Q,KEY_W,KEY_R,KEY_W,KEY_W,KEY_W,KEY_D,KEY_S]:key(k)
	check(g.accord.phases==g.accord.TARGET,"solve optics")
	key(KEY_E)
	end_chat()
	check(g.journey.log.done("sunlight"),"unlock recording")
	var decision:=saved()
	interact("lumi")
	choose("memory",1)
	check(g.accord.signatures(g.journey)[1][2]==2,"sealed vote")
	restore(decision)
	interact("lumi")
	choose("memory",0)
	check(g.accord.signatures(g.journey)[1][2]==1,"signed vote")
	interact("apartment")
	key(KEY_UP)
	key(KEY_E)
	end_chat()
	check(g.journey.log.done("ring_home"),"visit with friend")
	ship("port")
	talk("spare_bowl","takeaway")
	ship("tower")
	gate("downlift","haven")
	talk("arrival_book","signatures")
	gate("lift","tower")
	ship("summer")
	talk("rian","table_for_two")
	talk("selene","ring_trust")
	ship("zero")
	gate("gate_link","gate")
	talk("scope","scope")
	check(g.journey.log.done("stored"),"Lumi records")
	restore(saved())
	var pre:=saved()
	await process_frame
	for route in range(3):
		restore(pre)
		interact("ballot")
		key(KEY_E)
		key(KEY_E)
		check(not g.journey.log.done("return_beacon") and g.panel=="assembly","cautious confirm")
		key(KEY_ESCAPE)
		interact("ballot")
		for i in range(route):key(KEY_DOWN)
		key(KEY_E)
		key(KEY_S)
		key(KEY_E)
		end_chat()
		check(g.journey.log.done("return_beacon"),"signed")
		check(g.journey.log.answers.get("mandate","")==g.accord.CHOICES[route],"mandate "+str(route))
		var size:int=g.accord.signatures(g.journey).size()
		g.journey.log.mark("homeland")
		restore(saved())
		check(g.accord.signatures(g.journey).size()==size,"frozen electorate")
		var coin:int=g.journey.field.bag.coin
		interact("ballot")
		for k in [KEY_DOWN,KEY_E]:key(k)
		check(g.panel=="" and g.journey.field.bag.coin==coin,"no double reward")
		var before:int=g.journey.field.bag.core
		interact("switchboard")
		if route<2:
			check(g.panel=="gate_routes","service")
			if route==1:key(KEY_S)
			key(KEY_E)
			check(g.journey.zone==("bank" if route==0 else "summer"),"crossing")
			if route==0:
				interact("gate_harbor")
				key(KEY_E)
				check(g.journey.zone=="gate","shuttle return")
		else:
			interact("switchboard")
			check(g.journey.field.bag.core==before+1,"one parcel per day")
			g.journey.field.seconds+=g.journey.field.DAY
			interact("switchboard")
			check(g.journey.field.bag.core==before+2,"tomorrow's parcel")
		if g.journey.zone=="gate":
			gate("return_zero","zero")
			ship("summer")
		interact("apartment")
		for k in [KEY_DOWN,KEY_DOWN,KEY_E]:key(k)
		end_chat()
		check(g.journey.log.done("final_post"),"ending mail")
		restore(saved())
		check(g.journey.freight.following and is_instance_valid(g.cat),"cat persists")
		await process_frame
	g.queue_free()
	await process_frame
	print("CHAPTER TESTS / ",checks," checks / ",failed," failures / ",trips," trips / ",read_lines," dialogue pages")
	quit(1 if failed else 0)

