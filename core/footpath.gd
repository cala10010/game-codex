extends RefCounted
## The map samples the same terrain and solid footprints as walking.
## A route ends at an actual interaction point, never inside a prop.
const Atlas=preload("res://core/atlas.gd")
const DEPTH={"port":Vector2(preload("res://world/quay.gd").BACK,5.95),"pump":Vector2(preload("res://world/intake.gd").BACK,preload("res://world/intake.gd").FRONT),"wild":Vector2(-32.,32.),"bank":Vector2(-6.65,9.98),"haven":Vector2(-9.,5.95),"forest":Vector2(-11.1,10.47)}
var grid:=AStarGrid2D.new()
var step:=.23
var points:=PackedVector2Array()
var message:=""
var site_id:=0
var destination:=""
var crosses_floodway:=false
var length:=0.
var revision:=0
const Intake=preload("res://world/intake.gd")

func ensure(g)->void:
	# Neither night-shift map edits the walk mask in place. Rebuilding the
	# bridge spawns a new site. Construction in other zones can move supports.
	if g.journey.zone not in g.survey.AREAS or site_id!=g.site.get_instance_id():
		rebuild(g)

func rebuild(g)->void:
	site_id=g.site.get_instance_id()
	destination=""
	var zone:String=g.journey.zone
	var x:=Atlas.bounds(zone)
	var y:Vector2=DEPTH.get(zone,Vector2(-3.75,5.95))
	step=.38 if zone=="wild" else .21
	var first:=Vector2i(floori(x.x/step),floori(y.x/step))
	var last:=Vector2i(ceili(x.y/step),ceili(y.y/step))
	grid.clear()
	grid.region=Rect2i(first,last-first+Vector2i.ONE)
	grid.cell_size=Vector2.ONE*step
	grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for j in range(first.y,last.y+1):
		for i in range(first.x,last.x+1):
			if not g.site.on_ground(Vector3(i*step,0,j*step)):grid.set_point_solid(Vector2i(i,j))
	for rect in g.site.supports:
		var solid:Rect2=rect.grow(.126)
		var a:=Vector2i((solid.position/step).ceil())
		var b:=Vector2i((solid.end/step).floor())
		var overlap:=Rect2i(a,b-a+Vector2i.ONE).intersection(grid.region)
		if overlap.has_area():grid.fill_solid_region(overlap,true)
	if zone=="pump":
		# Give the low bridge rail a little clearance.
		for j in range(floori(14.2/step),ceili(17./step)+1):
			for i in range(-13,13):
				var cell:=Vector2i(i,j)
				if absf(grid.get_point_position(cell).y-15.61)>.79:grid.set_point_weight_scale(cell,1.38)
		# Prefer the dry patrol walk and, after repair, the short bridge.
		# Keep both banks of the low channel reachable for deliberate detours.
		for j in range(floori(2.55/step),ceili(5.95/step)+1):
			for i in range(-12,13):
				var cell:=Vector2i(i,j)
				if Intake.floodway(grid.get_point_position(cell)):grid.set_point_weight_scale(cell,2.2)
	points.clear()
	message=""

func nearest(pos:Vector2,g,id:="")->Array:
	var base:=Vector2i((pos/step).round())
	var reach:=1.49 if id!="" else .97
	var span:=ceili(reach/step)
	var candidates:=[]
	for y in range(-span,span+1):
		for x in range(-span,span+1):
			var cell:=base+Vector2i(x,y)
			if not grid.region.has_point(cell) or grid.is_point_solid(cell):continue
			var p:=grid.get_point_position(cell)
			var dist:=pos.distance_to(p)
			if dist>reach:continue
			if id!="" and g.nearest_target(g.at(p))!=id:continue
			var score:=dist if id=="" else absf(dist-.71)+.2*p.distance_to(Vector2(g.hero.position.x,g.hero.position.z))
			candidates.append([score,cell])
	candidates.sort_custom(func(a,b):return a[0]<b[0])
	return candidates

func preview(g,id:String)->void:
	revision+=1
	destination=id
	crosses_floodway=false
	length=0.
	points.clear()
	message="没有通路    /    可尝试搬移前方设施"
	if id not in g.poi:return
	var from:=Vector2(g.hero.position.x,g.hero.position.z)
	var dest:Vector3=g.poi[id]
	if g.nearest_target(g.hero.position)==id:
		points.append(from)
		message="已经到达    /    关闭地图，按 E 互动"
		return
	var starts:=nearest(from,g)
	if starts.is_empty():return
	var ends:=nearest(Vector2(dest.x,dest.z),g,id)
	for item in ends:
		var way:=grid.get_point_path(starts[0][1],item[1])
		if way.is_empty():continue
		points=way
		points[0]=from
		for i in range(1,way.size()):
			length+=points[i-1].distance_to(points[i])
			if g.journey.zone=="pump" and Intake.floodway(points[i]):crosses_floodway=true
		message="步行约 %.1f 米    /    "%length+g.point_name(id)
		if crosses_floodway:message+="    ·    经过泄洪口，等红灯熄灭再走"
		return

