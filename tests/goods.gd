extends SceneTree
const Field=preload("res://core/field.gd")
const Bag=preload("res://ui/inventory.gd")
var g
var checks:=0
var errors:=0

func _initialize()->void:call_deferred("run")

func check(ok:bool,label:String)->void:
	checks+=1
	if ok:return
	errors+=1
	push_error("GOODS "+label)

func press(code:int)->void:
	var e:=InputEventKey.new()
	e.pressed=true
	e.keycode=code
	g._unhandled_input(e)

func click(box:Rect2)->void:
	var e:=InputEventMouseButton.new()
	e.position=box.get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._unhandled_input(e)

func run()->void:
	var f=Field.new()
	for id in Field.SHOP:
		var selling:bool=id in Field.SALES
		var cost:int=Field.SALES[id][1] if selling else Field.PRICES[id]
		var material:String=Field.SALES[id][0] if selling else id
		for money in [0,cost-1,cost,99989,99990,99998,99999]:
			for count in [0,1,98,99,100,99999]:
				f.bag.coin=money
				f.bag[material]=count
				var snapshot:Dictionary=f.bag.duplicate()
				var ok:bool=(count>0 and money+cost<=99999) if selling else (money>=cost and count<99)
				check((f.trade_issue(id)=="")==ok,"issue "+id)
				check(f.trade(id)==ok,"transaction "+id)
				if ok:
					snapshot[material]+=(-1 if selling else 1)
					snapshot.coin+=(cost if selling else -cost)
				check(f.bag==snapshot,"atomic "+id)
	f=Field.new()
	f.bag.alloy=8
	f.bag.cell=4
	f.bag.fiber=5
	check(f.craft("garden",0),"plant")
	f.bag.fiber=99999
	var before:Dictionary=f.facts().duplicate(true)
	check(not f.dismantle(0) and f.facts()==before,"no lost materials, timers or building")
	f.bag.fiber=99997
	check(f.dismantle(0) and f.bag.fiber==99999 and f.bag.cell==4 and not f.next_harvest.has("plot0"),"refund")
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	g._visit("pump")
	f=g.journey.field
	before=f.bag.duplicate()
	press(KEY_I)
	click(Bag.SUBMIT)
	check(f.bag==before and "苇纤维" in g.menu.tip,"shortage")
	press(KEY_UP)
	click(Bag.SUBMIT)
	check(f.gear.has("lantern") and f.bag.cell==0 and f.bag.fiber==0,"lamp")
	before=f.bag.duplicate()
	click(Bag.SUBMIT)
	check(f.bag==before and "已经装备" in g.menu.tip,"once")
	f.food=5.
	click(Bag.EAT)
	check(f.food==60. and g.panel=="pack","food")
	click(Bag.RACK)
	check(g.panel=="rack","workbench")
	press(KEY_I)
	click(Bag.RETURN)
	check(g.panel=="","back")
	g.menu.open_page(g,"shop")
	before=f.bag.duplicate()
	click(Bag.EAT)
	check(f.bag==before,"hidden")
	press(KEY_UP)
	f.bag.coin=99997
	f.bag.glass=1
	click(Bag.SUBMIT)
	check("放不下" in g.menu.tip and f.bag.glass==1 and f.bag.coin==99997,"no overflow")
	f.bag.coin=0
	click(Bag.SUBMIT)
	check(f.bag.glass==0 and f.bag.coin==10 and "10" in g.menu.tip,"sale")
	click(Bag.RETURN)
	check(g.panel=="","shop back")
	print("GOODS / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
