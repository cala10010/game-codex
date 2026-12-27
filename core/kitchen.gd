extends RefCounted
## Supply stops on the way to Ahe's stove. No separate inventory, progress
## flags or reserved ingredients. Recheck the current bag after every pickup.
const SCRAP:=["p13","p1","p18","p6"]
const CELLS:=["p14","p2","p8"]
const FRUIT:=["p11","p15","p10","p4"]
const COST=preload("res://core/field.gd").RECIPES.stove


static func first(f,spots:Array)->String:
	for id in spots:
		if f.ready_in(id)==0:return id
	return ""


static func repair(f,from_ship:=false)->String:
	var cell:bool=f.bag.cell<COST.cell
	var alloy:int=maxi(COST.alloy-f.bag.alloy,0)
	# A battery case contains one piece of alloy as well. Avoid a
	# needless detour to the scrap pile if this will finish the repair.
	if cell:
		var box:="p2" if from_ship and f.ready_in("p2")==0 else first(f,CELLS)
		if box!="":return box
		if alloy<=1:return "river_hut"
	if alloy>0:
		if from_ship and f.ready_in("p1")==0:return "p1"
		var scrap:=first(f,SCRAP)
		if scrap!="":return scrap
		if alloy==1:
			var spare:=first(f,CELLS)
			if spare!="":return spare
		return "river_hut"
	return ""


static func forage(q)->String:
	var f=q.field
	var crop:bool=q.shift.growth(f.seconds)==0
	var berries:=first(f,FRUIT)
	if berries=="p11":return berries
	if crop:return "steps_garden"
	return berries if berries!="" else "river_hut"


static func missing(q,action:String)->String:
	var f=q.field
	var s=q.shift
	match action:
		"build","salvage","find_fire":
			if not s.stove:return repair(f)
		"soup":
			if f.bag.fruit<1:return forage(q)
			if s.flask==0:return "rain_tank"
		"bake":
			if f.bag.fruit<2:return forage(q)
		"plant","tea":
			if s.flask==0:return "rain_tank"
	return ""


static func target(q)->String:
	var f=q.field
	var s=q.shift
	if not s.stove:
		var part:=repair(f,true)
		if part!="":return part
	if f.bag.fruit<1 or (s.flask==0 and f.bag.fruit<2):
		var fruit:=forage(q)
		if fruit=="river_hut" and f.bag.fruit==1:return "rain_tank"
		return fruit
	return "river_stove"


static func label(id:String)->String:
	if id in FRUIT:return "找灯果"
	if id in CELLS:return "找电源箱"
	if id in SCRAP:return "找废金属"
	if id=="steps_garden":return "去摘灯果"
	if id=="rain_tank":return "去接水"
	if id=="river_hut":return "去小屋歇脚"
	return ""


static func caption(q)->String:
	var id:=target(q)
	if id in CELLS:return "开电源箱，取电池和废合金"
	if id in SCRAP:return "捡废金属，修芦湾暖炉"
	if id in FRUIT:return "采两枚灯果，带去暖炉"
	if id=="steps_garden":return "温室灯果熟了，摘一把"
	if id=="river_hut":return "附近找遍了，去小屋歇一晚"
	if id=="rain_tank":return "去东岸接一杯净水煮汤"
	if not q.shift.stove:return "带齐了，去西岸修暖炉"
	if q.field.bag.meal>=99:return "饭盒满了，按 H 吃一份"
	return "去暖炉熬一碗果汤" if q.shift.flask>0 else "去暖炉烤两枚灯果"
