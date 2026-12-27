extends RefCounted
## System coordinates use X and Z on the upper causeway.
enum Mode { PATROL, LOCK, CHARGE, COOL }
var mode := Mode.PATROL
var timer := 0.
var hp := 3
var aim := Vector3.ZERO
var from := Vector3.ZERO
var patrol := 1.
var hit := false
var chill:=0.
var cooldown := 0.


func update(dt: float, enemy: Node3D, player: Node3D) -> bool:
	if chill>0.:
		chill=maxf(0.,chill-dt)
		dt*=.42
	timer -= dt
	cooldown -= dt
	var p := enemy.position
	var target := player.position
	match mode:
		Mode.PATROL:
			p.x += patrol * dt * 1.28
			p.z = move_toward(p.z, -2.44, dt)
			if absf(p.x) > 5.:
				patrol = -signf(p.x)
			if target.z < -.85 and target.distance_to(p) < 5.35:
				var through:=target+(target-p).normalized()*1.43
				aim = Vector3(clampf(through.x, -6.55, 6.55), p.y, clampf(through.z, -3.58, -1.13))
				from = p
				mode = Mode.LOCK
				timer = .83
		Mode.LOCK:
			if timer <= 0:
				mode = Mode.CHARGE
				hit = false
				timer = .43
		Mode.CHARGE:
			p = from.lerp(aim, clampf(1. - timer / .43, 0., 1.))
			if timer <= 0:
				mode = Mode.COOL
				timer = 1.64
		Mode.COOL:
			if timer <= 0:
				mode = Mode.PATROL
	enemy.position = p
	if mode == Mode.CHARGE and not hit and p.distance_to(target) < .92:
		hit = true
		return true
	return false
