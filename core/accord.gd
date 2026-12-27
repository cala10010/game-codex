extends RefCounted
## Chapters after the first delivery. The convoy and the letter can progress
## independently. The signed roll is frozen on ratification, not on inspection.
const Atlas=preload("res://core/atlas.gd")
const CHOICES=["open","consent","mail"]
const NAMES=["公共航道","逐站确认","只寄信件"]
const EFFECTS=[
	"向过往飞船开放廊桥。零号站和弥雨星南滩之间将有双向公共驳船，往来不收费。",
	"各站自己决定是否接驳。可从廊桥直达签署接入许可的停靠点，只发布获准的坐标。",
	"船只继续走原航线。每个新日可在引航台领取一次远方寄来的材料包，内含回声晶和雷核。"
]
const PANELS=["prisms","assembly","ratify","gate_routes","steward"]
const VOICES=[
	["port","灯塔七号",0,"灯永远亮着，谁来都能靠岸。"],
	["summer","长夏号",1,"先问过门后的人，再把钥匙交出去。"],
	["zero","零号站",2,"寄信的时候，背面不必写上住址。"],
	["haven","滴水镇",0,"让运药的船走直线吧。"],
	["forest","萤川林",1,"让树蛙冬眠的地方静一静。"],
	["wild","风息原",1,"东桥是自己修的，该让大家自己决定。"],
	["convoy","十二船队",0,"雾里的小船更需要大路。"],
	["bank","南滩营地",2,"今晚想听家里的声音。"]
]
const NEED={"haven":"guardian","forest":"garden_ledge","wild":"homeland","convoy":"defense"}
const SHORTCUT={"port":"port","summer":"summer","haven":"haven","wild":"wild","forest":"forest","convoy":"ark","bank":"bank"}
const COMPENSATION={
	"manifest":{"coin":12},"awakened":{"cell":2},"writ":{},"empty_bowl":{"meal":2},
	"sunlight":{"glass":2},"signatures":{},"ring_trust":{"plate":2},"takeaway":{},
	"table_for_two":{"meal":4,"coin":9},"scope":{},"room":{},"final_post":{"glass":2,"meal":2},
	"ring_home":{"coin":6}
}
const TASK={
	"manifest":"旧档案中的呼号    /    可从白塔登船前往长夏号",
	"awakened":"存信人    /    分别询问塞琳和莱恩",
	"writ":"出境记录    /    滴水镇的旅店还保留着寄宿簿",
	"empty_bowl":"两双碗筷    /    灯塔七号的面摊边有个旧食盒",
	"sunlight":"解开折光锁    /    把这段光交还给露弥",
	"signatures":"第十七艘船    /    把签名交给长夏号的塞琳",
	"ring_trust":"放行的船    /    R 同伴页可接通塞琳",
	"takeaway":"还有一份    /    把多装的面送去长夏号",
	"table_for_two":"两双碗筷    /    R 同伴页可接通莱恩",
	"scope":"迟到的录音    /    中央调度盘正在等待你",
	"room":"收到钥匙    /    再次进入可布置房间、休息或收信",
	"final_post":"回执已归档    /    湖畔三号室",
	"ring_home":"夜班的窗    /    记下了一张新的合照"
}
const TARGET=[4,1,3]
const COLOURS=[Color("ffbc62"),Color("76eae0"),Color("a8a4ff")]
var phases:=[1,5,2]
var cursor:=0
var tip:=""
var steps:=0
var draft:=0
var stops:=[]

static func day(q)->int:
	return floori(q.field.seconds/q.field.DAY)

static func segment(q,next:=false)->String:
	return ["白塔背面","苍庭星远日点","弥雨星同步轨道","礁带以北"][posmod(day(q)+(1 if next else 0),4)]

static func signatures(q,archive:=true)->Array:
	var result:=[]
	for v in VOICES:
		var k:String=v[0]
		var present:bool=k in ["port","summer","zero"]
		if k in NEED:present=q.log.done(NEED[k])
		if k=="bank":present=q.base.wins>0 or q.base.units("hut")>0
		if archive and q.log.done("return_beacon"):present=q.log.done("sign_"+k)
		if present:
			if k=="summer" and q.log.answers.get("memory","")=="sealed":
				result.append(["summer","长夏号",2,"让船留在湖边，先送出信件。"])
			else:result.append(v)
	return result

static func step(q)->Array:
	var log=q.log
	if not log.done("report"):return ["port","aya","先走完白塔邮路，把回信交给绫"]
	if not log.done("manifest"):return ["tower","ledger","查阅白塔东南长椅上的未投递档案"]
	if not log.done("awakened"):return ["summer","lumi","登上长夏号，去湖畔找露弥"]
	if not log.done("writ"):return ["summer","selene","到折光池西边找塞琳"]
	if not log.done("empty_bowl"):return ["summer","rian","到柑橘摊前找莱恩"]
	if not log.done("sunlight"):return ["summer","sun_pool","在折光池重合三束光"]
	if not log.done("stored"):return ["summer","lumi","把光里的记忆交还露弥"]
	if not log.done("scope"):return ["gate","scope","去零号站东侧的廊桥听取旧录音"]
	if not log.done("return_beacon"):return ["gate","ballot","在廊桥中央决定星门的去向"]
	return ["gate","switchboard","星门已回应    /    "+NAMES[CHOICES.find(log.answers.mandate)]]

static func suggested(q)->String:
	var s:=step(q)
	if q.zone==s[0]:return s[1]
	if q.zone=="zero" and s[0]=="gate":return "gate_link"
	if q.zone=="summer" and s[0]=="gate":return "ship"
	return ""

func open(g,id:String)->bool:
	var q=g.journey
	var f=q.field
	var log=q.log
	var tag:="idle"
	var lines:=[]
	match id:
		"ledger":
			if not log.done("report"):
				lines=[["post","这批无人签收的档案全都封着。拿到零号站的回信，带回七号给原来的机械师验过章，就能借阅了。"]]
			elif not log.done("manifest"):
				tag="manifest"
				lines=[["post","迟星号。寄送失败两次。第三次，邮差自己把收件地址撕下来了。"],
				["hero","这张收条背面有个歪歪扭扭的太阳。我小时候画的。最后那位邮差是我养父。"],
				["post","他向我借了十五分钟，好给一船人换个收件地址。已经过了两百零六万分钟。"],
				["post","您把这张纸带去长夏号。船上的存信人叫露弥，她认得旧格式。\n那十五分钟，我就先不向您催了。"]]
			else:lines=[["post","那张太阳我已经复印了一张。贴在退件窗里，这样他们等得久了，也有落日可看。"]]
		"lumi":
			if not log.done("awakened"):
				tag="awakened"
				lines=[[id,"请输入出厂日期。"],
				["hero","我只带了一个画歪的太阳。"],
				[id,"……很像。我醒来时天花板上挂着一个差不多的。你的养父把我从旧门里背了出来。"],
				[id,"我保管了一张逃亡名单。十二岁的小孩和九十岁的老人，在名单上都只有一个编号。"],
				[id,"我想看看那些人后来过得怎么样。去问问池子西边的塞琳，还有柑橘摊旁边的莱恩。两个人各有一半密钥。"]]
			elif not log.done("writ") or not log.done("empty_bowl"):
				lines=[[id,"塞琳把半张钥匙编在发绳里。莱恩的那一半，我猜，可能在他的调味罐下面。"]]
			elif not log.done("sunlight"):
				lines=[[id,"这次不用输入日期了。把两半放进西边的折光池，调到靠岸那天的光。外环四刻，中环一刻，内环三刻。"]]
			elif not log.done("stored"):
				tag="lumi_choice"
				lines=[[id,"原来出厂前写给我的第一条指令是，永远把逃走的人带回家。"],
				[id,"但小孩们现在都管这儿叫家。我会留下他们唱过的歌，删掉那张名单。"],
				["hero","我去给你作证。纸上这个空格，要怎么填？"],
				[id,"我来签。你替我选一条寄送的路吧。"]]
			elif not log.done("return_beacon"):
				lines=[[id,"到零号花园的东头去。廊桥上有架老望远镜，每次它转过来，镜片上都能看见一轮画歪的太阳。"]]
			else:lines=[[id,"我昨天给自己加了一条新指令。每星期三，休息。要一起去喝汽水吗？"]]
		"selene":
			if not log.done("awakened"):
				lines=[[id,"桥上风大，帽子压好。露弥在东边听水声。"]]
			elif not log.done("writ"):
				tag="writ"
				lines=[[id,"开火令下来的时候，前面十六艘船都停了。第十七艘还在加速。"],
				[id,"我让开了。那是我最后一天值勤。后来我听说，有几户人家在弥雨星上了岸。"],
				[id,"这半片玻璃是当年封存的出境记录。你拿去吧。\n哪天路过滴水镇，帮我看看旅店外的寄宿簿。别跟他们提我。"]]
			elif not log.done("signatures"):
				lines=[[id,"滴水镇，北岸。旅店门外有本旧册子。只要看看那些人过得好不好。"]]
			elif not log.done("ring_trust"):
				tag="ring_trust"
				lines=[["hero","有人在你放行那天的记录上补了个字。走，改成了到。"],
				[id,"……到。真好。"],
				[id,"你要出门的话，把我的频道也存上。下一次，换我替你挡一下。"]]
			else:lines=[[id,"我也试着开了一小盆花。今天冒芽了。这次不需要向谁提交报告。"]]
		"arrival_book":
			if log.done("signatures"):lines=[[id,"‘十七号船全员平安到岸。豆苗长得很好。’"]]
			else:
				tag="signatures"
				lines=[[id,"订口被雨水泡开了。十七号船那一页，三十四个名字后面紧跟着三十四个小小的手印。"],
					["ferryman","新来的娃娃们一年按一次，比划手长大了多少。把这张拓印带给那位总爱站得笔直的姑娘吧。"]]
		"rian":
			if not log.done("awakened"):lines=[[id,"刀收一收。你来得巧，这一锅还没放盐。去叫露弥，趁热啊。"]]
			elif not log.done("empty_bowl"):
				tag="empty_bowl"
				lines=[[id,"你看人举刀，总盯着刀尖，看不清吧？看肩膀。它往下一沉，你就按 Q。"],
				["hero","这条船上连碗底都有编号？"],
				[id,"这只碗以前是搭档的。逃出来那晚，她把半把钥匙塞在底下，叫我先走。给，刚好能对上。"],
				[id,"她要是还在跑船，多半会路过七号面摊。那儿有只食盒，我擦了好多年啦。帮我去看一眼？"]]
			elif not log.done("takeaway"):lines=[[id,"阿禾那儿那只旧食盒，右边缺个角。别拿错啦。"]]
			elif not log.done("table_for_two"):
				tag="table_for_two"
				lines=[["hero","给。阿禾说，你光看葱花就能认出来。"],
				[id,"横着切，切三刀就散了。她还是一点没学会。"],
				["voice","“莱恩。今天我在七号吃的。下次轮到你来，碗归你洗。”"],
				[id,"小伙子，帮我多盛一勺。以后想练格挡就叫我。"]]
			else:lines=[[id,"两双筷子，刚好。这次用不着我把两碗都吃完。"]]
		"spare_bowl":
			if log.done("takeaway"):lines=[["ahe","下次记得还盒子，盖也要。"]]
			else:
				tag="takeaway"
				lines=[["ahe","正找捎东西的人呢！半小时前有人把葱花切得满台子都是。"],
					["ahe","拿去长夏号。让那老家伙尝第一口之前，先按一下盒盖。"]]
		"sun_pool":
			if not log.done("writ") or not log.done("empty_bowl"):g._note("玻璃缺了两半。先去问问露弥和她的两位朋友。");return true
			if log.done("sunlight"):lines=[[id,"阳光落在一池碎银上。那上面一个编号也没有。"]]
			else:
				open_panel(g,"prisms")
				return true
		"scope":
			if log.done("scope"):
				lines=[["father","小野，你那张画我收到了。太阳画得有点歪，刚好照到我的驾驶座。"]]
			else:
				tag="scope"
				lines=[["hero","光路里有两段记录。第一段，是三百年前星门停摆那一晚。"],
				["voice","“东闸门关闭。为避免舰队循路追踪，各站已自行切断传送。请求保留信件，直到有人来取。”"],
				["lumi","第二段近得多。那是几年前，一位邮差来把最后一封信送到门口。"],
				["father","小野，我把你画的太阳带走啦。剩下的路我得陪最后一艘船走完。"],
				["father","送信这行有件事最难。知道门后有人，还得等他自己来开门。"],
				["hero","最后半秒，传来两声敲门声。我在镜筒上，也回了两下。"]]
		"ballot":
			if not log.done("scope"):
				g._note("先听听西侧望远镜里的两段旧录音。")
			else:open_panel(g,"assembly")
			return true
		"switchboard":
			handle_switch(g)
			return true
		"gate_harbor":
			if log.answers.get("mandate","")!="open":return false
			open_panel(g,"gate_routes")
			stops=[["gate","回声廊桥"]]
			return true
		"orange":
			if f.ready_in("orangery")>0:
				g._note("青果还酸。等 %d 秒再来。"%f.ready_in("orangery"))
				return true
			f.gather("orangery","berry")
			g.audio.chime("leaf")
			g._note("柑橘味的灯果 × 2")
			q.save()
			return true
		"lake_soda":
			if f.bag.coin<2:g._note("一杯冰汽水要 2 港币。")
			else:
				tag="soda"
				lines=[[id,"新鲜橘子，加一勺碎冰。两枚港币一杯，恢复饱腹并获得 40 秒加速。\n按 E 购买，Esc 离开。"]]
		"apartment":
			if log.done("room"):open_panel(g,"steward");return true
			if f.bag.coin<12:g._note("还差 %d 港币。可以做货运委托，或出售回声晶。"%(12-f.bag.coin));return true
			tag="room"
			lines=[[id,"湖畔三号室。租一整个航季，12 港币。随时都能回来过夜。房费含一把旧钥匙和门口的那盆花。\n按 E 租下，Esc 离开。"]]
		"lobby":
			lines=[[id,"当前航段    /    "+segment(q)+"\n下次换轨    /    "+segment(q,true)+"。每个新日换轨。迟星号自动跟踪这艘船的泊位。"]]
		_:return false
	g._dialog(lines,tag)
	return true


func after(g,tag:String)->bool:
	var q=g.journey
	if tag=="lumi_choice":
		g.menu.subject="memory"
		g.menu.index=0
		g.panel="choice"
		return true
	if tag=="soda" and q.field.bag.coin>=2:
		q.field.bag.coin-=2
		q.field.food=100.
		q.kit.timers.speed=40.
		g._note("冰镇橘子水    /    风叶加速 40 秒")
		q.save()
		return false
	if tag not in COMPENSATION or q.log.done(tag):return false
	if tag=="room":
		if q.field.bag.coin<12:return false
		q.field.bag.coin-=12
	q.log.mark(tag)
	q.field.give(COMPENSATION[tag])
	if tag in ["room","sunlight","ring_home"]:g.refresh_scenery()
	g._note(TASK[tag])
	g.audio.chime("found")
	q.save()
	return false

func handle_switch(g)->void:
	var q=g.journey
	var log=q.log
	if not log.done("return_beacon"):
		g._note("请在中央调度盘听取各地意见。")
		return
	if log.answers.mandate=="mail":
		var f=q.field
		if f.ready_in("last_mail")>0:
			g._note("今天的邮件已经送达。再过 %d 秒是新的投递日。"%f.ready_in("last_mail"))
			return
		f.next_harvest.last_mail=(day(q)+1)*f.DAY
		f.give({"glass":2,"core":1,"cell":2})
		g.audio.chime("found")
		q.save()
		g._dialog([["speaker","“我家有人在维修站上夜班，她说，有人能用得上这些。”\n来信附有雷核 × 1、回声晶 × 2 和电池 × 2。"]],"idle")
		return
	open_panel(g,"gate_routes")
	if log.answers.mandate=="open":
		stops=[["bank","南滩营地"]]
		return
	stops=[]
	for v in signatures(q):
		if v[0] in SHORTCUT and v[2]!=2:
			stops.append([SHORTCUT[v[0]],v[1]])

func open_panel(g,name:String)->void:
	g.panel=name
	cursor=CHOICES.find(g.journey.log.answers.mandate) if name=="assembly" and g.journey.log.done("return_beacon") else 0
	tip=""
	g.audio.chime("ui")

func steer(g,key:int)->void:
	var q=g.journey
	var locked:bool=q.log.done("return_beacon")
	if key==KEY_ESCAPE:
		if g.panel=="ratify":
			g.panel="assembly"
			cursor=draft
		else:g.panel=""
		return
	if g.panel=="prisms":
		optics(g,key)
		return
	var direction:=0
	if key in [KEY_W,KEY_A,KEY_UP,KEY_LEFT]:direction=-1
	elif key in [KEY_S,KEY_D,KEY_DOWN,KEY_RIGHT]:direction=1
	var count:int={"assembly":3,"gate_routes":stops.size(),"steward":4,"ratify":2}[g.panel]
	if direction:
		if g.panel=="assembly" and locked:return
		cursor=posmod(cursor+direction,count)
		tip=""
		g.audio.chime("tick")
		return
	if key not in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:return
	match g.panel:
		"assembly":
			if locked:
				g.panel=""
				return
			draft=cursor
			open_panel(g,"ratify")
		"ratify":
			if cursor==0:
				g.panel="assembly"
				cursor=draft
			else:ratify(g)
		"gate_routes":
			var dest:String=stops[cursor][0]
			g.audio.chime("travel")
			g._visit(dest)
			g._note("接驳成功    /    "+Atlas.PLACES[dest][1])
		"steward":
			match cursor:
				0:g.menu.open_page(g,"sleep")
				1:
					q.patio=(q.patio+1)%4
					g.refresh_scenery()
					g.audio.chime("leaf")
					q.save()
					tip="门廊装饰已经换好，关上面板就能看见。"
				2:
					if not locked:
						tip="还没有回执。等星门会议结束再来。"
					else:
						var lines:=[["speaker",[
							"“我们今天搭第一班驳船去看了海。小孩在沙滩上把家写错了三次。”",
							"“先来的是一阵敲门声。我们把桌子收拾好了，才请他们进来。”",
							"“这里没人学过怎么盖邮戳。你收到的这枚，大概有点歪。”"][CHOICES.find(q.log.answers.mandate)]]]
						if not q.log.done("final_post"):lines.append(["hero","信封里还夹着两块回声晶和两张餐券。"])
						g._dialog(lines,"final_post")
				3:
					var friend:String=q.log.partner()
					if friend=="" and q.log.done("stored"):friend="lumi"
					if friend=="":tip="先交还露弥的记忆，或邀请一位恋人。"
					else:
						var speech:String={"aya":"离开修理台，手都不知道该往哪里放。嗯……借你一只。","xiaoye":"把耳机摘了吧。今晚电台休息，换我听你说。","lumi":"我今天没有工作。闲着的时候，原来可以把一杯橘子水喝这么久。"}[friend]
						g._dialog([[friend,speech],["hero","门口的相机咔哒一声。那一秒，窗户正好框住了两个人。"]],"ring_home")

func optics(g,key:int)->void:
	tip=""
	if key in [KEY_LEFT,KEY_A,KEY_RIGHT,KEY_D]:
		cursor=posmod(cursor+(-1 if key in [KEY_LEFT,KEY_A] else 1),3)
		g.audio.chime("tick")
	elif key in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		# Coupled gears conserve the total number of turns modulo six.
		var d:=1 if key in [KEY_W,KEY_UP] else -1
		phases[cursor]=posmod(phases[cursor]+d,6)
		phases[(cursor+1)%3]=posmod(phases[(cursor+1)%3]-d,6)
		steps+=1
		g.audio.chime("tone"+str(cursor+1))
		if phases==TARGET:g.audio.chime("chord")
	elif key==KEY_R:
		phases=[1,5,2]
		steps=0
	elif key==KEY_Q:
		var i:=0 if phases[0]!=TARGET[0] else 1
		var turns:=posmod(TARGET[i]-phases[i],6)
		if turns!=0:tip="露弥    /    选中%s，按 %s 转 %d 格。"%[["外环","中环"][i],"W" if turns<=3 else "S",mini(turns,6-turns)]
	elif key in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		if phases==TARGET:
			g._dialog([["sun_pool","第三束光亮起。池底映出一张婚礼照片，还有一个坐在门槛上吃橘子的小孩。"],
			["lumi","这是那些编号原来的样子吗？我可以……把他们留下吗？"]],"sunlight")
		else:tip="顺时针转动一环，下一环会逆转。按 Q 请露弥提示。"

func ratify(g)->void:
	var q=g.journey
	var log=q.log
	if not log.choose("mandate",CHOICES[draft]):return
	for v in signatures(q,false):log.mark("sign_"+v[0])
	log.mark("return_beacon")
	q.field.give({"coin":25,"core":1,"plate":2})
	g.refresh_scenery()
	g.audio.chime("show")
	g.show_time=17.
	q.save()
	var outcome:String=[
		"一艘公共驳船穿过了星门。船长报站时，把南滩念成了南湾。船舱里响起一片纠正他的声音。",
		"长夏号最后一个按下应答键。接驳灯逐个亮起，湖边的几扇窗仍然暗着。没有人去催。",
		"一张折了好几次的纸从投递口掉下来。三百年来第一封新信，问的是明天会不会下雨。"][draft]
	var reply:=[["speaker",outcome],["hero","我把回执放在左舷那扇特别宽的窗台上。窗玻璃里，像是有个人朝我点点头。"]]
	if log.done("defense"):reply.append(["captain","十二条船，全员收到。迟星号，今晚还给你留着原来的泊位。"])
	if log.done("ring_trust"):reply.append(["selene","刚才有三十四个人向我招手。我一时没想好怎么回礼。最后，敬了个礼。"])
	reply.append(["lumi","还有一封，写着你的名字。放在长夏号的湖畔三号室了。\n去廊桥东端的引航台吧，看看这一次，门那边送来了什么。"])
	g._dialog(reply,"idle")

