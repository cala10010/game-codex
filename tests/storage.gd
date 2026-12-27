extends SceneTree
## Test real replacement semantics using files unique to the test run.
const Quest=preload("res://core/journey.gd")
const Store=preload("res://core/save_store.gd")
const Typeset=preload("res://ui/typeset.gd")
var checks:=0
var failed:=0
var path:String

func check(ok:bool,label:String)->void:
	checks+=1
	if not ok:
		failed+=1
		push_error("STORAGE "+label)

func put(suffix:String,text:String)->void:
	var f:=FileAccess.open(path+suffix,FileAccess.WRITE)
	f.store_string(text)
	f.close()

func _initialize()->void:call_deferred("run")

func run()->void:
	path="user://test-%d-%d.json"%[OS.get_process_id(),Time.get_ticks_usec()]
	var q:=Quest.new()
	check(not Store.load_best(q,path),"no save")
	check(Store.write(q,path) and q.serial==1,"first save")
	q.stage=1
	q.field.give({"spore":4})
	check(Store.write(q,path) and q.serial==2,"second save")
	check(Store.read(path+".bak").get("serial",0)==1,"backup before overwrite")
	q.stage=2
	q.zone="pump"
	q.field.next_harvest.den3=q.field.seconds+53.
	q.field.give({"fiber":4,"alloy":4})
	q.wilderness.place(q.field,19,"hut",Vector3.ZERO)
	q.base.drinks=2
	check(Store.write(q,path) and q.serial==3,"third save")
	var current:=Quest.new()
	check(Store.load_best(current,path) and current.stage==2 and current.primary_ok,"load newest")
	check(current.field.ready_in("den3")==53 and current.base.drinks==2 and current.wilderness.plots.has("19"),"habitat and hunts")
	var old_backup:=FileAccess.get_file_as_string(path+".bak")
	put("","{broken")
	current=Quest.new()
	check(Store.load_best(current,path) and current.stage==1 and current.recovered,"truncated main")
	check(Store.write(current,path),"auto-save recovered")
	check(FileAccess.get_file_as_string(path+".bak")==old_backup,"good backup survived")
	var later:=q.facts()
	later.serial=5
	put(".new",JSON.stringify(later))
	current=Quest.new()
	check(Store.load_best(current,path) and current.serial==5 and current.stage==2 and current.recovered,"interrupted rename")
	check(current.primary_ok and not FileAccess.file_exists(path+".new"),"promoted temp")
	put(".new","{\"version\":2,\"stage\":7,\"serial\":30}")
	current=Quest.new()
	check(Store.load_best(current,path) and current.serial==5,"malformed new")
	var modern:=path+".tide"
	var older:=q.facts()
	older.journal.erase("photos")
	older.serial=23
	var original:=JSON.stringify(older)
	put(".new",original)
	var imported:=Quest.new()
	check(Store.load_profile(imported,modern,path) and imported.serial==23,"load old unswapped save")
	check(FileAccess.get_file_as_string(path+".new")==original and not imported.primary_ok,"old save untouched")
	imported.log.mark("scope_pump")
	imported.log.photos.scope_pump=[1.2,88,true]
	check(Store.write(imported,modern),"first photo write")
	var reread:=Quest.new()
	check(Store.load_profile(reread,modern,path) and reread.log.photos.scope_pump[1]==88,"resume new album")
	check(FileAccess.get_file_as_string(path+".new")==original,"no legacy rotation")
	if FileAccess.file_exists(modern):DirAccess.remove_absolute(modern)
	var early:=Quest.new()
	check(early.read_facts({"version":1,"stage":1,"wet":true}) and early.zone=="pump","migrate v1 surface")
	check(early.read_facts({"version":1,"stage":4,"lamp":"bridge"}) and early.kit.owned.is_empty(),"migrate v1 town")
	var cases:=[
		{"version":false},{"version":[]},{"stage":4.87},{"lamp":1},{"boat":.15},{"rocket":4},{"zone":[]},{"zone":"summer"},
		{"zone":"gate"},{"patio":6},{"field":{"bag":{"coin":-1}}},{"field":{"bag":{"glass":.5}}},
		{"field":{"gear":{"coat":1}}},{"field":{"food":"NaN"}},{"journal":{"marked":{"reply":true}}},
		{"journal":{"marked":{"air":true}}},{"journal":{"marked":{"return_beacon":true}}},
		{"journal":{"marked":{"stored":true}}},{"journal":{"marked":{"unrecognised_fact":true}}},
		{"journal":{"answers":{"aya":"love"}}},{"habitat":{"plots":{"65":{"level":1,"kind":"bogus"}}}},
		{"wild":{"plots":{"1421":{"level":1,"kind":"hut","last":2.}}}},
		{"freight":{"current":10}},{"kit":{"slots":{"gun":"drill"}}},{"kit":{"ally":"rian"}},
		{"kit":{"quick":"dome"}},{"kit":{"stock":{"aid":100}}},{"kit":{"timers":{"speed":128.}}},
		{"kit":{"owned":["lens"]}},{"kit":{"stock":{"aid":1.5}}}]
	var valid:=early.facts()
	for data in cases:
		var item:=valid.duplicate(true)
		item.merge(data,true)
		check(not early.read_facts(item),"rejected "+str(data))
		check(early.facts()==valid,"transaction "+str(data))
	for text in ["……很像。我醒来时天花板上挂着一个差不多的。你的养父把我从旧门里背了出来。","回收全场弹幕。每枚转为 12 点脉冲，至少回充 35 点。","“这是我的。”她说。今天，她在信的末尾写下自己的名字。"]:
		for size in [190,401,472,883]:
			var rows:=Typeset.lines(text,size,24)
			for i in range(rows.size()):
				var row:=rows[i]
				check(Typeset.width(row,24)<=size and (i==0 or row[0] not in Typeset.CLOSE) and row[-1] not in Typeset.OPEN,"Chinese line break "+row)
	for suffix in ["",".new",".bak"]:
		if FileAccess.file_exists(path+suffix):DirAccess.remove_absolute(path+suffix)
	print("STORAGE / ",checks," checks / ",failed," failures")
	quit(1 if failed else 0)

