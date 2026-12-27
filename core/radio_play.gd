extends RefCounted
## The same four errands can be repeated in any order. Only a finished
## delivery stamps its author's slip. Anyone who misses the show can replay it.

const REPLIES:={"save_frogs":"frogs","save_spoons":"spoons","air_frogs":"frogs","air_spoons":"spoons"}
const TITLES:={"supper":"打烊前两声","rain":"玻璃房的雨","frogs":"隔岸对唱","spoons":"两只搪瓷碗"}


static func name_of(s)->String:
	return TITLES.get(s.tape,"")


static func clip(g)->String:
	if g.action=="shore_playback":return g.journey.shift.tape
	return REPLIES.get(g.action,"")


static func target(q)->String:
	var s=q.shift
	if q.zone not in ["pump","port"]:return ""
	if s.recorded!=s.aired:return "receiver" if q.zone=="port" else "ship"
	if s.stamps!=15 or s.listened:return ""
	if q.zone=="port":return "receiver" if s.tape=="" else "ship"
	return "ship" if s.tape=="" else "shore_radio"


static func caption(q)->String:
	var s=q.shift
	if q.zone not in ["pump","port"]:return ""
	if s.recorded!=s.aired:return "到绫身后的短波机播回信" if q.zone=="port" else "带上录音，搭船回灯塔七号"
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
	g.Site.Quay.update_dial(g.site,s)
	q.save()
	g.audio.foley("relay")
	var result:=["ahe","等会儿！那一句「都给我出去」能不能剪掉？"] if slot==0 else ["su","最响的那一下是灯果掉下来了。隔着玻璃，我接不住。"]
	g._dialog([result,["xiaoye","录好了。芦湾小屋往西，长椅上那台旧机器还能放。"],
		["lin","记得把本子也翻过来。"]],"airtime_sent")


static func rewind(g)->void:
	if g.panel!="chat" or clip(g)=="":return
	g.audio.tape(clip(g))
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
	if s.recorded==0:
		pages.append(["hero","咦，本子底下还藏着台录音机。小夜的字。\n「屋檐下、暖炉边。挑你爱听的，录回来给我。」"])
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
	if s.aired==3:return "下回要是听见青蛙拿勺子敲碗，记得叫醒我。小铃说她教得会。"
	if s.aired==1:return "我还空着一面。你试过拿勺子敲芦湾炉边那两只碗吗？"
	if s.aired==2:return "小铃在问，芦湾屋檐下那两只蛙还吵架吗？带回来给她听听吧。"
	if s.listened:return "小夜把录音机留在芦湾了。去屋檐下、暖炉边听听，给我们捎一段吧。"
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


static func listen_here(g,id:String)->void:
	var q=g.journey
	var s=q.shift
	if q.zone!="pump" or not s.listened:return
	var lines:Array
	if id=="frogs" and s.desk=="river_hut":
		lines=[["hero","嘘。等一下。"],["receiver","咕呱。……咕、呱。"],
			["hero","还有一只。躲在桥对面，专门等这只唱完。"]]
	elif id=="spoons" and s.desk=="river_stove" and s.stove:
		lines=[["hero","一样大的碗，怎么这只声音低一点？"],["receiver","叮。铛。"],
			["hero","啊，底下压着张纸。\n「阿禾的。请勿用来拌鱼饵。」"]]
	else:return
	var bit:=1 if id=="frogs" else 2
	if not (s.recorded & bit):lines.append(["hero","把这段带回去吧。小夜应该还没睡。"])
	g.audio.tape(id)
	g._dialog(lines,"save_"+id)


static func broadcast(g)->void:
	var q=g.journey
	var s=q.shift
	if q.zone!="port" or s.recorded==s.aired:return
	var frogs:bool=((s.recorded ^ s.aired) & 1)!=0
	var id:="frogs" if frogs else "spoons"
	var lines:Array
	if frogs:
		lines=[["xiaoye","这儿静了半拍。我给你剪……"],["lin","别剪！等对面那只。"],
			["receiver","咕、呱。"],["lin","听见了吧？我就知道它会回。"]]
		lines.append(["su","桥刚修好那天，我就听见它叫了。" if q.lamp=="bridge" else "上次去换雾灯，我跟它对叫了一路。"])
	else:
		lines=[["ahe","哎，把后面那一下再放一遍。"],["receiver","……铛。"],
			["ahe","找着了。我那只蓝边碗，少了个耳朵的。"],
			["hero","我下趟带回来？"],["ahe","放那儿吧。下回去芦湾，我也有碗用了。"]]
	if s.aired!=0:lines.append(["xiaoye","好了。等末班船靠岸，就从头放一遍。"])
	g.audio.tape(id)
	g._dialog(lines,"air_"+id)


static func store_reply(g,event:String)->void:
	var q=g.journey
	var s=q.shift
	if not s.listened:return
	var id:String=REPLIES[event]
	var bit:=1 if id=="frogs" else 2
	if event.begins_with("save_"):
		if q.zone!="pump" or (s.recorded & bit) or (bit==2 and not s.stove):return
		s.recorded|=bit
		g._note("收好《"+TITLES[id]+"》。回七号，在短波机上播给小夜听。")
	else:
		if q.zone!="port" or (s.aired & bit) or not (s.recorded & bit):return
		s.aired|=bit
		g.Site.Quay.update_dial(g.site,s)
		var rest:="还有一段，再按 E 播放。" if s.aired!=s.recorded else "下次去芦湾还能重听。"
		g._note("《"+TITLES[id]+"》播完了。"+rest)
	g.audio.foley("relay")
	q.save()
