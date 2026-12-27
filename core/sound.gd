extends Node
## Procedural station bells / rain. Cache the short generated samples.
var buffer: Dictionary = {}
var bed := AudioStreamPlayer.new()
var time_left := 1.
var planet := false
var step := 0
var pending: Array[Vector2] = []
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
	silent = get_parent().has_meta("check") or DisplayServer.get_name() == "headless"
	if silent:
		return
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


func arrive(wet: bool) -> void:
	if silent:
		return
	planet = wet
	if wet:
		bed.play()
	else:
		bed.stop()
	chime("pump" if wet else "port")
	step = 0
	time_left = 2.


func set_air(zone:String,rain:float)->void:
	if silent: return
	location=zone
	air=rain
	if planet:
		bed.volume_db=lerpf(-43.,-15.,rain)
		bed.pitch_scale=1.09 if zone=="forest" else (.69 if zone=="ridge" else 1.)

func _process(delta: float) -> void:
	if silent:
		return
	for idx in range(pending.size() - 1, -1, -1):
		pending[idx].x -= delta
		if pending[idx].x <= 0.:
			_play(pending[idx].y, -13., false)
			pending.remove_at(idx)
	time_left -= delta
	if time_left < 0:
		var note: float = [
			146.83,
			220.,
			277.18,
			329.63,
			392.,
			329.63,
			246.94,
			220.,
			130.81,
			196.,
			246.94,
			293.66,
			329.63,
			293.66,
			246.94,
			196.
		][step % 16]
		var pitch:float={"forest":.75,"ridge":.84,"zero":.56,"vault":.37,"tower":1.122,"haven":.95}.get(location,.5 if planet else 1.)
		_play(note * pitch, -23., true)
		step += 1
		time_left = 2.81 if location in ["zero","vault"] else (2.1 if planet else 1.22)


func foley(id:String,pitch:=1.,db:=-10.)->void:
	if silent:return
	if not buffer.has(id):buffer[id]=_sample(preload("res://core/foley.gd").make(id))
	var voice:=AudioStreamPlayer.new()
	voice.stream=buffer[id]
	voice.pitch_scale=pitch
	voice.volume_db=db
	add_child(voice)
	voice.finished.connect(voice.queue_free)
	voice.play()

func chime(id: String) -> void:
	if silent:
		return
	for i in range(TUNES[id].size()):
		pending.append(Vector2(.132 * i, TUNES[id][i]))


func _play(frequency: float, db: float, long_note: bool) -> void:
	var key := Vector2(frequency, float(long_note))
	if not buffer.has(key):
		var bytes := PackedByteArray()
		var count := 48510 if long_note else 7560
		bytes.resize(count * 2)
		for i in range(count):
			var t := float(i) / 22050.
			var phase := t * frequency * TAU
			var v := sin(phase) + .16 * sin(phase * 2.001) + .08 * sin(phase * 3.005)
			var env := minf(1., t * (13. if long_note else 148.)) * exp(-t * (2.6 if long_note else 16.))
			bytes.encode_s16(i * 2, int(v * env * 21500.))
		buffer[key] = _sample(bytes)
	var node := AudioStreamPlayer.new()
	node.volume_db = db
	node.stream = buffer[key]
	add_child(node)
	node.finished.connect(node.queue_free)
	node.play()


func _exit_tree() -> void:
	for voice in get_children():
		if voice is AudioStreamPlayer:
			voice.stop()
			voice.stream = null
	pending.clear()
	buffer.clear()
