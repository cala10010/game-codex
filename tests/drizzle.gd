extends SceneTree
const Audio=preload("res://core/foley.gd")
var g
var checks:=0
var errors:=0
func _initialize()->void:call_deferred("run")
func expect(ok:bool,name:String)->void:
	checks+=1
	if ok:return
	push_error(name)
	errors+=1

func run()->void:
	g=preload("res://main.tscn").instantiate()
	g.set_meta("check",true)
	root.add_child(g)
	g.set_physics_process(false)
	var e=g.ecology
	var w=e.tracks
	expect(not w.enabled and w.marks.is_empty(),"no steps in orbit")
	g.journey.accept()
	g.journey.field.seconds=311.
	g._visit("pump",Vector2(-4.7,18.22),true)
	expect(w.enabled and w.marks.size()==16 and w.frames.size()==7,"fixed pool")
	w.tread(g,Vector3.RIGHT)
	expect(w.cursor==2 and w.marks[0].texture==w.boot and w.marks[1].visible,"wet boot and splash")
	var spot:Vector3=w.marks[0].global_position
	g.zoom=5.7
	g._camera(1.,true)
	expect(w.marks[0].global_position==spot,"camera motion")
	var age:float=w.age[0]
	g.panel="pause"
	g._physics_process(1.)
	expect(w.age[0]==age,"pause tracks")
	g.panel=""
	w.tick(g,.41)
	expect(w.marks[0].visible and not w.marks[1].visible,"drying")
	w.tick(g,3.1)
	expect(not w.marks[0].visible,"evaporation")
	w.stamp(g,Vector3.ZERO,true)
	expect(w.cursor==2,"no floating marks in canal")
	var frog=e.frogs[1]
	g.hero.moving=false
	frog.wait=2.
	e.next_call=0.
	e.update(g,.04)
	expect(frog.call>0. and frog.sprite.texture==e.frog_texture("song"),"call")
	g.hero.moving=true
	e.update(g,.02)
	expect(frog.hop>0. and g.site.can_stand(frog.end) and frog.call==0.,"escape")
	g.hero.moving=false
	e.update(g,.51)
	expect(frog.rest>0. and w.cursor==3,"drop on landing")
	g.journey.field.seconds=163.
	g.environment(.4)
	expect(w.rain==0. and not frog.root.visible,"dry day")
	var before:int=w.cursor
	g.journey.shift.soak=0.
	w.tread(g,Vector3.RIGHT)
	expect(w.cursor==before,"dry soles")
	g.journey.shift.soak=88.
	w.tread(g,Vector3.RIGHT)
	expect(w.cursor==before+1,"wet shoes after rain")
	g.journey.field.seconds=390.
	e.next_call=0.
	frog.wait=3.
	frog.call=0.
	g.environment(.51)
	expect(w.rain==1. and frog.call==0.,"silent storm")
	for i in 70:w.tread(g,Vector3.LEFT)
	expect(w.marks.size()==16,"recycle")
	g._visit("port")
	expect(w.marks.is_empty() and e.frogs.is_empty(),"leave shore")
	var bytes:=Audio.make("croak")
	expect(bytes.size()==roundi(22050*.49)*2 and bytes.decode_s16(0)==0 and bytes.decode_s16(bytes.size()-2)==0,"call envelope")
	print("DRIZZLE / ",checks," checks / ",errors," failures")
	quit(int(errors>0))
