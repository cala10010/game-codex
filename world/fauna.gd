extends RefCounted
## Species and their restored habitats. All sightings use persistent clock
## time. Leaving an area or opening the map cannot reroll an observation.
const Props=preload("res://world/props.gd")
const Puppet=preload("res://actors/puppet.gd")
const HOME={
	"axolotl":["forest",Vector2(.1,2.46),1.12],
	"otter":["dam",Vector2(-1.87,4.67),1.39],
	"goldwing":["ridge",Vector2(8.66,3.83),1.36]}
const DATA=[
	["frog","玻璃树蛙","萤川林  /  西北的树洞","水车停下后，它把蛙卵留在叶背。每转动一次水轮，就有一串蝌蚪落进溪流。","走近会惊动它。修好水车后，在老树下按 E 记录蛙鸣。"],
	["axolotl","青苇螈","萤川林  /  中桥南岸","长鳃会挂住水里的苇絮。它们挤在一起晒太阳时，看上去像长了腿的花。","恢复水流后，到观测箱东北侧的浅滩观察。"],
	["otter","背晶獭","沉钟水闸  /  南侧岸边","背上的晶石是从秘库门口捡回来的。雨季，两只水獭合起来能搭一座很小的灯塔。","闸蟹停机后才敢上岸。低潮时它会潜到水边，藏好晶石。"],
	["goldwing","金翅夜蝶","云轨断崖  /  南侧花圃","云苔开花后，整群蝴蝶借着信号塔的光横渡山谷。它们用翅膀听风。","种好云苔。入夜后，往花圃西边走几步就能听见振翅。"],
	["drone","巡检机","泵站遗址  /  北栈道","这台机器只认一枚过期了三百年的通行证。它会先用瞄准线警告闯入者。","离开它的锁定方向。也可以趁南侧泄洪口退水时通过。"],
	["moth","织电蛾","萤川林  /  北岸","旧电缆上的铜丝是它的巢材。有人见过第二只沿着管道飞向泵站。","会刻意拉开距离。抓住它停下来蓄力的机会，用脉冲枪射击。"],
	["warden","沉钟闸蟹","沉钟水闸  /  旧闸门","修闸时留下的维护机。它听命于两个制动阀，西北角和东南角各一只。","靠近时会举钳重砸，退到橙圈外。拉下两只制动阀也能让它安静休眠。"],
	["ram","机械角兽","南滩与水闸  /  值守时","追逐强光的旧引航机。起跑前会把角贴向地面，留下一条笔直的冲撞线。","优先守住信标。第三刀可以同时扫到身边其他敌人。护栏能拖慢营地内的角兽。"],
	["jelly","浮游电母","南滩与水闸  /  值守时","航道标记失效后，它开始对一切会移动的东西发报。三发一组，正中一发能击穿信标。","等它发射后侧闪。冲过飞弹可以充能，短时间内强化刀击。"],
	["oracle","潮汐守望者","停摆天穹  /  钟心","驻守在天穹的机械游龙。每次钟摆回到起点，它都会再数一遍没能回家的乘客。","远离脚下的潮圈，沿环射间隙走。拨动西月、东日、南星三盘唤醒它。"]
]
var residents:={}

func load_area(g)->void:
	residents.clear()
	for species in HOME:
		var data:Array=HOME[species]
		if data[0]!=g.journey.zone:continue
		var root:=Node3D.new()
		g.site.add_child(root)
		root.position=g.at(data[1])
		var sprite:=Puppet.make(root,species,data[2])
		Props.shade(root,Vector3.ZERO,data[2],.33)
		residents[species]={"node":root,"sprite":sprite,"home":root.position}
	update(g)

func update(g)->void:
	var q=g.journey
	var f=q.field
	for species in residents:
		var entry:Dictionary=residents[species]
		var animal:Node3D=entry.node
		var sprite:Sprite3D=entry.sprite
		match species:
			"axolotl":animal.visible=q.log.done("wheel")
			"otter":animal.visible=q.log.done("guardian") and not g.watch.active
			"goldwing":animal.visible=q.log.done("garden_ledge") and f.night()
		if not animal.visible:continue
		var t:float=f.seconds
		var base:Vector3=entry.home
		var close:bool=animal.position.distance_to(g.hero.position)<1.48
		var phase:float=t*{"axolotl":1.38,"otter":1.62,"goldwing":3.01}[species]
		Puppet.set_frame(sprite,0,fposmod(phase,1.))
		match species:
			"goldwing":
				animal.position=g.site.ground(base+Vector3(.76*cos(t*.9),0.,sin(t*.67)*.44))
				sprite.position.y=.82+sin(t*4.)*.15
				sprite.rotation_degrees.z=6.*sin(t*1.55)
			"axolotl":
				var cycle:=sin(t*.66)
				var next:=base+Vector3(cycle*.86,0.,.18*cos(t*.96))
				if g.site.can_stand(next):animal.position=g.site.ground(next)
				sprite.flip_h=g.hero.position.x>animal.position.x if close else cos(t*.66)>0.
				sprite.position.y=.065*absf(sin(t*6.))
				sprite.rotation_degrees.z=1.9*sin(t*3.)
			"otter":
				var wait:=clampf(cos(t*.74)*1.82,-1.,1.)
				var slide:=smoothstep(.05,.45,sin(fposmod(t,32.)/13.*PI)) if f.low_tide() else 0.
				animal.position=g.site.ground(base+Vector3(1.47*wait,0.,.74*slide))
				sprite.flip_h=g.hero.position.x>animal.position.x if close else sin(t*.74)<0.
				sprite.rotation_degrees.z=(9.*slide+1.4*sin(t*2.1))*(-1. if sprite.flip_h else 1.)
				sprite.position.y=.087*absf(sin(t*11.))*(1.-absf(wait))

func include_points(points:Dictionary)->void:
	for id in residents:
		var root:Node3D=residents[id].node
		if root.visible:points[id]=root.position

static func observed(q,id:String)->bool:
	match id:
		"drone":return q.won
		"frog":return q.log.done("roost")
		"moth":return q.log.done("moth") or q.log.done("moth2")
		"warden":return q.log.done("guardian")
		"ram","jelly":return q.base.wins>0
		_:return q.log.done(id)

static func total(q,animals_only:=false)->int:
	var count:=0
	for i in range(4 if animals_only else DATA.size()):
		if observed(q,DATA[i][0]):count+=1
	return count

static func next(q)->String:
	for id in ["roost","axolotl","otter","goldwing"]:
		if not q.log.done(id):return id
	return "eve"

func use(g,id:String)->bool:
	if not residents.has(id) or not residents[id].node.visible:return false
	var q=g.journey
	for i in range(1,4):
		if DATA[i][0]!=id:continue
		if q.log.mark(id):
			q.field.give({"fruit":1,"fiber":1})
			q.save()
			g.audio.chime("leaf")
			g._note("新增观察    /    "+DATA[i][1]+"    ·    灯果、苇纤维各一份")
		g.menu.open_page(g,"species")
		g.menu.index=i
	return true
