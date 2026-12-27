extends RefCounted
## Placement mode is superimposed on the real yard. Navigation, collision and
## cursor positions all share the exact footprint defined in Habitat.
const H=preload("res://core/habitat.gd")
var cell:=27
var blueprint:=0
var status:=""
var old_view:=0

func enter(g)->void:
	cell=H.nearest(g.hero.position)
	status=""
	old_view=g.view_mode
	g.panel="plan"
	g.hero.moving=false
	g.view_mode=0
	g.zoom=12.5
	g._camera(1.,true)

func edit(g,key:int)->void:
	var q=g.journey
	var base=q.base
	var f=q.field
	var x:=cell%H.WIDTH
	var y:=int(cell/H.WIDTH)
	var result:=""
	var operation:=""
	status=""
	match key:
		KEY_ESCAPE,KEY_B:
			g.panel=""
			g.view_mode=old_view
			g.zoom=g.Scale.CAMERA[old_view]
			g._camera(1.,true)
			return
		KEY_A,KEY_LEFT: x=posmod(x-1,H.WIDTH)
		KEY_D,KEY_RIGHT: x=posmod(x+1,H.WIDTH)
		KEY_W,KEY_UP: y=posmod(y-1,H.HEIGHT)
		KEY_S,KEY_DOWN: y=posmod(y+1,H.HEIGHT)
		KEY_Q: blueprint=posmod(blueprint-1,H.KINDS.size())
		KEY_F,KEY_TAB:blueprint=posmod(blueprint+1,H.KINDS.size())
		KEY_E,KEY_SPACE,KEY_ENTER:
			operation="已安装"
			result=base.place(f,cell,H.KINDS[blueprint],g.hero.position)
		KEY_X:
			operation="已回收全部建材"
			result=base.remove(f,cell)
		KEY_R:
			operation="升级完成"
			result=base.improve(f,cell)
		_:
			if key>=KEY_1 and key<=KEY_9:blueprint=key-KEY_1
			else:return
	cell=y*H.WIDTH+x
	if operation=="":
		g.audio.chime("tick")
		return
	if not result.is_empty():
		status=result
		g.audio.chime("alert")
		return
	status=operation
	g.rebuild_yard()
	g._update_targets()
	q.save()
	g.audio.chime("found")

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
	if not q.base.plots.has(str(i)):return true
	var kind:String=q.base.plots[str(i)].kind
	if kind=="hut":
		g.menu.open_page(g,"sleep")
	else:
		g._note(q.base.harvest(i,q.field))
		q.save()
		g.audio.chime("leaf")
	return true

