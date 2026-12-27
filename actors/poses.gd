extends RefCounted
## Public contract between the offline cutout baker and the game. Pixel anchors
## use the same one-hundredth-of-a-person unit as the original walk sheet.
const FRAMES:=16
const COLS:=21
const TILE:=Vector2(192,160)
const SOLE:=Vector2(96,132)
const CLIPS:=["cut","reverse","sweep","fire","dash","guard","hurt","fall"]
const TIMING:=[.36,.36,.4,.34,.23,.39,.26,.78]
const PRIORITY:=[1,1,1,1,3,2,4,5]

static func tile(idx:int,facing:int,frame:int)->Rect2:
	var cell:=((idx%4)*8+facing)*FRAMES+clampi(frame,0,FRAMES-1)
	return Rect2(Vector2(cell%COLS,int(cell/COLS))*TILE,TILE)

