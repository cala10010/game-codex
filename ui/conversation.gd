extends RefCounted
const Types = preload("res://ui/typeset.gd")
const Story = preload("res://core/story.gd")
const TEXT := Color("fff5df")
const PAPER := Color("edd7ad")
const SEA := Color("82c9c9")
const TINT := Color("122638")
const HEARING := ["receiver","intercom","speaker","voice","radio","father"]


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
	var clip:String=g.gigs.Air.clip(g)
	var tape:=clip!=""
	var remote:bool=not hero and (tape or g.action in ["airtime","airtime_sent"])
	var radio:bool=speaker in HEARING or remote
	var portrait:bool=h.portrait.visible
	var start:=85. if hero else (426. if portrait else 238.)
	var edge:=1011. if hero else (1359. if portrait else 1202.)
	var center:=Vector2((start+edge)*.5,0)
	var accent:Color = SEA if hero or radio else h.GOLD
	h.draw_texture_rect(h.grad,Rect2(0,0,1440,81),false,Color(.005,.012,.039,.49))
	h.draw_texture_rect(h.grad,Rect2(0,810,1440,-361),false,Color(.008,.018,.047,.95))
	var box:=Rect2(37,541,1366,265)
	h.Trim.frame(h,box,accent)
	h.draw_rect(Rect2(start,630,edge-start,2),Color("355564"))
	h.Trim.star(h,Vector2(edge-8.,630),accent)
	var name:String=Story.NAME.get(speaker,speaker)
	if tape and speaker=="receiver":
		name="七号短波机" if g.journey.zone=="port" else ("芦湾收音机" if g.action=="shore_playback" else "口袋录音机")
	if remote and speaker!="receiver":
		name+="  ·  录音" if g.action=="shore_playback" else "  ·  短波"
	h._txt(Vector2(start,611),name,30,accent)
	if radio:
		var rx:float=start+h.Trim.PIXEL.get_string_size(name,HORIZONTAL_ALIGNMENT_LEFT,-1,30).x+23.
		for i in range(23):
			var amp:=minf(1.,g.blocking.spoken*8.)*(1.-smoothstep(.9,2.85,g.blocking.spoken))
			var size:=3.+roundf(16.*amp*absf(sin(i*2.37+h.t*8.)*cos(i*.48-h.t*2.2)))
			h.draw_rect(Rect2(rx+i*5,602.-size*.5,2.,size),Color(accent,.69))
	if tape:
		var track=g.audio.RECORDINGS[clip]
		var duration:float=track.get_length()
		var playing:bool=g.audio.cassette.playing
		var seconds:float=clampf(g.blocking.elapsed,0.,duration)
		if not g.audio.silent:seconds=g.audio.cassette.get_playback_position() if playing else duration
		var meter:=clampf(seconds/duration,0.,1.)
		var left:=edge-417.
		var title:String=g.gigs.Air.TITLES[clip]
		h._txt(Vector2(left,607),title,18,SEA)
		for j in range(25):
			h.draw_rect(Rect2(left+102.+j*5,594,3,13),PAPER if j<roundi(25.*meter) else TINT)
		h._txt(Vector2(left+244,607),"%02d / %02d"%[floori(seconds),roundi(duration)],17,SEA)
		h.Trim.cap(h,Vector2(edge-80.,606),"R",SEA)
		h._txt(Vector2(edge-42.,607),"重听",17,TEXT)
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
	if position>0:h._txt(Vector2(edge-232.,776),"↑  上一句",17,h.MUTED)
	h.Trim.cap(h,Vector2(edge-108.,775),"E",accent)
	h._txt(Vector2(edge-65.,776),"继续" if g.pages.size()>1 else "结束",17,PAPER)
	h._diamond(Vector2(edge-11.,773+2.*sin(h.t*3.9)),5.,accent)
