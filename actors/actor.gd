extends Node3D
## Anchor every pose at the soles. Map walk atlas, residents and conversation art have separate sampling grids.
const PILOT = preload("res://assets/pilot.png")
const CREW = preload("res://assets/friends.png")
const Props = preload("res://world/props.gd")
const WALK = preload("res://assets/pilot_steps.png")
# Feet travel 34.8 atlas pixels in half a cycle. The world-space stride matches that travel.
const CELL := Vector2(104., 128.)
const LOCALS = preload("res://assets/residents.png")
const VISITORS = preload("res://assets/visitors.png")
const CRAFTERS = preload("res://assets/crafters.png")
const KIDS = preload("res://assets/kids.png")
# Iris landmarks in the original atlas. First pair is the nearer eye.
# Negative coordinates indicate hair covering the other eye.
const IRIS = {
	"aya": Vector4(324, 116, 355, 115),
	"pilot": Vector4(795, 103, 827, 104),
	"ahe": Vector4(1246, 109, 1279, 101),
	"lin": Vector4(251, 350, 288, 346),
	"su": Vector4(695, 166, 665, 177),
	"captain": Vector4(1286, 74, 1313, 75),
	"tang": Vector4(318, 231, 404, 212),
	"mian": Vector4(986, 270, 894, 253),
	"clock": Vector4(314, 153, 367, 166),
	"eve": Vector4(990, 149, 1044, 154),
	"courier": Vector4(292, 82, -1, -1),
	"mia": Vector4(767, 78, 801, 89),
	"singer": Vector4(1262, 71, 1296, 84)
}
var blinking := false
const TOWN = {
	"tang": Rect2(0, 8, 615, 1246),
	"mian": Rect2(663, 0, 581, 1250),
	"clock": Rect2(8, 0, 580, 1243),
	"eve": Rect2(645, 0, 558, 1243),
	"mia": Rect2(510, 0, 457, 1019),
	"courier": Rect2(70, 0, 421, 1019),
	"singer": Rect2(1009, 0, 459, 1019),
	"lin": Rect2(55, 220, 370, 803),
	"su": Rect2(481, 2, 464, 1021),
	"captain": Rect2(972, 0, 544, 1022)
}
const NPC = {
	"aya": Rect2(78, 0, 440, 1010), "pilot": Rect2(552, 0, 480, 1010), "ahe": Rect2(1048, 0, 416, 1010)
}
var kind: String
var sprite: Sprite3D
var age := 0.
var step_phase := 0.
var face := Vector2(1, 1).normalized()
var happy := 0.
var flash := 0.
var moving := false
var attack := 0.
var height := 1.40


func setup(who: String, spot: Vector3) -> void:
	kind = who
	position = spot
	sprite = Sprite3D.new()
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = .61
	sprite.rotation_degrees.x = -32
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	sprite.region_enabled = true
	add_child(sprite)
	if kind == "hero":
		sprite.texture = WALK
		sprite.pixel_size = height / 99.
		sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
		sprite.offset.y = 50
		_pose(0)
	elif kind in TOWN:
		sprite.texture = sheet(kind)
		sprite.region_rect = TOWN[kind]
		sprite.offset.y = sprite.region_rect.size.y * .472
		height = (
			{
				"tang": .93,
				"mian": .88,
				"lin": .95,
				"su": 1.25,
				"captain": 1.51,
				"clock": 1.21,
				"eve": 1.24
			}
			. get(kind, 1.43)
		)
		sprite.pixel_size = height / (sprite.region_rect.size.y - 42.)
		_pixel_grid(true)
	elif kind in NPC:
		sprite.texture = CREW
		sprite.region_rect = NPC[kind]
		sprite.offset.y = 488
		height = 1.40 if kind != "ahe" else 1.35
		sprite.pixel_size = height / 990.
		_pixel_grid(false)
	else:
		sprite.texture = Props.ATLAS
		sprite.region_rect = Props.FRAMES[kind]
		Props.cutout(sprite, Props.ATLAS)
		sprite.offset.y = 203.
		sprite.pixel_size = .0015 if kind == "cat" else .0032
		height = .68 if kind == "cat" else 1.64
		_small_frame(0)
	_shadow()


func _pixel_grid(keyed: bool) -> void:
	var grid := ShaderMaterial.new()
	grid.shader = preload("res://actors/pixel.gdshader")
	grid.set_shader_parameter("sheet_tex", sprite.texture)
	grid.set_shader_parameter("resolution", sprite.texture.get_size())
	grid.set_shader_parameter("cell", sprite.region_rect.size.y / (height * 72.))
	grid.set_shader_parameter("keyed", keyed)
	grid.set_shader_parameter("iris", IRIS[kind])
	grid.set_shader_parameter("tinted", kind == "pilot")
	grid.set_shader_parameter("left", kind in ["mian", "su", "courier"])
	grid.set_shader_parameter("blink", kind == "singer")
	sprite.material_override = grid


func _shadow() -> void:
	var shade := MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(1.18, .72) if kind != "cat" else Vector2(.82, .48)
	shade.mesh = disc
	var material := ShaderMaterial.new()
	material.shader = preload("res://actors/shadow.gdshader")
	material.render_priority = -4
	shade.material_override = material
	shade.position = Vector3(-.06, .043, 0)
	add_child(shade)


func _small_frame(frame: int) -> void:
	if kind == "cat":
		sprite.position.y = .024 + (.096 * absf(sin(age * 8.)) if happy > 0 else frame * .001)


func _pose(idx: int) -> void:
	var row := posmod(roundi(atan2(face.x, face.y) * 4. / PI), 8)
	if attack > 0:
		idx = 17 + clampi(int((.32 - attack) * 25.), 0, 7)
	sprite.region_rect = Rect2(CELL * Vector2(idx, row), CELL)


func advance_step(distance: float) -> void:
	moving = distance > .0001
	if moving:
		step_phase = fposmod(step_phase + distance / (69.6 * sprite.pixel_size), 1.)


func _process(dt: float) -> void:
	age += dt
	attack = maxf(0., attack - dt)
	happy = maxf(0., happy - dt)
	flash = maxf(0., flash - dt)
	sprite.modulate = Color(1.8, 1., .68) if flash > 0 else Color.WHITE
	if kind in ["cat", "drone"]:
		_small_frame(int(age * 6.) % 8)
		if kind == "drone":
			sprite.position.y = .23 + sin(age * 4.) * .09
	elif kind == "hero":
		_pose(1 + int(step_phase * 16.) if moving else 0)
		sprite.position.y = .014 if moving else .014 + .012 * sin(age * 3.3)
	else:
		sprite.position.y = .02 + .013 * sin(age * 2.8 + position.x)
		if kind not in ["pilot", "singer"]:
			var shut := fposmod(age + position.x, 3.6 + absf(position.z) * .37) < .12
			if shut != blinking:
				blinking = shut
				sprite.material_override.set_shader_parameter("blink", shut)


static func sheet(who: String) -> Texture2D:
	if who in ["mian", "tang"]:
		return KIDS
	if who in ["mia", "courier", "singer"]:
		return VISITORS
	if who in ["clock", "eve"]:
		return CRAFTERS
	return LOCALS
