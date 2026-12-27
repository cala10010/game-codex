extends RefCounted
const Types = preload("res://ui/typeset.gd")
const Story = preload("res://core/story.gd")
const TEXT := Color("fff5df")
const PAPER := Color("edd7ad")
const SEA := Color("82c9c9")
const TINT := Color("122638")
const HEARING := ["intercom","speaker","voice","radio","father"]


static func measure(text:String,space:int) -> Array:
	var size := 26
	var lines:=Types.lines(text,space,size)
	while lines.size()>3 and size>19:
		size-=1
		lines=Types.lines(text,space,size)
	return [size,lines]


static func draw(h,g) -> void:
	if g.pages.is_empty():return
	var speaker:String=g.pages[0][0]
	var hero:=speaker=="hero"
	var radio:=speaker in HEARING
	var portrait:bool=h.portrait.visible
	var start:=85. if hero else (426. if portrait else 238.)
	var edge:=1011. if hero else (1359. if portrait else 1202.)
	var center:=Vector2((start+edge)*.5,0)
	var accent:Color = SEA if hero or radio else h.GOLD
	h.draw_texture_rect(h.grad,Rect2(0,0,1440,81),false,Color(.005,.012,.039,.49))
	h.draw_texture_rect(h.grad,Rect2(0,810,1440,-361),false,Color(.008,.018,.047,.95))
	h.draw_rect(Rect2(0,566,1440,244),Color("071425eb"))
	h.draw_rect(Rect2(0,568,1440,2),Color("c49b6885"))
	h.draw_texture_rect(h.grad,Rect2(0,570,1440,139),false,Color(.14,.24,.31,.33))
	h.draw_rect(Rect2(start,566,68,4),accent)
	var name:String=Story.NAME.get(speaker,speaker)
	h._txt(Vector2(start,617),name,25,accent)
	if radio:
		var rx:=start+Types.width(name,25)+22.
		for i in range(23):
			var amp:=minf(1.,g.blocking.spoken*8.)*(1.-smoothstep(.9,2.85,g.blocking.spoken))
			var size:=3.+roundf(16.*amp*absf(sin(i*2.37+h.t*8.)*cos(i*.48-h.t*2.2)))
			h.draw_rect(Rect2(rx+i*5,607.-size*.5,2.,size),Color(accent,.69))
	var typeset:=measure(g.pages[0][1],floori(edge-start))
	var lines:PackedStringArray=typeset[1]
	var dy:=mini(38,floori(93./maxi(1,lines.size()-1)))
	for i in range(lines.size()):
		h._txt(Vector2(start,663+i*dy),lines[i],typeset[0],TEXT)
	var position:int=g.transcript.size()
	var count:int=position+g.pages.size()
	if count>1:
		for i in range(count):
			var x:=start+i*19.
			h.draw_rect(Rect2(x,771,14,3),accent if i<=position else Color("426077"))
	if position>0:h._txt(Vector2(edge-232.,780),"↑  上一句",17,h.MUTED)
	h._txt(Vector2(edge-108.,780),"E  继续" if g.pages.size()>1 else "E  结束",17,PAPER)
	h._diamond(Vector2(edge-11.,773+2.*sin(h.t*3.9)),5.,accent)
