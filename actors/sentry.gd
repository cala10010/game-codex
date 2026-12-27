extends RefCounted
## Keep the projected lane, the charge and the hit test on the same deck.
const DECK:=preload("res://world/intake.gd").DECKS[2]
const RADIUS:=.92
const WINDUP:=.83
const TRAVEL:=.43
const RECOVER:=1.64
enum Mode { PATROL, LOCK, CHARGE, COOL }
var mode := Mode.PATROL
var timer := 0.
var hp := 3
var aim := Vector3.ZERO
var from := Vector3.ZERO
var patrol := 1.
var hit := false
var chill:=0.
var lane:MeshInstance3D
var repelled:=false


static func on_deck(point:Vector3)->bool:
	return DECK.has_point(Vector2(point.x,point.z))


static func touches(point:Vector3,a:Vector3,b:Vector3)->bool:
	if not on_deck(point):return false
	var nearest:=a if a.is_equal_approx(b) else Geometry3D.get_closest_point_to_segment(point,a,b)
	return point.distance_squared_to(nearest)<RADIUS*RADIUS


func _lock(p:Vector3,target:Vector3)->void:
	if not on_deck(target) or target.distance_to(p)>=5.35:return
	# Extend the line through the target, stopping at the rail. Clamping
	# just one component of a long extension used to bend oblique attacks.
	var stop:=target.clamp(Vector3(-6.55,p.y,-3.58),Vector3(6.55,p.y,-1.13))
	var heading:=p.direction_to(stop)
	var length:=1.43
	if absf(heading.x)>.0001:length=minf(length,(signf(heading.x)*6.55-stop.x)/heading.x)
	if absf(heading.z)>.0001:length=minf(length,((-1.13 if heading.z>0. else -3.58)-stop.z)/heading.z)
	aim=stop+heading*length
	from=p
	mode=Mode.LOCK
	timer=WINDUP
	hit=false
	repelled=false


func repel(enemy:Node3D,hero:Node3D)->void:
	repelled=true
	mode=Mode.COOL
	timer=RECOVER
	# Keep the machine on the approach side, even on a long physics tick.
	var retreat:=hero.position.direction_to(from)
	var stop:=hero.position+retreat*1.26
	enemy.position=Geometry3D.get_closest_point_to_segment(stop,from,aim) if not from.is_equal_approx(aim) else from
	if lane:lane.hide()


func update(dt: float, enemy: Node3D, player: Node3D) -> bool:
	if chill>0.:
		chill=maxf(0.,chill-dt)
		dt*=.42
	timer -= dt
	var p := enemy.position
	var target := player.position
	var contact:=false
	match mode:
		Mode.PATROL:
			p.x += patrol * dt * 1.28
			p.z = move_toward(p.z, -2.44, dt)
			if absf(p.x) > 5.:patrol = -signf(p.x)
			_lock(p,target)
		Mode.LOCK:
			if timer <= 0.:
				timer=TRAVEL
				mode=Mode.CHARGE
				contact=touches(target,p,p)
		Mode.CHARGE:
			var next:=from.lerp(aim,clampf(1.-timer/TRAVEL,0.,1.))
			contact=not hit and touches(target,p,next)
			p=next
			if timer <= 0.:
				mode=Mode.COOL
				timer=RECOVER
		Mode.COOL:
			if timer <= 0.:
				mode=Mode.PATROL
				repelled=false
				if absf(p.x)>5.:patrol=-signf(p.x)
	if contact:hit=true
	enemy.position=p
	if enemy.is_inside_tree():_show_lane(enemy)
	return contact


func _show_lane(enemy:Node3D)->void:
	if mode not in [Mode.LOCK,Mode.CHARGE] or hit:
		if lane:lane.hide()
		return
	if not lane:
		lane=MeshInstance3D.new()
		lane.name="CastOnDeck"
		lane.top_level=true
		lane.layers=2
		lane.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var plane:=PlaneMesh.new()
		plane.size=DECK.size
		lane.mesh=plane
		var material:=ShaderMaterial.new()
		material.shader=preload("res://actors/lane.gdshader")
		material.set_shader_parameter("radius",RADIUS)
		material.render_priority=-7
		lane.material_override=material
		enemy.add_child(lane)
		var center:=DECK.get_center()
		lane.position=Vector3(center.x,from.y+.026,center.y)
	lane.show()
	var mark:ShaderMaterial=lane.material_override
	mark.set_shader_parameter("start",Vector2(enemy.position.x,enemy.position.z))
	mark.set_shader_parameter("finish",Vector2(aim.x,aim.z))
	mark.set_shader_parameter("charge",mode==Mode.CHARGE)
	mark.set_shader_parameter("stage",1.-timer/(WINDUP if mode==Mode.LOCK else TRAVEL))
