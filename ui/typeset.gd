extends RefCounted
## Prevent hanging opening marks and rows beginning with punctuation.
## Dialogue and menu text use the same font and wrapping rules.
const FONT=preload("res://assets/NotoSansSC.otf")
const CLOSE="。、，」』：！？”’）】》…％!?.,)]"
const OPEN="「『“‘（【《(["
static var cache:={}

static func width(text:String,size:int)->float:
	return FONT.get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x

static func lines(text:String,max_width:int,size:int)->PackedStringArray:
	var key:="%d/%d/"%[max_width,size]+text
	if key in cache:return cache[key]
	var result:=PackedStringArray()
	for block in text.split("\n"):
		var rest:=block
		while width(rest,size)>max_width and rest.length()>1:
			var low:=1
			var high:=rest.length()-1
			while low<high:
				var mid:=ceili((low+high)*.5)
				if width(rest.left(mid),size)>max_width:high=mid-1
				else:low=mid
			var n:=low
			if rest.length()-n<4 and n>6:n-=4-(rest.length()-n)
			for i in range(n,maxi(1,n-8),-1):
				if rest[i-1] in "。，？！、" and rest[i] not in CLOSE and rest.length()-i>=4:
					n=i
					break
			while n>1 and (rest[n] in CLOSE or rest[n-1] in OPEN):n-=1
			result.append(rest.left(n).strip_edges())
			rest=rest.substr(n).strip_edges()
		result.append(rest)
	if cache.size()>=640:cache.clear()
	cache[key]=result
	return result

