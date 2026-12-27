extends RefCounted
const Kitchen=preload("res://core/kitchen.gd")
## Persistent changes to the two night-shift maps. The rain tank integrates
## the same weather clock as the HUD, even across rest, travel and saves.
const Field=preload("res://core/field.gd")
const Shore=preload("res://world/strand.gd")
const CAPACITY:=3.
const GROW:=55.
const RATE:=[.031,.061,0.,.014]
const ROOF:=Shore.HUT+Vector2(0.,.26)
const POTS:=Vector2(6.85,12.21)
var stove:=false
var seed_at:=-1.
var flask:=0
var tank:=2.
var last_rain:=334.
var dry:=0.
var soak:=0.
var rotations:=0
# Four independent stamps, followed by the tape chosen at the shortwave set.
var stamps:=0
var tape:=""
var listened:=false
# Bits 0 and 1 are the hut and the stove. Only a complete listen counts.
var recorded:=0
var aired:=0
var work:=-1
var step:=0
var harvests:=0
var meals:=0
var sleeps:=0
var frames:=0
var sighting:=""
var last_call:=-1.
var desk:=""
var choice:=0
var hint:=""

var soaked_before:=false
var sparks:=0.
var season:=-1
var water_due:=false

var message:=0.


func stamped(i:int)->bool:
	return (stamps & (1<<i))!=0


func signatures()->int:
	var count:=0
	for i in 4:
		if stamped(i):count+=1
	return count


func facts()->Dictionary:
	return {"stove":stove,"seed":seed_at,"flask":flask,"tank":tank,"rain":last_rain,
		"dry":dry,"soak":soak,"rotations":rotations,"stamps":stamps,"tape":tape,"listened":listened,"recorded":recorded,"aired":aired,"work":work,"step":step,
		"harvests":harvests,"meals":meals,"sleeps":sleeps,"frames":frames,"sighting":sighting,"last_call":last_call}


func read_facts(data,clock:float)->bool:
	if not data is Dictionary or not data.get("stove") is bool:return false
	var caps:={"flask":3,"rotations":1e8,"step":2,"harvests":1e8,"meals":1e8,"sleeps":1e8,"frames":1e8}
	for k in caps:
		var val=data.get(k)
		if not Field.number(val,0.,caps[k]) or int(val)!=val:return false
		set(k,int(val))
	# v0.3.0 only counted jobs. A count alone cannot tell us who signed.
	var bits=data.get("stamps",0)
	if not Field.number(bits,0.,15.) or int(bits)!=bits:return false
	stamps=int(bits)
	if signatures()>rotations:return false
	if data.get("tape","") not in ["","supper","rain"]:return false
	tape=data.get("tape","")
	if tape!="" and stamps!=15:return false
	if not data.get("listened",false) is bool:return false
	listened=data.get("listened",false)
	if listened and tape=="":return false
	for k in ["recorded","aired"]:
		var mask=data.get(k,0)
		if not Field.number(mask,0.,3.) or int(mask)!=mask:return false
		set(k,int(mask))
	if (aired & recorded)!=aired or (recorded!=0 and not listened):return false
	if (recorded & 2) and not data.stove:return false
	var values:={"tank":CAPACITY,"rain":1.e9,"dry":60.,"soak":100.}
	for k in values:
		if not Field.number(data.get(k),0.,values[k]):return false
	if not Field.number(data.get("work"),-1.,3.) or int(data.work)!=data.work:return false
	if not Field.number(data.get("seed"),-1.,1.e9):return false
	if data.seed<0 and data.seed!=-1:return false
	if data.seed>clock+GROW+.001:return false
	if data.step>1 or (data.work==-1 and data.step!=0):return false
	if data.get("sighting") not in ["","runner","gardens","barge"]:return false
	work=int(data.work)
	stove=data.stove
	sighting=data.sighting
	var stamp=data.get("last_call",-1.)
	if not Field.number(stamp,-1.,clock):return false
	if stamp!=-1 and (stamp<0. or sighting==""):return false
	last_call=stamp
	tank=data.tank
	seed_at=data.seed
	dry=data.dry
	soak=data.soak
	last_rain=minf(clock,data.rain)
	soaked_before=soak>=74.
	return true


static func flow(at:float)->float:
	return RATE[posmod(floori(at/68.)-4,4)]


static func turn(at:float)->float:
	return (floori(at/68.)+1)*68.


func refill(now:float)->void:
	# At most one weather cycle matters for a three-cup tank.
	var t:=clampf(last_rain,maxf(0.,now-272.),now)
	while t<now and tank<CAPACITY:
		var end:=minf(now,turn(t))
		tank=minf(CAPACITY,tank+(end-t)*flow(t))
		t=end
	last_rain=now


func available()->int:
	return floori(tank+.0000001)


func next_cup(now:float)->int:
	if available()>=3:return 0
	var missing:=float(available()+1)-tank
	var t:=now
	# Skip a whole dry front rather than dividing by the current rate.
	for i in 5:
		var rate:=flow(t)
		var end:=turn(t)
		if rate>0. and missing<=(end-t)*rate+.0000001:
			return maxi(1,ceili(t-now+missing/rate-.000001))
		missing-=(end-t)*rate
		t=end
	return 0


func yield_text(now:float)->String:
	if available()>=3:return "罐里已满"
	return "再过 %d 秒接满下一杯"%next_cup(now)


func crop_text(now:float)->String:
	var t:=growth(now)
	if t<0:return "温室还没浇水"
	if t==0:return "灯果熟了，可以采摘"
	return "灯果还要 %d 秒成熟"%t


func growth(clock:float)->int:
	if seed_at<0.:return -1
	return maxi(0,ceili(seed_at-clock))


func inside(p:Vector3)->bool:
	var v:=Vector2(p.x,p.z)
	if v.distance_to(ROOF)<1.97:return true
	if v.distance_to(POTS)<1.59:return true
	return stove and v.distance_to(Shore.FIRE)<2.16


func drench(g)->void:
	soak=100. if not g.journey.field.gear.has("coat") else maxf(soak,53.)
	g.journey.field.heat=maxf(0.,g.journey.field.heat-9.)
	soaked_before=true


func update(g,dt:float,protected:bool)->void:
	var q=g.journey
	var f=q.field
	var here:bool=q.zone=="pump"
	if not here:
		water_due=false
		dry=maxf(0.,dry-dt)
		if not q.wet:soak=0.
		else:soak=maxf(0.,soak-dt*1.8)
		return
	refill(f.seconds)
	if flask>0:water_due=false
	if water_due and available()>0 and dt>0. and g.notice_life<=0. and g.panel=="":
		water_due=false
		g._note("东岸雨水罐攒够一杯了。")
		g.audio.foley("bowl",1.37,-20.)
	dry=maxf(0.,dry-dt)
	sparks=maxf(0.,sparks-dt)
	message=maxf(0.,message-dt)
	var p:Vector3=g.hero.position
	var by_fire:bool=stove and Vector2(p.x,p.z).distance_to(Shore.FIRE)<2.16
	if dt>0. and protected:
		soak=maxf(0.,soak-(20. if by_fire else 7.)*dt)
		if by_fire:f.heat=minf(100.,f.heat+dt*6.)
	elif dt>0.:
		var rain:float=[1.8,3.8,-2.6,.74][f.weather()]
		if dry>0.:rain=-2.3
		if f.gear.has("coat") and rain>0.:rain*=.31
		soak=clampf(soak+rain*dt,0.,100.)
		if soak>=51.:
			f.heat=maxf(0.,f.heat-dt*smoothstep(51.,96.,soak)*.69)
	if soak>=74. and not soaked_before:
		soaked_before=true
		if g.notice_life<=0.:g._note("衣服湿透了。南岸小屋能烘干，H 吃热饭也能回温。")
	elif soak<28.:soaked_before=false
	if dt>0. and minf(f.food,f.heat)<23. and not protected and message<=0.:
		message=23.
		if g.notice_life<=0.:
			g._note("H 吃热饭，或下西梯进屋。" if f.bag.meal>0 else "南岸有灯果。到暖炉边做饭，或回港找阿禾。")
	var ripe:=growth(f.seconds)
	var next:=0 if ripe<0 else 2 if ripe==0 else 1
	if next==2 and season==1 and dt>0. and g.notice_life<=0. and (p.z>9.95 or work==2):
		g._note("东岸的灯果熟了。")
		g.audio.chime("leaf")
	if season!=next or dt==0.:
		season=next
		Shore.flower(g.site,season)


func use(g,id:String)->bool:
	if id not in ["river_hut","river_stove","rain_tank","steps_garden"]:return false
	desk=id
	choice=0
	hint=""
	g.notice_life=0.
	g.panel="shore"
	g.audio.foley("bowl" if id=="river_stove" and stove else "relay",.92,-15.)
	return true


func page(g)->void:
	if g.nearby in ["river_hut","river_stove","rain_tank","steps_garden"]:
		use(g,g.nearby)
		return
	desk="plan"
	choice=0
	hint=""
	g.panel="shore"
	g.audio.chime("ui")


func with_recorder(items:Array,bit:int)->Array:
	if not listened:return items
	var frogs:=bit==1
	var title:="屋檐下的蛙声" if frogs else "炉边的搪瓷碗"
	var hint_text:="听完这一段，带回七号给小夜。Esc 取消。"
	if recorded & bit:
		title="重听 · "+title
		hint_text="已在七号播出。" if aired & bit else "带回七号，放进绫身后的短波机。"
	items.append(["radio",title,hint_text,"frogs" if frogs else "spoons"])
	return items


func rows(g)->Array:
	var f=g.journey.field
	var left:=growth(f.seconds)
	var take:=mini(3-flask,available())
	match desk:
		"river_hut":
			return with_recorder([["shelter","睡到早上","醒来是 06:42。饱腹减 12，回满生命和体温。","morning"],
				["lunch","歇到天黑","醒来是 19:00。夜光蕨只在夜里舒叶。","dusk"],
				["thermos","拧干外衣","晾干衣服，接下来 34 秒不再淋湿。","towel"]],1)
		"river_stove":
			if not stove:
				var list:=[["stove","修好暖炉","废合金 × 3，电池 × 1。靠近后自动烘干。","build"]]
				var part:=Kitchen.repair(f)
				if part!="":
					var icon:="cache" if part in Kitchen.CELLS else ("scrap" if part in Kitchen.SCRAP else "shelter")
					var info:="电源箱里有一块电池和一块废合金。"
					if icon=="scrap":info="铁皮堆里能拆出三块废合金。"
					if icon=="shelter":info="附近已经找遍了。歇一晚，醒来再找。"
					list.append([icon,Kitchen.label(part),info,"salvage"])
				return list
			return with_recorder([["ramen","熬一碗果汤","灯果 × 1，净水 × 1。装盒带走，按 H 吃。","soup"],
				["lunch","烤一盒灯果","灯果 × 2。烤好带走，不用净水。","bake"],
				["thermos","烧壶热水","净水 × 1。立刻回暖，60 秒防湿。","tea"]],2)
		"rain_tank":
			return [["catcher","接 %d 杯净水"%take if take>0 else ("水壶已满" if flask==3 else "还不够一杯"),yield_text(f.seconds)+"。离开菜单后继续计时。","fill"],
				["glasshouse","去温室","用一杯净水浇菜，55 秒后回来收果。","find_pots"]]
		"steps_garden":
			if left<0:return [["glasshouse","浇一畦灯果","净水 × 1。55 秒后能摘下四枚。","plant"],
				["catcher","去接水","蓄水罐在温室东南边。","find_water"]]
			if left>0:return [["berry","再等 %d 秒"%left,"关掉菜单后继续生长。睡一觉或回港也行。","wait"],
				["shelter","去小屋休息","走过木桥，到炉子旁的小屋过夜。","find_hut"]]
			return [["berry","摘下灯果","收下四枚灯果。浇过水就能再种。","pick"]]
	return [["stove","芦湾暖炉" if stove else "修一座暖炉","站在火边烘干外衣，也可以做饭。" if stove else "西岸下石阶。废合金 × 3，电池 × 1。","find_fire"],
		["shelter","芦湾小屋","可以过夜，拧干衣服，恢复体温和生命。","find_hut"],
		["glasshouse","东岸温室","接水、浇灌、收果。走木桥就能到。","find_pots"],
		["catcher","雨水罐","可接 %d 杯。%s。"%[available(),yield_text(f.seconds)],"find_water"]]


func key(g,k:int)->void:
	if k==KEY_H:
		g.menu.eat(g)
		hint=g.notice
		g.notice_life=0.
		return
	if k==KEY_F:
		var need:=Kitchen.missing(g.journey,rows(g)[choice][3])
		if need!="":locate(g,need)
		return
	if k in [KEY_ESCAPE,KEY_B]:
		g.panel=""
		return
	if k in [KEY_UP,KEY_W,KEY_DOWN,KEY_S]:
		choice=posmod(choice+(-1 if k in [KEY_W,KEY_UP] else 1),rows(g).size())
		hint=""
		g.audio.chime("tick")
	if k in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:
		perform(g,rows(g)[choice][3])


func locate(g,target:String)->void:
	if target=="" or target not in g.poi:
		hint="找不到这处材料，去小屋歇一晚再来。"
		return
	g.menu.focus=target
	g.panel=""
	g._update_targets()
	g._note("已标出"+g.point_name(target)+"。按 V 看走法。")


func perform(g,id:String)->void:
	var f=g.journey.field
	var lines:={"find_fire":"river_stove","find_hut":"river_hut","find_pots":"steps_garden","find_water":"rain_tank"}
	if id in lines:
		locate(g,lines[id])
		return
	if id=="salvage":
		locate(g,Kitchen.repair(f))
		return
	match id:
		"frogs","spoons":
			g.gigs.Air.listen_here(g,id)
			return
		"build":
			if stove:return
			if not f.can_pay(Field.RECIPES.stove):
				hint="先把材料捡齐。按 F 就能找到。"
				return
			f.give(Field.RECIPES.stove,-1)
			stove=true
			g.refresh_scenery()
			sparks=1.4
			g.audio.foley("build",.74)
			g._note("炉子着了。站在火边就能烘干，按 E 做饭。")
		"morning","dusk":
			f.rest(id=="dusk")
			dry=0.
			g.health=f.max_hp()
			soak=0.
			sleeps+=1
			g.refresh_forage()
			g.environment(0.)
			g._note(f.clock_text()+"    窗台上的靴子已经干了。")
		"towel":
			soak=0.
			dry=maxf(34.,dry)
			g._note("衣服拧干了。防湿 34 秒。")
		"fill":
			var take:=mini(3-flask,available())
			if take==0:
				water_due=flask==0
				hint="水壶已经满了。" if flask>=3 else ("离开菜单后，接满一杯会响铃提醒。" if flask==0 else "水壶里还有水，可以先去浇灯果。")
				return
			flask+=take
			tank=maxf(0.,tank-take)
			g.audio.foley("splash")
			g._note("水壶装满了。" if flask==3 else "接了 %d 杯净水。水壶还装得下 %d 杯。"%[take,3-flask])
		"plant":
			if flask==0:
				hint="水壶是空的。下边有去雨水罐的路。"
				return
			if seed_at>=0.:return
			flask-=1
			seed_at=f.seconds+GROW
			g.audio.foley("splash")
			g._note("浇透了。55 秒后回来摘灯果。")
		"wait":
			g.panel=""
			return
		"pick":
			if growth(f.seconds)!=0:return
			if f.bag.fruit>99995:
				hint="装不下四枚灯果。果子还挂在枝上。"
				return
			seed_at=-1.
			harvests+=1
			f.give({"fruit":4})
			g.audio.chime("leaf")
			g._note("四枚灯果。小的那枚也熟了。")
			g.gigs.mark(g,2)
		"tea":
			if flask==0:
				hint="去河对岸接点净水。"
				return
			flask-=1
			f.heat=100.
			dry=60.
			soak=0.
			g.audio.foley("bowl")
			g._note("手暖过来了。防湿 60 秒。")
		"soup","bake":
			var count:=1 if id=="soup" else 2
			if f.bag.fruit<count or (id=="soup" and flask<1):
				if f.bag.fruit<count:
					hint="还差 %d 枚灯果。"%(count-f.bag.fruit)
				else:hint="还差一杯净水。" + ("也可以直接烤灯果。" if f.bag.fruit>=2 else "去东岸接吧。")
				return
			if f.bag.meal>=99:
				hint="饭盒装不下了，先按 H 吃一份吧。"
				return
			if id=="soup":flask-=1
			f.bag.fruit-=count
			f.give({"meal":1})
			meals+=1
			g.audio.foley("bowl")
			g._note("装好了一份热饭。按 H 吃。")
			g.gigs.mark(g,0)
		_:return
	g.panel=""
	g.environment(0.)
	g._update_targets()
	g.journey.save()
