extends RefCounted
## Field resources stay connected to the persistent clock. Wildlife uses
## the same bank elevations as the player. No extra physics bodies per plant.
const Props=preload("res://world/props.gd")
const WIDTH={"ore":1.59,"spore":1.02,"resin":1.17,"scrap":1.02,"cache":.73,"crystal":.91,"bloom":1.07,"berry":1.01,"reed":1.14}
const POSES={
	"idle":[
		"     xxx     xxx     ",
		"    xwwixxxxxiwwx    ",
		"    xwiiypgpyiiwx    ",
		"   xgpypplylppypgx   ",
		"   xppplppppplpppx   ",
		"   xggexxxxxxxeggx   ",
		"   xbggeeewweeegbx   ",
		" xxppbgeewwwwegbppxx ",
		"xpglgbgeewwwwegbglgpx",
		"xggggbgeeyyyyegbggggx",
		" xbbxggbbeeebbggxbbx ",
		"  xoxoyoxxxxyoyoxox  ",
		"   xx xx     xx xx   "],
	"kick":[
		"     xxx     xxx     ",
		"    xwwixxxxxiwwx    ",
		"    xwiiypgpyiiwx    ",
		"   xgpypplylppypgx   ",
		"   xppplppppplpppx   ",
		"   xggexxxxxxxeggx   ",
		"    xggeeewweeeggx   ",
		"    xpggewwwweggpx   ",
		"   xpgbggeeeeggbgpx  ",
		"   xpgbxgbyybgxbgpx  ",
		"   xgg xgxxxxgx ggx  ",
		" xgggx xox  xox xgggx",
		" xoyo  xx    xx  ooyx",
		" xx               xx "]
}
const PALETTE={"x":"141f36","i":"142642","w":"fffada","e":"f2c16d","o":"ee7339","p":"8ec64d","l":"c7ed67","g":"399d6c","b":"24616b","y":"fcdf49"}
var shoal:=preload("res://world/shoal.gd").new()
var fauna:=preload("res://world/fauna.gd").new()
var reeds:={}
var frogs:=[]
var poses:={}
var last_state:=""
var half_tick:=0.

func load_area(g)->void:
	reeds.clear()
	frogs.clear()
	last_state=""
	half_tick=0.
	for id in g.forage:
		var point: Array=g.forage[id]
		var root:=Node3D.new()
		g.site.add_child(root)
		root.position=g.at(point[1])
		var s:=Props.place(root,{"resin":"maple","spore":"fungus"}.get(point[0],point[0]), Vector3.ZERO,WIDTH[point[0]],Color.WHITE,.43)
		reeds[id]=[root,s]
	refresh(g)
	var homes:Array={
		"forest":[Vector2(-9.1,2.44),Vector2(4.7,-5.),Vector2(-14.19,-7.24),Vector2(13.33,5.97)],
		"haven":[Vector2(-4.12,-.24),Vector2(-7.92,4.69)],
		"dam":[Vector2(-9.83,3.4)],"pump":[Vector2(-4.74,4.41),Vector2(-3.92,18.14),Vector2(4.37,12.48)]
	}.get(g.journey.zone,[])
	for home in homes: spawn_frog(g,home)
	fauna.load_area(g)
	shoal.load_area(g)

func refresh(g)->void:
	var f=g.journey.field
	for id in reeds:
		var s:Sprite3D=reeds[id][1]
		var kind:String=g.forage[id][0]
		var dormant:bool=kind=="bloom" and not f.night()
		var wilted:bool=f.ready_in(id)>0
		reeds[id][0].visible=not wilted or kind in ["berry","bloom","reed"]
		s.scale=Vector3.ONE*(.23 if wilted else (.52 if dormant else 1.))
		s.modulate=Color("406a61") if wilted else (Color("376576") if dormant else Color.WHITE)
		if kind=="reed": s.material_override.set_shader_parameter("animate",.083 if f.weather()==1 else .033)
	for frog in frogs:
		frog.root.visible=g.journey.zone=="forest" and g.journey.log.done("wheel") or f.weather()!=2 or f.night()

func frog_texture(id:String)->Texture2D:
	if poses.has(id): return poses[id]
	var body:=Image.create(22,15,false,Image.FORMAT_RGBA8)
	for y in range(POSES[id].size()):
		var line:String=POSES[id][y]
		for x in range(line.length()):
			var c:=line[x]
			if c in PALETTE: body.set_pixel(x,15-POSES[id].size()+y,Color(PALETTE[c]))
	poses[id]=ImageTexture.create_from_image(body)
	return poses[id]

func spawn_frog(g,where:Vector2)->void:
	var root:=Node3D.new()
	g.site.add_child(root)
	var s:=Sprite3D.new()
	root.add_child(s)
	root.position=g.at(where)
	s.texture=frog_texture("idle")
	s.pixel_size=.019
	s.alpha_cut=SpriteBase3D.ALPHA_CUT_DISCARD
	s.texture_filter=BaseMaterial3D.TEXTURE_FILTER_NEAREST
	s.rotation_degrees.x=-32.
	s.offset.y=7.45
	Props.shade(root,Vector3.ZERO,.52,.27)
	frogs.append({"root":root,"sprite":s,"home":root.position,"end":root.position,"start":root.position,
		"wait":float(frogs.size())*1.25+1.7,"hop":0.,"n":0})

func update(g,dt:float)->void:
	fauna.update(g)
	shoal.update(g,dt)
	half_tick-=dt
	if half_tick<=0.:
		half_tick=.28
		refresh(g)
	for frog in frogs:
		var body:Node3D=frog.root
		if not body.visible: continue
		var s:Sprite3D=frog.sprite
		frog.wait-=dt
		if frog.hop>0.:
			frog.hop=maxf(0.,frog.hop-dt)
			var u:float=1.-frog.hop/.48
			body.position=frog.start.lerp(frog.end,u)
			s.position.y=1.73*u*(1.-u)
			s.texture=frog_texture("kick" if u<.82 else "idle")
		else:
			s.scale.y=1.+.043*sin(g.anim_time*5.6+frog.n*1.47)
			var diff:Vector3=body.position-g.hero.position
			var shy:bool=diff.length()<1.32 and g.hero.moving
			if frog.wait>0. and not shy: continue
			frog.n+=1
			frog.wait=2.7+1.2*cos(frog.n*2.53)
			var angle:float=atan2(diff.z,diff.x) if shy else float(frog.n)*2.34+frog.home.x
			var to:=body.position+Vector3(cos(angle),0.,sin(angle))*(1.16 if shy else .73)
			if to.distance_to(frog.home)>1.63 or not g.site.can_stand(to):
				to=frog.home
			if absf(body.position.y-g.site.ground(to).y)>.30: continue
			frog.hop=.48
			frog.start=body.position
			frog.end=g.site.ground(to)
			s.flip_h=(to.x<body.position.x)

func use(g,id:String)->bool:
	var q=g.journey
	var log=q.log
	var f=q.field
	var p:=[]
	var event:="chat_done"
	match id:
		"survey":
			if not log.done("survey"):
				event="survey"
				p=[[id,"箱内留着一副听诊器、一块电池和伊芙的野外笔记。\n“雨苇的根堵住水车了。树蛙没法把卵送到下游。”"],
					["eve","“先去一趟北岸。旧水车只缺两块废合金和一块电池。\n如果蛙声回来了，请到老树下一趟。”"]]
			else:
				p=[[id,"水车在北岸中央，树蛙巢在西北角。\n晴时树蛙躲进树洞，水车修复后河边全天都有水声。"]]
		"wheel":
			if log.done("wheel"):
				p=[[id,"小水轮带动了下游的踏板。现在可以从中间过河了。"]]
			elif not f.can_pay({"alloy":2,"cell":1}):
				p=[[id,"检修需要两块废合金和一块电池。\n西北有废料，东边有电源箱。先翻一翻南岸的观测箱也行。"]]
			else:
				event="wheel"
				p=[[id,"用废合金 × 2 和电池 × 1 修复水轮。\n转动的齿轮会放下南北岸之间的检修踏板。\n按 E 装入零件，Esc 放回背包。"]]
		"roost":
			if not log.done("wheel"):
				p=[[id,"树洞下方只剩湿泥。几只青绿色的树蛙缩在叶背。\n河水需要重新流起来。"]]
			elif not log.done("roost"):
				event="roost"
				p=[[id,"你屏住呼吸。第一只树蛙从树根跳下，第二只、第三只……\n等你数到十二，整个河岸都在唱歌。"],
					["hero","树蛙脚上粘着金色的云苔。风停时，孢子都飘向东北边的断崖。带一小包去看看。"]]
			else:
				p=[[id,"一串蛙卵挂在叶尖上。伊芙一定会想知道这件事。"]]
		"ruin":
			if not log.done("ruin"):
				event="ruin"
				p=[["voice","“不要爬上旧轨道。风向一变，连船都会被吹进山里。”\n——第七号护林站，最后一次广播"],
					["hero","拆掉断线的小齿轮，信号总算稳了。\n山崖上有一座空花圃，进水孔还没有堵。"]]
			else:
				p=[[id,"新的信号沿着高架桥传出去。越来越远的地方，陆续有小灯亮起。"]]
		"sprout":
			if not log.done("roost"):
				p=[[id,"花圃里的土是湿的，标签上写着“云苔”。\n不妨回萤川林看看老树下的蛙巢。"]]
			elif not log.done("ruin"):
				p=[[id,"花圃下面埋着一条线，另一头接在附近的信号塔上。"]]
			elif not log.done("garden_ledge"):
				event="garden_ledge"
				p=[[id,"你把云苔种在迎风的坡面。头顶的探照灯转过来，花圃亮起一丛浅蓝。\n信号塔发来了第二种声音，听着很像河边的蛙鸣。"]]
			else:
				p=[[id,"叶尖滚落一颗水珠。一会儿，又是一颗。"]]
		_: return false
	g._dialog(p,event)
	return true

static func after(g,id:String)->void:
	var q=g.journey
	if id not in ["survey","wheel","roost","ruin","garden_ledge"] or q.log.done(id): return
	var f=q.field
	match id:
		"survey":
			f.give({"cell":1,"alloy":2})
			g._note("获得修理包    /    北岸水车需要检修")
		"wheel":
			var cost={"cell":1,"alloy":2}
			if not f.can_pay(cost): return
			f.give(cost,-1)
			g._note("水轮重启    /    河心检修踏板已展开")
		"roost":
			g._note("找到了云苔孢子    /    沿东北小路去断崖")
		"ruin":
			f.give({"cell":1,"coin":5})
			g._note("护林站信号恢复    /    获得备用电池和港币")
		"garden_ledge":
			f.give({"glass":1,"fruit":4})
			g._note("云顶开花    /    获得回声晶和灯果，回港找伊芙")
	q.log.mark(id)
	if id in ["wheel","ruin","garden_ledge"]: g.refresh_scenery()
	q.save()
	g.audio.chime("leaf")

