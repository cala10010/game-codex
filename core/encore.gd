extends RefCounted
## Character payoffs aboard the ark. Dialogue results use independent ids,
## so completing the letter never erases the other stories.
const REWARDS={
	"snack":["收到一袋小鱼干    /    回七号泊位找螺帽",{}],
	"lead":["米娅的赌约    /    登船后按 F 领航，穿过四个金环",{}],
	"race":["获得助推喷口    /    闪避冷却缩短",{"coin":10,"cell":2}],
	"songbook":["没有歌词的曲子    /    收集船笛和广播里的雨声",{}],
	"recital":["洄游号的露天首演    /    收到一张金色唱片",{"coin":16}],
	"repair_watch":["时枝的三声船笛    /    进入潮下秘库，听完三声回港音",{}],
	"watch":["获得船钟    /    野外可提前看见天气变化",{"glass":1}],
	"date":["夜市合照    /    已收进旅途纪念册",{"meal":2}],
	"convoy":["第二章    /    从洄游号集齐音乐和航路，回水闸迎船",{"cell":2,"alloy":3}],
	"farewell":["第二章完成    /    十二条船都亮着灯",{"coin":30,"glass":2}],
	"return_mail":["退件重新分拣    /    蓝桥送来一袋未拆的明信片",{"coin":8}],
	"tea_party":["邀请已送出    /    去洄游号东侧的观景座碰面",{}]
}

static func open(g,id:String)->bool:
	var q=g.journey
	var log=q.log
	var lines:=[]
	var tag:="chat_done"
	match id:
		"fish":
			if not log.done("snack"):
				tag="snack"
				lines=[[id,"炭火熄了，纸袋却还是热的。\n“鱼尾有刺，留给人。鱼肚微温，留给船上的猫。”"],
					["hero","这袋薄片刚好能塞进螺帽的宇航包。带回灯塔七号，看看它愿不愿意一起出门。"]]
			else:
				lines=[[id,"摊主在账本上画了个猫爪。\n领取过小鱼干的船员，可在灯塔七号摸摸螺帽，再按 P 邀请它同行。"]]
		"trader":g.menu.open_page(g,"shop");return true
		"board":g.menu.open_page(g,"freight");return true
		"mia":
			if q.zone!="ark":
				if not log.done("race"):return false
				lines=[[id,"你这条船哪都好，就是冒险时喜欢往灯串上蹭。下次等我修完再比一趟。"]]
			elif not log.done("lead"):
				tag="lead"
				lines=[[id,"这艘大鲸鱼每天吞进两千吨货，还没吃饱。我嘛，赢一场就饱了。要不要打个赌？"],
					[id,"上船选好航线后按 F。七个金环，穿过四个就算你赢。办到了我把备用喷口送你，进闸时就不怕撞了。"]]
			elif not log.done("courier_run"):
				lines=[[id,"升降靠方向键，实在躲不开就按空格开护盾。哪条航线都算，只要你亲自开。"]]
			elif not log.done("race"):
				tag="race"
				lines=[[id,"让我看看签章。嘿，真过了。给，这是喷口。\n它有点歪，往左多偏半寸。跟我一样，想直来直去也不行。"]]
			else: lines=[[id,"今天我不跟你比。今晚我是先导艇，得给后面的船留一条平顺的尾流。"]]
		"singer":
			if q.zone!="ark":return false
			if not log.done("songbook"):
				tag="songbook"
				lines=[[id,"他们请我给出港写支曲子。我试了三遍，听起来都像在送人走。"],
					[id,"想借两样声音。一个是滴水镇何伯记得的回港船笛，一个是灯塔七号小夜播出的雨。拿来吧，这次咱们唱给回来的人。"]]
			elif not log.done("tide") or not log.done("air"):
				lines=[[id,"何伯在滴水镇旅店门口。找他问三声船笛。" if not log.done("tide") else "回灯塔七号，帮西翼的小夜把那档节目播出来。别急，词我还没写好。"]]
			elif not log.done("recital"):
				tag="recital"
				lines=[[id,"都带来了？别递歌词本，我把它留空了。听。"],
					["speaker","一声高笛，一声低笛，最后一声落在正中。雨点填进每个间隙。\n船上的人陆续放下碗筷，哼起各自家乡的调子。"],
					[id,"听见了吗？他们都知道下一句。"]]
			else:lines=[[id,"有人想买这首歌。我说，可以，先去替何伯把船洗一遍。"]]
		"clock":
			if not log.done("repair_watch"):
				tag="repair_watch"
				lines=[[id,"这只表慢了三百年，又偏偏每天准时响三次。它磨坏我七把起子了。"],
					[id,"表背压着三道音纹，像沉钟水闸的回港暗号。解开潮下秘库的音锁，来洄游号找我，咱们对一对。"]]
			elif not log.done("vault"):lines=[[id,"表盘上三道音纹从高到低，再升回中间。你去潮下秘库听一听。"]]
			elif q.zone=="ark" and not log.done("watch"):
				tag="watch"
				lines=[[id,"它量的根本不是时间，是船笛在潮水里走过的距离。你听，下一声是雷。"],
					[id,"送给你。我终于可以下班了。要是再有人送表来，就说我去昨天度假了。"]]
			else:lines=[[id,"我在洄游号的航图摊旁等你。那里的风正好，能听见三百年前的回音。" if not log.done("watch") else "修表的人最怕听见的一句话，是‘反正你有的是时间’。"]]
		"courier":
			if q.zone!="tower" or not log.done("reply") or log.done("return_mail"):return false
			tag="return_mail"
			lines=[[id,"真的寄到了？我把仓库里那些没人敢碰的信全拖了出来。逾期的邮票上，都长出蘑菇了。"],
				[id,"我会一张张换新的。这回的发车时间，由我来写。"]]
		"captain":
			if log.done("farewell"):
				lines=[[id,"电梯第一班下来时，十一个人坐着，一个人站着。\n第十二个嫌窗户太高，要站着才看得见家。"]]
			elif log.done("defense"):
				tag="farewell"
				lines=[[id,"十二条船来了十一条。先别说话，听。"],["speaker","很远的地方，有人吹了一声跑调的口哨。\n一条带着旧船名牌的小艇穿过航标，最后一盏灯亮起。"],
					["ferryman","点完名了，十二条，一条也没少。"],
					[id,"我本来准备了一封很长的致辞。现在想做的只有一件事。\n把那口汤锅搬上来。今天，没人值夜班。"]]
			elif log.done("report") and not log.done("convoy"):
				tag="convoy"
				lines=[[id,"你寄回来的那封信，让一些很久不出门的人开始收拾行李。我们要把停在洄游号上的住户接回来。"],
					[id,"请萨娜修好轨道电梯，再请黛拉在洄游号唱一首回港曲。\n做好准备，去沉钟水闸东边的调度台值一班。坏掉的引航机会追着灯来。"]]
			elif log.done("convoy"):
				lines=[[id,chapter(q)+"。灯亮之前，谁也不用着急。"]]
			elif q.stage==4:
				lines=[[id,"先去白塔把旧信的来历弄清楚。夜市那艘洄游号也通航了，遇到米娅可别被她激将。"]]
			else:return false
		"lookout":
			var who:String=log.partner()
			if log.done("date"):
				lines=[[id,"拍立得的胶卷用光了，椅子还留着两个人的余温。"]]
			elif who!="" and log.done("tea_party"):
				tag="date"
				lines=[[who,"你看那边的楼，每一层都挂着小灯。你养父说过，这种船一旦停下，就会长成一座城市。" if who=="aya" else "大家都说太空里没有声音。现在把耳朵贴在椅背上。听见了吧，是船肚子里慢慢涨上来的潮。"],
					["hero","往这边靠一点，镜头装不下这么大的鲸鱼。"],
					[who,"拍到了吗？让我看看……留着吧。晃成这样，一看就知道那天我们笑得很开心。"]]
			else:
				lines=[[id,"座椅上摆着一台拍立得，镜头正对着整片星港。\n和绫吃完夜宵或和小夜确认恋爱后，去找云笙要两张夜市座票。"]]
		"yun":
			if not can_invite(q) or not log.done("tea") or log.done("tea_party") or (log.done("fig") and not log.done("kettle")):return false
			tag="tea_party"
			lines=[[id,"明晚我不在店里。鲸鱼背上那两张靠窗的座票，我替你留着。\n别把茶带过去，会洒。空着两只手，刚好可以拍照。"]]
		_:return false
	g._dialog(lines,tag)
	return true

static func can_invite(q)->bool:
	var partner:String=q.log.partner()
	return partner=="xiaoye" or (partner=="aya" and q.log.done("dinner"))

static func chapter(q)->String:
	var log=q.log
	if log.done("farewell"):return "归航夜结束，十二盏灯都亮着"
	if not log.done("report"):return "先把回信带回灯塔七号"
	if not log.done("convoy") or log.done("defense"):return "在七号泊位找程岚站长"
	if not log.done("lift"):return log.town_step()
	if not log.done("recital"):return "去洄游号，帮黛拉准备回港曲"
	return "在水闸东头的调度台为船队护航"

static func after(g,tag:String)->void:
	var q=g.journey
	if tag=="freight_paid":
		q.freight.pay(g)
		return
	if tag not in REWARDS or not q.log.mark(tag):return
	q.field.give(REWARDS[tag][1])
	g._note(REWARDS[tag][0])
	if tag in ["recital","farewell"]:
		g.refresh_scenery()
		g.show_time=13.
		g.audio.chime("show")
	else:g.audio.chime("found")
	q.save()

