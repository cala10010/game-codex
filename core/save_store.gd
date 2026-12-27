extends RefCounted
## Never let a corrupt primary displace a known-good backup. The path is
## explicit so the recovery tests can run in an isolated user subdirectory.
const LIMIT:=4*1024*1024
const SERIAL_MAX:=9007199254740900

static func read(path:String)->Dictionary:
	if not FileAccess.file_exists(path):return {}
	var file:=FileAccess.open(path,FileAccess.READ)
	if not file:return {}
	if file.get_length()==0 or file.get_length()>LIMIT:
		file.close()
		return {}
	var json:=JSON.new()
	var error:=json.parse(file.get_as_text())
	file.close()
	if error!=OK or not json.data is Dictionary:return {}
	var obj:Dictionary=json.data
	var sequence=obj.get("serial",0)
	if typeof(sequence) not in [TYPE_INT,TYPE_FLOAT] or not is_finite(sequence):return {}
	if sequence<0 or sequence>SERIAL_MAX or int(sequence)!=sequence:return {}
	return obj

## Read older runs without rotating or promoting their .new/.bak files.
## If this version has any files of its own, never resurrect a retired slot.
static func load_profile(q,path:String,legacy:String,earlier:="")->bool:
	for candidate in [path,legacy,earlier]:
		if candidate=="":continue
		for suffix in ["",".bak",".new"]:
			if not FileAccess.file_exists(candidate+suffix):continue
			if candidate==path:return load_best(q,path)
			if not load_best(q,candidate,true):return false
			q.primary_ok=false
			return true
	return false

static func load_best(q,path:String,read_only:=false)->bool:
	var options:=[]
	for suffix in ["",".new",".bak"]:
		var item:=read(path+suffix)
		if item.is_empty():continue
		options.append([int(item.get("serial",0)),suffix,item])
	# The primary takes precedence for equal legacy revisions.
	while not options.is_empty():
		var best:int=0
		for i in range(1,options.size()):
			if options[i][0]>options[best][0]:best=i
		var entry:Array=options.pop_at(best)
		if not q.read_facts(entry[2]):continue
		q.serial=entry[0]
		q.recovered=entry[1]!=""
		q.primary_ok=not q.recovered
		if entry[1]==".new" and not read_only:
			q.primary_ok=DirAccess.rename_absolute(path+".new",path)==OK
		return true
	q.primary_ok=false
	return false

# A cancelled or failed restart must never be mistaken for an interrupted
# autosave on next launch. Keep its temporary file outside load_best().
static func restart(fresh,path:String)->bool:
	if fresh.stage!=0 or fresh.zone!="port":return false
	var pending:=path+".restart"
	var keep_previous:bool=fresh.primary_ok
	fresh.primary_ok=false
	if not write(fresh,pending):return false
	if keep_previous and FileAccess.file_exists(path):
		var previous:=read(path)
		if not previous.is_empty() and fresh.get_script().new().read_facts(previous):
			if DirAccess.rename_absolute(path,path+".bak")!=OK:return false
	if DirAccess.rename_absolute(pending,path)!=OK:return false
	return true


static func write(q,path:String)->bool:
	var data:Dictionary=q.facts()
	data.serial=q.serial+1
	var text:=JSON.stringify(data,"",false,true)
	var out:=FileAccess.open(path+".new",FileAccess.WRITE)
	if not out:return false
	out.store_string(text)
	out.flush()
	var okay:=out.get_error()==OK
	out.close()
	if not okay or FileAccess.get_file_as_string(path+".new")!=text:return false
	if q.primary_ok and FileAccess.file_exists(path):
		var last:=read(path)
		if not last.is_empty() and q.get_script().new().read_facts(last):
			if DirAccess.rename_absolute(path,path+".bak")!=OK:return false
	if DirAccess.rename_absolute(path+".new",path)!=OK:return false
	q.serial=data.serial
	q.primary_ok=true
	return true
