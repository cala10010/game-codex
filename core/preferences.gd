extends RefCounted
## Local settings are independent of the voyage. Never bundle a machine's
## sound mix or comfort preferences with a save shared between players.
const FILE:="user://settings.cfg"
const NAMES:=["音乐","环境音","动作与提示","景深","雷暴闪光","地面引路灯"]
const DEFAULTS:=[10,10,10,1,1,1]
var values:=DEFAULTS.duplicate()
var cursor:=0
var failed:=false

func read(path:=FILE)->void:
	var file:=ConfigFile.new()
	if file.load(path)!=OK:return
	for i in range(values.size()):
		var v=file.get_value("preferences",str(i),DEFAULTS[i])
		if v is int and v>=0 and v<=(10 if i<3 else 1):values[i]=v

func write(path:=FILE)->void:
	var file:=ConfigFile.new()
	for i in range(values.size()):file.set_value("preferences",str(i),values[i])
	failed=file.save(path)!=OK

func apply(g,persist:=true)->void:
	g.use_focus=bool(values[3])
	g.get_node("Lens/Focus").material.set_shader_parameter("use_focus",g.use_focus)
	g.audio.mix=Vector3(values[0],values[1],values[2])*.1
	if persist and not g.journey.test_mode:write()

func change(g,i:int,step:int)->void:
	if i<0 or i>=values.size():return
	values[i]=clampi(values[i]+step,0,10) if i<3 else 1-values[i]
	apply(g)
	g.audio.chime("tick")

func key(g,k:int)->void:
	match k:
		KEY_ESCAPE,KEY_F4:g.panel="pause"
		KEY_DOWN,KEY_S,KEY_UP,KEY_W:
			cursor=posmod(cursor+(-1 if k in [KEY_UP,KEY_W] else 1),values.size())
			g.audio.chime("tick")
		KEY_LEFT,KEY_A:change(g,cursor,-1)
		KEY_RIGHT,KEY_D:change(g,cursor,1)
		KEY_E,KEY_SPACE,KEY_ENTER,KEY_KP_ENTER:
			if cursor>=3:change(g,cursor,1)
