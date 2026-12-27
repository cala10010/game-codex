extends RefCounted
const Quest = preload("res://core/journey.gd")
const NAME = {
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
	"wreck": "旧舰记录",
	"roof": "屋顶天线",
	"bridge": "断桥桥头",
	"note": "泵站值班簿"
}
const ACTIONS = {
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
	["aya", "脚挪一下。"],
	["hero", "踩着你了？"],
	["aya", "压着我头发了。\n……先别走，刚才这段你听听。"],
	["intercom", "七号，七号。看不见港灯，我在泵站上头绕第三圈了。\n还有，谁帮我跟阿禾说一声？面先别下。"],
	["aya", "乔音的油撑不了多久。你开迟星号下去一趟吧。\n泵站东头有艘旧舰，拆个灯芯给她引路。拿着，扳手。"]
]
const CHILD = [["aya", "你还记得小时候那条纸船吗？我把走廊里的灯拆了，安在船头上。"], ["hero", "记得。我爸半夜起来上厕所，撞门上了。"]]
const LETTER = ["radio", "“灯塔七号，听见请回答。你们那边……还有人在等船吗？”"]
const CLOSING = ["aya", "这封信在星门里等了三百年。收信人写的，是你养父那艘船的呼号。"]


static func talk(who: String, q: Quest) -> Array:
	match who:
		"tang":
			return [
				[
					who,
					[
						"倒数第三、第二、第一……等等，火箭缺一位船长！你能问问飞船边的棉棉，她的兔子愿不愿意来吗？",
						"棉棉戴着红帽子。要是兔子船长愿意，副驾驶可以让给你！",
						"这个大小刚好贴在舷窗上！这枚火箭徽章送你。三，二，一，点火！",
						"船长报告，月球上没有胡萝卜。我们把目的地换成了食堂。"
					][q.rocket]
				]
			]
		"mian":
			if q.rocket == 1:
				return [[who, "它有一点怕高。这样吧，我画张它的画像带上去，它就能从这里看着自己的火箭啦。"]]
			if q.rocket == 3:
				return [[who, "阿棠每到一颗星，就给我发一张画。兔子船长的旅行日记，都快装订成书了。"]]
			return [[who, "嘘，兔子船长刚下夜班。它说今天的星星太亮了，想借我的帽子睡一会儿。"]]
		"clock":
			return [
				[who, "有人从白塔寄来一只停摆了三百年的表。奇怪的是，我每晚都能听见里面传出一声船笛。"],
				[who, "这可是我开店第八年，头一回遇到这种事。你要是找到什么线索，就来我的钟表铺。"]
			]
		"eve":
			return [[who, "温室里的花开了。你知道吗？那株花在弥雨星只朝着旧航标生长。"], [who, "等我整理完十年的观测笔记，想跟你们去看看那座泵站。"]]
		"lin":
			return [
				[
					who,
					[
						"大哥哥，我的纸船没有星图。你能请旁边戴星星帽子的苏遥姐姐，帮我画一张吗？",
						"苏遥姐姐说她画的星星，就算沾到水也不会掉色。",
						"哇，她把站里的每一盏灯都画上了！这颗纸星星送给你。",
						"我的纸船叫小小迟星号。等它长大，就跟你们一起出航！"
					][q.boat]
				]
			]
		"su":
			if q.boat == 1:
				return [[who, "把船帆展开一点。这里是家，这里是弥雨星，中间那颗金色星星代表你。好了，拿给小铃看吧。"]]
			return [[who, "我在数还亮着的星门。等我从观测学校毕业，就能亲自去核对啦。"]]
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
					d.append(["aya", "乔音落地了。你听，隔老远我都能听见她点菜。"])
				else:
					d.append(["aya", "乔音在邻港，刚才借了人家的电台报平安。\n桥开了，镇上的人总算不用趟水了。"])
				d.append_array([["aya", "给我看看你带回来的核心。等一下……它还在收信。"], LETTER, CLOSING])
				return d
			if q.stage == Quest.Stage.HOME:
				return [["aya", "你想再听一遍？我一直给你存着呢。"], LETTER]
			if not q.memory:
				return CHILD
			return [["aya", "扳手？你摸摸左边口袋。"]]
		"ahe":
			if q.log.done("late_meal") and q.lamp!="":
				if q.field.bag.meal<2:return [[who,"饭盒放这儿。盖子呢？我得给你扣紧了。"]]
				if q.log.done("intake_book"):return [[who,"滤池那只铝饭盒还在啊？我师父当年在那儿送过饭。"]]
				return [[who,"上回装汤那个盒子还漏吗？我换了圈胶皮。"]]
			if q.lamp=="roof":
				return [["kitchen","乔音把碗往外推了推。"],["pilot","我说了不要葱。"],[who,"那是我的。你那碗在锅里。"],["pilot","那你怎么不吃？"],[who,"你坐我凳子上了。"]]
			if q.lamp=="bridge":
				return [["kitchen","阿禾在盒盖上贴了张纸，又撕下来。"],["hero","写错了？"],[who,"明早乔音回来，看见写着昨晚，又嫌不新鲜。"],["intercom","阿禾？我在邻港。明早那碗别放葱啊。"]]
			if q.pet:return [[who,"螺帽刚来过。它吃过了，别听它瞎叫。"]]
			return [[who,"要吃面吗？坐这边吧。那张凳子给乔音留的。"]]
		"pilot":
			if q.log.done("late_meal"):return [[who,"我刚刚都吃完半碗了，才想起来手套还戴着。"]]
			return [[who,"你那盏灯，我差点错过去了。\n正低头算剩下的油够不够飞到隔壁呢。"]]
		"wreck":
			return [
				["wreck", "最后一条值班记录 · 断航当夜\n“信没寄出去。把它留在核心里，等下一班船。”"],
				["hero", "取出了星门核心，还有一枚灯芯、两块合金。\n桥头和高台都有支架，材料只够做一盏引航灯。"]
			]
		"note":
			return [["note", "交班记事　　北边两架木梯能绕去旧滤池。\n要抄近道，见红线就往旁边躲。南渠一响铃就别下去，上回冲走了两双靴子。"]]
	return []
