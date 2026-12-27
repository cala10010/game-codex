extends RefCounted
const Kit=preload("res://core/loadout.gd")
const TABS=["武器","外装与工具","消耗品","同伴"]
var tab:=0
var cursor:=0
var tip:=""

func selected()->String:
	return Kit.PAGES[tab][cursor]

func open(g)->void:
	g.panel="rack"
	tip=""
	g.audio.chime("ui")

func handle(g,key:int)->void:
	var kit=g.journey.kit
	var id:=selected()
	if key in [KEY_R,KEY_ESCAPE]:
		g.panel=""
		return
	if key in [KEY_I,KEY_V,KEY_O,KEY_L,KEY_N]:
		g.menu.open_page(g,g.menu.COMMANDS[key])
		return
	if key==KEY_B and not g.watch.active and g.journey.zone in ["bank","wild"]:
		g.builder.enter(g)
		return
	tip=""
	if key in [KEY_LEFT,KEY_A,KEY_TAB,KEY_D,KEY_RIGHT]:
		tab=posmod(tab+(-1 if key in [KEY_LEFT,KEY_A] else 1),TABS.size())
		cursor=0
	elif key in [KEY_W,KEY_UP,KEY_S,KEY_DOWN]:
		cursor=posmod(cursor+(-1 if key in [KEY_W,KEY_UP] else 1),Kit.PAGES[tab].size())
	elif key in [KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER]:
		tip=kit.equip(id,g.journey)
		g._update_targets()
		if tip.begins_with("制作完"):g.audio.chime("build")
		else:g.audio.chime("ui")
		g.journey.save()
	elif key in [KEY_F,KEY_Z] and id in kit.stock:
		kit.quick=id
		tip="已放入快捷栏    /    关闭面板后按 Z 使用"
		g.audio.chime("ui")
		g.journey.save()

