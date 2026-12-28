extends RefCounted
## Swap only the few occluding billboards to the alpha pass. Their silhouettes
## retain colour, while the hero and attack telegraphs stay readable.
const SOFT=preload("res://world/cover.gdshader")
var tracked:=[]
var alpha:={}
const Scale=preload("res://world/scale.gd")

func rebuild(g)->void:
	tracked.clear()
	alpha.clear()
	for sprite in g.get_tree().get_nodes_in_group("foreground"):
		if not g.site.is_ancestor_of(sprite):continue
		var whole:ShaderMaterial=sprite.get_meta("solid",sprite.material_override)
		sprite.material_override=whole
		if sprite.has_meta("skin"):sprite.get_meta("skin").material_override=whole
		sprite.set_meta("solid",whole)
		var w:float=sprite.pixel_size*sprite.region_rect.size.x*absf(sprite.scale.x)
		var height:float=absf(sprite.scale.y)*sprite.pixel_size*(sprite.offset.y+.5*sprite.region_rect.size.y)
		tracked.append([sprite,w,height])

func update(g,dt:float,immediate:bool)->void:
	var step:=1. if immediate else minf(1.,dt*9.5)
	var eye:Vector3=g.hero.global_position
	var plan:bool=g.panel=="plan"
	if plan and g.journey.zone=="wild":eye=g.at(g.journey.wilderness.location(g.builder.cell))
	var view:Basis=g.camera.basis.transposed()
	for info in tracked:
		if not is_instance_valid(info[0]):continue
		var sprite:Sprite3D=info[0]
		var d:Vector3=sprite.global_position-eye
		var projected:=view*d
		var canopy:bool=absf(projected.x)<info[1]*.5+.42 and projected.y<1.48 and projected.y> -info[2]-.12 and projected.z>.008
		if sprite.has_meta("shell"):
			var shell:MeshInstance3D=sprite.get_meta("shell")
			var cut:bool=absf(projected.x)<info[1]*.5+.5 and projected.y<1.6 and projected.y> -info[2]-1.6 and projected.z>.008
			shell.material_override.set_shader_parameter("cutaway",cut)
			if cut:shell.material_override.set_shader_parameter("feet",eye)
		if not canopy and sprite not in alpha:continue
		var value:=move_toward(float(alpha.get(sprite,1.)),.10 if canopy else 1.,step)
		if value>=1.:
			alpha.erase(sprite)
			sprite.material_override=sprite.get_meta("solid")
		else:
			alpha[sprite]=value
			var faded:ShaderMaterial
			if sprite.has_meta("faded"):faded=sprite.get_meta("faded")
			else:
				faded=ShaderMaterial.new()
				faded.shader=SOFT
				for key in ["relief_enabled","relief_map","page","tile","anchor","extent","clean_alpha","span_clip","animate","light_count","fixtures","hues"]:
					var param=sprite.material_override.get_shader_parameter(key)
					if param!=null:faded.set_shader_parameter(key,param)
				sprite.set_meta("faded",faded)
			faded.set_shader_parameter("opacity",value)
			faded.set_shader_parameter("anchor_feet",eye)
			faded.set_shader_parameter("plan_view",plan)
			sprite.material_override=faded
		if sprite.has_meta("skin"):sprite.get_meta("skin").material_override=sprite.material_override
