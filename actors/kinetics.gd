extends RefCounted
## Five tracks per actor. Coordinates in a 250-unit local square. The same
## soles and projection are used by the baker and the in-game billboard.
const IDS:=["warden","oracle","ram","moth","jelly","drone","axolotl","otter","goldwing"]
const FILES:=["res://assets/giants.png","res://assets/airborne.png","res://assets/river.png"]
const SIZE:=[224,160,128]
const FEET:=[240,244,229,223,235,213,195,193,214]
const SPAN:=[250,250,246,241,184,245,239,245,250]
const PAD:=38.
const WIDTH:=250.+PAD*2.
const FRAMES:=16
const TRACKS:=5
enum Mode{STEP,PREPARE,ATTACK,STAGGER,END}

static func tile(index:int,mode:int,frame:int)->Rect2:
	var s:float=SIZE[int(index/3)]
	return Rect2(s*clampi(frame,0,15),s*(index%3*TRACKS+mode),s,s)

