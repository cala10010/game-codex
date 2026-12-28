extends RefCounted
## Continuous layers belong to places. Two adjacent rooms can share the same
## music clock, while moving away from a counter fades only that counter.
const LOOPS := {
	"table": preload("res://assets/audio/kitchen.ogg"),
	"pump": preload("res://assets/audio/waterworks.ogg"),
	"port": preload("res://assets/audio/last_train.ogg"),
	"surface": preload("res://assets/audio/undertow.ogg")
}
const STATIONS := ["port","tower","ark","summer"]
const OPEN_AIR := ["pump","dam","forest","ridge","bank","wild"]
const QUIET_PANELS := ["chapel","chat","pause","options","reset","ending","log","album","rack","map","tuner","bridge","roof","shore","ignition","dispatch","telescope"]
var players := {}
var gains := {}
var duck := 0.


func setup(parent: Node) -> void:
	for id in LOOPS:
		var player := AudioStreamPlayer.new()
		player.stream = LOOPS[id]
		player.volume_db = -80.
		player.name = id
		players[id] = player
		gains[id] = 0.
		parent.add_child(player)


static func proximity(p: Vector2, source: Vector2, size: float) -> float:
	return 1. - smoothstep(size * .22, size, p.distance_to(source))


func mix_layer(id: String, gain: float, delta: float, speed: float) -> void:
	var player: AudioStreamPlayer = players[id]
	var linear := lerpf(gains[id], gain, 1. - exp(-delta * speed))
	if linear <= .00045 and gain <= .00045:
		if player.playing:
			player.stop()
		gains[id] = 0.
		return
	gains[id] = linear
	var sound=player.get_parent()
	player.volume_db = linear_to_db(maxf(.0001, linear))+sound.gain(sound.mix.x if id in ["port","surface"] else sound.mix.y)
	if not player.playing:
		player.play()


func update(g, delta: float) -> void:
	if not is_instance_valid(g.hero):
		return
	var zone: String = g.journey.zone
	var p := Vector2(g.hero.position.x, g.hero.position.z)
	var counter := 0.
	var water := 0.
	var threatened := false
	match zone:
		"port":
			counter = proximity(p, Vector2(-6.15, .4), 9.6)
		"haven":
			counter = proximity(p, Vector2(-10.3, -4.8), 7.6)
			water = .71 * proximity(p, Vector2(7.,-4.25), 6.1)
		"ark":
			counter = .86 * proximity(p, Vector2(-1.2, .42), 6.3)
		"pump":
			water = .43 + .57 * maxf(proximity(p, Vector2(0.,3.8), 9.),maxf(proximity(p,Vector2(0.,15.61),9.),proximity(p, Vector2(0.,-12.), 8.)))
			if g.journey.shift.stove:
				counter=.32*proximity(p,g.Site.Strand.FIRE,4.8)
			threatened = (is_instance_valid(g.drone) and g.sentry.mode != g.sentry.Mode.PATROL) or (g.flood >= 4.8 and absf(p.x) < 6. and p.y > 1.9 and p.y<8.)
		"dam","vault","sanctum": water = .69
		"forest": water = .62 * proximity(p, Vector2(2.,-5.), 11.6)
		"bank": water = .41
	var stage: bool = g.show_time > 0. or g.panel in ["music","concert","tune","watch","relay"]
	var damp: float = .12 if stage else (.55 if g.panel in QUIET_PANELS or threatened else 1.)
	if g.panel=="chat" and g.gigs.Air.clip(g)!="":
		damp=.13
		water*=.28
	if g.panel == "flight":
		damp = .14
		counter = 0.
		water = 0.
	duck = lerpf(duck, damp, 1. - exp(-delta * (6. if damp < duck else 2.2)))
	mix_layer("table", .58 * counter, delta, 3.4)
	mix_layer("pump", .56 * water, delta, 2.5)
	mix_layer("port", .40 * duck if zone in STATIONS or zone == "haven" else 0., delta, 1.58)
	mix_layer("surface", .35 * duck if zone in OPEN_AIR else 0., delta, 1.58)
