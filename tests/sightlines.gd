extends SceneTree
## Foreground pass at playable coordinates, including old blind spots.
var g
var errors:=0
var total:=0

func _initialize()->void:call_deferred("run")

func expect(ok:bool,label:String)->void:
	total+=1
	if ok:return
	errors+=1
	push_error("SIGHT "+label)

func stand(x:float,z:float,snap:=true)->void:
	g.hero.position=g.at(Vector2(x,z))
	expect(g.site.can_stand(g.hero.position),"blocked at "+str(Vector2(x,z)))
	g._camera(1./60.,snap)

func inspect_mask(x:float,z:float)->void:
	var found:=false
	for s in g.cover.alpha:
		if absf(s.position.x-x)>.05 or absf(s.position.z-z)>.05:continue
		found=true
		var m:ShaderMaterial=s.material_override
		expect(m.get_shader_parameter("anchor_feet")==g.hero.position,"mask tracks hero")
		expect(m.get_shader_parameter("opacity")<.15,"local transparency")
		expect(not m.get_shader_parameter("plan_view"),"keep roof")
		expect(m.get_shader_parameter("light_count")==s.get_meta("solid").get_shader_parameter("light_count"),"relighting")
	expect(found,"occluder "+str(Vector2(x,z)))

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	for pos in [Vector2(-11.8,.18),Vector2(-12.95,.8),Vector2(-3.3,-3.22),Vector2(12.92,.8),Vector2(10.48,.66)]:
		expect(not g.site.can_stand(g.at(pos)),"solid pallet "+str(pos))
	stand(-14.,.87)
	stand(-11.61,-.54)
	inspect_mask(-11.8,.4)
	var old:Array=g.cover.alpha.keys()
	stand(-11.61,1.2,false)
	for s in old:expect(g.cover.alpha.get(s,1.)>.1,"fade returns")
	g._camera(1.,true)
	for s in old:expect(s.material_override==s.get_meta("solid"),"opaque again")
	for zoom in [5.7,8.8,12.5]:
		g.zoom=zoom
		stand(-2.92,-3.72)
		inspect_mask(-3.3,-3.04)
	g.journey.accept()
	g._visit("pump")
	stand(-7.48,10.55)
	expect(not g.cover.alpha.is_empty(),"cabin")
	for s in g.cover.alpha:expect(g.site.is_ancestor_of(s),"no old deck")
	stand(-3.26,20.86)
	print("SIGHTLINES: ",total," checks / ",errors," failures")
	quit(int(errors>0))
