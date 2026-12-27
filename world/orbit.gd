extends RefCounted
## The station and the pump share a clock. No wall time or new save fields.
const Fleet=preload("res://ui/fleet.gd")
const CRAFT:=["shuttle","ark","post"]
const WIDTH:=[.213,.318,.235]
const PERIOD:=54.
var ship:=Sprite3D.new()
var current:=-1
var light:=Vector4.ZERO

func install(g)->void:
	ship.name="PassingShip"
	ship.layers=g.survey.SKY_LAYER
	ship.region_enabled=true
	ship.texture=Fleet.ATLAS
	ship.visible=false
	ship.material_override=ShaderMaterial.new()
	ship.material_override.shader=preload("res://world/orbit.gdshader")
	ship.material_override.set_shader_parameter("atlas",Fleet.ATLAS)
	g.camera.add_child(ship)
	RenderingServer.global_shader_parameter_set("quay_orbit",light)


func update(q)->void:
	var next:=Vector4.ZERO
	if q.zone=="port":
		var day:float=q.field.sunlight()
		var azimuth:=sin(TAU*fposmod(q.field.seconds,q.field.DAY)/q.field.DAY)
		# Daylight, lateral slope, sunset and active location.
		next=Vector4(day,azimuth*.48,4.*day*(1.-day),1.)
	if not light.is_equal_approx(next):
		light=next
		RenderingServer.global_shader_parameter_set("quay_orbit",light)


func frame(g)->void:
	var q=g.journey
	ship.visible=q.zone=="port"
	if not ship.visible:return
	var time:float=q.field.seconds-310.
	var observed:int=g.gigs.SIGNALS.find(q.shift.sighting)
	# Close the telescope to see the hailed ship pass the current window.
	# Start left of the telescope and continue right, in the direction of
	# the prow. Subsequent ships change only after crossing out of view.
	if observed>=0 and q.shift.last_call>=0.:
		time=q.field.seconds-q.shift.last_call+PERIOD*.36
	else:observed=0
	var i:=posmod(observed+floori(time/PERIOD),3)
	if i!=current:
		current=i
		ship.region_rect=Fleet.PIECES[CRAFT[i]]
	var z:float=g.camera.size
	# A nearer parallax layer between the planet and the window tracery.
	var travel:=fposmod(time,PERIOD)/PERIOD
	var px:float=z/810.
	var x:float=z*(2.52*travel-1.26)-g.cam_target.x*z*.0082
	var y:float=z*(.335+travel*.066-i*.012)
	ship.pixel_size=z*WIDTH[i]/ship.region_rect.size.x
	ship.position=Vector3(snappedf(x,px),snappedf(y,px),-47.)
