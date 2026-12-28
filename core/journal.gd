extends RefCounted
## Log rows contain the next visible step and optional on-site track target.
const Story=preload("res://core/story.gd")
const Atlas=preload("res://core/atlas.gd")
static func entries(g)->Array:
	var q=g.journey
	var log=q.log
	var encore=g.Encore
	var signal_target:String="aya"
	if q.zone=="port" and q.stage in [1,2]: signal_target="ship"
	if q.zone=="pump": signal_target=["","wreck","bridge","ship","ship"][q.stage]
	if q.zone=="dam":signal_target="to_town"
	if q.zone=="haven":signal_target="to_pump"
	if q.zone=="forest":signal_target="forest_pump"
	if q.zone=="ridge": signal_target="from_ridge"
	if q.zone=="vault":signal_target="exit"
	var current:String=[
		"夜班泊位  /  找面摊旁的绫领一把扳手",
		"弥雨星  /  打开泵站东岸渡船的应急箱",
		"泵站  /  在桥头或高台安放唯一的灯芯",
		"灯塔七号  /  找绫交付旧信",
		"乔音赶上了面摊的夜宵" if q.lamp=="roof" else "折叠桥从此常开，乔音已报平安"
	][q.stage]
	var second: String="post" if not log.done("address") else ("green" if not log.done("garden") else "console")
	if log.done("reply"): second="aya"
	if second not in g.poi: second="ship"
	var tea:String="先去星灯小剧场东侧的茶摊找云笙"
	if log.done("tea"): tea="夜晚采集一簇夜光蕨，带给云笙"
	if log.done("fig"): tea="把蕨叶带回灯塔七号的茶摊"
	if log.done("kettle"): tea="保温壶让热饭能多恢复 20 点体温"
	var clues:String="泵站东北和南侧各有一条路。北边有会冲撞的巡检机，南边会定时泄洪。"
	if q.stage==4: clues="装灯位置和当晚的回忆已经记入航海日志。"
	var pillar:String="低潮进秘库，听何伯讲一讲回港船笛"
	if log.done("tide"): pillar="按高、低、中三声船笛的顺序敲响音柱"
	if log.done("vault"): pillar="打开大厅东边的古种箱"
	if log.done("seed"): pillar="回滴水镇，告诉何伯船的下落"
	if log.done("uncle"): pillar="第十二条渡船的名牌已经挂回来了"
	var eco:String="从泵站北栈道进林，查看南岸的观测箱"
	var eco_target:String="survey"
	if log.done("survey"):
		eco="过河修水车，带上废合金 × 2、电池 × 1"
		eco_target="wheel"
	if log.done("wheel"):
		eco="在林子西北的老树下找树蛙"
		eco_target="roost"
	if log.done("roost"):
		eco="去东北断崖修好信号塔，把云苔种进花圃"
		eco_target="sprout" if log.done("ruin") else "ruin"
	if log.done("garden_ledge"):
		eco="回到灯塔七号，向伊芙分享观测记录"
		eco_target="eve"
	if log.done("samples"): eco="伊芙把你的名字写进了野外图鉴"
	var stage_target:String="stage" if log.done("baili") and log.done("lizi") else ("lizi" if log.done("baili") else "baili")
	var radio_target:String="xiaoye"
	if log.done("radio") and not log.answers.has("archive"):
		radio_target="rainwell" if log.done("microphone") and not log.done("rain_song") else "zhixia"
	var terra:String="sana"
	if log.done("sana") and not log.done("guardian"): terra="to_dam" if q.zone!="dam" else ("brake2" if log.done("brake1") else "brake1")
	if log.done("beacon"): terra="lift"
	var aya_target:String="aya"
	if log.done("gift") and not log.done("model"): aya_target="note"
	if log.answers.has("aya") and not log.done("dinner"): aya_target="ahe"
	var guide:Array=g.accord.step(q)
	return [
		["灯塔七号",q.stage==4,current,clues,signal_target],
		["三百年的回信",log.done("report"),log.next_step() if q.stage==4 else "交付旧信后，白塔的邮路会开放","白塔中央站的邮务员能辨认旧邮戳。零号站空无一人，长椅下还存着最后一班撤离船留下的口粮。",second],
		["闸蟹与修理工",log.done("lift"),log.town_step(),"从泵站东口去滴水镇，沿楼梯过渠。东边的水闸有两只制动阀，西北一只，东南一只。",terra],
		["第十二条船",log.done("uncle"),pillar,"入口在沉钟水闸南侧的格栅下。可以在入口等到退潮。探洞灯能照出音柱下方的刻记。","ferryman" if q.zone=="haven" else ("hatch" if q.zone=="dam" else ("cache_vault" if log.done("vault") else "tone_high"))],
		["蛙声从哪里来",log.done("samples"),eco,"林子西南通往泵站，东南通往镇上。木桥跨河，修好水车后中央的踏板也会通电。",eco_target],
		["谁把夜色带回来",log.done("show"),log.theatre_step(),"从面摊一直向左走。星灯剧场的舞台可以走上去，演出以后也能重新点灯。",stage_target],
		["夜航频率",log.answers.has("xiaoye"),log.audio_step() if not log.answers.has("xiaoye") else "录音归档，夜航频率重新开播","从剧场和面摊之间的楼梯上去，小夜和知夏都在电台。雨水塔在滴水镇右侧的楼梯上方。",radio_target],
		["舷窗的尺寸",log.done("dinner"),log.mechanic_step(),"交信之后，绫还有件私事想拜托你。值班簿在弥雨星泵站西边、迟星号以东。",aya_target],
		["夜色泡的茶",log.done("kettle"),tea,"入夜后，到泵站北栈道、林间河岸或滴水镇北部采摘。白天只剩下闭合的花苞。","yun"],
		["纸船也能航行",q.boat==3,["去找灯塔七号楼上观景廊的小铃","请戴星星帽子的苏遥画张图","把星图带回给小铃","你得到了一颗纸星星"][q.boat],"小铃把纸船挂在观景廊东头的小小星系上了。去拧一下发条。" if q.boat==3 else "小铃要做一艘不怕迷路的纸船。","su" if q.boat==1 else "lin"],
		["兔子船长",q.rocket==3,["去找灯塔七号楼上观景廊的阿棠","向飞船旁的棉棉借一位船长","把画像交给阿棠","你得到了一枚玩具火箭徽章"][q.rocket],"兔子船长已经上岗。上观景廊，在阿棠旁边转一转小小星系。" if q.rocket==3 else "阿棠的玩具火箭缺一位宇航员。","mian" if q.rocket==1 else "tang"],
		["螺帽的宇航包",log.done("cat_trip"),"洄游号的烤鱼铺给螺帽留了小鱼干" if not log.done("snack") else "回到灯塔七号，摸过螺帽后按 P 邀请同行","同行时按 P 可以让螺帽回港。它会提醒你留意附近的资源。","cat" if q.zone=="port" else "fish"],
		["十二盏灯",log.done("farewell"),encore.chapter(q),"第二章。交回旧信后，程岚站长想在沉钟水闸为一队船开路。守住调度灯，接船回港。","captain" if q.zone=="port" else "dispatch_panel"],
		["空白歌词本",log.done("recital"),"去洄游号找黛拉" if not log.done("songbook") else ("回港曲已唱响" if log.done("recital") else "问何伯船笛的调子，帮小夜完成广播，再找黛拉"),"洄游号是一艘会移动的夜市。首航结束后在航线图里选它。","singer" if q.zone=="ark" else ("ferryman" if q.zone=="haven" else "xiaoye")],
		["米娅的赌约",log.done("race"),"洄游号上找米娅领取喷口" if log.done("courier_run") else "亲自驾驶，在单次航行穿过至少四个金环","飞船前按 E，选择目的地后按 F。W 和 S 调整高度，空格打开护盾。","mia" if q.zone=="ark" else "ship"],
		["慢了三百年",log.done("watch"),"到洄游号找时枝，带上潮下秘库的三声音纹","钟表匠时枝正调查一块能预测天气的船钟。她出港后就去了洄游号。","clock" if q.zone!="vault" else "basin"],
		["夜市合照",log.done("date"),"到鲸背夜市的东侧观景座赴约" if log.done("tea_party") else "确认恋爱关系后，再去茶摊找云笙","绫需要完成两碗夜宵。小夜需要播完节目。只有恋人可以参加这段可选插曲。","lookout" if q.zone=="ark" else "yun"],
		["一河之隔",log.done("sightings"),"记录四种野生动物，回去找伊芙    ·    %d / 4"%g.ecology.fauna.total(q,true),"按 O 翻手记。修复水车后到南岸找青苇螈，闸蟹停机后寻找背晶獭。断崖开花后的夜里会有金翅夜蝶。",g.ecology.fauna.next(q)],
		["窗台以下的乘客",log.done("ticket"),"从潮下秘库东北门进入停摆天穹" if not log.done("oracle") else ("把旧船票交给滴水镇的何伯" if log.done("second_hand") else "查看守望者身下的钟心"),"守望者会预判你的落脚点。可以击败它，也可以按月、日、星的顺序拨动钟盘。回潮可清除身边的飞弹。","ferryman" if log.done("second_hand") else ("inner" if q.zone!="sanctum" else g.encounters.keeper.target(g))],
		["营火的方向",log.done("homeland"),g.Site.Frontier.objective(q),"从南滩东南角或云轨断崖进入风息原。西桥常开。井架边能开采辉铜矿，北岸夜里可收获更多孢子。",g.Site.Frontier.start(g)],
		["新桥，旧河",log.done("planks"),"在风息原东桥任一端安装三块合金和两份树脂","两岸的树脂能加固旧索，带上材料走到桥头就能开始修复。","wild_boards"],
		["沿途捎件",q.freight.total>0,"货运台已完成 %d 单"%q.freight.total,"按 L 选择要捎带的货物。带齐物资再去指定区域找收件人。明晨可以再接同一单。","board"],
		["存信人",log.done("stored"),"露弥已经自己写了落款" if log.done("stored") else guide[2],"把回信交给绫，回到白塔邮务大厅。东南长椅上压着一叠未投递档案，其中一份写着你家的呼号。",guide[1]],
		["第十七艘船",log.done("ring_trust"),"把拓印给塞琳" if log.done("signatures") else ("查看滴水镇北岸的寄宿簿" if log.done("writ") else "在长夏号拜访露弥、塞琳"),"她知道第十七艘船是怎样离开的。她想知道的，是那些人怎样到达。","arrival_book" if log.done("writ") and not log.done("signatures") else "selene"],
		["两双碗筷",log.done("table_for_two"),"把面送去长夏号" if log.done("takeaway") else ("灯塔七号面摊前长椅上的旧食盒" if log.done("empty_bowl") else "去长夏号柑橘摊前找莱恩"),"锅里有两个人的份。另一副筷子，从来都没有用过。","spare_bowl" if log.done("empty_bowl") and not log.done("takeaway") else "rian"],
		["湖畔三号室",log.done("ring_home"),"在房里邀朋友喝汽水" if log.done("room") else "长夏号东侧，租下橘子树旁的房间","可更换摆设、留影、等天亮。露弥的记忆归还后也能和她一起过个下午。","apartment"],
		["星门的去向",log.done("return_beacon"),guide[2],"存信人交出旧格式后，去零号站东侧上廊桥。帮过的聚落会捎来自己的意见，协议将改变接驳航班或投递方式。",guide[1]],
		["写给岑野的信",log.done("final_post"),"去长夏号湖畔三号室翻看信箱" if log.done("return_beacon") else "签署星门公约后将有一封回信","每一种公约，都有不同的回执。","apartment"],
		g.lens.entry(q)
	]

