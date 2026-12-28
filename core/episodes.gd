extends RefCounted
## Each conversation has a result id. Only finishing the final line dispatches
## the result. Closing a page, browsing the log or walking past has no effects.
const Story = preload("res://core/story.gd")
const CHOICES = {
	"airtime":["留给下一班的十秒钟","小夜的剪辑台","留着面摊打烊前那阵响动","把音量拧低，听听窗外","阿禾在锅沿敲了两下。下回去芦湾，有人请你吃夜宵。","雨点落在玻璃房顶。下回去芦湾，苏遥给你留了一只水壶。"],
	"memory":["露弥的落款","存信人","用露弥的名字署名","请露弥私下寄给每户","留下她的证词，不会公布乘客的名字。","每户各收到一封，星门不保留副本。"],
	"archive":["把哪一段交给小夜？","知夏","留下何伯的口哨","把口哨留在镇上","广播里能听见水声和人声。","只播雨声，口哨单独寄回家。"],
	"letter":["替迟星号回信","零号观测站","向全航线公开回信","只寄给旧船呼号","广播会成为全航线的归航信标。","让这一声平安先到达家人耳边。"],
	"aya":["和绫一起收工","星野绫","我想跟你约会","做一辈子的搭档","成为恋人。只可与一人确认恋爱关系。","成为挚友，保留两个人的夜宵约定。"],
	"xiaoye":["推子拉到底之后","小夜","下次，想和你约会","做你的常驻搭档","成为恋人。只可与一人确认恋爱关系。","成为挚友，和她一起做深夜电台。"]
}

static func open(g, id: String) -> bool:
	var q = g.journey
	var log = q.log
	var f = q.field
	var lines := []
	var event := "chat_done"
	match id:
		"baili":
			if log.done("show"):
				lines = [[id,"你看我鞋尖。我把词儿写这儿了。\n刚刚谢幕一鞠躬，才想起来。"]]
			else:
				event="baili"
				lines=[[id,"你也来排练吗？我叫白梨，今天演一盏迷路的灯。\n嘘，得先让月亮睡着，才能轮到星星。"],
				[id,"帮我记好，第一盏是二号月亮，接着按一号星星。最后一盏……栗子不让我偷说。"]]
		"lizi":
			if log.done("show"):
				lines=[[id,"我的角卡住幕布啦。白梨还以为是我临场加戏！\n你要再打一次灯，我就再飞一次。"]]
			else:
				event="lizi"
				lines=[[id,"我是偷走黑夜的大魔王！嘿，开玩笑的。没了黑夜，白梨那盏灯不就没人看得见啦？"],
				[id,"我藏在三号翅膀里，得最后才飞出来。\n去我俩中间那个位置，按白梨说的顺序点灯！"]]
		"xiaoye":
			if log.answers.has(id):
				var close:bool = log.answers[id]=="love"
				lines=[[id,"待会儿从后门进。我在两把椅子中间加了张毯子。\n今晚不用对着话筒说喜欢。" if close else "我把片尾改成了双人署名。来，搭档，试读一遍明天的天气。"]]
			elif log.done("air"):
				event="ask_xiaoye"
				lines=[[id,"刚刚那句‘明天也想听见你的声音’，没有写在稿子里。\n关了麦克风，我也想问问你。"]]
			elif not log.done("radio"):
				event="radio"
				lines=[[id,"……你什么时候来的？\n帮我听听，左边耳机里有声儿吗？"],
				[id,"又在报时？这段带子比我妈年纪还大。\n你去弥雨星吧？帮我录点雨声。话筒找知夏借，她就在右边的工作台。"]]
			elif not log.answers.has("archive"):
				lines=[[id,log.audio_step()+"。有些声音得等很久，不过我们刚好值夜班。"]]
			elif not log.done("show"):
				lines=[[id,"开场还缺点什么。去帮舞台上那俩小家伙打个灯吧，我去接收现场的掌声。"]]
			else:
				event="air"
				lines=[[id,"三、二、一。各位，在声波走完这一段路之前，不用急着回话。\n让我们先听一小会儿弥雨星。"],
				["speaker","雨滴打在空罐上。过了一会儿，有人顺着雨点吹起走调的口哨。" if log.answers.get("archive","quiet")=="raw" else "雨声在旧水塔里绕了一圈，像极了一列很慢的夜班车。"],
				[id,"屏幕上有人打字。‘收到了。今天终于睡得着了。’\n岑野，陪我坐到这首曲子放完好不好？"]]
		"zhixia":
			if not log.done("radio"):
				lines=[[id,"别踩那块地板，有回声。我在给猫录呼噜声。\n白噪音里夹了一串小气泡，听起来像船在沸腾。"]]
			elif not log.done("microphone"):
				event="microphone"
				lines=[[id,"小夜又忘带话筒了？这支给你。别正对风口，会噗噗响。"],
				[id,"滴水镇北边有座水塔，下雨时整座塔都是乐器。\n没赶上也没事，塔肚里存的水还能滴一个钟头。"]]
			elif not log.done("rain_song"):
				lines=[[id,"从泵站向东走到滴水镇，过右边的楼梯就能见到水塔。录好交给我。"]]
			elif not log.answers.has("archive"):
				event="edit"
				lines=[[id,"第四十秒有口哨。是何伯吧？他给我留了言，说我们可以播，也可以单独寄给他女儿。"],
				[id,"我平时总剪掉杂音。今天我拿不准。你觉得呢？"]]
			else:
				lines=[[id,"母带留了一份在镇上。下次听见第一滴雨，镇上的人就知道那是他们自己的声音。"]]
		"rainwell":
			if log.done("microphone") and not log.done("rain_song"):
				event="rain_song"
				lines=[[id,"你把话筒放进水塔的检修孔。\n三滴，停一小会儿，再两滴。远处有人跟着节奏吹口哨。"],
				["ferryman","我女儿小时候拿个铁盆接雨，说是能存住夏天。\n这段你们留着吧，得空也带一份给她。"]]
			else:
				lines=[[id,"塔底的旧铁盆刻着一条鱼。雨水沿着鱼尾滴落。\n在这儿避一会儿雨，能很快暖和起来。"]]
		"yun":
			if not log.done("tea"):
				event="tea"
				lines=[[id,"喝一口。青的是茶叶，黑的是我今早烧坏的壶底。\n开玩笑的，这是灯果焙茶，不收你的钱。"],
				[id,"去弥雨星时帮我看看，东边水闸的夜光蕨还开不开。等到天黑再摘一簇，把叶尖给我就好。"]]
			elif not log.done("fig"):
				lines=[[id,"夜光蕨只在晚六点十五分到清晨五点半开。住一晚旅店，或者搭顶帐篷等天黑。"]]
			elif not log.done("kettle"):
				event="kettle"
				lines=[[id,"这种叶尖只要两片，第三片会苦。你把整片林子都带回来了？"],
				[id,"这是我的保温壶。装一口热饭，趁汤没凉就盖紧。\n往后你在野外吃饭，也能再暖和一点。"]]
			else:
				lines=[[id,"壶里泡的是什么？今天是秘密。要是猜得出来，我就换个名字再问一遍。"]]
		"ferryman":
			if not log.done("tide"):
				event="tide"
				lines=[[id,"十一……哎，你帮我数数，那边有几条？"],
				[id,"上回刮大风前还有十二条。你要下东头的水闸，帮我留个神。\n等水退了再下去。开锁就照船笛吹，高、低、中。"]]
			elif log.done("seed") and not log.done("uncle"):
				event="uncle"
				lines=[[id,"原来第十二条船沉在那儿了。它载的都是要送到天上的种子。"],
				[id,"我老念叨少了一条，原来是还没靠岸啊。\n谢谢你。我得把那张船名牌从抽屉里取出来了。"]]
			elif log.done("second_hand") and not log.done("ticket"):
				event="ticket"
				lines=[[id,"这张船票？是闺女当年自己拿铅笔描的，角上还咬了两个小牙印。"],
					["hero","您拿好。天穹里的那座钟，已经肯往前走了。"],
					[id,"那我也得给她补个票。盖今天的戳，让她带着自家的小家伙回船上坐坐。"]]
			elif log.answers.has("archive"):
				lines=[[id,"女儿说我还是吹错了最后一节。嘿，小丫头都快当船长了，还肯笑话我。"]]
			else:
				lines=[[id,"三音环，先高、再低、再中。\n和以前渡船回港打招呼的调子一样。"]]
		"sana":
			if not log.done("sana"):
				event="sana"
				lines=[[id,"别碰！我刚焊的。\n……你也来催电梯？还差个稳压器。"],
				[id,"水闸那台老闸蟹身上有稳压器。你可以拆了它，也可以依次拉开西北和东南两个制动阀。"],
				[id,"我更希望它能留下。每到汛期，它还会给小船让路。\n拿到稳压器来找我，别自己往上接。"]]
			elif log.done("guardian") and not log.done("beacon"):
				event="beacon"
				lines=[[id,"老家伙安静下来了？明早我带油去看看它。" if log.done("bypass") else "你把接口留得很完整。等我把它的腿焊回去，还能当牵引车。"],
				[id,"来，听这个声音。电压稳了。去南岸东头的电梯试机吧。\n白塔只认盖过灯塔七号章的船，先把那封信交给绫。"]]
			elif log.done("lift"):
				lines=[[id,"昨晚第一班电梯下来，全是空箱子。我数了，有四十个。\n下星期它们会装满灯果。"]]
			else:
				lines=[[id,log.town_step()+"。我在这儿等你。"]]
		"post":
			if not log.done("address"):
				event="address"
				lines=[[id,"我是第十三台自动邮员。请出示未送达件。\n……目的地不存在。将于三秒后退件。三，二，二，二。"],
				["hero","你是不是卡住了？"],
				[id,"我在等您申请复核。复核通过。\n旧邮戳来自零号观测站，它被注销了四十七年。已为您恢复一次特别投递。"],
				[id,"顺便问一句，那里的玻璃温室还在吗？\n活的种子或两枚灯果都可以启动育苗床。"]]
			elif log.done("reply") and not log.done("stamp"):
				event="stamp"
				lines=[[id,"投递完成。耗时三百年零四分。\n其中三分钟是我重复报数。请在回执单上隐去这部分。"]]
			else:
				lines=[[id,"零号观测站列入了星图。西侧的迟星号随时可以出发。\n谢谢您等待我的倒数。"]]
		"bench":
			if not log.done("soil"):
				event="soil"
				lines=[[id,"坐垫底下压着一包干灯果和半张报纸。\n“最后一班撤离船今日发出。请带走你的花。”"]]
			else:
				lines=[[id,"长椅有两道磨痕，窄的那道像猫爪。"]]
		"green":
			if log.done("garden"):
				lines=[[id,"那颗古种伸出了第一片船帆形的叶子。" if log.done("restored") else "两棵灯果幼苗的叶尖都朝着天线方向。"]]
			elif log.done("seed") or f.bag.fruit>=2:
				event="garden"
				lines=[[id,"你将潮下秘库的古种放进空槽。\n一颗颗小灯沿着玻璃穹顶亮起来。" if log.done("seed") else "你从背包里取出两枚灯果，剥下它们的种子，放进育苗床。"],
				["voice","“这里是零号。我们拆掉了最后一台发电机，只留下温室的电池。\n如果还有花开，就替我们给家里回个信吧。”"]]
			else:
				lines=[[id,"休眠模式。植入古种或两枚灯果，回收温室的剩余电力。\n访客请到西边的长椅下领取口粮。"]]
		"console":
			if log.done("reply"):
				lines=[[id,"信标向所有过往飞船重复一句话。‘我们还在等你。’" if log.answers.get("letter","family")=="public" else "收件状态已更新。\n迟星号旧呼号    /    已读。"]]
			elif not log.done("garden"):
				lines=[[id,"电力不足。备用电源接在玻璃温室里。"]]
			else:
				event="reply_choice"
				lines=[Story.LETTER,["hero","这里是迟星号。我们这边还有人在等船。\n你看，连你留下的花都赶上了。"]]
		"cache_vault":
			if not log.done("vault"):
				lines=[[id,"种箱扣着三枚音锁。去大厅中央，按渡船回港的顺序敲响它们。"]]
			elif not log.done("seed"):
				event="seed"
				lines=[[id,"一只青铜盒浮出水面。刻字是“第十二号渡船，零号观测站收”。"],
				["hero","种子还活着。得让何伯知道，他的船没白跑。\n咦，箱底的钥匙能打开东北角的石门。"]]
			else:
				lines=[[id,"三枚音锁已经解开，箱底积了一点清水。"]]
		"aya":
			if q.stage!=4: return false
			if log.done("reply") and not log.done("report"):
				event="report"
				lines=[[id,"你把迟星号的频道开到最大了吗？我刚才听见一整条航线的人在答‘收到’。" if log.answers.get("letter","family")=="public" else "只有我们这艘船接到了。那段旧呼号里，竟然还有你以前总吹错的那个音。"],
				["radio","“晚饭在锅里。记得替我留盏灯。”"],
				[id,"这是他每晚离港前录的回执。原来我们都带在身边，绕了这么远才把它听完。\n走吧，今天轮到我们等船了。"]]
			elif not log.done("gift"):
				event="gift"
				lines=[[id,"那封信的邮戳得去白塔中央站查。还有件私事，想麻烦你。"],
				[id,"我在做迟星号的模型。你养父偷偷把左舷的窗开大过一次，我想做得跟他那时候一样。\n下次去弥雨星，能替我翻翻泵站西侧的值班簿吗？"]]
			elif not log.done("model"):
				lines=[[id,"船图夹在泵站西侧的值班簿里。\n我总记得他说，窗开大一点，回家的人就能早一点看见光。"]]
			elif not log.done("lamp_walk"):
				event="lamp_walk"
				lines=[[id,"找着了！你看，窗边歪歪扭扭那个圆点，是你第一次拿烙铁留下的。"],
				["hero","你连这个也做出来了？"],
				[id,"嗯。做得很像吧。我试了整整七次。\n想陪你做的事有点多，一条船也装不下。"]]
			elif not log.answers.has("aya"):
				event="ask_aya"
				lines=[[id,"岑野。今天我想听听你的答案。\n以后下了夜班，还愿意跟我一起走吗？"]]
			elif not log.done("dinner"):
				lines=[[id,"快去找阿禾，今晚的两碗都算我的。"]]
			elif log.answers.aya=="love":
				lines=[[id,"袖子挽一下，我给你换块新的护腕。\n好了，另一只手留给我牵。"]]
			else:
				lines=[[id,"模型摆在驾驶室里了。\n下次我开船，换你去舷窗边数星星。"]]
		"intake_book":
			if log.done("intake_book"):
				lines=[[id,"盒盖上那一小块已经擦干净了。底下刻着一个歪歪扭扭的「禾」字。"]]
			else:
				event="intake_book"
				lines=[[id,"长椅上有个开着盖的铝饭盒，底下压了张送餐条。"],[id,"「夜班两份。老陈的不要葱。\n上星期的盒子麻烦还我，我店里就剩仨了。」"],["hero","这字我怎么在哪儿见过……"]]
			if q.shift.work==3 and q.shift.step==0:
				lines.append(["hero","纸透得能看见底下的木纹。垫一张干纸，轻轻蹭一下……字印上来了。"])
				if event!="intake_book":event="night_rubbing"
		"note":
			if log.done("gift") and not log.done("model"):
				event="model"
				lines=[[id,"书脊里掉出一张泛黄的草图。\n左舷窗，改大两寸。原因一栏写的是‘小孩够不着’。"]]
			else:
				lines=Story.talk(id,q)
				lines.append([id,"翻到背面是张航测图，往北是旧滤池，往南走能进芦湾。西边岔路去萤川林，渡船再往东是滴水镇。"])
		"ahe":
			if log.answers.has("aya") and not log.done("dinner"):
				event="dinner"
				lines=[[id,"绫订了两碗。蛋在你那一边，筷子在她那一边。\n好好吃，我去后厨待一会儿。"],
				["aya","我练了一路怎么开口，结果你先说了。\n咱们的第一次约会，居然连班都没换。" if log.answers.aya=="love" else "你果然还记得我不吃葱。\n那就一言为定，回去把副驾驶那张椅子也修修。你一个人坐倒是舒服。"]]
			else:
				lines=Story.talk(id,q)
				if q.lamp!="" and not log.done("late_meal") and log.done("intake_book"):
					lines.append([id,"你说滤池那只饭盒？我师父的。他走哪儿都爱往东西上刻我的名。"])
				event="pantry"
		"courier":
			if q.zone!="tower": return false
			if log.done("reply"):
				lines=[[id,"信到了。这次邮差比信晚到一步，没什么丢人的。"]]
			elif not log.done("dispatch"):
				event="dispatch"
				lines=[[id,"别看这座站每天有上万封信，没地址的都压在我桌上。\n喏，这一捆退件的邮戳全是一个地方。"],
				[id,"要是你能把那封三百年前的信送到，告诉我一声。我好把它们也寄出去。"]]
			else:
				lines=[[id,"拾叁在金色的柜台前。它数到二的时候，别催。"]]
		"eve":
			if log.done("garden_ledge") and not log.done("samples"):
				event="samples"
				lines=[[id,"你听见了？断崖上也有蛙声？我录了十年，一直以为是电流杂音。"],
				[id,"我要把这条写进新版图鉴。发现者的名字怎么写？\n……‘岑野和十二只树蛙’。好，就这么写。"]]
			elif g.ecology.fauna.total(q,true)==4 and not log.done("sightings"):
				event="sightings"
				lines=[[id,"我用十年写了一张表，证明它们没法住在同一条河边。你用一把扳手证明那张表错了。"],
					[id,"我把报告公开了，头一页就贴你的手记。这里，替你把衬里缝紧一点。穿上防雨衣，能多留住些热。"]]
			elif g.lens.count(q)==3 and not log.done("tidecoat"):
				event="tidecoat"
				lines=[[id,"这条焰尾鲤的尾巴缺了一个角。看，水母的伞里也映着它。"],
					["hero","第三张，那片鳐鱼的影子底下……它游到海里了？"],
					[id,"嗯。大家都说水闸截断了洄游的路。明年春天，我想带镇上的孩子去接它们。"],
					[id,"这件内衬给你。仿的是鳐鱼振鳍时的水纹。\n精准格挡能驱散身边的弹幕，还能让你暖和一点。"]]
			elif log.done("tidecoat") and not log.done("samples") and not log.done("garden_ledge"):
				lines=[[id,"孩子们给那条小鱼取名叫缺角。船厂的师傅连欢迎它的旗子都做好了。\n你去萤川林的话，记得看看观测箱里的留言。"]]
			elif log.done("samples") and not log.done("sightings"):
				lines=[[id,"图鉴还缺几页。去找青苇螈、背晶獭和金翅夜蝶。\n按 O 翻开手记，走近按 E 观察。"]]
			elif log.done("samples"):
				lines=[[id,"新图鉴已经印出来了。小铃第一次在书上看见熟人的名字，连翻了七遍。"]]
			else: return false
		"notice":
			lines=[[id,"西行    /    云笙的茶摊、星灯小剧场、夜航电台\n东行    /    阿禾的面摊、七号泊位、迟星号"],
				[id,"按 V 打开本区地图，查看每个人的位置。\n按 Tab 翻阅委托与线索。"]]
		_:
			return false
	g._dialog(lines,event)
	return true


const REWARDS={
	"tidecoat":["潮纹内衬已装好    /    精准格挡清弹并回复 18 点体温",{"plate":2,"core":1}],
	"samples":["蛙声从哪里来    /    收到伊芙赠送的科考物资",{"glass":1,"coin":12}],
	"baili":["白梨的提示    /    月亮在先，星星在后",{}],
	"lizi":["栗子的提示    /    翅膀压轴",{}],
	"radio":["夜航频率    /    向知夏借话筒",{}],
	"microphone":["获得防水话筒    /    去滴水镇的水塔录音",{}],
	"rain_song":["录到了雨声    /    回港交给知夏",{}],
	"air":["夜航频率    /    收到听众寄来的谢礼",{"coin":12,"cell":2}],
	"tea":["一壶焙茶    /    入夜后，采一簇夜光蕨",{"meal":1}],
	"kettle":["获得保温壶    /    热饭额外恢复 20 点体温",{"meal":2}],
	"tide":["记下船笛    /    高、低、中",{}],
	"uncle":["第十二条船    /    获得何伯珍藏的回声晶",{"glass":1}],
	"sana":["闸蟹与修理工    /    收到一份工具包",{"alloy":2,"cell":1}],
	"beacon":["稳压器已修复    /    去镇东试机",{"coin":8}],
	"address":["零号观测站已录入航线    /    前往西侧泊位",{}],
	"stamp":["特别投递    /    收到了拾叁的纪念邮票",{"coin":10}],
	"soil":["长椅下的口粮    /    灯果 × 2",{"fruit":2}],
	"garden":["温室已恢复    /    东面的发报塔可以使用了",{}],
	"sightings":["一河之隔    /    防雨衬层保温效果提升",{"coin":26,"meal":2}],
	"ticket":["窗台以下的乘客    /    收到何伯的谢礼",{"coin":20,"meal":2}],
	"second_hand":["窗台以下的乘客    /    取回一张旧船票",{"glass":1}],
	"seed":["第十二条船    /    找到了古种和一箱物资",{"glass":2,"coin":12,"cell":2}],
	"report":["第一章完成    /    获得迟星号的旧呼号",{"coin":25}],
	"gift":["迟星号模型    /    去泵站西边查看值班簿",{}],
	"model":["获得一张旧船图    /    回去找绫",{}],
	"lamp_walk":["舷窗边的约定    /    再听听绫的想法",{}],
	"dinner":["两碗夜宵    /    生命、饱腹和体温已经恢复",{"meal":2}],
	"dispatch":["一捆旧退件    /    邮差蓝桥托你问一声平安",{"coin":4}]
}

static func after(g,event:String) -> bool:
	var q=g.journey
	var log=q.log
	var f=q.field
	if event=="airtime":
		g.menu.subject="airtime"
		g.menu.tip=""
		g.menu.index=0
		g.panel="choice"
		return true
	if event in ["edit","ask_aya","ask_xiaoye","reply_choice"]:
		g.menu.subject={"edit":"archive","ask_aya":"aya","ask_xiaoye":"xiaoye","reply_choice":"letter"}[event]
		g.menu.index=1 if g.menu.subject in log.PARTNERS else 0
		g.panel="choice"
		return true
	if event=="intake_book":
		log.mark("intake_book")
		g.gigs.mark(g,3)
		q.save()
	if event=="pantry":
		g.audio.foley("bowl",.91,-14.)
		if q.lamp!="":
			log.mark("late_meal")
			if q.zone=="port":g.Site.Quay.clear_supper(g.site)
		var packed:int=maxi(0,2-f.bag.meal)
		g.health=f.max_hp()
		f.heat=100.
		f.food=100.
		f.bag.meal=maxi(2,f.bag.meal)
		g._note("吃饱了。阿禾又给你装了%d份热饭。"%packed if packed>0 else "吃饱了，身上也暖和了。")
		q.save()
	if event not in REWARDS or log.done(event): return false
	if event=="garden":
		if log.done("seed"):
			log.mark("restored")
		elif f.bag.fruit>=2:
			f.bag.fruit-=2
		else:
			return false
	if event in ["tea","dinner"]:
		f.heat=100.
		f.food=100.
		g.health=f.max_hp()
	log.mark(event)
	f.give(REWARDS[event][1])
	if event in ["garden","seed"]:
		g.refresh_scenery()
	if event=="air":
		g.audio.chime("studio")
		g.show_time=7.
	else:
		g.audio.chime("found")
	g._note(REWARDS[event][0])
	q.save()
	return false


static func confirm(g,key:String,index:int) -> void:
	if key=="airtime":
		g.gigs.Air.choose(g,index)
		return
	var q=g.journey
	var log=q.log
	var values: Array={"memory":["signed","sealed"],"letter":["public","family"],"archive":["raw","quiet"]}.get(key,["love","friend"])
	if not log.choose(key,values[index]):
		g.menu.tip="已经有恋人了。可以选择成为搭档。"
		return
	var lines := []
	match key:
		"memory":
			log.mark("stored")
			q.field.give({"cell":3,"glass":1})
			lines=[["lumi","这是我第一次用自己的名字签字。那个叫露弥的人，今天决定留下。" if index==0 else "我会一户一户地寄。原来投递的路，也可以这么长。"],
				["lumi","请你去零号站东侧，打开观测廊桥。你养父来过。我的频道也接通了，以后你可以按 R 找我。"]]
		"aya":
			lines=[["aya","那就说定了。今晚的第一站，我想和你去吃碗面。" if index==0 else "好。搭档的第一条规矩，谁晚到谁请客。快走，去阿禾那儿！"]]
		"xiaoye":
			lines=[["xiaoye","好呀。这一段我想自己留着，谁也不给听。" if index==0 else "这回不怕冷场了。给，你的那副耳机我早就备好了。"]]
		"archive":
			lines=[["zhixia","好，把那一声口哨留在第四十秒。节目交给小夜吧。" if index==0 else "口哨我会单独寄回去。现在把这段干净的雨交给小夜吧。"]]
		"letter":
			log.mark("reply")
			lines=[["speaker","一个又一个陌生的呼号亮了起来。有人在很远的地方为你开了一盏灯。" if index==0 else "一串熟悉的旧呼号在整个频道里单独亮起。你等了很久，才舍得松开按钮。"],
				["hero","该回灯塔七号了。绫还在等这封回信。"]]
	q.save()
	g.audio.chime("found")
	g._dialog(lines,"choice_complete")

