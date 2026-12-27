extends RefCounted
## A shot is anchored to the people at the point of interaction. A distant
## voice on a handset never moves the camera to a different part of the map.
var partner := ""
var anchor := Vector3.ZERO
var elapsed := 0.
var spoken := 0.
var shot_size := 8.2
var step_to := Vector3.INF
var looks := {}
var recover := 0.


func reset(g) -> void:
	partner=""
	step_to=Vector3.INF
	recover=0.
	looks.clear()
	for id in g.cast:
		if id in ["hero","cat","drone"]:continue
		var actor=g.cast[id]
		var x:float=actor.position.x
		var friend:String={"su":"lin","lin":"su","lizi":"baili","baili":"lizi","captain":"courier",
			"courier":"captain","zhixia":"xiaoye","xiaoye":"zhixia","ahe":"pilot","pilot":"ahe"}.get(id,"")
		var look:float=x+(-1. if x>0. else 1.)
		if friend in g.cast:look=g.cast[friend].position.x
		if id=="aya":look=-2.64
		if id=="tang":look=3.31
		actor.face_partner(look)
		looks[id]=look


# Keep the target visible. Only step onto connected walkable ground and
# keep the original interaction closest, so repeated presses are safe.
func plan_step(g,at:Vector3,subject:Vector3,id:String)->void:
	if absf(subject.x-at.x)>=.71 or g.on_planet or g.watch.active:return
	var direction:=1. if subject.x<=at.x else -1.
	if id=="receiver":direction=1. # Leave room for Aya on the left.
	for side in [direction,-direction]:
		var dest:=Vector2(subject.x+.86*side,lerpf(at.z,subject.z,.38))
		if absf(dest.x-at.x)>1.18:continue
		var next:Vector3=g.at(dest)
		var fits:=true
		for j in range(1,13):
			var sample:Vector3=g.site.ground(at.lerp(next,j/12.))
			if not g.site.can_stand(sample) or absf(sample.y-at.y)>.05:
				fits=false
				break
		if fits and g.nearest_target(next)==id:
			step_to=next
			return


func begin(g) -> void:
	elapsed=0.
	spoken=0.
	step_to=Vector3.INF
	var at:Vector3=g.hero.position
	partner=""
	for page in g.pages:
		var who:String=page[0]
		if who!="hero" and who in g.cast and g.cast[who].position.distance_to(at)<2.25:
			partner=who
			break
	anchor=at
	if partner!="":
		var friend=g.cast[partner]
		friend.face_partner(at.x)
		var to:Vector3=friend.position-at
		if to.length_squared()>.001:
			g.hero.face=Vector2(to.x,to.z).normalized()
		plan_step(g,at,friend.position,partner)
		anchor=(at if step_to==Vector3.INF else step_to).lerp(friend.position,.52)
	elif g.nearby in g.poi and at.distance_to(g.poi[g.nearby])<1.73:
		if g.nearby=="receiver":plan_step(g,at,g.poi[g.nearby],g.nearby)
		anchor=(at if step_to==Vector3.INF else step_to).lerp(g.poi[g.nearby],.47)
		var facing:Vector3=g.poi[g.nearby]-at
		if facing.length_squared()>.025:g.hero.face=Vector2(facing.x,facing.z).normalized()
	# Leave space at the bottom for three lines of type. Keep a familiar
	# distance when the player is already using the close inspection lens.
	shot_size=minf(g.zoom,7.22 if partner!="" else 7.89)
	anchor.z+=shot_size*.151
	recover=.8


func beat(g) -> void:
	spoken=0.
	if g.pages.is_empty():return
	var id:String=g.pages[0][0]
	if id in ["intercom","speaker","voice","radio","father"]:
		g.audio.foley("radio",1.,-14.)
	if id=="kitchen" or (id=="ahe" and g.transcript.is_empty()):
		g.audio.foley("bowl",.91,-13.)
	if id in g.cast:
		var actor=g.cast[id]
		actor.gesture=.51
		if actor!=g.hero and actor.position.distance_to(g.hero.position)<2.5:
			actor.face_partner(g.hero.position.x)
			var v:Vector3=actor.position-g.hero.position
			if v.length_squared()>.03:g.hero.face=Vector2(v.x,v.z).normalized()


func tick(g,dt:float) -> void:
	if g.panel=="chat":
		elapsed+=dt
		spoken+=dt
		if step_to!=Vector3.INF:
			var from:Vector3=g.hero.position
			g.hero.position=from.move_toward(step_to,dt*2.24)
			var moved:Vector3=g.hero.position-from
			g.hero.advance_step(moved.length())
			g.hero.face=Vector2(moved.x,moved.z).normalized()
			if g.hero.position.is_equal_approx(step_to):
				g.hero.moving=false
				step_to=Vector3.INF
				var npc=g.cast.get(partner)
				if is_instance_valid(npc):
					var diff:Vector3=npc.position-g.hero.position
					g.hero.face=Vector2(diff.x,diff.z).normalized()
					npc.face_partner(g.hero.position.x)
				elif g.nearby=="receiver" and "receiver" in g.poi:
					var dial:Vector3=g.poi.receiver-g.hero.position
					g.hero.face=Vector2(dial.x,dial.z).normalized()
				g._update_targets()
		return
	step_to=Vector3.INF
	recover=maxf(0.,recover-dt)
	if recover<=0. and partner!="":
		if partner in g.cast and partner in looks:g.cast[partner].face_partner(looks[partner])
		partner=""
