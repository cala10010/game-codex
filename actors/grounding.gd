extends RefCounted
## Duplicate the projected silhouette, not the albedo or the character node.
## The diffuse contact disc remains visible when the projection can't be cast.
const SHADER := preload("res://actors/cast_shadow.gdshader")


static func attach(parent: Node3D, sprite: Sprite3D, keyed: bool, power: float) -> MeshInstance3D:
	var patch := MeshInstance3D.new()
	var mat := ShaderMaterial.new()
	var plane := PlaneMesh.new()
	plane.size=Vector2(1.,1.)
	patch.mesh=plane
	patch.extra_cull_margin=3.6
	mat.shader=SHADER
	mat.render_priority=-6
	mat.set_shader_parameter("chroma",keyed)
	mat.set_shader_parameter("power",power)
	patch.material_override=mat
	patch.position=sprite.position+Vector3.UP*.008
	parent.add_child(patch)
	fit(patch,sprite)
	sprite.set_meta("projection",patch)
	return patch


static func fit(patch: MeshInstance3D, sprite: Sprite3D) -> void:
	var uv := sprite.region_rect
	var sole := uv.size.y*.5+sprite.offset.y
	uv.size.y=sole
	var mat:ShaderMaterial=patch.material_override
	mat.set_shader_parameter("atlas",sprite.texture)
	mat.set_shader_parameter("crop",Vector4(uv.position.x,uv.position.y,uv.size.x,uv.size.y))
	mat.set_shader_parameter("footprint", Vector2(uv.size.x,sole)*sprite.pixel_size*Vector2(1.,1.17))
	mat.set_shader_parameter("flip",sprite.flip_h)


static func install(g) -> void:
	var s=g.site
	for walker in g.cast.values():
		if walker.kind=="drone": continue
		var shot:=attach(walker,walker.sprite,walker.kind in walker.TOWN,.32)
		s.illuminate(shot.material_override)
		walker.contact=shot
	for child in s.get_children():
		if not child is Sprite3D: continue
		if child.position.y>1.7 or child.name in ["rescue","girder","hoist","footboard","footrail","footedge","lily"]:continue
		var width:float=child.pixel_size*child.region_rect.size.x
		if width<.56 or width>4.4:continue
		var delta:=absf(child.position.y-s.elevation(child.position.x,child.position.z))
		if delta>.05:continue
		var keyed:bool=child.texture!=s.PORT
		var shadow:=attach(s,child,keyed,.19)
		s.illuminate(shadow.material_override)
