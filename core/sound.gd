extends Node
## Short, cached spot sounds over location-specific beds.
var buffer: Dictionary = {}
# x = score, y = ambience, z = actions and dialogue cues
var mix:=Vector3.ONE
var bed := AudioStreamPlayer.new()
var cassette:=AudioStreamPlayer.new()
const RECORDINGS:={
	"frogs":preload("res://assets/audio/frogs.ogg"),
	"spoons":preload("res://assets/audio/spoons.ogg"),
	"supper":preload("res://assets/audio/supper.ogg"),
	"rain":preload("res://assets/audio/rain.ogg")
}
var scene := preload("res://core/soundscape.gd").new()
var planet := false
var step := 0
var hush := 0.
var pending: Array[Vector3] = []
var silent := false
var location:=""
var air:=0.
const TUNES = {
	"build":[196.,523.25,783.99],
	"tone1":[392.],"tone2":[523.25],"tone3":[659.25],
	"leaf":[523.25,783.99],"tick":[469.],
	"slam":[56.,69.],"dart":[294.,194.],"gun":[349.,118.],"alert":[196.,196.],
	"chord":[659.,392.,523.,784.,1046.],
	"studio":[392.,659.,784.,523.,880.,987.,784.,659.],
	"show":[523.,392.,659.,523.,784.,987.,880.,784.,659.,1318.],
	"ui": [732.],
	"cat": [784., 989.],
	"swing": [115.],
	"dash": [88.],
	"hit": [70., 47.],
	"found": [493., 587., 880.],
	"travel": [330., 392., 494., 659.],
	"port": [587., 740., 880.],
	"pump": [587., 740.]
}


func _ready() -> void:
	add_child(bed)
	add_child(cassette)
	silent = get_parent().has_meta("check") or DisplayServer.get_name() == "headless"
	if silent:
		return
	scene.setup(self)
	var n := PackedByteArray()
	n.resize(44100 * 2)
	var last := 0.
	for i in range(44100):
		last = last * .77 + randf_range(-.17, .17)
		n.encode_s16(i * 2, int(last * 22000.))
	var rain := _sample(n)
	rain.loop_mode = AudioStreamWAV.LOOP_FORWARD
	rain.loop_end = 44100
	bed.stream = rain
	bed.volume_db = -19


func _sample(bytes: PackedByteArray) -> AudioStreamWAV:
	var s := AudioStreamWAV.new()
	s.format = AudioStreamWAV.FORMAT_16_BITS
	s.mix_rate = 22050
	s.data = bytes
	return s


func tape(id:String)->void:
	if silent:return
	cassette.stream=RECORDINGS[id]
	cassette.volume_db=-4.+gain(mix.z)
	cassette.play()


func arrive(wet: bool) -> void:
	cassette.stop()
	if silent:
		return
	planet = wet
	if wet:
		bed.play()
	else:
		bed.stop()
	step = 0


func set_air(zone:String,rain:float)->void:
	if silent: return
	location=zone
	air=rain
	if planet:
		bed.volume_db=lerpf(-54.,-24.,rain)+gain(mix.y)
		bed.pitch_scale=1.09 if zone=="forest" else (.69 if zone=="ridge" else 1.)

static func gain(level:float)->float:
	return -80. if level<=0. else linear_to_db(level)


func _process(delta: float) -> void:
	if silent:
		return
	var g=get_parent()
	if planet:bed.volume_db=lerpf(-54.,-24.,air)+gain(mix.y)
	if cassette.playing and (g.panel!="chat" or g.gigs.Air.clip(g)==""):cassette.stop()
	scene.update(g, delta)
	hush = maxf(0., hush - delta)
	for idx in range(pending.size() - 1, -1, -1):
		pending[idx].x -= delta
		if pending[idx].x <= 0.:
			_play(pending[idx].y, pending[idx].z)
			pending.remove_at(idx)


func tread(zone: String, at: Vector3) -> void:
	if silent: return
	var wet := zone == "pump" and at.z > 2.68 and at.z<6. and absf(at.x)<7.4
	var dirt := zone in ["bank","forest","ridge","wild"] or (zone=="pump" and (at.z < -8. or at.z>10.))
	var wood := (zone=="port" and at.x < -14.) or (zone=="pump" and (at.y > .06 or (at.z>6. and at.z<10.) or preload("res://world/strand.gd").on_board(at.x,at.z)))
	var sound := "wade" if wet else ("plank" if wood else ("step" if dirt else "heel"))
	step += 1
	foley(sound, .96 if step % 2 else 1.045, -16. if wet else -18.)


func foley(id:String,pitch:=1.,db:=-10.)->void:
	spot(id,pitch,db,mix.z)


func ambient(id:String,pitch:float,db:float)->void:
	spot(id,pitch,db,mix.y)


func spot(id:String,pitch:float,db:float,level:float)->void:
	if silent or level<=0.:return
	if not buffer.has(id):buffer[id]=_sample(preload("res://core/foley.gd").make(id))
	var voice:=AudioStreamPlayer.new()
	voice.stream=buffer[id]
	voice.pitch_scale=pitch
	voice.volume_db=db+gain(level)
	add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()

func chime(id: String) -> void:
	if silent:
		return
	if id=="ui" or id=="tick":
		if hush <= 0.:
			foley("paper" if id=="ui" else "switch", 1., -22. if id=="ui" else -18.)
			hush = .07
		return
	var volume := -20. if id in ["leaf","found","travel","build"] else -15.
	for i in range(TUNES[id].size()):
		pending.append(Vector3(.132 * i, TUNES[id][i], volume))


func _play(frequency: float, db: float) -> void:
	var key := frequency
	if not buffer.has(key):
		var bytes := PackedByteArray()
		var count := 8350
		bytes.resize(count * 2)
		for i in range(count):
			var t := float(i) / 22050.
			var phase := t * frequency * TAU
			var v := sin(phase) + .16 * sin(phase * 2.001) + .08 * sin(phase * 3.005)
			var env := minf(1., t * 125.) * exp(-t * 14.)
			bytes.encode_s16(i * 2, int(v * env * 21500.))
		buffer[key] = _sample(bytes)
	var node := AudioStreamPlayer.new()
	node.volume_db = db+gain(mix.z)
	node.stream = buffer[key]
	add_child(node)
	node.finished.connect(node.queue_free)
	node.play()


func _exit_tree() -> void:
	shutdown()


func shutdown()->void:
	silent=true
	for voice in get_children():
		if voice is AudioStreamPlayer:
			voice.stop()
			voice.stream = null
	pending.clear()
	buffer.clear()
