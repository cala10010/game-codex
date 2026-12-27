extends RefCounted
const FRAMES = {
	"cat": Rect2(58, 0, 416, 460),
	"drone": Rect2(516, 0, 503, 448),
	"cargo": Rect2(1034, 0, 499, 458),
	"pier": Rect2(36, 463, 437, 554),
	"hull": Rect2(478, 517, 565, 463),
	"lamp": Rect2(1048, 469, 463, 537)
}
const ATLAS = preload("res://assets/salvage.png")


static func cutout(s: Sprite3D, sheet: Texture2D) -> void:
	var mat := ShaderMaterial.new()
	mat.shader = preload("res://world/key.gdshader")
	mat.set_shader_parameter("page", sheet)
	s.material_override = mat


static func make(
	parent: Node3D, id: String, x: float, y: float, z: float, width: float, color := Color.WHITE
) -> Sprite3D:
	var s := Sprite3D.new()
	s.region_enabled = true
	s.region_rect = FRAMES[id]
	s.texture = ATLAS
	s.rotation_degrees.x = -32
	s.position = Vector3(x, y, z)
	s.pixel_size = width / s.region_rect.size.x
	s.offset.y = s.region_rect.size.y * .43
	s.modulate = color
	cutout(s, ATLAS)
	parent.add_child(s)
	return s
