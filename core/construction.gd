extends RefCounted
## Preview, relocate and rotate use the same clearance test as final placement.
## Relocation commits only when a new cell is confirmed.
const H=preload("res://core/habitat.gd")
const F=preload("res://core/frontier.gd")
var cell:=27
var blueprint:=0
var status:=""
var old_view:=0
var turn:=false
var moving:=-1
var blocked:={}

func enter(g)->void:
	var land=g.journey.settlement
	cell=land.nearest(g.hero.position)
	status=""
	old_view=g.view_mode
	moving=-1
	turn=false
	g.panel="plan"
	g.hero.moving=false
	g.view_mode=0
	g.zoom=12.5
	blocked.clear()
	if land.wild:
		for i in range(land.columns*land.rows):
			var v:Vector2=land.location(i)
			if F.protected(v):blocked[i]=true
			else:
				for j in range(g.site.fixed_size):
					if g.site.supports[j].grow(1.14).has_point(v):
						blocked[i]=true
						break
	g._camera(1.,true)

func clearance(g,kind:String)->String:
	var land=g.journey.settlement
	if cell in blocked:return "这里要留给河道、主路或自然资源。"
	if kind not in ["stone","floor"] and land.footprint(cell,kind,turn).grow(.15).has_point(Vector2(g.hero.position.x,g.hero.position.z)):
		return "角色站在占地范围里，请先走开一点。"
	return ""

func edit(g,key:int)->void:
	var q=g.journey
	var base=q.settlement
	var f=q.field
	var x:int=cell%base.columns
	var y:=int(cell/base.columns)
	var result:=""
	var operation:=""
	var source:=str(cell)
	status=""
	if moving>=0 and key in [KEY_X,KEY_R,KEY_Y]:
		status="搬迁中，按 E 落下或按 Esc 取消。"
		return
	match key:
		KEY_ESCAPE,KEY_B:
			if moving!=-1:
				moving=-1
				turn=false
				return
			g.panel=""
			g.view_mode=old_view
			g.zoom=g.Scale.CAMERA[old_view]
			g._camera(1.,true)
			return
		KEY_A,KEY_LEFT:x=posmod(x-1,base.columns)
		KEY_D,KEY_RIGHT:x=posmod(x+1,base.columns)
		KEY_W,KEY_UP:y=posmod(y-1,base.rows)
		KEY_S,KEY_DOWN:y=posmod(y+1,base.rows)
		KEY_Q:blueprint=posmod(blueprint-1,H.KINDS.size())
		KEY_F:blueprint=posmod(blueprint+1,H.KINDS.size())
		KEY_TAB:blueprint=9 if blueprint<9 else 0
		KEY_Y:
			if base.plots.has(source):
				moving=cell
				blueprint=H.KINDS.find(base.plots[source].kind)
				turn=base.plots[source].get("turn",false)
				status="移动中，选择新地块按 E 落下。Esc 取消。"
			else:status="选中设施才能移动。"
		KEY_Z:turn=not turn
		KEY_E,KEY_SPACE,KEY_ENTER:
			var kind:String=H.KINDS[blueprint] if moving<0 else base.plots[str(moving)].kind
			result=clearance(g,kind)
			if result=="":
				if moving>=0:
					if moving!=cell and base.plots.has(source):result="目的地已有设施。"
					else:
						var data:Dictionary=base.plots[str(moving)]
						base.plots.erase(str(moving))
						data.turn=turn
						base.plots[source]=data
						operation="设施已移动"
						moving=-1
				else:
					operation="已安装"
					result=base.place(f,cell,kind,g.hero.position,turn)
			else:operation="放置"
		KEY_X:
			moving=-1
			operation="已回收全部建材"
			result=base.remove(f,cell)
		KEY_R:
			operation="升级完成"
			result=base.improve(f,cell)
		_:
			if key>=KEY_1 and key<=KEY_9:blueprint=mini(H.KINDS.size()-1,key-KEY_1+(9 if blueprint>=9 else 0))
			else:return
	cell=y*base.columns+x
	if moving>=0:blueprint=H.KINDS.find(base.plots[str(moving)].kind)
	if not result.is_empty():
		status=result
		g.audio.chime("alert")
		return
	if operation=="":
		if base.wild:g._camera(1.,true)
		g.audio.chime("tick")
		return
	status=operation
	g.rebuild_yard()
	g._update_targets()
	q.save()
	g.audio.foley("build")

func jump(g,i:int)->void:
	var base=g.journey.settlement
	if base.active("relay_pad")<2:
		g._note("同一区域需要至少两座已通电的跃迁信标。")
		return
	var cells:=[]
	for k in base.plots:
		if base.plots[k].kind=="relay_pad":cells.append(int(k))
	cells.sort()
	var pos:Vector2=base.location(cells[(cells.find(i)+1)%cells.size()])
	for offset in [Vector2(0.,.78),Vector2(-1.,.58),Vector2(1.,.58),Vector2(0.,1.21)]:
		var landing:Vector3=g.at(pos+offset)
		if not g.site.can_stand(landing):continue
		g.hero.position=landing
		if g.journey.freight.following:g.place_cat()
		g._camera(1.,true)
		g.invincible=1.42
		g.audio.chime("travel")
		g._note("跃迁完成    /    按 E 前往下一座信标")
		g._update_targets()
		return
	g._note("目的地被挡住，请移动设施。")

func use(g,id:String)->bool:
	var q=g.journey
	if id=="kit":
		if not q.base.first_kit:
			q.base.first_kit=true
			q.field.give({"cell":3,"fiber":8,"fruit":2,"alloy":12})
			q.save()
			g._dialog([["sana","不用担心地租，退潮以前这儿都是海。货箱里有我攒下的建材，先把日光电池板架起来。"],
			["sana","按 B 打开工地。方向键选地，数字键选图纸。拆掉会退还材料。\n集雨塔离菜畦不要超过两格，炮台有电才能自动开火。"]],"chat_done")
		else: enter(g)
		return true
	if not id.begins_with("base_"):return false
	var i:=int(id.trim_prefix("base_"))
	if not q.settlement.plots.has(str(i)):return true
	var kind:String=q.settlement.plots[str(i)].kind
	if kind=="relay_pad":jump(g,i)
	elif kind=="hut":
		g.menu.open_page(g,"sleep")
	else:
		if kind=="catcher" and q.settlement!=q.base:q.settlement.drinks=q.base.drinks
		g._note(q.settlement.harvest(i,q.field))
		if kind=="catcher" and q.settlement!=q.base:
			q.base.drinks=q.settlement.drinks
			q.settlement.drinks=0
		q.save()
		g.audio.chime("leaf")
	return true

