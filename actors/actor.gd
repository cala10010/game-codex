extends Node3D
## Anchor every pose at the soles. Map walk atlas, residents and conversation art have separate sampling grids.
const PILOT = preload("res://assets/pilot.png")
const CREW = preload("res://assets/friends.png")
const Props = preload("res://world/props.gd")
const Poses=preload("res://actors/poses.gd")
const ACTIONS=[preload("res://assets/pilot_weapons.png"),preload("res://assets/pilot_states.png")]
const Light=preload("res://actors/motion_light.gd")
var light:Light
var clip_index:=-1
var clip_age:=0.
var clip_facing:=0
const WALK = preload("res://assets/pilot_steps.png")
# Feet travel 34.8 atlas pixels in half a cycle. The world-space stride matches that travel.
const CELL := Vector2(104., 128.)
const LOCALS = preload("res://assets/residents.png")
const VISITORS = preload("res://assets/visitors.png")
const CRAFTERS = preload("res://assets/crafters.png")
const KIDS = preload("res://assets/kids.png")
const DUET = preload("res://assets/duet.png")
const NIGHT = preload("res://assets/nightshift.png")
const PIONEERS = preload("res://assets/pioneers.png")
const CAT = preload("res://assets/tabby.png")
const Scale = preload("res://world/scale.gd")
# Iris landmarks in the original atlas. First pair is the nearer eye.
# Negative coordinates indicate hair covering the other eye.
const IRIS = {
	"lumi":Vector4(279,142,313,145),"selene":Vector4(782,137,815,139),"rian":Vector4(1293,102,1327,103),
	"ferryman": Vector4(302, 127, 343, 123),
	"sana": Vector4(760, 129, 720, 138),
	"post": Vector4(1294, 421, 1232, 419),
	"baili": Vector4(315, 258, 395, 240),
	"lizi": Vector4(970, 246, 884, 232),
	"xiaoye": Vector4(278, 113, 319, 103),
	"yun": Vector4(763, 114, 803, 105),
	"zhixia": Vector4(1270, 92, 1225, 106),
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
	"lumi":Rect2(35,6,422,995),"selene":Rect2(547,0,440,1009),"rian":Rect2(1027,0,454,1009),
	"ferryman": Rect2(0,0,510,1024),
	"sana": Rect2(542,0,508,1024),
	"post": Rect2(1056,222,478,802),
	"baili": Rect2(2, 0, 606, 1254),
	"lizi": Rect2(616, 0, 632, 1254),
	"xiaoye": Rect2(74, 0, 413, 1024),
	"yun": Rect2(539, 0, 420, 1024),
	"zhixia": Rect2(1040, 0, 464, 1024),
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
# First and last visible pixel rows in source coordinates. Use actual soles,
# rather than the bottom of the rectangular source tile, as the world anchor.
const BOUNDS = {
	"lumi":Vector2(42,982),"selene":Vector2(27,980),"rian":Vector2(25,981),
	"ferryman": Vector2(24,1009), "sana": Vector2(14,1009), "post": Vector2(249,1009),
	"aya": Vector2(10, 991),
	"pilot": Vector2(21, 994),
	"ahe": Vector2(11, 995),
	"lin": Vector2(245, 994),
	"su": Vector2(57, 998),
	"captain": Vector2(8, 998),
	"clock": Vector2(20, 1214),
	"eve": Vector2(33, 1204),
	"tang": Vector2(35, 1237),
	"mian": Vector2(10, 1240),
	"mia": Vector2(12, 998),
	"courier": Vector2(15, 994),
	"singer": Vector2(10, 994),
	"baili": Vector2(28, 1239),
	"lizi": Vector2(31, 1236),
	"xiaoye": Vector2(17, 1011),
	"yun": Vector2(6, 1014),
	"zhixia": Vector2(9, 1010)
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
var offset_phase := 0.
var breath_period := 3.4
var breath := 0.
var cat_clip := 0
var gesture := 0.
var acting := false
var paused := false
var shade: MeshInstance3D
var contact: MeshInstance3D
var previous_frame:=Rect2()
var previous_flip:=false

func face_partner(x:float) -> void:
	if kind=="hero" or kind=="drone" or kind=="cat":return
	var left:=kind in ["mian","su","courier","lizi","zhixia","sana","post","pilot"]
	if absf(x-position.x)>.22:
		sprite.flip_h=left!=(x<position.x)

func _project()->void:
	if contact==null:return
	if sprite.region_rect!=previous_frame or sprite.flip_h!=previous_flip:
		preload("res://actors/grounding.gd").fit(contact,sprite)
		previous_frame=sprite.region_rect
		previous_flip=sprite.flip_h



func setup(who: String, spot: Vector3) -> void:
	kind = who
	name = who
	position = spot
	offset_phase = fposmod(float(who.hash() % 104729) / 241., TAU)
	breath_period = 2.82 + float(who.hash() % 91) * .013
	sprite = Sprite3D.new()
	sprite.alpha_cut = SpriteBase3D.ALPHA_CUT_DISCARD
	sprite.alpha_scissor_threshold = .61
	sprite.rotation_degrees.x = -Scale.PITCH
	sprite.texture_filter = BaseMaterial3D.TEXTURE_FILTER_NEAREST
	sprite.region_enabled = true
	add_child(sprite)
	height = Scale.height_of(kind)
	if kind=="hero" or kind in TOWN or kind in NPC:height*=1.07
	if kind == "hero":
		sprite.texture = WALK
		sprite.pixel_size = height / 99.
		sprite.offset.y = 50
		var mat := ShaderMaterial.new()
		mat.shader = preload("res://actors/pilot.gdshader")
		mat.set_shader_parameter("sheet_tex", WALK)
		sprite.material_override = mat
		light=Light.new()
		add_child(light)
		light.prepare(sprite)
		_pose(0)
	elif kind in TOWN or kind in NPC:
		sprite.texture = sheet(kind)
		sprite.region_rect = TOWN[kind] if kind in TOWN else NPC[kind]
		var bounds: Vector2 = BOUNDS[kind]
		sprite.offset.y = bounds.y - sprite.region_rect.get_center().y
		sprite.pixel_size = height / (bounds.y - bounds.x)
		_pixel_grid(kind in TOWN)
	elif kind == "cat":
		sprite.texture = CAT
		sprite.pixel_size = height / 48.
		sprite.offset.y = 25
		_cat_pose()
	else:
		preload("res://actors/puppet.gd").bind(sprite,kind,1.36)
	_shadow()


func _pixel_grid(keyed: bool) -> void:
	var grid := ShaderMaterial.new()
	grid.shader = preload("res://actors/pixel.gdshader")
	grid.set_shader_parameter("sheet_tex", sprite.texture)
	grid.set_shader_parameter("resolution", sprite.texture.get_size())
	grid.set_shader_parameter(
		"region",
		Vector4(
			sprite.region_rect.position.x,
			sprite.region_rect.position.y,
			sprite.region_rect.size.x,
			sprite.region_rect.size.y
		)
	)
	grid.set_shader_parameter("cell", 1. / (sprite.pixel_size * Scale.PX_PER_M))
	grid.set_shader_parameter("keyed", keyed)
	grid.set_shader_parameter("iris", IRIS[kind])
	grid.set_shader_parameter("raw_eyes", kind in ["post", "ferryman","rian","lumi","selene"])
	grid.set_shader_parameter("tinted", kind == "pilot")
	grid.set_shader_parameter("left", kind in ["mian", "su", "courier", "lizi", "zhixia", "sana"])
	sprite.material_override = grid


func _shadow() -> void:
	shade = MeshInstance3D.new()
	var disc := PlaneMesh.new()
	disc.size = Vector2(.80, .42) * height if kind != "cat" else Vector2(.69, .39)
	shade.mesh = disc
	var material := ShaderMaterial.new()
	material.shader = preload("res://actors/shadow.gdshader")
	material.render_priority = -4
	shade.material_override = material
	shade.position = Vector3(-.045, .012, .02)
	add_child(shade)


func _cat_pose() -> void:
	var frame := 0
	var cycle := fmod(age, 9.6)
	if moving:
		cat_clip = 3
		frame = int(step_phase * 16.) % 16
	elif happy > 1.35:
		cat_clip = 2
		frame = clampi(int((2.65 - happy) * 20. / 1.30), 0, 19)
	elif cycle >= 3.2 and cycle < 4.8:
		cat_clip = 1
		frame = int((cycle - 3.2) * 15.)
	else:
		cat_clip = 0
		frame = int((cycle if cycle < 3.2 else cycle - 1.6) * 10.) % 32
	sprite.region_rect = Rect2(frame * 72, cat_clip * 60, 72, 60)


func play_pose(index:int,direction:Vector2)->void:
	if clip_index==7 and index!=7:return
	if clip_index==6 and clip_age<.084 and index<4:return
	clip_index=index
	clip_age=0.
	clip_facing=posmod(roundi(atan2(direction.x,direction.y)*4./PI),8)
	attack=Poses.TIMING[index] if index<4 else 0.
	_pose(0)

func pose_tick(dt:float)->void:
	if clip_index<0:return
	clip_age+=dt
	if clip_age>=Poses.TIMING[clip_index] and clip_index!=7:
		clip_index=-1
		attack=0.
	_pose(1+int(step_phase*16.) if moving else 0)

func _pose(idx: int) -> void:
	if clip_index>=0:
		var sheet:Texture2D=ACTIONS[int(clip_index/4)]
		if sprite.texture!=sheet:
			sprite.texture=sheet
			sprite.material_override.set_shader_parameter("sheet_tex",sheet)
			sprite.material_override.set_shader_parameter("lift",0.)
			sprite.offset.y=Poses.SOLE.y-Poses.TILE.y*.5
		var i:=floori(clip_age*Poses.FRAMES/Poses.TIMING[clip_index])
		sprite.region_rect=Poses.tile(clip_index,clip_facing,i)
		light.pose(clip_index,clip_facing,i)
		return
	light.blade.hide()
	if sprite.texture!=WALK:
		sprite.texture=WALK
		sprite.material_override.set_shader_parameter("sheet_tex",WALK)
		sprite.offset.y=50
	var row := posmod(roundi(atan2(face.x, face.y) * 4. / PI), 8)
	if attack > 0:
		idx = 17 + clampi(int((.32 - attack) * 25.), 0, 7)
	sprite.region_rect = Rect2(CELL * Vector2(idx, row), CELL)


func advance_step(distance: float) -> void:
	moving = distance > .0001
	if moving:
		var stride := 51. if kind == "cat" else 69.6
		step_phase = fposmod(step_phase + distance / (stride * sprite.pixel_size), 1.)


func _process(dt: float) -> void:
	if paused:
		return
	age += dt
	attack = maxf(0., attack - dt)
	happy = maxf(0., happy - dt)
	flash = maxf(0., flash - dt)
	gesture = maxf(0., gesture - dt)
	sprite.modulate = Color(1.8, 1., .68) if flash > 0 else Color.WHITE
	if kind == "cat":
		_cat_pose()
		_project()
		return
	if kind == "drone":
		sprite.position.y = .24 + sin(age * 4.) * .085
		shade.scale = Vector3.ONE * (.92 - .075 * sin(age * 4.))
		return
	var pulse := (sin(age * TAU / breath_period + offset_phase) + 1.) * .5
	breath = snappedf(pulse * (1.32 if height < 1.14 else 1.86), .25)
	if kind == "hero":
		_pose(1 + int(step_phase * 16.) if moving else 0)
		if attack > 0. or moving or clip_index>=0:
			breath = 0.
		sprite.material_override.set_shader_parameter("lift", breath)
		_project()
		return
	_project()
	sprite.material_override.set_shader_parameter("lift", breath)
	var nod := sin(PI * gesture / .51) * -1.45 if gesture > 0. else 0.
	if acting:
		nod = -maxf(0., sin(age * TAU * 1.2 + offset_phase))
	sprite.material_override.set_shader_parameter("nod", nod)
	var shut := fposmod(age + offset_phase, breath_period * 1.27) < .135
	if shut != blinking:
		blinking = shut
		sprite.material_override.set_shader_parameter("blink", shut)
	if kind == "baili":
		sprite.material_override.set_shader_parameter("lamp", .36 + pulse * .56 + float(acting))


static func sheet(who: String) -> Texture2D:
	if who in ["lumi","selene","rian"]:return preload("res://assets/voyagers.png")
	if who in ["post","sana","ferryman"]:
		return PIONEERS
	if who in NPC:
		return CREW
	if who in ["baili", "lizi"]:
		return DUET
	if who in ["xiaoye", "yun", "zhixia"]:
		return NIGHT
	if who in ["mian", "tang"]:
		return KIDS
	if who in ["mia", "courier", "singer"]:
		return VISITORS
	if who in ["clock", "eve"]:
		return CRAFTERS
	return LOCALS
