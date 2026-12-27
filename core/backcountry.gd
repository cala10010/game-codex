extends RefCounted
## Authored objectives in the outer basin. Spending takes place only on the
## last page. The eastern bridge is useful but never required.
const Map=preload("res://core/frontier.gd")
const COSTS={
	"mill":{"ore":3},"botany":{"spore":2,"resin":1},"relay":{"cell":2},
	"planks":{"alloy":3,"resin":2}}
const GIFTS={
	"field_kit":{"meal":2,"cell":2,"alloy":3,"fiber":4},
	"mill":{"plate":2,"motor":1},"botany":{"meal":3,"fruit":4,"fiber":6},
	"relay":{"glass":2,"cell":3},"planks":{"coin":8},"homeland":{"coin":35,"core":1,"glass":3},
	"dig":{"core":1,"motor":2,"cell":3,"plate":2}}
var ore_id:=""
var chips:=0
var swing:=0.

func reset()->void:
	ore_id=""
	chips=0
	swing=0.

func mine(g,id:String)->void:
	if swing>0.:return
	var q=g.journey
	if id!=ore_id:
		ore_id=id
		chips=0
	var p:Vector3=g.poi[id]
	var direction:Vector3=p-g.hero.position
	if direction.length_squared()>.002:g.hero.face=Vector2(direction.x,direction.z).normalized()
	g.hero.play_pose(chips%3,g.hero.face)
	swing=.28
	chips+=1
	g.audio.foley("rock",1.+chips*.057)
	g.encounters.hits.append({"type":"hit","pos":p+Vector3.UP*.6,"life":.34})
	if chips>=3 or q.field.gear.has("drill"):
		var reward:Dictionary=q.field.gather(id,"ore")
		if reward.is_empty():return
		ore_id=""
		chips=0
		q.log.mark("survey_ore")
		g._note("开采    /    "+q.field.describe(reward))
		g.refresh_forage()
		g._update_targets()
		q.save()
	else:
		g._note("开采矿脉    /    %d · 3     再按 E 敲击"%chips)
		g.ecology.reeds[id][1].scale=Vector3.ONE*(1.-.14*chips)

func use(g,id:String)->bool:
	var q=g.journey
	if q.zone!="wild":return false
	if id.begins_with("field_ore") and id in g.poi:
		mine(g,id)
		return true
	var log=q.log
	var f=q.field
	var tag:=""
	var lines:=[]
	match id:
		"wild_cache":
			if log.done("field_kit"):
				g._note("V 查地图，B 自选营地。矿脉可连续按 E 开采。")
				return true
			tag="field_kit"
			lines=[["voice","你在地图的背面发现了一句手写的叮嘱。\n“山谷里的路每年都得重画。记准河的方向就行。”"],
				["voice","沿西边的木桥过河，到北岸找到旧井架。矿脉要按三次 E 敲开。\n第一夜如果没能搭好屋子，就来北岸营火边睡吧。"]]
		"derrick":
			if log.done("mill"):
				if f.bag.ore<2:g._note("井架可免费压板。需要两份辉铜矿。")
				else:
					f.give({"ore":2},-1)
					f.give({"plate":1})
					g._note("精炼铜板 × 1    /    R 查看改装")
					g.audio.foley("build")
					q.save()
				return true
			tag="mill"
			lines=[[id,"一群矿工曾在这里给未出世的孩子录过一段话。现在只有绞盘不停地打滑。"],
				["hero","三份辉铜矿够重了。把它们放进空吊篮，另一头的零件箱应该就能上来。\n按 E 装载，Esc 退出。"]]
		"farm_lab":
			if log.done("botany"):
				g.menu.open_page(g,"sleep")
				return true
			tag="botany"
			lines=[[id,"温室门上刻着孩子的身高。最后一道刻线停在去年，旁边有个小小的问号。"],
				["hero","北岸发光菌的孢子能把死土救活。南岸的树脂可以先把窗缝补好。\n投入两份青光孢子和一份树脂。"]]
		"wild_post":
			if log.done("relay"):
				g._note("气象塔正常。东南荒台上的诱导器可控。")
				return true
			if not log.done("mill") or not log.done("botany"):
				g._note("缺两路接地。先修井架和南岸温室。")
				return true
			tag="relay"
			lines=[["voice","“不能让它再听见铲子碰到石头的声音。”\n风塔指向东南落雷荒台，那边有一只体型异常的机械角兽。"],
				["hero","接入两块电池，就可以去荒台把它引出来。我得先备好热饭。"]]
		"wild_boards","north_boards":
			if log.done("planks"):
				g._note("东桥两岸已经连通。")
				return true
			tag="planks"
			lines=[[id,"吊索还在，旧桥板被冲到了下游。修桥要三块废合金和两份树脂。\n按 E 接通东桥，或者先向西走，绕道木桥。"]]
		"nest":
			if log.done("alpha"):
				g._note("荒台安静下来了。回北岸营火看看。")
				return true
			if not log.done("relay"):
				g._note("诱导器断电了，去东北气象塔问问。")
				return true
			if g.encounters.hunt.in_duel:
				g._note("诱导器正在工作。等它冲过来，再侧向闪避。")
				return true
			tag="summon"
			lines=[[id,"铸角正在休眠。听到金属撞击声，它会沿直线冲锋，撞停时会释放电弧。\n按 E 引出它，Esc 先准备。"]]
		"wild_home":
			if not log.done("alpha") or log.done("homeland"):
				g.menu.open_page(g,"sleep")
				return true
			tag="homeland"
			lines=[["voice","“这里是第一批乘东桥回来的孩子。我们在每个问号上面都添了一道刻线。”"],
				["hero","我之前一直以为，地图上那一圈小红点是矿井。现在才看清，画的是篝火。"]]
		"buried":
			if log.done("dig"):
				g._note("旧冰柜里还亮着一盏小灯。")
				return true
			if not f.gear.has("lens"):
				g._note("这儿有一根埋进地下的电缆。需要调查透镜。")
				return true
			tag="dig"
			lines=[["hero","透镜照出了六根支线，其中一根居然还通着电。\n沿着它挪开草皮，地下厨房的冷冻柜发出了叮的一声。"],
				["voice","“如果有人来得晚了，雷核和剩菜都在冰箱里。\n记得把门关上。”"]]
		_:return false
	if tag in COSTS and not f.can_pay(COSTS[tag]):
		g._note("所需材料    /    "+f.describe(COSTS[tag]))
		return true
	g._dialog(lines,tag)
	return true

func after(g,tag:String)->void:
	var q=g.journey
	if q.zone!="wild":return
	if tag=="summon":
		g.encounters.hunt.summon(g)
		return
	if tag not in GIFTS or q.log.done(tag):return
	if tag in COSTS:
		if not q.field.can_pay(COSTS[tag]):return
		q.field.give(COSTS[tag],-1)
	q.log.mark(tag)
	q.field.give(GIFTS[tag])
	if tag in ["planks","botany","mill"]:g.refresh_scenery()
	g._note("拓荒记录    /    "+q.field.describe(GIFTS[tag]))
	g.audio.chime("found")
	q.save()
