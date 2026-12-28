extends RefCounted
## Resolve on the blade/beam contact frame. A single buffered tap covers the
## end of recovery. A dodge or a hit cancels an unreleased weapon.
var pending:=""
var delay:=0.
var recovery:=0.
var buffered:=""
var expiry:=0.
var step_window:=0.
var guard:=0.
var guard_cool:=0.
var counter:=0.
var riposte:=0.
var down:=0.
var hurt:=0.
var aim:=Vector2.RIGHT
var blade:=0
var contact_pause:=0.

func clear()->void:
	contact_pause=0.
	step_window=0.
	pending=""
	recovery=0.
	buffered=""
	guard=0.
	guard_cool=0.
	down=0.
	counter=0.
	riposte=0.
	hurt=0.

static func target_direction(g,enemy:Dictionary)->Vector2:
	if not enemy.is_empty():
		var d:Vector3=enemy.body.position-g.hero.position
		var v:=Vector2(d.x,d.z)
		if v.length_squared()>.0001:return v.normalized()
	if g.hero.face.is_zero_approx():return Vector2.RIGHT
	return g.hero.face

func request(g,method:String,allow_buffer:=true)->void:
	if g.panel!="" or g.health<1:return
	var battle=g.encounters
	var melee:bool=method=="slash"
	var cooldown:float=g.strike_cool if melee else battle.gun_cool
	var locked:float=maxf(maxf(recovery,cooldown),maxf(g.dash,guard))
	if g.hero.clip_index==6:locked=maxf(locked,.084-g.hero.clip_age)
	if locked>0. or pending!="":
		if allow_buffer and locked<.16:
			expiry=.16
			buffered=method
		return
	var enemy:Dictionary=battle.closest(g,2.67 if melee else battle.reach(g))
	if not melee:
		if enemy.is_empty():
			g._note("射程内没有敌意目标。")
			return
		if battle.energy<battle.price(g):
			g._note("脉冲枪充能中。")
			return
	buffered=""
	pending=method
	contact_pause=0.
	aim=target_direction(g,enemy)
	g.hero.face=aim
	g.strike_dir=signf(aim.x) if absf(aim.x)>.001 else 1.
	if melee:
		blade=battle.combo%3
		g.hero.light.steel(g.journey.kit.slots.blade)
		# Alternate the opening cut on the sickle. Keep the sweep on the finisher.
		var pose:=1-blade if blade<2 and g.journey.kit.has("leech") else blade
		g.hero.play_pose(pose,aim)
		g.strike_cool=.40 if blade==2 else .37
		delay=.145 if blade==2 else .128
		recovery=.263
		g.audio.foley("swing",.94+blade*.084)
	else:
		g.hero.play_pose(3,aim)
		delay=.073
		battle.gun_cool=.86 if g.journey.kit.has("rail") else .43
		recovery=.23

func raise_guard(g)->void:
	if guard_cool>0. or g.dash>0. or g.health<=0:return
	pending=""
	buffered=""
	aim=target_direction(g,g.encounters.closest(g,6.6))
	guard=.34
	counter=.24 if g.journey.kit.has("guard") else .148
	guard_cool=.79
	g.hero.play_pose(5,aim)
	g.audio.foley("draw")

func dodge(g)->void:
	guard=0.
	pending=""
	buffered=""
	g.hero.play_pose(4,Vector2(g.dash_vector.x,g.dash_vector.z))
	g.audio.foley("swing",1.37)

func block(g)->bool:
	if guard<=0.:return false
	var b=g.encounters
	var perfect:bool=counter>0.
	var drain:=10. if g.journey.kit.has("guard") else 22.
	if not perfect and b.energy<drain:return false
	guard=0.
	g.invincible=.4
	b.energy=clampf(b.energy+(32. if perfect else -drain),0.,100.)
	var contact:Vector3=g.hero.position+Vector3(aim.x*.6,.92,aim.y*.64)
	b.hits.append({"type":"block","pos":contact,"life":.38,"span":.38,"perfect":perfect})
	g.audio.foley("clang",1.13 if perfect else .82)
	if perfect:
		b.overdrive=2.83
		recovery=.0
		g.strike_cool=0.
		riposte=1.43
		if g.journey.log.done("tidecoat"):
			b.trigger_surge(g)
			g._note("精准格挡    /    潮纹扩散，回温并驱散弹幕")
		else:
			g._note("精准格挡    /    反击强化，脉冲回充")
	return true

func stagger(g)->void:
	pending=""
	buffered=""
	guard=0.
	aim=g.hero.face
	hurt=.29
	down=1.01 if g.health<=0 else 0.
	g.hero.play_pose(7 if g.health<=0 else 6,aim)
	g.audio.foley("fall" if down>0. else "hit")
	g.encounters.hits.append({"type":"injury","pos":g.hero.position+Vector3.UP*.87,"life":.34})

func update(g,dt:float)->void:
	down=maxf(0.,down-dt)
	hurt=maxf(0.,hurt-dt)
	# Hold only the contact pose. Movement, input buffers and the world keep ticking.
	if g.hero.clip_index not in [0,1,2]:contact_pause=0.
	g.hero.pose_tick(maxf(0.,dt-contact_pause))
	contact_pause=maxf(0.,contact_pause-dt)
	g.hero.light.step(g.hero,dt)
	if g.panel!="":return
	step_window=maxf(0.,step_window-dt)
	recovery=maxf(0.,recovery-dt)
	guard=maxf(0.,guard-dt)
	guard_cool=maxf(0.,guard_cool-dt)
	counter=maxf(0.,counter-dt)
	riposte=maxf(0.,riposte-dt)
	if pending!="":
		delay-=dt
		if delay<=0.:
			var skill:=pending
			pending=""
			if skill=="slash":
				g.encounters.slash(g)
			else:g.encounters.discharge_gun(g)
	if buffered!="":
		expiry-=dt
		if expiry<=0.:buffered=""
		else:request(g,buffered,false)

