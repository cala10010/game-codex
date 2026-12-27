extends RefCounted
## The same four errands can be repeated in any order. Only a finished
## delivery stamps its author's slip. Anyone who misses the show can replay it.

static func name_of(s)->String:
	return "打烊前两声" if s.tape=="supper" else "玻璃房的雨"


static func target(q)->String:
	var s=q.shift
	if s.stamps!=15 or s.listened or q.zone not in ["pump","port"]:return ""
	if q.zone=="port":return "receiver" if s.tape=="" else "ship"
	return "ship" if s.tape=="" else "shore_radio"


static func caption(q)->String:
	var s=q.shift
	if s.stamps!=15 or s.listened:return ""
	if s.tape=="":return "去绫身后的短波机听留言" if q.zone=="port" else "回灯塔七号听短波留言"
	return "到芦湾西边长椅听录音" if q.zone=="pump" else "搭船去弥雨星泵站听录音"


static func invite(g,line:String)->void:
	var pages:=[]
	if g.journey.shift.sighting!="":pages.append(["receiver",line])
	pages.append_array([
		["xiaoye","岑野？先别挂。听得见我把这张纸翻过来吗？"],
		["hero","沙沙的。你又把话筒搁本子上了？"],
		["xiaoye","小铃把四张回执粘一块儿了。背面写着一句话。"],
		["lin","「给睡过头没听着节目的人。」我写的。"],
		["su","她指的是你。你每回都赶着去泵站。"],
		["xiaoye","这盘带子还剩十秒。给你留哪一段？"]])
	g._dialog(pages,"airtime")


static func choose(g,slot:int)->void:
	var q=g.journey
	var s=q.shift
	if q.zone!="port" or s.stamps!=15 or s.tape!="" or slot not in [0,1]:return
	s.tape="supper" if slot==0 else "rain"
	q.save()
	g.audio.foley("relay")
	var result:=["ahe","等会儿！那一句「都给我出去」能不能剪掉？"] if slot==0 else ["su","最响的那一下是灯果掉下来了。隔着玻璃，我接不住。"]
	g._dialog([result,["xiaoye","录好了。芦湾小屋往西，长椅上那台旧机器还能放。"],
		["lin","记得把本子也翻过来。"]],"airtime_sent")


static func rewind(g)->void:
	if g.panel!="chat" or g.action!="shore_playback":return
	g.audio.tape(g.journey.shift.tape)
	g.blocking.elapsed=0.


static func play(g)->void:
	var q=g.journey
	var s=q.shift
	g.audio.tape(s.tape)
	var pages:=[]
	if s.tape=="supper":
		pages=[["receiver","嗞……铛，铛。"],["ahe","还蹲门口干吗？进来。椅子自己搬。"],
			["lin","这一碗是谁的？"],["ahe","装盒。岑野回来才有得吃。"]]
	else:
		pages=[["receiver","沙……啪嗒。"],["su","小点声。看，最底下那片叶子。"],
			["lin","是条鱼！"],["su","水珠里映着河呢。你脑袋往左偏一点，就游走了。"]]
	if not s.listened:
		pages.append(["hero","本子背面画了张地图。四支歪歪扭扭的箭头，全指着我坐的地方。"])
		pages.append(["hero","……还真有个饭盒。压在凳子底下，热的。" if s.tape=="supper" else "椅背上挂着一壶热水。壶盖里还塞着两枚灯果。"])
	else:
		pages.append(["hero","后面那点沙沙声，是她把纸翻了个面。"])
	g._dialog(pages,"shore_playback")


static func complete(g)->void:
	var q=g.journey
	var s=q.shift
	if q.zone!="pump" or s.listened or s.tape=="":return
	s.listened=true
	if s.tape=="supper":
		q.field.give({"meal":2})
		q.field.food=100.
	else:
		s.flask=3
		s.dry=60.
		s.soak=0.
		q.field.give({"fruit":2})
	q.field.heat=100.
	g.audio.chime("leaf")
	g._note("《"+name_of(s)+"》    ·    "+("吃饱了，另装好两份热饭。" if s.tape=="supper" else "灯果 × 2，水壶已满，防湿 60 秒。"))
	# Only the notebook disappears. Keep the active pump and wildlife intact.
	var book=g.site.get_node_or_null("ShoreNote")
	if book:book.visible=false
	q.save()


static func reply(q)->String:
	var s=q.shift
	if s.listened:return "刚才长椅上多了张纸条。「听到了。下一班也请留十秒。」"
	if s.tape!="":return "给岑野的带子送到芦湾了。长椅在小屋西边，别坐在收音机上。"
	match s.sighting:
		"runner":return "乔音说那张红纸谁也不许摘。" if q.lamp=="roof" else "乔音已经在邻港下船了，走之前给你们留了半包糖。" if q.lamp=="bridge" else "你们看见乔音那艘船了吗？我们刚从她后面过来。"
		"gardens":return "有人又在旁边添了一只兔子。画得太胖，一扇窗装不下。" if q.rocket==3 else "窗户要除雾了。还有两秒，一、二……哎呀，没了。"
		"barge":return "听见没？那是最后一辆菜车压过新桥的声音。" if q.lamp=="bridge" else "谁去告诉阿禾一声，今天可以多煮一锅汤了。"
	return "乔音，碗吃完了搁水池边，你别洗，手上还有伤呢。" if q.lamp=="roof" else "等乔音回来，告诉她面摊还给她留着座呢。"


static func again(work:int,turn:int)->Array:
	var replies:=[
		[["这次锅底还糊吗？","不糊就行。上次拿砂纸磨那口锅，磨到三点。"],["这张纸先别收走。","你把烤了几分钟写背面，我贴厨房里。"]],
		[["呀，还是那条缺了一小片鳍的。","我认得它。上回它也拿脑门顶镜头。"],["照得正好。我要拿它当明晚的谜面。","谜底？小铃说是水里游的橘子。"]],
		[["先别给我，帮我按住这一页。","夹在这儿。再过两个星期，翻开还有味儿。"],["上回的萼片晒干了，颜色一点没褪。","你拿两片，夹在船票里。"]],
		[["等一下，我把两张纸叠起来看。","这回横平了！竖……还是歪的。"],["你这笔为什么往回拐？","噢，你画的饭盒。那我给它加双筷子。"]]]
	return replies[work][turn%2]
