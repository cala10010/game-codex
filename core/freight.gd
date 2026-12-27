extends RefCounted
## The flying market, crew errands and the final chapter. Cargo is paid for
## only when it changes hands. The same job refreshes at the next dawn.
const LIST=[
	["两盏坏灯","港口的熔丝不够用了。把合金带给绫。","port","aya",{"alloy":3},{"coin":9,"fiber":2}],
	["水塔保温","风越过水渠就钻进管道。去滴水镇见萨娜。","haven","sana",{"fiber":4},{"coin":12,"cell":1}],
	["过夜船员","渡船夜里不靠岸。何伯说两碗热饭就好。","haven","ferryman",{"meal":2},{"coin":11,"fruit":2}],
	["玻璃唱针","给洄游号的黛拉送去一枚晶体。","ark","singer",{"glass":1},{"coin":19,"cell":1}],
	["没有地址的包裹","把新鲜灯果交给白塔邮员拾叁。","tower","post",{"fruit":3},{"coin":14,"alloy":2}],
	["剧团的备用电源","灯塔七号的演出要用五十盏灯。交给小夜就好。","port","xiaoye",{"cell":2},{"coin":15,"meal":1}]
]
const THANKS=[
	"我把它抽成细丝，一根接一根，一直拉到新码头去。别急着走，帮我拽住这头！",
	"今冬不用再轮流睡在水塔旁了。对，轮流睡过去给它捂热。笑什么，我认真的。",
	"咦，碗底还藏了个荷包蛋。替我谢谢开灶的人，明天渡船给你留座。",
	"新唱针一点沙沙声都没有。我忽然有点想念旧的了。旧的每转一圈，都轻轻咳一声。",
	"按规定，本站不得转交没有地址的包裹。所以我把它交给了……本站。真甜。",
	"试过啦，哪怕全站都熄灯，我也能坐在台前说完那句‘明天见’。"
]
var current:=-1
var total:=0
var completed:={}
var following:=false
var best:=0

func day(field)->int:
	return floori((field.seconds+field.DAY-120.)/field.DAY)
func available(i:int,q)->String:
	if current==i:return "运送中"
	if completed.get(str(i),-1)==day(q.field):return "明晨补单"
	if LIST[i][2] in ["tower","ark"] and q.stage<4:return "交信后开放"
	if q.stage==0:return "先领取扳手"
	return ""
func select(g,i:int)->void:
	var q=g.journey
	if current==i:
		current=-1
		g.menu.tip="已取消委托。没有扣除物资。"
	elif current>=0:
		g.menu.tip="货舱已预留。先交付或取消当前委托。"
	elif available(i,q)!="":
		g.menu.tip=available(i,q)
	else:
		current=i
		g.menu.tip="已接单，备齐物资后找收件人交付。"
		q.log.mark("board")
		if q.zone==LIST[i][2]: g.menu.focus=LIST[i][3]
	q.save()
func deliver(g,id:String)->bool:
	if current<0:return false
	var item:Array=LIST[current]
	var q=g.journey
	if id!=item[3] or q.zone!=item[2] or not q.field.can_pay(item[4]):return false
	# The main signal must always be able to resolve before any other errand.
	if id=="aya" and q.stage in [0,3]:return false
	g._dialog([[id,"收件单  ·  "+item[0]+"\n交付 "+q.field.describe(item[4])+"。按 E 签收，Esc 保留。"],[id,THANKS[current]]],"freight_paid")
	return true
func pay(g)->void:
	if current<0:return
	var q=g.journey
	var item:Array=LIST[current]
	if q.zone!=item[2] or not q.field.can_pay(item[4]):return
	q.field.give(item[4],-1)
	q.field.give(item[5])
	total+=1
	completed[str(current)]=day(q.field)
	current=-1
	q.save()
	g.audio.chime("found")
	g._note("签收成功    /    "+q.field.describe(item[5]))

func facts()->Dictionary:
	return {"current":current,"total":total,"completed":completed.duplicate(),"following":following,"best":best}
func read_facts(data:Variant)->bool:
	if not data is Dictionary or not data.get("completed",{}) is Dictionary or not data.get("following",false) is bool: return false
	for k in ["current","total","best"]:
		var value=data.get(k,-1 if k=="current" else 0)
		if typeof(value) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(value) or value!=int(value): return false
		if value<(-1 if k=="current" else 0) or value>({"current":LIST.size()-1,"total":10000000,"best":7}[k]):return false
	for k in data.get("completed",{}):
		if not k is String or not k.is_valid_int() or int(k)<0 or int(k)>=LIST.size():return false
		var n=data.completed[k]
		if typeof(n) not in [TYPE_FLOAT,TYPE_INT] or not is_finite(n) or n<0 or n>1.e9:return false
		completed[k]=int(n)
	current=int(data.get("current",-1))
	total=int(data.get("total",0))
	best=int(data.get("best",0))
	following=data.get("following",false)
	return true

