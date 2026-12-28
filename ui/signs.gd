extends RefCounted
## Place labels in viewport coordinates, after the camera and the world have
## moved. The walking route and interaction priority stay in world space.
const Places=preload("res://core/landmarks.gd")
const ICONS:={"chapel":"door","wreck":"case","note":"logbook","bridge":"lever","roof":"beacon","rain_tank":"catcher",
	"river_stove":"stove","intake_book":"lunch","river_hut":"shelter","quay_scope":"telescope",
	"steps_garden":"glasshouse","shore_radio":"radio","ship":"hull","night_board":"dispatch","star_model":"orrery"}
const SIDE:=Rect2(26,111,1388,586)
var taken:Array[Rect2]=[]
var labels:Array[Dictionary]=[]

func clear(rect:Rect2)->bool:
	if not SIDE.encloses(rect):return false
	for blocker in taken:
		if blocker.grow(6.).intersects(rect):return false
	return true


func reserve(rect:Rect2)->void:
	taken.append(rect)


func start(h,g)->void:
	taken.clear()
	labels.clear()
	if g.on_planet:
		var y:=240 if g.journey.zone=="pump" else 207
		if g.encounters.combo>0 or g.encounters.overdrive>0:y+=18
		reserve(Rect2(0,0,506,y))
	if g.notice_life>0.:reserve(Rect2(0,660,1440,68))
	var scale:float=h.camera_scale()
	for id in g.cast:
		var actor=g.cast[id]
		var feet:Vector2=h._pos(actor.position)
		var height:float=actor.height*scale*.87
		var half:float=maxf(18.,height*.25)
		var body:=Rect2(feet-Vector2(half,height+6.),Vector2(half*2,height+13.))
		if SIDE.intersects(body):reserve(body)


func clamp_inside(at:Vector2,size:Vector2)->Rect2:
	var corner:Vector2=(at-size*.5).clamp(SIDE.position,SIDE.end-size)
	return Rect2(corner.round(),size)


func choose(at:Vector2,size:Vector2,important:bool)->Rect2:
	# Never nudge a secondary icon across the screen to a different object.
	for bias in [0.,-1.,1.]:
		var rect:=clamp_inside(at+Vector2(0,bias*(size.y+8.)),size)
		if clear(rect):return rect
		if not important:break
	if important:
		# Prioritize the nearest open row and steer clear of the
		# survival readout even on the closest camera.
		var base:=clamp_inside(at,size).get_center()
		for i in range(1,16):
			for signum in [-1.,1.]:
				var rect:=clamp_inside(base+Vector2(0,signum*i*42.),size)
				if clear(rect):return rect
	return Rect2()


func tag(h,g,id:String,primary:bool,second:=false)->void:
	if id not in g.poi or id==g.nearby:return
	var gate:bool=id in Places.LINKS
	var lens:bool=id in g.lens.SITES
	var icon:String=ICONS.get(id,"")
	var lift:=1.01 if id=="ship" else 1.72
	var sprite:Sprite3D=g.site.landmarks.get(id)
	if id=="river_stove" and not g.journey.shift.stove:icon="tool_cart"
	if id in g.cast:lift=g.cast[id].height
	if id in g.forage:
		var kind:String=g.forage[id][0]
		sprite=g.ecology.reeds[id][1]
		icon={"spore":"fungus","resin":"maple"}.get(kind,kind)
	if gate:icon="sign"
	if lens:icon="camera"
	var foot:Vector2=h._pos(g.poi[id])
	var anchor:Vector2=h._pos(g.poi[id]+Vector3.UP*lift)-Vector2(0,29)
	if is_instance_valid(sprite):
		# The ground pivot may sit several rows above the image bottom.
		foot=h._pos(sprite.global_position)
		var pixels:float=(sprite.region_rect.size.y*.5+sprite.offset.y)*sprite.pixel_size
		anchor=h._pos(sprite.to_global(Vector3.UP*pixels))-Vector2(0,30 if primary else 17)
	var dist:float=g.hero.position.distance_to(g.poi[id])
	var out:=not SIDE.has_point(foot)
	if not primary and (out or not SIDE.has_point(anchor)):return
	var label:String=g.point_name(id)
	var tint:Color=h.GOLD
	if not primary:
		tint=h.ICE if not gate else Color("edc993")
		if g.journey.log.done(id):tint=Color("add8b1")
		if not gate and dist>2.65:label=""
		elif lens:label="水下相机"
	elif out:
		var metres:float=g.waylights.remaining if g.waylights.target==id and g.waylights.remaining>0. else dist
		label+="  %d m"%maxi(1,roundi(metres))
	# Narrow untracked notes keep just their actual object icon.
	var font_size:=18 if primary else 16
	var text_width:=ceili(h.FONT.get_string_size(label,HORIZONTAL_ALIGNMENT_LEFT,-1,font_size).x)
	var size:=Vector2(42 if primary else 34,42 if primary else 34)
	if label!="":size.x+=text_width+10.
	if out:size.x+=20.
	if out:anchor=foot
	var rect:=choose(anchor,size,primary)
	if not rect.has_area() and not primary and label!="":
		label=""
		rect=choose(anchor,Vector2(34,34),false)
	if not rect.has_area():return
	var direction:=Vector2.UP if foot.y<rect.get_center().y else Vector2.DOWN
	if out:
		if foot.x<SIDE.position.x:direction=Vector2.LEFT
		elif foot.x>SIDE.end.x:direction=Vector2.RIGHT
		elif foot.y<SIDE.position.y:direction=Vector2.UP
		else:direction=Vector2.DOWN
	reserve(rect)
	labels.append({"id":id,"rect":rect,"label":label,"icon":icon,"size":font_size,
		"primary":primary,"tint":tint,"edge":out,"bearing":direction,"second":second})


func gather(h,g)->void:
	if g.watch.active:return
	tag(h,g,g.target_id,true)
	if g.journey.zone=="pump" and g.journey.stage==2 and g.target_id!="roof":
		tag(h,g,"roof",true,true)
	var voice=g.overheard
	if voice.who in g.cast and g.notice_life<=0.:
		var source=g.cast[voice.who]
		var anchor:Vector2=h._pos(source.position+Vector3.UP*source.height)-Vector2(0,40)
		if SIDE.has_point(anchor):
			var width:float=ceilf(h.FONT.get_string_size(voice.text,HORIZONTAL_ALIGNMENT_LEFT,-1,18).x)+32.
			var rect:=choose(anchor,Vector2(width,46.),false)
			if rect.has_area():
				reserve(rect)
				labels.append({"speech":voice.text,"rect":rect})
	var i:int=g.lens.ZONES.find(g.journey.zone)
	if i>=0:
		var id:String=g.lens.SITES[i]
		if id!=g.target_id and not g.journey.log.done(id):tag(h,g,id,false)
	for id in g.fixed_points:
		if id==g.target_id or id==g.menu.focus:continue
		var gate:bool=id in Places.LINKS
		var record:bool=g.journey.zone=="wild" and id in g.Site.Frontier.LOGS
		if gate or record or id in ["survey","bell","note","brake1","brake2","roost","basin","kit","patrol","dispatch_panel","rainwell","stage","supply","vendor","wheel"]:
			tag(h,g,id,false)


func arrow(h,center:Vector2,dir:Vector2,colour:Color)->void:
	var across:=dir.orthogonal()
	for i in 5:
		for side in [-1.,1.]:
			h.draw_rect(Rect2((center+dir*(3.-i*2.)+across*(i*2.*side)).round(),Vector2(3,3)),colour)


func draw(h)->void:
	for e in labels:
		var r:Rect2=e.rect
		if e.has("speech"):
			h.Trim.plaque(h,r)
			h._txt(r.get_center()+Vector2(0,7),e.speech,18,h.PEARL,true)
			continue
		var primary:bool=e.primary
		if primary:
			h.Trim.plaque(h,r,Color("987343") if not e.second else Color("52747a"))
		else:
			h.Trim.box(h,r,Color("081626e6"),4)
		var x:float=r.position.x+r.size.y*.5
		var left:bool=e.bearing==Vector2.LEFT
		if e.edge:
			arrow(h,Vector2(r.position.x+14. if left else r.end.x-15.,r.get_center().y),e.bearing,e.tint)
			if left:x+=20.
		elif primary:
			var offset:float=r.size.y*.5+8.+roundf(sin(h.t*3.)*2.)
			var v:Vector2=r.get_center()+e.bearing*offset
			arrow(h,v+Vector2(0,2),e.bearing,h.INK)
			arrow(h,v,e.bearing,e.tint)
		var slot:=Vector2(x,r.get_center().y)
		if e.icon!="":h.objects.icon(e.icon,slot,Vector2.ONE*(30. if primary else 26.))
		else:h.Trim.star(h,slot,e.tint,2 if primary else 1)
		if e.label!="":h._txt(slot+Vector2(r.size.y*.5,6.),e.label,e.size,e.tint)
