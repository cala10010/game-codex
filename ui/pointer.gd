extends RefCounted
## Mouse selection must never purchase an item, confirm a relationship or
## restart the game just because a player clicked the backdrop. A second
## click on the same item confirms, using the same path as the E key.
const Maps=preload("res://ui/maps.gd")
const Shore=preload("res://ui/shore.gd")
const Charts=preload("res://core/atlas.gd")
# x, y, width, pitch, count (-1 for runtime lists), height
const Lists={
	"pack":[176,220,418,52,5,50],"shop":[176,220,418,52,7,50],"build":[176,220,418,52,3,50],
	"rest":[302,287,832,57,3,55],"plot":[302,287,832,57,2,55],"sleep":[302,287,832,57,2,55],
	"choice":[303,281,831,74,2,60],"freight":[163,221,425,61,-1,56],
	"species":[164,193,355,46,-1,43],"log":[153,184,379,44,11,42],"map":[1012,144,307,42,13,38],
	"shore":[211,262,391,64,-1,57]
}


static func row(p:Vector2,line:Array,limit:int)->int:
	if p.x<line[0] or p.x>=line[0]+line[2] or p.y<line[1]:return -1
	var n:=floori((p.y-line[1])/float(line[3]))
	if line.size()>5 and p.y-line[1]-n*line[3]>=line[5]:return -1
	return n if n<limit else -1


static func pick(g,p:Vector2)->int:
	var panel:String=g.panel
	var m=g.menu
	if panel=="map" and p.x<985.:
		var index:=-1
		var near:=22.
		for i in range(m.locators.size()):
			var pos:Vector3=g.poi[m.locators[i]]
			var at:=Maps.projected(g,Vector2(pos.x,pos.z))
			if p.distance_to(at)<near:
				near=p.distance_to(at)
				index=i
		return index
	if panel in ["travel","chart"]:
		var i:=0
		for place in Charts.CHART:
			if p.distance_to(Charts.WORLDS[place][5])<35.:return i
			i+=1
		return -1
	if panel=="rack":
		var w=g.workbench
		var ally:bool=w.Kit.PAGES[w.tab].size()>6
		return row(p,[138,178 if ally else 186,386,51 if ally else 68,-1,47 if ally else 62],w.Kit.PAGES[w.tab].size())
	if not panel in Lists:return -1
	var line:Array=Lists[panel]
	var limit:int=line[4]
	var top:=0
	match panel:
		"shore":limit=g.journey.shift.rows(g).size()
		"species":limit=g.ecology.fauna.DATA.size()
		"freight":limit=g.journey.freight.LIST.size()
		"map":
			limit=mini(13,m.locators.size())
			top=m.list_start(m.locators.size(),13)
		"log":
			limit=mini(11,g.tracker.IDS.size())
			top=m.list_start(g.tracker.IDS.size(),11)
	var n:=row(p,line,limit)
	return top+n if n>=0 else -1


static func press(g,p:Vector2)->int:
	var panel:String=g.panel
	var m=g.menu
	if panel in ["pack","shop","build"]:
		var key:=preload("res://ui/inventory.gd").press(g,p)
		if key!=0:return key
	if panel=="shore":
		if Shore.SUPPLY.has_point(p) and Shore.need(g)!="":return KEY_F
		if Shore.EAT.has_point(p):return KEY_H
		if Shore.EXIT.has_point(p):return KEY_ESCAPE
	if panel=="chat" and g.gigs.Air.clip(g)!="" and not g.pages.is_empty():
		var who:String=g.pages[0][0]
		var end:=1011. if who=="hero" else (1202. if who=="receiver" else 1359.)
		if Rect2(end-90.,573.,98.,52.).has_point(p):return KEY_R
	if panel=="album":
		if Rect2(952,713,399,61).has_point(p):return KEY_E
		if Rect2(286,713,190,61).has_point(p):return KEY_F
		if Rect2(114,166,1212,488).has_point(p):return KEY_LEFT if p.x<720 else KEY_RIGHT
		return 0
	if panel in ["pause","reset","options"]:
		return preload("res://ui/pause.gd").press(g,p)
	if panel=="guide":
		if Rect2(242,606,230,64).has_point(p):return KEY_LEFT
		if Rect2(499,606,231,64).has_point(p):return KEY_RIGHT
		if Rect2(947,606,246,64).has_point(p):return KEY_ESCAPE
		return 0
	if panel in g.accord.PANELS:
		var a=g.accord
		if panel=="prisms" and p.distance_to(Vector2(422,429))<40.:return KEY_E
		var rects:={"prisms":[713,257,492,67,3,56],"assembly":[730,242,552,70,3,57],
			"gate_routes":[267,249,901,58,a.stops.size(),52],"ratify":[288,418,856,70,2,58],
			"steward":[278,262,875,68,4,60]}
		var line:Array=rects[panel]
		var n:=row(p,line,line[4])
		if n<0:return 0
		if panel=="assembly" and g.journey.log.done("return_beacon"):return KEY_ESCAPE
		if n==a.cursor:return KEY_UP if panel=="prisms" else KEY_E
		a.cursor=n
		a.tip=""
		g.audio.chime("tick")
		return 0
	if panel=="jobs":
		for i in range(4):
			var box:=preload("res://ui/jobs.gd").ROW
			box.position.y+=i*77.
			if not box.has_point(p):continue
			if g.gigs.index==i:return KEY_E
			if g.journey.shift.work<0:g.gigs.select(g,i)
		return 0
	if panel=="window":
		if preload("res://ui/jobs.gd").SWITCH.has_point(p):return KEY_F
		var sky=g.gigs.sky
		if sky.active:
			if preload("res://ui/jobs.gd").REPLAY.has_point(p):return KEY_R
			for i in sky.STARS.size():
				if p.distance_to(sky.STARS[i])<54.:
					sky.cursor=i
					return KEY_E
			return 0
		if preload("res://ui/jobs.gd").SIGHT.has_point(p):return KEY_E
		return 0
	if panel=="slot":
		for i in range(6):
			if Rect2(302+(i%3)*282,271+int(i/3)*104,264,84).has_point(p):
				if m.slot==i:return KEY_E
				m.slot=i
				g.audio.chime("tick")
		return 0
	if panel=="score":
		for i in range(3):
			if p.distance_to(Vector2(476+i*245,390))<61.:
				m.index=i
				return KEY_E
		return 0
	if panel=="tuner":
		var s=g.salvage
		if Rect2(97,633,257,53).has_point(p):return KEY_F
		if Rect2(357,633,145,53).has_point(p):return KEY_ESCAPE
		for n in range(2):
			if absf(p.y-337.-n*107.)>45. or p.x<361 or p.x>755 or s.closed[n]:continue
			var x:=clampi(roundi((p.x-438.)/45.),0,s.STEPS)
			if n==s.row and s.position[n]==x:return KEY_E
			s.row=n
			s.position[n]=x
			s.bump=0.
			g.audio.chime("tick")
		return 0
	if panel=="ending":return preload("res://ui/jobs.gd").ending_key(p)
	if panel in ["bridge","roof"]:
		if preload("res://ui/salvage.gd").INSTALL.has_point(p):return KEY_E
		if preload("res://ui/salvage.gd").CANCEL.has_point(p):return KEY_ESCAPE
		return 0
	if panel=="travel" and Rect2(944,650,390,56).has_point(p):
		return KEY_F if p.x>1139. else KEY_E
	if panel=="rack" and Rect2(525,87,764,73).has_point(p):
		g.workbench.tab=clampi(floori((p.x-525.)/191.),0,3)
		g.workbench.cursor=0
		g.workbench.tip=""
		g.audio.chime("tick")
		return 0
	if panel not in Lists and panel not in ["rack","travel","chart"]:
		if panel in ["chat","down","victory","retry","guide","tidelens","flight","ignition"]:return KEY_E
		if panel in ["watch","pass","lift"] and Rect2(320,530,201,62).has_point(p):return KEY_E
		return 0
	var i:=pick(g,p)
	if i<0:return 0
	var same:=false
	match panel:
		"rack":
			same=g.workbench.cursor==i
			g.workbench.cursor=i
			g.workbench.tip=""
		"chart","travel":
			same=g.route_index==i
			g.route_index=i
			g.destination=Charts.CHART[i]
		"shore":
			same=g.journey.shift.choice==i
			g.journey.shift.choice=i
			g.journey.shift.hint=""
		_:
			same=m.index==i
			m.index=i
			if panel=="species":m.lab_notes=i
			if panel=="log":m.journal=i
			if panel=="map":
				m.list_start(m.locators.size(),13,p.x<985.)
				m.path.preview(g,m.locators[i])
	if same:return KEY_E
	m.tip=""
	g.audio.chime("tick")
	return 0
