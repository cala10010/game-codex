extends SceneTree
## Flood-fill the actual movement mask. Each destination must be targetable,
## not merely inside the bounds of a scene or visually next to a walkway.
const Atlas=preload("res://core/atlas.gd")
const Places=preload("res://core/landmarks.gd")
var STEP:=.19
var g
var failures:=0
var checks:=0
var examined:=0
func _initialize()->void:
	call_deferred("run")

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failures+=1
		push_error("ROUTING "+g.journey.zone+" "+label)

func run()->void:
	g=load("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	g.journey.field.seconds=435.
	for branch in ["","bridge","roof"]:
		var q=g.journey
		q.lamp=branch
		q.stage=2 if branch=="" else 4
		if branch=="bridge":
			q.log.mark("wheel")
			q.log.mark("planks")
			q.log.mark("bypass")
			q.log.mark("guardian")
			q.log.mark("show")
			q.log.mark("lift")
			q.log.mark("address")
			q.field.give({"cell":14,"alloy":24,"fiber":24})
			for i in range(6): q.field.craft(q.field.STRUCTURES[i%3],i)
		for zone in Atlas.ARRIVALS:
			if branch=="roof" and zone not in ["pump","port"]: continue
			g._visit(zone)
			STEP=.48 if zone=="wild" else .19
			var start:Vector2=Atlas.ARRIVALS[zone]
			var grid:=search(start)
			check(g.site.can_stand(g.at(start)),"arrival "+str(start))
			for name_id in Places.LINKS:
				var link=Places.LINKS[name_id]
				if link[0]==zone:
					check(g.site.can_stand(g.at(link[1])) and grid.has((link[1]/STEP).round()),"link "+name_id+" -> "+str(link[1]))
			var found=0
			for id in g.poi:
				var point:Vector3=g.poi[id]
				var coordinate:=(Vector2(point.x,point.z)/STEP).round()
				var ok:=false
				for dx in range(-8,9):
					if ok:break
					for dz in range(-8,9):
						var cell:=coordinate+Vector2(dx,dz)
						if cell not in grid: continue
						var pos:Vector3=g.at(cell*STEP)
						if pos.distance_to(point)>1.48: continue
						var closest:=best_target(pos)
						if closest==id:
							ok=true
							found+=1
							break
				check(ok,"unreachable "+id+" at "+str(point))
			print("%s %s    %d/%d points   %d tiles"%[zone,branch if branch else "early",found,g.poi.size(),grid.size()])
			await process_frame
	print("ROUTING: %d checks / %d failures   %d points sampled"%[checks,failures,examined])
	g.queue_free()
	await process_frame
	quit(1 if failures else 0)

func best_target(p:Vector3)->String:
	# Use the game selector, including overlapping NPCs and short-reach items.
	g.hero.position=p
	g._update_targets()
	return g.nearby

func search(start:Vector2)->Dictionary:
	var first:=(start/STEP).round()
	var todo:Array[Vector2]=[first]
	var grid={first:true}
	var seen={first:true}
	var cursor:=0
	while cursor<todo.size():
		var here:Vector2=todo[cursor]
		cursor+=1
		for d in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
			var p:Vector2=here+d
			if p in seen: continue
			seen[p]=true
			var v:Vector2=p*STEP
			examined+=1
			if g.site.can_stand(Vector3(v.x,0,v.y)):
				grid[p]=true
				todo.append(p)
	return grid

