extends Node2D
## Articulated cutouts with overlapping hinges, grouped by their mechanical
## parent. All source points are local to one atlas cell. Only the original
## sprites' textures are used, without resampling between animation frames.
const Layout=preload("res://actors/kinetics.gd")
const Wild=preload("res://assets/wildlife.png")
const Field=preload("res://assets/field.png")
const Parts=preload("res://assets/salvage.png")
var atlas:int
var source:Texture2D
var uv0:Vector2
var origin:=Vector2.ZERO
var pixel:=1.
var t:=0.
var period:=0.
var loadup:=0.
var release:=0.
var jerk:=0.
var drop:=0.
var track:int
var root_transform:=Transform2D.IDENTITY
var tint:=Color.WHITE
var id:=""

func _ready()->void:
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	material=ShaderMaterial.new()
	material.shader=preload("res://tools/rig.gdshader")

func _draw()->void:
	pixel=float(Layout.SIZE[atlas])/Layout.WIDTH
	for n in range(3):
		var k:=atlas*3+n
		id=Layout.IDS[k]
		source=Field if id in ["warden","moth"] else (Parts if id=="drone" else Wild)
		uv0=Vector2([1,2,0,0,1,1,0,1,2][k],1 if atlas==2 else 0)*250.
		for line in range(Layout.TRACKS):
			track=line
			for f in range(Layout.FRAMES):
				var box:=Layout.tile(k,track,f)
				origin=box.position+Vector2.ONE*Layout.PAD*pixel
				t=float(f)/15.
				period=TAU*f/16.
				loadup=smoothstep(0.,.84,t) if track==1 else (1.-smoothstep(0.,.31,t) if track==2 else 0.)
				release=sin(PI*pow(t,.72)) if track==2 else 0.
				jerk=sin(PI*pow(t,.59)) if track==3 else 0.
				drop=smoothstep(.03,.88,t) if track==4 else 0.
				var collapse:=Vector2(125.,Layout.FEET[k])
				# Land rigs keep contact with the ground. Flyers lose lift and
				# fold their wings before the end-of-life particle burst.
				root_transform=pivot(collapse,.084*jerk+.096*drop,Vector2(6.*jerk,0.),Vector2(1.,1.-.37*drop))
				tint=Color.WHITE.lerp(Color(1.,.7,.48),.51*loadup).lerp(Color("657387"),.59*drop)
				call(id)

func pivot(at:Vector2,radians:float,offset:=Vector2.ZERO,squash:=Vector2.ONE)->Transform2D:
	var rotation:=Transform2D(radians,squash,0.,Vector2.ZERO)
	rotation.origin=at+offset-rotation.basis_xform(at)
	return rotation

func cut(coordinates:Array,pose:=Transform2D.IDENTITY,light:=Color.WHITE)->void:
	var points:=PackedVector2Array()
	var texture_points:=PackedVector2Array()
	for j in range(0,coordinates.size(),2):
		var s:=Vector2(coordinates[j],coordinates[j+1])
		var dst:Vector2=root_transform*(pose*s)
		# UVs never leak a pixel from the next creature on the source sheet.
		texture_points.append((uv0+s.clamp(Vector2(.2,.2),Vector2(249.8,249.8)))/Vector2(750,500))
		points.append(origin+dst.clamp(Vector2(-37.,-37.),Vector2(287.,287.))*pixel)
	if Geometry2D.triangulate_polygon(points).size()<3:
		push_error("Invalid cut polygon "+id+" "+str(coordinates))
		return
	draw_polygon(points,PackedColorArray([tint*light]),texture_points,source)

func hinge(p:Vector2,r:float,pose:=Transform2D.IDENTITY,c:=Color("24212d"))->void:
	draw_circle(origin+(root_transform*(pose*p))*pixel,r*pixel,c*tint)

func ram()->void:
	var spring:=absf(sin(period))*3.4 if track==0 else 0.
	var drift:=Vector2(loadup*7.-release*9.,loadup*9.-spring)
	var body:=pivot(Vector2(136,157),-.091*loadup+.037*release,drift)
	var stride:=.27 if track==0 else (.38 if track==2 else 0.)
	var leg_a:=stride*sin(period)-.59*drop
	var leg_b:=-stride*sin(period)-.61*drop
	for k in range(4):
		var hip:Vector2=[Vector2(83,175),Vector2(170,178),Vector2(210,159),Vector2(155,169)][k]
		var knee:Vector2=[Vector2(57,201),Vector2(176,201),Vector2(228,182),Vector2(124,202)][k]
		var thigh:Array=[
			[28,158,81,153,104,177,81,200,62,208,43,203,48,191],
			[150,162,182,170,189,207,164,208,158,192],
			[191,150,216,144,242,184,229,194,212,189,198,175],
			[128,154,170,144,172,177,154,200,129,215,106,197]
		][k]
		var boot:Array=[
			[45,192,66,192,74,224,29,225,29,210],
			[162,195,188,191,189,220,148,220,150,209],
			[215,182,237,174,249,226,205,226,212,216,218,200],
			[103,192,138,189,142,234,91,234,93,217]
		][k]
		var swing:=leg_a if k in [0,2] else leg_b
		var upper:=body*pivot(hip,swing)
		var lower:=upper*pivot(knee,-swing*.59,Vector2(0.,-maxf(0.,swing)*23.))
		hinge(knee,8.,upper)
		cut(boot,lower)
		cut(thigh,upper)
	# Housing, two pressure tanks, face and horns.
	cut([68,80,133,54,203,52,243,119,247,162,219,166,206,161,194,176,169,174,155,154,134,161,121,182,93,181,67,160],body)
	hinge(Vector2(72,123),26.,body)
	var nod:=-.31*loadup+.15*release+.016*sin(period)-.32*drop
	cut([1,34,114,36,137,62,144,99,127,126,86,130,80,153,44,179,3,155],body*pivot(Vector2(88,125),nod))

func warden()->void:
	var body:=pivot(Vector2(125,156),.018*sin(period),Vector2(0.,3.*sin(period*2.)+8.*loadup))
	for side in [-1.,1.]:
		var left:bool=side<0.
		var lift:float=sin(period)*side*.125+.47*drop*side
		var x:=49. if left else 201.
		var lower:=body*pivot(Vector2(x,171),lift)
		hinge(Vector2(x,177),13.,body)
		cut([0,146,47,150,63,167,40,200,22,235,0,235] if left else [250,146,203,150,187,167,210,200,228,235,250,235],lower)
		cut([21,174,51,155,106,184,93,244,20,249] if left else [229,174,199,155,144,184,157,244,230,249],body*pivot(Vector2(72. if left else 178.,178.),-lift))
	cut([46,127,65,94,75,86,76,62,107,60,112,37,146,38,151,60,180,60,181,85,197,100,202,124,213,143,199,161,177,176,151,190,161,217,88,217,87,190,52,161],body)
	for side in [-1.,1.]:
		var left:bool=side<0.
		var shoulder:=Vector2(54. if left else 196.,135.)
		var elbow:=Vector2(24. if left else 226.,88.)
		var lift:float=(-.33*loadup+.275*release+.19*drop+.062*sin(period))*side
		var joint:=body*pivot(shoulder,lift)
		var claw:=joint*pivot(elbow,side*(-.12*loadup+.197*release+.19*drop))
		hinge(shoulder,15.,body)
		cut([9,74,34,74,74,125,69,150,39,153,11,105] if left else [241,74,216,74,176,125,181,150,211,153,239,105],joint)
		hinge(elbow,11.,joint)
		cut([0,10,100,7,97,53,74,54,61,81,43,87,26,106,0,102] if left else [250,10,151,7,155,54,182,64,187,81,204,87,230,106,250,101],claw)
	hinge(Vector2(126,139),4.+5.*loadup,body,Color("ffec9d"))

func oracle()->void:
	var body:=pivot(Vector2(125,135),.034*sin(period))
	var flap:=sin(period)*.105+.35*loadup-.24*release-.51*drop
	for side in [-1.,1.]:
		var wing:=pivot(Vector2(125.+side*27.,132.),-side*flap,Vector2.ZERO,Vector2(.91+.09*cos(period),1.))
		cut([0,23,46,29,54,76,70,94,107,123,101,146,66,150,60,152,36,157,19,205,0,198] if side<0. else [250,23,204,29,196,76,180,94,143,123,149,146,183,150,189,152,214,157,231,205,250,198],wing)
	var tail:=pivot(Vector2(125,163),sin(period)*.076,Vector2(0.,5.*cos(period)))
	cut([13,172,77,146,131,158,180,145,238,174,220,249,27,250],tail)
	cut([89,108,106,87,145,89,161,119,159,166,143,197,125,250,107,228,94,182,91,133],body)
	hinge(Vector2(125,150),6.+3.*loadup,body,Color("95edff"))
	var neck:=body*pivot(Vector2(124,111),-.09*jerk,Vector2(0.,9.*drop-5.*sin(period)-6.*loadup+13.*release))
	cut([48,0,204,0,200,75,180,104,142,122,133,143,105,122,74,110,54,83],neck)

func moth()->void:
	for s in [-1.,1.]:
		var side:bool=s<0.
		var wing:=pivot(Vector2(125.+16.*s,117.),s*(.18*sin(period)+.36*drop),Vector2.ZERO,Vector2(.91+cos(period)*.09-.36*drop,.95+cos(period)*.13))
		var hind:=pivot(Vector2(125.+15.*s,124.),s*(.24*sin(period+.7)+.44*drop))
		cut([2,69,104,70,122,104,106,119,50,117,0,115] if side else [248,69,146,70,128,104,144,119,200,117,250,115],wing)
		cut([22,122,106,117,119,136,66,160,23,160] if side else [228,122,144,117,131,136,184,160,227,160],hind)
	cut([67,153,92,132,155,132,182,143,185,188,65,190])
	cut([106,142,148,144,144,222,86,239],pivot(Vector2(125,149),.15*sin(period)+.38*loadup-.36*release))
	cut([90,56,165,60,144,111,151,135,145,150,109,150,100,125,108,105])
	hinge(Vector2(125,118),3.+5.*loadup,Transform2D.IDENTITY,Color("ffe5a0"))

func jelly()->void:
	var neck:=Vector2(125,112)
	var chain:=Transform2D.IDENTITY
	for i in range(8):
		var y:float=113.+17.*i
		chain=chain*pivot(Vector2(125.,y),.041*sin(period-.74*i)*(.6+i*.09))
		cut([40,y-3.,208,y-3.,208,y+17.,40,y+17.],chain)
	cut([42,88,205,86,194,143,58,139])
	var hood:=pivot(neck,0.,Vector2.ZERO,Vector2(1.+.045*sin(period)+.05*loadup,1.+.06*cos(period)-.12*release))
	cut([30,8,221,8,211,97,151,94,139,109,108,108,89,96,28,105],hood)
	hinge(Vector2(125,106),5.+4.*loadup,Transform2D.IDENTITY,Color("bdffff"))

func drone()->void:
	var swivel:=pivot(Vector2(125,127),.046*sin(period)+.14*release)
	for s in [-1.,1.]:
		var jet:=swivel*pivot(Vector2(125.+s*76.,108.),-.16*s*(loadup+drop),Vector2(-s*6.*loadup,4.*sin(period)))
		cut([1,64,51,83,48,186,0,203] if s<0. else [249,64,199,83,202,186,250,203],jet)
	cut([36,70,99,8,158,2,193,0,212,51,200,90,203,154,159,218,65,212,40,179,52,111],swivel)
	hinge(Vector2(125,126),4.+6.*loadup,swivel,Color("ffb175"))

func axolotl()->void:
	var body:=pivot(Vector2(99,157),.014*sin(period),Vector2(0,-1.8*absf(sin(period))))
	cut([145,29,249,34,238,168,154,162,149,117],body*pivot(Vector2(172,137),.12*sin(period)))
	for i in range(4):
		var x:float=[54.,93.,141.,175.][i]
		var a:float=.17*sin(period+(PI if i in [1,3] else 0.))
		var leg:=body*pivot(Vector2(x,150),a)
		cut([x-12,143,x+20,143,x+21,203,x-21,201],leg)
	cut([48,123,130,111,180,121,190,150,155,165,82,173,36,152],body)
	cut([0,39,118,54,151,60,151,136,106,151,53,165,1,167],body*pivot(Vector2(81,133),.052*sin(period+.42)+.147*loadup))

func otter()->void:
	var body:=pivot(Vector2(102,131),.023*sin(period),Vector2(0.,-2.4*absf(sin(period))))
	cut([120,113,191,137,246,149,246,211,156,211,144,183],body*pivot(Vector2(158,151),.124*cos(period)+.23*loadup))
	for i in range(4):
		var x:float=[55.,78.,118.,147.][i]
		var leg:=body*pivot(Vector2(x,149),.19*sin(period+(PI if i in [0,2] else 0.)))
		cut([x-16,141,x+16,137,x+15,193,x-27,195],leg)
	cut([36,112,84,56,155,61,182,118,175,165,134,168,72,159,48,153],body)
	cut([0,59,61,54,88,104,75,140,54,149,0,125],body*pivot(Vector2(68,124),.075*sin(period)-.19*loadup))

func goldwing()->void:
	for s in [-1.,1.]:
		var center:=Vector2(125.+s*10.,113.)
		var stretch:=.67+.31*cos(period)
		var wing:=pivot(center,.14*s*sin(period),Vector2.ZERO,Vector2(stretch,1.))
		cut([0,17,118,42,125,115,108,144,98,230,10,201] if s<0. else [250,17,132,42,125,115,142,144,152,230,240,201],wing)
	cut([75,29,174,29,139,81,143,109,130,179,118,179,109,113,112,77])

