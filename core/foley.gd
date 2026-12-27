extends RefCounted
## Short deterministic, mono sound layers. The longest cue is 0.76 seconds.
const LENGTH:={"swing":.244,"clang":.56,"gun":.24,"hit":.22,"fall":.76,"draw":.19,"break":.48,"step":.089,"rock":.41,"build":.28,"splash":.42}
const RATE:=22050
static func make(id:String)->PackedByteArray:
	var size:=roundi(LENGTH[id]*RATE)
	var out:=PackedByteArray()
	out.resize(size*2)
	var rng:=RandomNumberGenerator.new()
	rng.seed=id.hash()
	var low:=0.
	var band:=0.
	for i in range(size):
		var white:=rng.randf_range(-1.,1.)
		low=lerpf(low,white,.115)
		band=lerpf(band,white,.46)
		var progress:=float(i)/size
		var t:=float(i)/RATE
		var s:=TAU*t
		var v:=0.
		match id:
			"swing":v=(1.5*low+.66*band+.11*sin((144.+70.*progress)*s))*pow(sin(PI*progress),1.85)
			"clang":v=(sin(s*944.)*.23+sin(s*1470.)*.18+sin(s*1580.)*.17+sin(s*2610.)*.094)*exp(-t*8.)+band*.47*exp(-t*26.)
			"gun":v=sin(s*(892.-1367.*t))*.39*exp(-t*17.)+sin(s*122.)*.48*exp(-t*21.)+white*.22*exp(-t*29.)
			"draw":v=(band-low+sin(s*(623.+t*770.))*.12)*sin(progress*PI)
			"hit":v=(sin(s*(146.-281.*t))*.46+low*1.31)*exp(-t*20.)+white*.31*exp(-t*50.)
			"break","rock":v=low*1.47*exp(-t*6.)+(.16*sin(s*69.)+.5*band+(.094*sin(s*1488.) if id=="break" else .0))*exp(-t*9.)*(.8+.2*cos(s*15.))
			"fall":v=(sin(s*(167.-85.*t))*.64+band*.25)*exp(-t*4.7)+low*sin(PI*progress)*.42
			"step":v=low*exp(-t*36.)+.33*band*exp(-t*49.)
			"build":v=(sin(s*230.)*.44+band*.82)*exp(-t*26.)+sin(s*920.)*.19*exp(-t*11.)
			"splash":v=1.53*low*sin(PI*progress)*exp(-t*3.)
		var fade:=minf(minf(1.,t*750.),float(size-i)*.004)
		out.encode_s16(i*2,clampi(int(v*fade*23900.),-28800,28800))
	return out
