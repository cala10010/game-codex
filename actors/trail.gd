extends RefCounted
## Replays a short chain of validated foot positions. Following the recorded
## path, rather than a line to the player, also works on bridges and stairs.
var trail:Array[Vector3]=[]
var length:=0.
var moving:=false

func reset(point:Vector3)->void:
	trail=[point]
	length=0.
	moving=false

func advance(cat,player,dt:float)->void:
	if trail.is_empty(): reset(cat.position)
	var d:float=trail.back().distance_to(player.position)
	if d>.055:
		trail.append(player.position)
		length+=d
	if length>1.47: moving=true
	if length<=.97: moving=false
	if not moving or cat.happy>1.35:
		cat.moving=false
		return
	var from:Vector3=cat.position
	var step:=minf(length-.89,dt*(2.58+clampf((length-2.)*1.3,0.,4.)))
	while trail.size()>1 and step>0.:
		var seg:=minf(cat.position.distance_to(trail[1]),step)
		cat.position=cat.position.move_toward(trail[1],seg)
		step-=seg
		length-=seg
		if cat.position.is_equal_approx(trail[1]): trail.pop_front()
		else: break
	if absf(cat.position.x-from.x)>.0001: cat.sprite.flip_h=cat.position.x>from.x
	cat.advance_step(from.distance_to(cat.position)*.60)

