extends RefCounted
## Small indexed sprites on the hero's fighting side. The direction is a
## cue, not a restriction on which attacks the guard can stop.
const SHIELD:=[
	"......01.......",
	"....012310.....",
	"..0123333210...",
	"01233212233210.",
	"03211010111230.",
	"03100020000130.",
	"03100232000130.",
	"03102343200130.",
	"03100232000130.",
	".031002000130..",
	".032100001230..",
	"..0321001230...",
	"...03211230....",
	"....032230.....",
	".....0330......",
	"......00......."
]

static func stamp(h,p:Vector2,grid:Array,size:float,palette:Array)->void:
	var at:Vector2=(p-Vector2(grid[0].length(),grid.size())*.5*size).round()
	for y in grid.size():
		var row:String=grid[y]
		for x in row.length():
			if row[x]==".":continue
			h.draw_rect(Rect2(at+Vector2(x,y)*size,Vector2.ONE*size),palette[int(row[x])])

static func guard(h,where:Vector2,facing:Vector2,counter:bool,amount:float)->void:
	var scale:float=h.camera_scale()
	var origin:=where+Vector2(.6*facing.x,-.73+.4*facing.y)*scale
	var hue:Color=Color("ffcc65") if counter else h.ICE
	var size:=clampf(roundf(scale*.025),2.,4.)
	stamp(h,origin,SHIELD,size,[h.INK,hue.darkened(.65),hue.darkened(.32),hue,h.PEARL])
	var left:Vector2=(origin+Vector2(-6.,9.)*size).round()
	for i in 3:
		h.draw_rect(Rect2(left+Vector2(4*i,0)*size,Vector2(3.,1.)*size),hue if amount>float(i)/3. else h.INK)

static func strike(h,p:Vector2,life:float,tint:Color,hard:=false)->void:
	var age:=1.-clampf(life,0.,1.)
	var fade:=1.-smoothstep(.46,1.,age)
	var size:float=clampf(roundf(h.camera_scale()*.033),2.,5.)
	var span:float=h.camera_scale()*(.95 if hard else .63)
	for i in (12 if hard else 8):
		var dir:=Vector2.from_angle(.59+2.39996*i)
		var k:=clampf(age*1.15-fmod(.39*i,.18),0.,1.)
		var radius:float=(.39+.12*(i%6))*span*(1.-pow(1.-k,2.))
		var tip:=p+dir*radius+Vector2.DOWN*span*.59*k*k
		for j in (5 if hard else 3):
			var point:Vector2=tip-dir*(j*size*1.19*(1.-k))
			var tone:Color=h.PEARL if j==0 and i%2==0 else tint
			h.draw_rect(Rect2((point/size).round()*size,Vector2.ONE*size),Color(tone,fade*(1.-j*.16)))
	if age<.42:
		var length:=ceili((7. if hard else 5.)*(1.-age/.42))
		for i in range(-length,length+1):
			for axis in [Vector2(1.,-.5),Vector2(.5,1.)]:
				var pos:Vector2=p+(axis*i).round()*size
				h.draw_rect(Rect2(pos.round(),Vector2.ONE*size),h.PEARL if absi(i)<3 else tint)
