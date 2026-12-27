extends RefCounted
## Short optional piloting leg. A missed gate costs a bonus, never the trip.
## Each gate has a safe alternative on the opposite side of the lane.
const TRACK := [1,0,2,1,2,0,1]
const ROCK := [2,2,1,0,0,1,2]
const SPEED := 385.
const DURATION := 13.7
const PILOT_X := 278.
var height:=397.
var clock:=0.
var tally:=0
var missed:=0
var hit_time:=0.
var shield:=0.
var cooldown:=0.
var last:=-1
var seed_index:=0
var paid:=false

func begin(g)->void:
	clock=0.
	height=397.
	paid=false
	tally=0
	missed=0
	hit_time=0.
	shield=0.
	cooldown=0.
	last=-1
	seed_index=g.route_index % TRACK.size()
	g.panel="helm"
	g.audio.chime("travel")

func ring_x(i:int)->float:
	return PILOT_X+(2.3+i*1.69-clock)*SPEED

func lane(i:int,rock:=false)->float:
	var pattern:=ROCK if rock else TRACK
	return 222.+175.*pattern[(i+seed_index)%TRACK.size()]

func guard(g)->void:
	if cooldown>0.:return
	shield=.77
	cooldown=2.34
	g.audio.chime("dash")

func update(g,dt:float,steer:float)->void:
	clock+=dt
	height=clampf(height+steer*dt*343.,155.,640.)
	hit_time=maxf(0.,hit_time-dt)
	shield=maxf(0.,shield-dt)
	cooldown=maxf(0.,cooldown-dt)
	for i in range(last+1,TRACK.size()):
		if ring_x(i)>PILOT_X: break
		last=i
		if absf(height-lane(i))<=66.:
			tally+=1
			g.audio.chime("tone"+str(tally%3+1))
		elif absf(height-lane(i,true))<63. and shield<=0.:
			missed+=1
			hit_time=.45
			g.audio.chime("hit")
	if clock>=DURATION and not paid:
		paid=true
		var q=g.journey
		q.freight.best=maxi(q.freight.best,tally)
		var coins:=maxi(0,tally*2-missed)
		q.field.give({"coin":coins})
		if tally>=4:
			q.log.mark("courier_run")
			q.field.give({"cell":1})
		g._visit(g.destination)
		g._note("穿环 %d / 7    ·    港币 +%d"%[tally,coins]+("    ·    电池 × 1    已取得领航签章" if tally>=4 else ""))

