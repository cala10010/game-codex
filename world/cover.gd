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
		sprite.set_meta("solid",whole)
		var w:float=sprite.pixel_size*sprite.region_rect.size.x*absf(sprite.scale.x)
		var height:float=absf(sprite.scale.y)*sprite.pixel_size*(sprite.offset.y+.5*sprite.region_rect.size.y)
		tracked.append([sprite,w,height])

func update(g,dt:float,immediate:bool)->void:
	var step:=1. if immediate else minf(1.,dt*9.5)
	var eye:Vector3=g.hero.global_position
	var plan:bool=g.panel=="plan"
	if plan and g.journey.zone=="wild":eye=g.at(g.journey.wilderness.location(g.builder.cell))
	for info in tracked:
		if not is_instance_valid(info[0]):continue
		var sprite:Sprite3D=info[0]
		var d:Vector3=sprite.global_position-eye
		var dy:float=d.z*Scale.ALTITUDE-d.y*Scale.VERTICAL
		var depth:float=d.y*Scale.ALTITUDE+d.z*Scale.VERTICAL
		var canopy:bool=absf(d.x)<info[1]*.5+.39 and dy> -1.33 and dy<info[2]+.06 and depth>.008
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
				for key in ["page","tile","anchor","extent","clean_alpha","span_clip","animate","light_count","fixtures","hues"]:
					var param=sprite.material_override.get_shader_parameter(key)
					if param!=null:faded.set_shader_parameter(key,param)
				sprite.set_meta("faded",faded)
			faded.set_shader_parameter("opacity",value)
			faded.set_shader_parameter("anchor_feet",eye)
			faded.set_shader_parameter("plan_view",plan)
			sprite.material_override=faded
