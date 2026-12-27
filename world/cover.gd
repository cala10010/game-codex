extends RefCounted
## Swap only the few occluding billboards to the alpha pass. Their silhouettes
## retain colour, while the hero and attack telegraphs stay readable.
const SOFT=preload("res://world/cover.gdshader")
var tracked:=[]
var alpha:={}
var elapsed:=0.

func rebuild(g)->void:
	tracked.clear()
	alpha.clear()
	for sprite in g.get_tree().get_nodes_in_group("foreground"):
		if not g.site.is_ancestor_of(sprite):continue
		var whole:ShaderMaterial=sprite.get_meta("solid",sprite.material_override)
		sprite.material_override=whole
		sprite.set_meta("solid",whole)
		var w:float=sprite.pixel_size*sprite.region_rect.size.x
		var height:float=sprite.pixel_size*(sprite.offset.y+.5*sprite.region_rect.size.y)
		tracked.append([sprite,sprite.global_position,w,height])
	elapsed=0.

func update(g,dt:float,immediate:bool)->void:
	elapsed+=dt
	if elapsed<.041 and not immediate:return
	var step:=1. if immediate else minf(1.,elapsed*8.9)
	elapsed=.0
	var eye:Vector3=g.hero.global_position
	var plan:bool=g.panel=="plan"
	if plan and g.journey.zone=="wild":eye=g.at(g.journey.wilderness.location(g.builder.cell))
	for info in tracked:
		var sprite:Sprite3D=info[0]
		if not is_instance_valid(sprite):continue
		var d:Vector3=info[1]-eye
		var dy:float=d.z*.53-d.y*.848
		var canopy:bool=absf(d.x)<info[2]*.43+.19 and dy>-.04 and dy<info[3]-.11 and d.z>.03
		if not canopy and sprite not in alpha:continue
		var value:=move_toward(float(alpha.get(sprite,1.)),.23 if canopy else 1.,step)
		if sprite.has_meta("projection"):
			sprite.get_meta("projection").material_override.set_shader_parameter("opacity",value)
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
				for key in ["page","tile","anchor","extent","clean_alpha","animate","light_count","fixtures","hues"]:
					var param=sprite.material_override.get_shader_parameter(key)
					if param!=null:faded.set_shader_parameter(key,param)
				sprite.set_meta("faded",faded)
			faded.set_shader_parameter("opacity",value)
			sprite.material_override=faded
