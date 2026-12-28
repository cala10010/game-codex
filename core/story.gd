extends RefCounted
const Quest = preload("res://core/journey.gd")
const NAME = {
	"chapel":"归航礼拜堂",
	"night_board":"夜班值班簿","receiver":"泊位短波机","quay_scope":"观景望远镜","star_model":"小小星系",
	"shore_radio":"长椅上的收音机","river_hut":"芦湾小屋","river_stove":"芦湾暖炉","rain_tank":"雨水罐","steps_garden":"东岸温室",
	"intake_book":"长椅上的饭盒","intercom":"乔音 · 短波","kitchen":"面摊",
	"scope_pump":"西岸水下相机","scope_forest":"林溪水下相机","scope_bank":"南滩水下相机",
	"lumi":"露弥","selene":"塞琳","rian":"莱恩","father":"岑师傅的录音",
	"ledger":"未投递档案","apartment":"湖畔三号室","lake_soda":"柑橘摊","sun_pool":"折光池","lobby":"航段牌",
	"gate_link":"观测廊桥","return_zero":"零号观测站","scope":"深空望远镜","ballot":"星门调度盘","switchboard":"引航台",
	"arrival_book":"滴水镇寄宿簿","spare_bowl":"旧食盒","orange":"柑橘树","gate_harbor":"公共驳船","glass_note":"房间信箱",
	"wild_cache":"队长的工具箱","back_bank":"南滩营地","to_wild":"风息原","ridge_wild":"风息原","to_ridge_path":"云轨断崖",
	"derrick":"废井架","farm_lab":"旧温室","wild_post":"气象塔","wild_boards":"东桥南端","north_boards":"东桥北端",
	"wild_home":"旧营火","buried":"地下厨房","nest":"荒台诱导器",
	"otter":"背晶獭","axolotl":"青苇螈","goldwing":"金翅夜蝶",
	"inner":"停摆天穹","reverse":"潮下秘库","moon_dial":"月盘","sun_dial":"日盘","star_dial":"星盘","heart":"第十二号钟心",
	"repair":"调度信标",
	"kit":"物资箱","patrol":"值守台","back_town":"滴水镇","to_bank":"南滩营地",
	"fish":"鲸尾烤鱼铺","trader":"航图商店","board":"货运台","lookout":"观景座","dispatch_panel":"船队调度台",
	"to_forest":"萤川林","forest_pump":"泵站遗址","forest_town":"滴水镇","town_forest":"萤川林",
	"wheel":"旧水车","survey":"观测箱","roost":"树蛙巢","to_ridge":"云轨断崖","from_ridge":"萤川林",
	"ruin":"信号塔","sprout":"云顶花圃","tone_high":"东音柱 · 高","tone_low":"西音柱 · 低",
	"baili":"白梨","lizi":"栗子","xiaoye":"小夜","yun":"云笙","zhixia":"知夏",
	"ferryman":"何伯","sana":"萨娜","post":"拾叁",
	"stage":"星灯小剧场","notice":"站内路牌","to_pump":"泵站西道","to_haven":"滴水镇",
	"to_town":"返回滴水镇","to_dam":"沉钟水闸","lift":"轨道电梯","downlift":"地表电梯",
	"rainwell":"雨水塔","supply":"镇上旅店","camp":"开拓营地","hatch":"潮下秘库",
	"brake1":"西制动阀","brake2":"东制动阀","exit":"水闸出口","basin":"三音环",
	"cache_vault":"古种箱","vendor":"邮局供货处","green":"玻璃温室","console":"发报塔","bench":"旧长椅",
	"voice":"值班录音","heroine":"夜班电台","valve":"水闸面板","speaker":"旧广播",
	"tang": "阿棠",
	"mian": "棉棉",
	"clock": "时枝",
	"eve": "伊芙",
	"lin": "小铃",
	"su": "苏遥",
	"captain": "程岚站长",
	"mia": "米娅",
	"courier": "蓝桥",
	"singer": "黛拉",
	"aya": "星野绫",
	"ahe": "阿禾",
	"pilot": "乔音",
	"cat": "螺帽",
	"hero": "岑野",
	"radio": "未送达的信",
	"ship": "迟星号",
	"wreck": "旧渡船的应急箱",
	"roof": "高台雾灯",
	"bridge": "桥头绞盘",
	"note": "泵站值班簿"
}
const ACTIONS = {
	"chapel":"进入",
	"night_board":"翻阅","receiver":"收听","quay_scope":"观测","star_model":"查看",
	"shore_radio":"播放","river_hut":"休息","river_stove":"查看","rain_tank":"接水","steps_garden":"照料",
	"intake_book":"查看",
	"scope_pump":"拍摄","scope_forest":"拍摄","scope_bank":"拍摄",
	"ledger":"查阅","apartment":"拜访","lake_soda":"光顾","sun_pool":"调整","lobby":"查看","gate_link":"通往",
	"scope":"观测","ballot":"查看","switchboard":"操作","arrival_book":"查看","spare_bowl":"检查","orange":"采摘","gate_harbor":"乘坐",
	"wild_cache":"打开","derrick":"检修","farm_lab":"育苗","wild_post":"供电","wild_boards":"修复","north_boards":"修复",
	"wild_home":"查看","buried":"调查","nest":"调试",
	"otter":"观察","axolotl":"观察","goldwing":"观察",
	"inner":"进入","reverse":"返回","moon_dial":"转动","sun_dial":"转动","star_dial":"转动","heart":"聆听",
	"repair":"修补",
	"kit":"查看","patrol":"启动",
	"fish":"探访","trader":"交易","board":"查看","lookout":"入座","dispatch_panel":"检查",
	"stage":"打灯","notice":"阅读","rainwell":"倾听","supply":"入住","camp":"建设","brake1":"制动",
	"brake2":"制动","basin":"敲响","tone_high":"敲响","tone_low":"敲响","vendor":"交易",
	"cache_vault":"打开","green":"查看","console":"使用","bench":"坐下","roost":"观察",
	"wheel":"检修","survey":"打开","ruin":"调查","sprout":"培育",
	"aya": "交谈",
	"ahe": "夜宵",
	"pilot": "交谈",
	"cat": "摸摸",
	"ship": "登船",
	"wreck": "打捞",
	"roof": "查看",
	"bridge": "查看",
	"note": "阅读"
}
const INTRO = [
	["aya", "岑野，帮我按着这根线。……对，就这儿。"],
	["intercom", "七号？总算通了。泵站这边，雾都糊到舷窗上了。\n哎，我怎么听见阿禾在敲锅？"],
	["hero", "他给你卧了个蛋。"],
	["intercom", "快捞出来！找不着落脚的地方，我得绕去邻港了。"],
	["aya", "等一下，东岸那艘旧渡船上还有枚灯芯。\n岑野，开迟星号去一趟？扳手给你，别又拿牙咬。"],
	["intercom", "要是桥那头还有人等着过河，你先顾他们。\n……还有，面上别放葱。"]
]
const CHILD = [["aya", "你还记得小时候那条纸船吗？我把走廊里的灯拆了，安在船头上。"], ["hero", "记得。我爸半夜起来上厕所，撞门上了。"]]
const LETTER = ["radio", "“灯塔七号，听见请回答。你们那边……还有人在等船吗？”"]
const CLOSING = ["aya", "这封信在星门里等了三百年。收信人写的，是你养父那艘船的呼号。"]


static func talk(who: String, q: Quest) -> Array:
	match who:
		"lin","su","tang","mian":
			return preload("res://core/paper.gd").talk(who,q)
		"clock":
			return [
				[who, "有人从白塔寄来一只停摆了三百年的表。奇怪的是，我每晚都能听见里面传出一声船笛。"],
				[who, "这可是我开店第八年，头一回遇到这种事。你要是找到什么线索，就来我的钟表铺。"]
			]
		"eve":
			return [[who, "温室里的花开了。你知道吗？那株花在弥雨星只朝着旧航标生长。"], [who, "等我整理完十年的观测笔记，想跟你们去看看那座泵站。"]]
		"captain":
			return [[who, "我接管这座站的时候，夜班只有两个人。现在每次有人晚归，要多泡七杯咖啡。"]]
		"mia":
			return [[who, "一枚灯芯就能让你忙成这样？下次让姐姐带路。先说好，赏金对半分。"]]
		"courier":
			return [[who, "你那台老接收器还活着啊？我从白塔捎来一张修理单，收件日期居然比咱俩都老。"]]
		"singer":
			return [[who, "今晚点歌的人给了我三声船笛。听着像一首摇篮曲，你也听过吗？"]]
		"aya":
			if q.stage == Quest.Stage.PORT:
				return INTRO
			if q.stage == Quest.Stage.LIT:
				var d: Array = []
				if not q.memory:
					d.append_array(CHILD)
				if q.lamp == "roof":
					d.append_array([["aya", "雾灯一亮，乔音就找着了跑道。她跑进来第一句，你猜是什么？"],["hero","蛋还在吗？"],["aya","一字不差。"]])
				else:
					d.append(["aya", "何伯那车菜过了桥，给面摊卸了两筐葱。\n乔音从邻港打来三回，叫我看着阿禾，别往她碗里放。"])
				d.append_array([["aya", "把旧船的核心给我。这个插头……刚好。\n嘘。里面有个人在说话。"], LETTER, CLOSING])
				return d
			if q.stage == Quest.Stage.HOME:
				return [["aya", "你想再听一遍？我一直给你存着呢。"], LETTER]
			if q.stage == Quest.Stage.SALVAGED:
				return [["aya","灯芯还在你兜里呢。何伯等着过桥，乔音还在兜圈子。"],["hero","知道了。我回泵站一趟。"]]
			if not q.memory:
				return CHILD
			return [["aya", "还没走？记着，渡船的箱扣上有道白线。对准了再拧。"]]
		"ahe":
			if q.log.done("late_meal") and q.lamp!="":
				if q.field.bag.meal<2:return [[who,"饭盒放这儿。盖子呢？我得给你扣紧了。"]]
				if q.log.done("intake_book"):return [[who,"滤池那只铝饭盒还在啊？我师父当年在那儿送过饭。"]]
				return [[who,"上回装汤那个盒子还漏吗？我换了圈胶皮。"]]
			if q.lamp=="roof":
				return [["kitchen","乔音把碗往外推了推。"],["pilot","我说了不要葱。"],[who,"那是我的。你那碗在锅里。"],["pilot","那你怎么不吃？"],[who,"你坐我凳子上了。"]]
			if q.lamp=="bridge":
				return [["kitchen","阿禾划掉饭盒上的日期，提笔又停了。"],["hero","写错了？"],[who,"写今天吧，她明早回来嫌不新鲜。写明天吧，像我会算命。"],["intercom","我可听得见啊。写明天，别放葱。"]]
			if q.pet:return [[who,"螺帽刚来过。它吃过了，别听它瞎叫。"]]
			return [[who,"要吃面吗？坐这边吧。那张凳子给乔音留的。"]]
		"pilot":
			if q.log.done("late_meal"):return [[who,"我刚刚都吃完半碗了，才想起来手套还戴着。"]]
			return [[who,"你那盏灯，我差点错过去了。\n正低头算剩下的油够不够飞到隔壁呢。"]]
		"wreck":
			return [
				["wreck", "旧渡船的末班记录　　　　十一月七日，雨。\n“那封信没寄出去。我把它塞进了星门核心，下一班捎走吧。”"],
				["hero", "绫，箱子底下有个旧核心。上头刻了个七。\n那个七也缺个角，跟咱们船上的一样。"],
				["aya", "……带回来给我看看。灯芯还在吗？"],
				["hero", "在。可绞盘和雾灯都缺灯芯。\n乔音，你还能等多久？"],
				["intercom", "刚绕了一圈，何伯的菜车还在桥头呢。\n你看着办。我这点油……飞去邻港倒是够。"]
			]
		"note":
			return [["note", "交班记事　　北边两架木梯能绕去旧滤池。\n要抄近道，见红线就往旁边躲。南渠一响铃就别下去，上回冲走了两双靴子。"]]
	return []
