extends RefCounted
## Local conversations never change quest state. A line can only play if
## the people taking part are present and in earshot. Silence is intentional.
var heard:={}
var queue:Array=[]
var who:=""
var text:=""
var delay:=0.
var topic:=""
var rest:=0.

func quiet(seconds:float)->void:
	queue.clear()
	who=""
	text=""
	delay=seconds

func near(g,id:String)->bool:
	return id in g.cast and g.cast[id].position.distance_to(g.hero.position)<3.85

func offer(g,key:String,lines:Array)->bool:
	if heard.has(key):return false
	for line in lines:
		if not near(g,line[0]):return false
	topic=key
	queue=lines.duplicate()
	return true

func update(g,dt:float)->void:
	if who!="" and not near(g,who):
		quiet(4.)
	delay-=dt
	if delay>0.:return
	who=""
	text=""
	var q=g.journey
	if queue.is_empty():
		if rest>0.:
			delay=rest
			rest=0.
			return
		delay=.4
		if q.zone=="port":
			if q.shift.aired & 1:
				offer(g,"chorus",[["lin","咕、呱。"],["su","你小声点，真给你叫来一只怎么办？"]])
			if queue.is_empty() and q.shift.aired & 2:
				offer(g,"enamel",[["ahe","铛。唉，还是蓝边那只响。"]])
			if queue.is_empty() and q.shift.aired==3:
				offer(g,"duet",[["xiaoye","小铃，你把蛙声剪进报时里了？"]])
			if queue.is_empty() and q.shift.tape=="supper":
				offer(g,"pots",[["ahe","我打烊那一声，怎么给剪成了开饭？"]])
			elif queue.is_empty() and q.shift.tape=="rain":
				offer(g,"quiet_rain",[["su","她把雨声剪得好短。"],["lin","我又倒回去听了五遍。"]])
			elif queue.is_empty() and q.shift.stamps==15 and q.shift.tape=="":
				offer(g,"four",[["aya","岑野，那边的短波机一直在叫你。"]])
			if queue.is_empty() and q.shift.sighting=="gardens":
				offer(g,"garden_ship",[["lin","窗户上那朵花少了一瓣。"],["su","没少。转到船背面去了。"]])
			if queue.is_empty() and q.shift.work==1 and q.shift.step==1:
				offer(g,"photo",[["xiaoye","快把那张洗出来，开播前还能赶得上。"]])
			if queue.is_empty() and q.shift.meals>0:
				offer(g,"cook",[["ahe","你袖子上这股味儿……芦湾那口炉子又能烧了？"]])
			if queue.is_empty() and q.lamp=="roof" and not q.log.done("late_meal"):
				offer(g,"stool",[["ahe","凳子翻过来坐，刚擦过。"],["pilot","你怎么不早说！"]])
			if queue.is_empty() and q.lamp=="" and q.pet:
				offer(g,"cat",[["aya","谁把我那卷胶带拿走了？"],["ahe","你看螺帽那条尾巴。"]])
			if queue.is_empty() and q.stage==0:
				offer(g,"radio",[["aya","乔音？听得见吗？"]])
			if queue.is_empty() and not q.log.done("show"):
				offer(g,"curtain",[["lizi","我数到三，你再拉。"],["baili","你上次只数到二。"]])
			if queue.is_empty() and q.boat==3 and q.rocket==3:
				offer(g,"race",[["lin","它又要追上了！"],["tang","那你倒是松手啊。"]])
			if queue.is_empty() and q.boat==3:
				offer(g,"stairs",[["lin","这个七是反着的。"],["su","绕到帆的另一面去。"]])
			if queue.is_empty() and q.rocket==3:
				offer(g,"carrot",[["tang","兔子也要系安全带的。"]])
		elif q.zone=="haven":
			if q.log.done("beacon"):
				offer(g,"lift",[["sana","先别装货。我自己坐一趟。"]])
			if queue.is_empty() and q.field.weather()!=2:
				offer(g,"rain",[["ferryman","网收进来点儿。又要下大了。"]])
			if queue.is_empty() and q.field.night():
				offer(g,"shift",[["sana","手电呢？刚刚还搁这儿的。"]])
		if queue.is_empty():return
	var line:Array=queue.pop_front()
	if not near(g,line[0]):
		quiet(4.)
		return
	who=line[0]
	if topic=="enamel":g.audio.ambient("bowl",.97,-19.)
	text=line[1]
	g.cast[who].gesture=.51
	delay=2.64
	if queue.is_empty():
		heard[topic]=true
		rest=9.
