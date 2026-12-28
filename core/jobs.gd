extends RefCounted
const Kitchen=preload("res://core/kitchen.gd")
## Repeatable errands share the night save. Only events after acceptance count.
## step 1 is an envelope, photo, etc., independent of the consumable inventory.
const CLIENT:=["ahe","xiaoye","su","lin"]
const PLACES:=["river_stove","scope_pump","steps_garden","intake_book"]
const PRICE:=[8,6,7,5]
const TITLE:=["试试这口锅","给鱼拍张照","玻璃房的春天","歪歪扭扭的字"]
const ICON:=["ramen","camera","glasshouse","lunch"]
const TASK:=["在芦湾暖炉做份果汤或烤灯果","用西岸相机拍到焰尾鲤","在东岸温室收一茬灯果","读完旧滤池长椅上的送餐条"]
const LETTER:=[
	"炉膛补好没？替我烤两个灯果，或者煮碗汤。\n你吃。把锅底哪边先热的记下来就成。",
	"这礼拜念小孩的来信，有封问鱼怎么打哈欠。\n你去西岸帮我拍一张，得拍今天的。",
	"我这包种子在船上待了三年。去东岸看看，\n等果子熟了，帮我把萼片夹在本子里。",
	"那张送餐条上，师父的「夜」字怎么写的？\n我临了七遍，总像有人在撑伞。"]
const REPLY:=[
	["靠左熟得快？嗯，左边的铁是旧船上拆的。","下回我煎两个蛋。你喜欢溏心的，往右边站。"],
	["你把相机借我一下。放大，再大一点……","看见没？它在吐泡泡。算了，我把照片寄过去，让她自己猜。"],
	["萼片卷成小钩了。小时候我们把它挂在耳朵上。","船上那一包也还活着。明天我就把窗台腾出来。"],
	["这里果然多了一点！你看，伞漏雨了。","我也要这么写。小夜姐姐的「夜」，得撑把花伞。"]]
const SIGNALS:=["runner","gardens","barge"]
const SHIPS:=["迟星号的姊妹船","花房运输船","七号引水驳"]
const LETTERS:=["晚点了九分钟。驾驶舱里还挂着过年的红纸。","水汽蒙住了整排窗。有人在雾里画了一朵花。","拖索收起来了。船尾两盏灯，亮一盏，灭一盏。"]
const ECHO:=["船上还有一张红纸。绫，说好的下趟来拿。","花苗没冻坏！看见你们了。窗上那朵，送给你。","水管接上了。告诉面摊，今晚不必再省着用。"]
const Air=preload("res://core/radio_play.gd")
var index:=0
var tip:=""
var returning:=false
var sky=preload("res://core/starwatch.gd").new()


func target(q)->String:
	var s=q.shift
	if s.work<0:return Air.target(q)
	if q.zone=="port":return "ship" if s.step==0 else CLIENT[s.work]
	if q.zone!="pump":return ""
	if s.step>0:return "ship"
	if s.work==0:return Kitchen.target(q)
	if s.work==2 and s.seed_at<0. and s.flask==0:return "rain_tank"
	return PLACES[s.work]


func caption(g)->String:
	var q=g.journey
	var s=q.shift
	if s.work<0:return Air.caption(q)
	if q.zone not in ["port","pump"]:return ""
	if s.step>0:return "回港找"+g.point_name(CLIENT[s.work]) if q.zone=="pump" else "把回执交给"+g.point_name(CLIENT[s.work])
	if q.zone=="port":return "搭迟星号去弥雨星泵站"
	if s.work==2:
		if s.seed_at<0.:
			if s.flask>0:return "给东岸温室浇水"
			if s.available()==0:return "雨水罐还要 %d 秒接满一杯"%s.next_cup(q.field.seconds)
			return "去雨水罐接杯水"
		if s.growth(q.field.seconds)>0:return "等灯果成熟    %d 秒"%s.growth(q.field.seconds)
	if s.work==0:return Kitchen.caption(q)
	return TASK[s.work]


func use(g,id:String)->bool:
	var q=g.journey
	var s=q.shift
	if id=="shore_radio" and q.zone=="pump" and s.tape!="":
		Air.play(g)
		return true
	if q.zone!="port":return false
	if id=="night_board":
		if q.stage<4:
			g._dialog([[id,"值班簿上压着一把备用钥匙。\n「岑野，修完灯记得先找绫销班，再来挑明天的活。别又干两份。」"]],"")
			return true
		g.panel="jobs"
		returning=false
		index=s.work if s.work>=0 else s.rotations%4
		if s.work<0 and s.stamps!=15:
			while s.stamped(index):index=posmod(index+1,4)
		tip=""
		g.audio.foley("relay")
		return true
	if id=="quay_scope":
		g.panel="window"
		sky.active=false
		sky.pattern.clear()
		sky.message=""
		index=maxi(0,SIGNALS.find(s.sighting))
		tip=""
		g.audio.chime("tick")
		return true
	if id=="star_model":
		var model=g.site.mobile
		g._dialog(preload("res://core/paper.gd").model(q,model.turns),"star_model")
		model.wind(q)
		g.audio.chime("tick")
		g.blocking.anchor=g.site.landmarks.star_model.global_position+Vector3(-.46,.32,.96)
		g.blocking.shot_size=5.7
		return true
	if id=="receiver":
		var line:String=ECHO[SIGNALS.find(s.sighting)] if s.sighting!="" else "听见我的请按两下通话键……上面观景廊的望远镜，还能用吗？"
		g.audio.foley("relay")
		if s.recorded!=s.aired:
			Air.broadcast(g)
		elif s.stamps==15 and s.tape=="":
			Air.invite(g,line)
		else:
			g._dialog([[id,line],[id,Air.reply(q)]],"")
		return true
	if s.work>=0 and s.step>0 and id==CLIENT[s.work]:
		var lines:Array=Air.again(s.work,s.rotations) if s.stamped(s.work) else REPLY[s.work]
		g._dialog([[id,lines[0]],[id,lines[1]]],"night_delivery")
		return true
	return false


func select(g,i:int)->void:
	if index!=i:
		index=i
		tip=""
		g.audio.chime("tick")


func key(g,k:int)->void:
	var q=g.journey
	var s=q.shift
	var scope:bool=g.panel=="window"
	if k==KEY_ESCAPE:
		g.panel=""
		return
	if scope and k==KEY_F:
		sky.toggle()
		g.audio.chime("tick")
		return
	if scope and sky.active:
		sky.key(g,k)
		return
	if not scope and k==KEY_Y and s.work>=0:
		if not returning:
			returning=true
			g.audio.chime("tick")
			return
		s.work=-1
		s.step=0
		returning=false
		q.save()
		g._update_targets()
		g.panel=""
		g._note("便条放回去了。下次来还能接。")
		return
	if k in [KEY_UP,KEY_W,KEY_A,KEY_LEFT,KEY_DOWN,KEY_S,KEY_D,KEY_RIGHT]:
		if scope or s.work<0:
			select(g,posmod(index+(-1 if k in [KEY_UP,KEY_W,KEY_A,KEY_LEFT] else 1),3 if scope else 4))
		return
	if k not in [KEY_E,KEY_ENTER,KEY_SPACE,KEY_KP_ENTER]:return
	if scope:
		var changed:bool=s.sighting!=SIGNALS[index]
		if changed:
			s.sighting=SIGNALS[index]
			s.frames+=1
		if changed or s.last_call<0. or q.field.seconds-s.last_call>=26.:
			s.last_call=q.field.seconds
			g.audio.foley("relay")
			q.save()
		tip="收起望远镜，往窗外看。回话在楼下的短波机里。"
		return
	if s.work<0:
		s.work=index
		s.step=0
		q.save()
		g.audio.chime("found")
	g.panel=""
	g._update_targets()
	g._note(caption(g)+("    /    Tab 取消日志追踪后显示引导" if q.track!="" else ""))


func mark(g,which:int)->bool:
	var q=g.journey
	var s=q.shift
	if q.zone!="pump" or s.work!=which or s.step!=0:return false
	s.step=1
	g._note("已收好"+["火候笔记","新照片","干萼片","送餐条拓印"][which]+"。"+caption(g)+"。")
	return true


func after(g,event:String)->void:
	var q=g.journey
	var s=q.shift
	if event=="shore_playback":Air.complete(g)
	if event in Air.REPLIES:Air.store_reply(g,event)
	if event=="night_rubbing" and mark(g,3):q.save()
	if event!="night_delivery" or s.work<0 or s.step==0 or q.zone!="port":return
	var price:int=PRICE[s.work]
	q.field.give({"coin":price})
	var collecting:bool=not s.stamped(s.work)
	s.stamps|=1<<s.work
	g.Site.Quay.update_dial(g.site,s)
	s.rotations+=1
	s.work=-1
	s.step=0
	g.audio.chime("found")
	var follow:="值班簿里还有几张便条。"
	if collecting and s.stamps==15:follow="四张回执齐了。绫身后的短波机响了。"
	elif collecting:follow="收好第 %d 个人的签名。"%s.signatures()
	g._note("收到 %d 港币。"%price+follow)
	q.save()
