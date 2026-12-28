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
	if sheet==FIXTURES or sheet==preload("res://assets/port.png"):
		mat.set_shader_parameter("relief_enabled",true)
		mat.set_shader_parameter("relief_map",preload("res://assets/fixtures_relief.png") if sheet==FIXTURES else preload("res://assets/port_relief.png"))
	mat.set_shader_parameter("tile", maxf(1.,1. / (s.pixel_size * 53.)))
	mat.set_shader_parameter("anchor",s.region_rect.position)
	mat.set_shader_parameter("extent",s.region_rect.size)
	s.material_override = mat


static func make(
	parent: Node3D, id: String, x: float, y: float, z: float, width: float, color := Color.WHITE
) -> Sprite3D:
	var s := Sprite3D.new()
	s.region_enabled = true
	s.region_rect = FRAMES[id]
	s.texture = ATLAS
	s.rotation_degrees.x = -Scale.PITCH
	s.position = Vector3(x, y, z)
	s.pixel_size = width / s.region_rect.size.x
	s.offset.y = s.region_rect.size.y * .43
	s.modulate = color
	cutout(s, ATLAS)
	if y>=-.25 and id in ["cargo","lamp","hull","pier"]:
		s.add_to_group("foreground")
	parent.add_child(s)
	if id in ["cargo","lamp","hull"] and y>=0.:shade(parent,s.position,width*1.17,width*.48)
	return s


const Scale = preload("res://world/scale.gd")
const FIXTURES = preload("res://assets/fixtures.png")
const THEATRE = preload("res://assets/theatre.png")
# Texture cutout and the last visible row. Store both to keep soles on the floor.
const SHIFT = preload("res://assets/night_shift.png")
const NIGHT_PIECES := ["tool_cart","radio","rescue","girder","hoist","wick"]
const SHORE := preload("res://assets/shore_kit.png")
const SHORE_PIECES := ["camera","lunch","ramen","case","logbook","dispatch"]
const BOOTHS := preload("res://assets/booths.png")
const SIGNAL := preload("res://assets/signal.png")
const SIGNAL_PIECES := ["blackout","beacon","lever","clamp","traffic","thermos"]
const CREEK := preload("res://assets/creek.png")
const CREEK_PIECES := ["willow_rock","iris","lily","footrail","footboard","footedge"]
const PIECES = {
	"span":[Rect2(16,109,1742,397),496],"winch":[Rect2(11,576,1750,259),820],
	"willow_rock":[Rect2(32,515,475,312),810],"iris":[Rect2(594,490,563,341),817],
	"lily":[Rect2(1233,574,495,252),811],"footrail":[Rect2(49,56,1680,185),236],
	"footboard":[Rect2(126,234,1526,158),392],"footedge":[Rect2(32,393,1712,86),462],
	"blackout":[Rect2(95,2,336,504),495],"beacon":[Rect2(607,2,336,504),495],
	"lever":[Rect2(1102,26,353,470),479],"clamp":[Rect2(3,616,501,314),915],
	"traffic":[Rect2(629,515,270,495),1002],"thermos":[Rect2(1084,529,385,475),988],
	"booth":[Rect2(22,26,845,811),816],"shelter":[Rect2(881,182,876,652),815],
	"camera":[Rect2(121,26,291,466),480],"lunch":[Rect2(569,67,390,390),442],
	"ramen":[Rect2(1071,13,400,447),449],"case":[Rect2(44,533,423,454),975],
	"logbook":[Rect2(512,580,490,355),922],"dispatch":[Rect2(1032,524,480,473),986],
	"tool_cart":[Rect2(35,20,439,453),461], "radio":[Rect2(562,3,395,464),451],
	"rescue":[Rect2(1032,71,481,317),369], "girder":[Rect2(92,505,347,496),989],
	"hoist":[Rect2(504,514,501,488),986], "wick":[Rect2(1124,506,311,506),996],
	"villa":[Rect2(22,6,457,494),485],"citrus":[Rect2(546,10,438,488),486],
	"parlor":[Rect2(1025,3,505,496),485],"fountain":[Rect2(19,516,471,493),993],
	"telescope":[Rect2(564,513,416,496),993],"orrery":[Rect2(1077,525,406,481),989],
	"maple":[Rect2(2,17,496,456),450],"fungus":[Rect2(531,19,469,456),447],
	"derrick":[Rect2(1030,20,504,451),449],"ore":[Rect2(22,596,467,372),926],
	"glasshouse":[Rect2(519,516,498,456),950],"dish":[Rect2(1137,525,305,465),963],
 "turret":[Rect2(46,82,444,403),465],"catcher":[Rect2(631,9,261,481),469],
 "solar":[Rect2(1032,88,469,403),459],"hut":[Rect2(1,520,510,487),966],
 "benchkit":[Rect2(539,542,458,448),963],"nursery":[Rect2(1031,610,499,371),953],
 "ram":[Rect2(3,69,502,420),466],"jelly":[Rect2(584,18,365,485),485],
 "oracle":[Rect2(1024,1,512,511),505],"axolotl":[Rect2(8,598,480,339),910],
 "otter":[Rect2(513,625,500,320),900],"goldwing":[Rect2(1025,580,510,403),951],
	"fish":[Rect2(20,669,728,347),993],"trader":[Rect2(780,666,738,347),992],
	"fig_tree":[Rect2(1,7,506,501),486],
	"wheel":[Rect2(522,14,488,489),482],
	"cliff":[Rect2(1040,7,475,492),482],
	"reed":[Rect2(2,549,500,452),975],
	"berry":[Rect2(519,546,496,458),977],
	"bloom":[Rect2(1031,544,496,454),977],
	"spire":[Rect2(6,0,500,511),480],
	"resonator":[Rect2(584,2,358,499),486],
	"gate":[Rect2(1021,0,514,503),476],
	"scrap":[Rect2(0,545,501,415),928],
	"cache":[Rect2(550,591,439,341),901],
	"crystal":[Rect2(1030,519,475,482),960],
	"inn": [Rect2(10,1,490,492),471],
	"forge": [Rect2(510,0,513,490),466],
	"tank": [Rect2(1040,0,482,500),479],
	"postoffice": [Rect2(8,511,502,508),993],
	"elevator": [Rect2(514,514,508,503),988],
	"greenhouse": [Rect2(1035,511,499,508),990],
	"moth": [Rect2(5,119,500,360),471],
	"warden": [Rect2(509,14,524,484),490],
	"relay": [Rect2(1109,2,355,504),498],
	"stove": [Rect2(68,534,396,462),983],
	"garden": [Rect2(478,580,515,420),970],
	"tent": [Rect2(1001,571,530,411),949],
	"door": [Rect2(6, 4, 489, 439), 420],
	"bench": [Rect2(515, 115, 503, 325), 425],
	"flowers": [Rect2(1029, 62, 505, 389), 420],
	"sign": [Rect2(60, 512, 358, 498), 988],
	"sewing": [Rect2(514, 556, 502, 451), 981],
	"cart": [Rect2(1066, 532, 437, 476), 985],
	"curtain": [Rect2(0, 0, 1774, 887), 859]
}


static func place(
	parent: Node3D, id: String, pos: Vector3, width: float, tint := Color.WHITE, footprint := .57
) -> Sprite3D:
	var info: Array = PIECES[id]
	var sprite := Sprite3D.new()
	sprite.name = id
	sprite.texture = sheet_for(id)
	sprite.region_enabled = true
	sprite.region_rect = info[0]
	sprite.offset.y = info[1] - sprite.region_rect.get_center().y
	sprite.pixel_size = width / sprite.region_rect.size.x
	sprite.rotation_degrees.x = -Scale.PITCH
	sprite.modulate = tint
	sprite.position = pos
	cutout(sprite, sprite.texture)
	if id=="reed" or id=="berry":
		sprite.material_override.set_shader_parameter("animate",.044 if id=="reed" else .017)
	if id in ["moth","goldwing"]:
		sprite.material_override.set_shader_parameter("animate",-.02)
	if (width>=1.43 or id in ["flowers","sign","tool_cart","radio","cart","catcher","stove","case","iris"]) and id not in ["rescue","hoist","moth","oracle","warden","crystal","resonator","ore","nursery","reed","flowers"]:
		sprite.add_to_group("foreground")
	parent.add_child(sprite)
	if footprint > 0.:
		shade(parent, pos, width * 1.20, footprint)
	return sprite


static func sheet_for(id: String) -> Texture2D:
	if id in ["span","winch"]:return preload("res://assets/drawspan.png")
	if id in ["booth","shelter"]:return BOOTHS
	if id in CREEK_PIECES:return CREEK
	if id in SIGNAL_PIECES:return SIGNAL
	if id in SHORE_PIECES:return SHORE
	if id in NIGHT_PIECES:return SHIFT
	if id in ["villa","citrus","parlor","fountain","telescope","orrery"]:return preload("res://assets/solstice.png")
	if id in ["maple","fungus","derrick","ore","glasshouse","dish"]:return preload("res://assets/uplands.png")
	if id in ["turret","catcher","solar","hut","benchkit","nursery"]: return preload("res://assets/works.png")
	if id in ["ram","jelly","oracle","axolotl","otter","goldwing"]: return preload("res://assets/wildlife.png")
	if id in ["fish","trader"]: return preload("res://assets/flotilla.png")
	if id in ["fig_tree","wheel","cliff","reed","berry","bloom"]:
		return preload("res://assets/forest.png")
	if id in ["spire","resonator","gate","scrap","cache","crystal"]:
		return preload("res://assets/grotto.png")
	if id in ["inn", "forge", "tank", "postoffice", "elevator", "greenhouse"]:
		return preload("res://assets/districts.png")
	if id in ["moth", "warden", "relay", "stove", "garden", "tent"]:
		return preload("res://assets/field.png")
	if id == "curtain":
		return THEATRE
	return FIXTURES


static func shade(parent: Node3D, pos: Vector3, w: float, depth: float) -> void:
	var m := MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(w, depth)
	m.mesh = disc
	var sh := ShaderMaterial.new()
	sh.shader = preload("res://actors/shadow.gdshader")
	sh.render_priority = -5
	m.material_override = sh
	m.position = pos + Vector3(-.03, .016, 0.)
	parent.add_child(m)


## Horizontal textured boards keep collision geometry independent of the
## viewing angle. The authored fascia and back rail are upright separate parts.
static func plank(parent:Node3D,id:String,pos:Vector3,span:Vector2,tint:=Color.WHITE)->Sprite3D:
	var board:=place(parent,id,pos,span.x,tint,0.)
	board.offset=Vector2.ZERO
	board.rotation_degrees.x=-90.
	board.scale.y=span.y/(board.pixel_size*board.region_rect.size.y)
	board.remove_from_group("foreground")
	return board
