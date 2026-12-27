extends RefCounted
## Homestead structures are keyed by cell, never by node. They are restored
## from a layout, an upgrade level and the last collection time. All structures
## can be salvaged at full cost, including the upgrade.
const WIDTH:=11
const HEIGHT:=6
const COUNT:=WIDTH*HEIGHT
var wild:=false
var columns:=WIDTH
var rows:=HEIGHT
func _init(open_land:=false)->void:
	wild=open_land
	if wild:
		columns=49
		rows=29

const KINDS:=["solar","turret","benchkit","catcher","nursery","hut","fence","stone","light","floor","wall","dome","relay_pad","press","store"]
const LABEL:={"floor":"枫木地板","wall":"铜骨墙","dome":"恒温大棚","relay_pad":"跃迁信标","press":"矿石精炼炉","store":"野外补给柜","solar":"日光电池板","turret":"弧光炮台","benchkit":"动力工台","catcher":"集雨塔","nursery":"露天菜畦","hut":"开拓木屋","fence":"护栏","stone":"石板路","light":"引路灯"}
const COST:={
	"floor":{"fiber":1,"resin":1},"wall":{"alloy":2,"ore":1},
	"dome":{"glass":1,"fiber":2,"ore":3},"relay_pad":{"cell":2,"alloy":3,"ore":1},
	"press":{"alloy":3,"ore":2},"store":{"fiber":2,"alloy":2},
	"solar":{"alloy":3,"fiber":1},"turret":{"alloy":4,"cell":2},
	"benchkit":{"alloy":3,"cell":1},"catcher":{"alloy":2,"fiber":2},
	"nursery":{"fiber":2,"fruit":1},"hut":{"alloy":3,"fiber":4},
	"fence":{"fiber":1},"stone":{"alloy":1},"light":{"cell":1}}
const TIP:={
	"floor":"枫木平台。移速提高，并遮住潮湿的地面。",
	"wall":"遮风的高墙。紧靠墙体也可以回温。",
	"dome":"耗电 1 格。每 87 秒出产灯果和青光孢子。",
	"relay_pad":"耗电 1 格。建两座后，按 E 传到本区下一座。",
	"press":"耗电 2 格。用两份辉铜矿压制精炼铜板。",
	"store":"每 126 秒整理一份热饭，可作为远行补给点。",
	"solar":"供电 3 格。每 120 秒可以取走一块电池。",
	"turret":"耗电 2 格。向水闸和营地发射援护炮火。",
	"benchkit":"耗电 1 格。脉冲充能加快，能在此回收废料。",
	"catcher":"每 75 秒净化一壶热饮。每座让附近菜畦成熟更快。",
	"nursery":"采收灯果。两格以内有集雨塔可缩短生长时间。",
	"hut":"避风休息。值守战中，木屋可以增强调度灯的耐久。",
	"fence":"占据一个格子。值守时会拖慢靠近的敌机。",
	"stone":"铺成小路。在石板上移动更快。",
	"light":"照亮附近小路，提供温暖。"}
const UPGRADE:={"glass":1,"alloy":2}
const MAX_LEVEL:=2
var plots:={}
var drinks:=0
var wins:=0
var first_kit:=false

func location(i:int)->Vector2:
	if wild:return Vector2((i%columns-24)*2.10,(int(i/columns)-14)*2.21)
	return Vector2((i%WIDTH-5)*2.10,(int(i/WIDTH)-2.5)*2.21+1.85)
func nearest(p:Vector3)->int:
	if wild:return clampi(roundi(p.z/2.21)+14,0,rows-1)*columns+clampi(roundi(p.x/2.1)+24,0,columns-1)
	var x:=clampi(roundi(p.x/2.10)+5,0,WIDTH-1)
	var z:=clampi(roundi((p.z-1.85)/2.21+2.5),0,HEIGHT-1)
	return z*WIDTH+x
func footprint(i:int,kind:String,turn:=false)->Rect2:
	var wh:Vector2={"wall":Vector2(1.86,.4),"dome":Vector2(1.79,1.19),"floor":Vector2.ZERO,"hut":Vector2(1.81,1.14),"fence":Vector2(1.87,.36),
		"catcher":Vector2(.84,.54),"light":Vector2(.31,.25),
		"stone":Vector2.ZERO}.get(kind,Vector2(1.35,.62))
	if turn and kind in ["wall","fence"]:
		return Rect2(location(i)-Vector2(wh.y,wh.x)*.5,Vector2(wh.y,wh.x))
	return Rect2(location(i)-Vector2(wh.x/2.,wh.y),wh)
static func upgradable(kind:String)->bool:
	return kind not in ["fence","light","stone","floor","wall","relay_pad"]

func place(f,cell:int,kind:String,hero:Vector3,turn:=false)->String:
	if kind not in KINDS or cell<0 or cell>=columns*rows: return "地块超出边界。"
	var k:=str(cell)
	if plots.has(k):return "已有设施。按 X 回收或 R 升级。"
	if kind not in ["stone","floor"] and footprint(cell,kind,turn).grow(.16).has_point(Vector2(hero.x,hero.z)):return "你站在施工范围内。请先走开一点。"
	if not f.can_pay(COST[kind]):return "建材不足。图纸上的数量是总消耗。"
	f.give(COST[kind],-1)
	plots[k]={"kind":kind,"level":1,"last":f.seconds,"turn":turn}
	return ""
func improve(f,cell:int)->String:
	var k:=str(cell)
	if not plots.has(k):return "先在这里建造一座设施。"
	var p:Dictionary=plots[k]
	if not upgradable(p.kind) or p.level>=MAX_LEVEL:return "已经达到最高等级。"
	if not f.can_pay(UPGRADE):return "升到二级需要一枚回声晶和两块废合金。"
	f.give(UPGRADE,-1)
	p.level+=1
	return ""
func remove(f,cell:int)->String:
	var k:=str(cell)
	if not plots.has(k):return "这里是空地。"
	var p:Dictionary=plots[k]
	f.give(COST[p.kind])
	if p.level>1:f.give(UPGRADE)
	plots.erase(k)
	return ""

func units(kind:String)->int:
	var power:=0
	for p in plots.values():
		if p.kind==kind:power+=p.level
	return power
func supply()->int:return 3*units("solar")
func demand()->int:return 2*units("turret")+units("benchkit")+units("relay_pad")+2*units("press")+units("dome")
func powered()->bool:return supply()>=demand()
func active(kind:String)->int:
	if kind in ["turret","benchkit","relay_pad","press","dome"] and not powered():return 0
	return units(kind)
func protected_at(point:Vector3)->bool:
	for k in plots:
		if plots[k].kind not in ["hut","light","wall"]: continue
		if location(int(k)).distance_to(Vector2(point.x,point.z))<(2.7 if plots[k].kind=="hut" else 1.83): return true
	return false

func speed(p:Vector3)->float:
	var i:=nearest(p)
	if plots.get(str(i),{}).get("kind","") in ["stone","floor"] and Vector2(p.x,p.z).distance_to(location(i))<1.24:return 1.44
	return 1.

func cycle(i:int)->float:
	var p:Dictionary=plots[str(i)]
	var period:float={"dome":87.,"store":126.,"solar":120.,"catcher":75.,"nursery":100.,"benchkit":110.}.get(p.kind,0.)
	if p.kind=="nursery":
		for k in plots:
			if plots[k].kind!="catcher":continue
			if location(int(k)).distance_to(location(i))<=4.49:
				period=53.
				break
	return period
func remaining(i:int,f)->int:
	return maxi(0,ceili(plots[str(i)].last+cycle(i)-f.seconds))
func harvest(i:int,f)->String:
	if not plots.has(str(i)):return "尚未建造。"
	var p:Dictionary=plots[str(i)]
	if p.kind in ["benchkit","dome","press","relay_pad"] and not powered():return "电力不足，需要补充日光电池板。"
	if p.kind=="press":
		if f.bag.ore<2:return "需要两份辉铜矿。去旧井架周围寻找矿脉。"
		f.give({"ore":2},-1)
		f.give({"plate":p.level})
		return "精炼铜板 × %d"%p.level
	if cycle(i)<=0.:return TIP[p.kind]
	var wait:=remaining(i,f)
	if wait>0:return "距离下一次收取还需 %d 秒。"%wait
	var factor:int=p.level
	if p.kind=="catcher":
		if drinks>=9:return "热饮已满。按 T 喝一壶。"
		drinks=mini(9,drinks+factor)
		p.last=f.seconds
		return "装好热饮    /    还剩 %d 壶，按 T 饮用"%drinks
	var prize:Dictionary={"dome":{"fruit":3*factor,"spore":factor},"store":{"meal":factor},"solar":{"cell":factor},"nursery":{"fruit":3*factor},"benchkit":{"alloy":2*factor}}[p.kind]
	f.give(prize)
	p.last=f.seconds
	return "已收取    /    "+f.describe(prize)
func drink(g)->void:
	if drinks<=0:
		g._note("热饮用完了。可在南滩的集雨塔收取。")
		return
	var f=g.journey.field
	drinks-=1
	f.heat=minf(100.,f.heat+63.)
	f.food=minf(100.,f.food+13.)
	f.hurt_timer=0.
	g.encounters.energy=100.
	g.journey.save()
	g.audio.chime("leaf")
	g._note("热饮驱散寒意，脉冲枪充满电。剩余 %d 壶"%drinks)

func facts()->Dictionary:
	return {"plots":plots.duplicate(true),"drinks":drinks,"wins":wins,"kit":first_kit}
func read_facts(data:Variant,f)->bool:
	if not data is Dictionary or not data.get("plots",{}) is Dictionary:return false
	if not data.get("kit",false) is bool:return false
	for k in ["wins","drinks"]:
		var val=data.get(k,0)
		if not f.number(val,0.,9. if k=="drinks" else 1000000.) or int(val)!=val:return false
	for k in data.get("plots",{}):
		if not k is String or not k.is_valid_int() or str(int(k))!=k or int(k)<0 or int(k)>=columns*rows:return false
		var p=data.plots[k]
		if not p is Dictionary or p.get("kind","") not in KINDS:return false
		if not f.number(p.get("level"),1.,2.) or p.level!=int(p.level) or not f.number(p.get("last"),0.,f.seconds+.01):return false
		if p.level>1 and not upgradable(p.kind):return false
		if not p.get("turn",false) is bool:return false
		plots[k]={"kind":p.kind,"level":int(p.level),"last":float(p.last),"turn":p.get("turn",false)}
	wins=int(data.get("wins",0))
	drinks=int(data.get("drinks",0))
	first_kit=data.get("kit",false)
	return true

