extends RefCounted
## Short deterministic, mono sound layers. The envelope reaches zero at both ends.
const LENGTH:={"croak":.49,"swing":.244,"clang":.56,"gun":.24,"hit":.22,"fall":.76,"draw":.19,"break":.48,"step":.089,"rock":.41,"build":.28,"splash":.42,
	"heel":.15, "wade":.24, "plank":.2, "paper":.078, "switch":.11,
	"supper":3.7,"rain":4.8,"radio":.39, "relay":.44, "horn":.75, "surge":1.45, "sweep":2.28, "bowl":.67}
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
			"croak":
				var u:=t if t<.207 else t-.224
				if u>=0. and u<.19:
					var phase:=TAU*u*(495.-426.*u+(32. if t>.207 else .0))
					var sac:=sin(phase)+.52*sin(phase*2.)+.21*sin(phase*3.)
					v=(sac*.35+band*.08)*pow(sin(PI*u/.19),1.36)*(.79+.21*sin(271.*u))
			"swing":v=(1.5*low+.66*band+.11*sin((144.+70.*progress)*s))*pow(sin(PI*progress),1.85)
			"clang":v=(sin(s*944.)*.23+sin(s*1470.)*.18+sin(s*1580.)*.17+sin(s*2610.)*.094)*exp(-t*8.)+band*.47*exp(-t*26.)
			"gun":v=sin(s*(892.-1367.*t))*.39*exp(-t*17.)+sin(s*122.)*.48*exp(-t*21.)+white*.22*exp(-t*29.)
			"draw":v=(band-low+sin(s*(623.+t*770.))*.12)*sin(progress*PI)
			"hit":v=(sin(s*(146.-281.*t))*.46+low*1.31)*exp(-t*20.)+white*.31*exp(-t*50.)
			"break","rock":v=low*1.47*exp(-t*6.)+(.16*sin(s*69.)+.5*band+(.094*sin(s*1488.) if id=="break" else .0))*exp(-t*9.)*(.8+.2*cos(s*15.))
			"fall":v=(sin(s*(167.-85.*t))*.64+band*.25)*exp(-t*4.7)+low*sin(PI*progress)*.42
			"heel":
				v=(.65*band+.28*sin(s*92.))*exp(-t*48.)+.17*sin(s*425.)*exp(-t*25.)
			"wade":
				v=.7*low*exp(-t*32.)+band*.49*sin(progress*PI)*exp(-t*4.)+.14*sin(s*(319.+t*1120.))*exp(-t*16.)
			"plank":
				v=(.34*sin(s*191.)+.41*band)*exp(-t*31.)+.22*sin(s*233.)*exp(-t*19.)
			"paper":
				v=((band-low)*1.16+.17*sin(s*478.))*sin(progress*PI)*exp(-t*18.)
			"switch":
				v=(.79*band+.2*sin(s*1240.))*exp(-t*53.)+.17*sin(s*633.)*exp(-t*38.)
			"radio":
				v=(band-low)*.58*(1.+.34*sin(s*22.))*sin(PI*progress)+.115*sin(s*972.)*smoothstep(.26,.28,t)*(1.-smoothstep(.31,.34,t))
			"relay":
				var hit:=t-.11
				v=(.24*sin(s*534.)+.48*band)*exp(-t*21.)
				if hit>0.:v+=(.32*sin(hit*TAU*124.)+1.09*low)*exp(-hit*16.)
			"horn":
				v=(sin(s*304.)*.37+sin(s*460.)*.24+sin(s*610.)*.2)*smoothstep(.01,.11,t)*(1.-smoothstep(.31,.72,t))
			"surge":
				v=(low*1.15+band*.25+.056*sin(s*62.))*sin(progress*PI)
			"sweep":
				var curve:=sin(progress*PI)
				v=(low*.96+sin(s*(145.-26.*progress))*.15+sin(s*(275.-58.*progress))*.084)*curve*curve
			"supper":
				var h:=sin(PI*progress)
				v=(low*.13+(band-low)*.085)*h
				for onset in [.24,.65,2.61,2.73]:
					var time:float=t-onset
					if time<=0.:continue
					var pitch:float=TAU*time*(1. if onset<.7 else 1.57)
					v+=((.23*sin(pitch*724.)+.17*sin(pitch*1691.)+.089*sin(pitch*2763.))*exp(-time*5.21)+band*.64*exp(-time*45.))*minf(1.,time*880.)
			"rain":
				var wash:=.76+.1*sin(4.3*t)+.14*cos(t*5.21)
				v=(low*.52+band*.18+white*.052)*wash*sin(PI*progress)
				for n in range(8):
					var time:float=t-[.23,.34,.79,1.27,2.4,3.18,3.47,4.11][n]
					if time<0. or time>.57:continue
					var freq:float=297. if n==4 else 1324.+453.*sin(n*2.78)
					var ring:=TAU*time*freq
					v+=(.51 if n==4 else .18)*minf(1.,time*920.)*(sin(ring)+.36*sin(ring*2.19))*exp(-time*(11. if n==4 else 24.))
			"bowl":
				v=(.23*sin(s*1340.)+.18*sin(s*1918.)+.094*sin(s*2289.))*exp(-t*8.)+band*.54*exp(-t*46.)
			"step":v=low*exp(-t*36.)+.33*band*exp(-t*49.)
			"build":v=(sin(s*230.)*.44+band*.82)*exp(-t*26.)+sin(s*920.)*.19*exp(-t*11.)
			"splash":v=1.53*low*sin(PI*progress)*exp(-t*3.)
		var fade:=minf(minf(1.,t*750.),float(size-i)*.004)
		out.encode_s16(i*2,clampi(int(v*fade*23900.),-28800,28800))
	return out
