extends "res://arena.gd"
const NAMES=["Nova","Atlas","Echo","Jinx","Quest","Blaze","Pixel","Ghost","Rocket","Drift","Sage","Piper","Jazz","Clover","Rush","Zen","Kite","Frost","Bolt","Lux"]
const KITS=["Bubble Pop","Zipster","Neon Rush","Candy Storm","Chromatic","Vortex","Splatter XL","Prism","Monsoon","Aurora","Chicago Royal"]
const PRICE=[0,800,1400,1650,2000,2300,2500,2800,3200,3500,4000]
const RATE=[4.,5.,8.,9.,6.,7.,4.,4.,8.,9.,10.]
const CAP=[24,21,26,29,32,35,50,22,58,41,44]
const POWER=[25,25,20,20,30,30,42,50,24,34,34]
const COMMANDS=["FOLLOW ME","REGROUP","OBJECTIVE","TOGETHER","SPREAD OUT","SUPPORT ME","DEFEND","MOVE HERE","CANCEL"]
var profile=preload("res://profile.gd").new()
var cfg=profile.data
var players=[]
var me
var balls=[]
var stains=[]

var territory={}
var score=[0,0]
var feed=[]
var elapsed=0.
var live=0.
var hit=0.
var hurt=0.
var order=8
var ping=Vector2.ZERO
var expires=0.
var sides=1
var watch=false
var callout=""
var camera:Camera3D
var sfx
var flags=[]
const CLUBS=["CURRENT","BLAZE","RAPIDS","METEORS"]
var clubs=[0,1]
var tourney=false
var bracket=[]
func team_name(t):return CLUBS[clubs[t]] if tourney else CLUBS[t]
func physics_map():
	var body=StaticBody3D.new()
	add_child(body)
	for b in blocks+[[Rect2(-22,-32,44,64),0.]]:
		if b[1]==4.:continue
		var shape=CollisionShape3D.new()
		shape.shape=BoxShape3D.new()
		shape.shape.size=xyz(b[0].size,b[1]+.1)
		body.add_child(shape)
		shape.position=xyz(b[0].get_center(),b[1]*.5-.05)
func xyz(p,y=0.):return Vector3(p.x,y,p.y)
func flat(p):return Vector2(p.x,p.z)
func ray(a,b):return get_world_3d().direct_space_state.intersect_ray(PhysicsRayQueryParameters3D.create(a,b))
func award(p,credits):
	p.cash+=credits/2 if p.human and cfg.assist else credits
func announce(s):
	feed.push_front([s,elapsed+4])
	if feed.size()>5:feed.pop_back()
func sound(i,pos):
	if sfx:sfx.play_at(i,pos,cfg.volume)
func home(t):return Vector2(0,27*(1-2*t)*sides)
func init_players():
	for p in players:p.model.queue_free()
	players=[]
	for i in 10:
		var t=int(i>=5)
		var id=clubs[t]*5+i%5 if tourney else i+cfg.roster*10
		var human=not watch and i==cfg.team*5
		var skill=cfg.friend if t==cfg.team else cfg.enemy
		if skill==6:skill=randi()%6
		var p={"id":i,"t":t,"name":"YOU" if human else NAMES[id],"skill":skill,"model":athlete(self,t,id),"cash":[1000,2000,4000,99999][cfg.start_cash],"kit":0,"hp":100,"assists":0,"tags":0,"outs":0,"shots":0,"hits":0,"points":0,"human":human,"lane":[0,-15,15,-7,7][i%5],"pace":randf_range(.93,1.08),"dir":0.,"vel":Vector2.ZERO,"pos":Vector2.ZERO,"last":Vector2.ZERO,"seen":-10.,"activity":"Ready","flag":false,"bonus":0}
		players.append(p)
	me=players[cfg.team*5]
func spawn(p):
	for mark in p.get("marks",[]):mark.queue_free()
	p.marks=[]
	p.pos=home(p.t)+Vector2(p.lane*.81,0)
	p.dir=0. if home(p.t).y>0 else PI
	p.vel=Vector2.ZERO
	p.hp=100
	p.ammo=CAP[p.kit]
	p.reload=0.
	p.cool=.2
	p.height=0.
	p.vy=0.
	p.duck=false
	p.dead=0.
	p.next=0.
	p.path=[]
	p.route_time=0.
	p.target=-1
	p.reaction=0.
	p.memory=-10.
	p.cover_until=0.
	p.cover_check=0.
	p.goal=Vector2.ZERO
	p.until=0.
	p.burst=0
	p.item=-1
	p.boost=0.
	p.guard=0.
	p.last_pos=p.pos
	p.stuck=0.
	p.check=0.
	p.damage_by={}
	p.seen=-10.
	p.flag=false
	p.activity="Opening"
	p.model.visible=not p.human
	p.model.position=xyz(p.pos)
	p.model.rotation=Vector3(0,p.dir,0)
func equip(p,k):
	if PRICE[k]>p.cash:return
	p.cash-=PRICE[k]
	p.kit=k
	if not p.human:
		var current=p.model.get_node("Gear")
		var replacement=marker(p.model,p.t,k)
		replacement.transform=current.transform
		current.free()
		replacement.name="Gear"
	p.ammo=CAP[k]
	p.reload=0.
func eye(p):return xyz(p.pos,p.height+(.97 if p.duck else 1.61))
func walk(p,vel,dt):
	p.vel=p.vel.move_toward(vel*(1.35 if p.boost>elapsed else 1.),dt*(62 if p.human else 27))
	p.vy-=dt*19
	var last_y=p.height
	p.height=maxf(0,p.height+dt*p.vy)
	for b in blocks:
		if b[0].grow(.33).has_point(p.pos) and last_y>=b[1] and p.height<b[1]:p.height=b[1]
	if p.height==0 or p.height==last_y:p.vy=0.
	for d in [Vector2(p.vel.x,0),Vector2(0,p.vel.y)]:
		var q=p.pos+d*dt
		if clear_at(q,.33,p.height):p.pos=q
func refill(p):
	if p.reload<=0 and p.ammo<CAP[p.kit]:
		p.reload=1.28
		if p.human:sound(2,eye(p))
func paint(p,a,dir):
	if p.cool>0 or p.reload>0 or p.hp<=0:return
	if p.ammo<=0:
		refill(p)
		return
	p.cool=1./RATE[p.kit]
	p.ammo-=1
	p.shots+=1
	var n=part(self,a,Vector3(.158,.158,.35),TEAM[p.t],"ball")
	n.look_at(a+dir,Vector3.RIGHT if abs(dir.y)>.95 else Vector3.UP)
	balls.append([p,n,dir*49.,1.72])
	sound(0,a)
var ink_quad=QuadMesh.new()
var ink_cache={}
func load_ink(t,id):
	var key=t*6+id
	if not ink_cache.has(key):
		var shader=ShaderMaterial.new()
		shader.shader=preload("res://paint.gdshader")
		shader.set_shader_parameter("ink",load("res://ink%d.png"%id))
		shader.set_shader_parameter("pigment",Color(TEAM[t]))
		ink_cache[key]=shader
	return ink_cache[key]
func splash(pos,normal,t):
	var run=abs(normal.y)<.44
	var id=(3 if run else 0)+randi()%3
	var n
	if stains.size()>=220:
		n=stains.pop_front()
		if n.has_meta("anim"):n.get_meta("anim").kill()
	else:
		n=MeshInstance3D.new()
		add_child(n)
		n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.mesh=ink_quad
	n.material_override=load_ink(t,id)
	n.position=pos+normal*(randf_range(.033,.037) if run else randf_range(.011,.016))
	n.look_at(pos+normal,Vector3.RIGHT if abs(normal.y)>.95 else Vector3.UP,true)
	n.rotate_object_local(Vector3.BACK,randf_range(-.15,.15) if run else randf()*TAU)
	var size=randf_range(.87,1.42)
	n.scale=Vector3.ONE*size
	if DisplayServer.get_name()!="headless" and camera.position.distance_squared_to(pos)<900:
		var anim=create_tween().bind_node(n)
		n.set_meta("anim",anim)
		anim.tween_property(n,"scale",Vector3.ONE*size,.105).from(Vector3.ONE*size*.28).set_trans(Tween.TRANS_QUART).set_ease(Tween.EASE_OUT)
		if run:
			n.material_override=n.material_override.duplicate()
			n.material_override.set_shader_parameter("flow",0.)
			anim.tween_property(n.material_override,"shader_parameter/flow",1.,randf_range(.9,2.6))
		burst(pos+normal*.042,t,normal)
	stains.append(n)
	territory[Vector2i(flat(pos).round())]=t
	sound(1,pos)
func projectiles(dt):
	for i in range(balls.size()-1,-1,-1):
		var b=balls[i]
		var p=b[0]
		var a=b[1].position
		var end=a+b[2]*dt
		var wall=ray(a,end)
		if wall:end=wall.position
		var victim=null
		for q in players:
			if q.t==p.t or q.hp<=0:continue
			var top=eye(q)
			var near=Geometry3D.get_closest_points_between_segments(a,end,top,xyz(q.pos,q.height+.32))
			if near[0].distance_to(near[1])<.385:
				victim=q
				end=near[0]
		b[1].position=end
		b[3]-=dt
		if victim:
			var q=victim
			q.hp-=roundi(POWER[p.kit]*(.5 if q.guard>elapsed else 1.))
			if not q.human:mark_jersey(q,end,p.t)
			if q.hp>0 and DisplayServer.get_name()!="headless":burst(end,p.t,Vector3.UP)
			q.damage_by[p.id]=elapsed
			p.hits+=1
			if q.human:hurt=.42
			elif q.target<0:q.dir=atan2(b[2].x,b[2].z)
			if p.human:hit=.18
			sound(1,end)
			if q.hp<=0:
				q.outs+=1
				q.dead=6. if cfg.mode==4 else 3.
				q.flag=false
				q.activity="Out"
				for id in q.damage_by:
					if id!=p.id and elapsed-q.damage_by[id]<8:
						award(players[id],100)
						players[id].assists+=1
				p.tags+=1
				award(p,250)
				announce(p.name+"   ›   "+q.name)
				splash(xyz(q.pos),Vector3.UP,p.t)
				burst(end,p.t)
				if cfg.mode==1:score[p.t]+=1
				if p.human:hit=.5
		elif wall:splash(end,wall.normal,p.t)
		elif b[3]>0:continue
		b[1].queue_free()
		balls.remove_at(i)
func visible_rival(p):
	var best=24.+p.skill*2
	var who=-1
	var facing=Vector2.UP.rotated(-p.dir)
	for q in players:
		if q.hp<=0 or p.t==q.t:continue
		var d=q.pos-p.pos
		if d.length()>best or (d.length()>5 and facing.dot(d.normalized())<.13):continue
		if ray(eye(p),eye(q)).is_empty():
			best=d.length()
			who=q.id
			q.last=q.pos
			q.seen=elapsed
	return who
func destination(p):
	var lane=p.lane
	var side=sign(home(p.t).y)
	if p.flag:
		p.activity="Returning"
		return home(p.t)
	if not watch and p.t==me.t and expires>elapsed and order<8:
		p.activity=COMMANDS[order]
		if order==2:return Vector2(lane*.4,0)
		if order==4:return Vector2(lane,me.pos.y)
		if order>=6:return ping+Vector2(lane*.14,0)
		return me.pos+Vector2(lane*(.13 if order!=3 else .08),side*(3 if order==5 else 1))
	if cfg.mode==4:
		p.activity="Flag run"
		if p.id%5==3 and live<28:return home(p.t)*.7
		return home(1-p.t) if side*p.pos.y<11 or abs(lane)<10 else Vector2(lane,0)
	if cfg.mode==2:
		p.activity="Bean Plaza"
		return Vector2(lane*.46,side*2)
	if elapsed-p.memory<3.5:return p.memo
	if live<13 and cfg.mode!=3:
		p.activity="Lane "+str(lane)
		return Vector2(lane,side*(7 if p.id%5 in [0,3,4] else 2))
	if not p.has("goal") or p.pos.distance_to(p.goal)<2 or elapsed>p.until:
		p.goal=Vector2(randf_range(-17,17),randf_range(-25,25))
		p.until=elapsed+randf_range(5,10)
	p.activity="Rotating"
	return p.goal
func choose_cover(p):
	var best=11.
	var goal=p.pos
	for b in blocks:
		if b[1]<1.1:continue
		var center=b[0].get_center()
		if center.distance_to(p.pos)>10:continue
		var away=p.memo.direction_to(center)
		var axis=Vector2(sign(away.x),0) if abs(away.x)>abs(away.y) else Vector2(0,sign(away.y))
		var pt=(center+axis*(b[0].size*.5+Vector2.ONE)).round()
		var cost=pt.distance_to(p.pos)
		if cost<best and clear_at(pt,.54) and abs(pt.x)<19 and abs(pt.y)<30:
			best=cost
			goal=pt
	if best<11:
		p.cover_until=elapsed+best/3.+randf_range(1.2,3.7)
		p.cover=goal
		p.route_time=0.
const ITEMS=["Paint balloon","Cleaning foam","Paint refill","Speed sneakers","Paint shield"]
const COST=[200,250,300,400,600]
func use_item(p):
	if p.item<0 or p.hp<=0:return
	match p.item:
		0:
			var a=eye(p)
			var dir=-camera.basis.z if p.human else (xyz(p.memo,1.)-a).normalized()
			for i in 13:
				var delta=Vector3(randf_range(-.11,.11),randf_range(-.11,.11),randf_range(-.11,.11))
				p.cool=0.
				p.ammo+=1
				p.reload=0.
				paint(p,a,(dir+delta).normalized())
		1:p.hp=mini(100,p.hp+40)
		2:
			p.ammo=CAP[p.kit]
			p.reload=0.
		3:p.boost=elapsed+10
		4:p.guard=elapsed+7
	p.item=-1
	sound(3,eye(p))
func think(p,dt):
	if p.item>=0:
		if (p.item==0 and p.target>=0 and p.reaction<=0) or (p.item==1 and p.hp<=60) or (p.item==2 and p.ammo==0) or p.item==3 or (p.item==4 and p.target>=0):use_item(p)
	p.next-=dt
	p.route_time-=dt
	p.reaction-=dt
	if p.next<=0:
		p.next=randf_range(.15,.23)-p.skill*.016
		var rival=visible_rival(p)
		if rival!=p.target:
			p.reaction=randf_range(.62,.98)-.095*p.skill
			p.target=rival
		if rival>=0:
			p.memo=players[rival].pos
			p.memory=elapsed
	var vel=Vector2.ZERO
	if p.target>=0 and elapsed>p.cover_check and not p.flag and cfg.mode==0 and live<82:
		p.cover_check=elapsed+randf_range(6.,11.)
		if randf()<.34+.07*p.skill or p.hp<55:choose_cover(p)
	var retreat=p.cover_until>elapsed
	p.duck=retreat and p.pos.distance_to(p.cover)<.8
	var runner=cfg.mode==4 and (p.flag or p.id%5 in [1,2])
	if p.target>=0 and not runner and not retreat and players[p.target].hp>0:
		var q=players[p.target]
		var d=p.memo-p.pos
		p.activity="Contesting"
		p.dir=atan2(-d.x,-d.y)
		if p.reaction<=0 and ray(eye(p),eye(q)).is_empty():
			var aim=eye(q)-eye(p)
			aim+=xyz(q.vel)*aim.length()/49.*(.3+.106*p.skill)
			aim.y-=.38
			var error=(.38+.055*aim.length())*(1.6-p.skill*.205)
			aim+=Vector3(randfn(0,error),randfn(0,error*.72),randfn(0,error))
			if p.cool<=0 and p.reload<=0:
				paint(p,eye(p),aim.normalized())
				p.burst+=1
				if p.burst>=3+p.skill:
					p.cool=randf_range(.55,1.4)
					p.burst=0
		vel=d.normalized().orthogonal()*sin(elapsed*2+p.id)*2.
		if d.length()>19 or p.flag:vel+=d.normalized()*1.5
	else:
		if p.route_time<=0:
			p.route_time=randf_range(.65,1.2)
			var dest=destination(p).clamp(Vector2(-18,-29),Vector2(18,29))
			if retreat:
				dest=p.cover
				p.activity="Cover"
				if p.duck:refill(p)
			p.path=Array(route(p.pos,dest))
			if p.path.size()>1:p.path.pop_front()
		while p.path.size() and p.pos.distance_to(p.path[0])<.38:p.path.pop_front()
		if p.path.size():
			vel=p.pos.direction_to(p.path[0])*(7.5 if runner else (2.85+p.skill*.33))*p.pace
			p.dir=lerp_angle(p.dir,atan2(-vel.x,-vel.y),min(1,dt*7))
		else:p.dir+=dt*1.5
		if cfg.mode==3:paint(p,eye(p),(xyz(vel.normalized()*4)-Vector3.UP*1.6).normalized())
	for q in players:
		if p!=q and q.hp>0 and p.pos.distance_to(q.pos)<1.05:vel+=q.pos.direction_to(p.pos)*2
	walk(p,vel,dt)
	if elapsed>p.check:
		p.check=elapsed+1.4
		if p.pos.distance_to(p.last_pos)<.3 and p.target<0 and not retreat:
			p.until=0.
			p.route_time=0.
			p.pos=p.pos.round() if clear_at(p.pos.round(),.45) else p.pos
		p.last_pos=p.pos

func burst(point,t,normal=Vector3.ZERO):
	var large=normal==Vector3.ZERO
	var fx=CPUParticles3D.new()
	fx.mesh=mesh("leaf")
	fx.material_override=mat(TEAM[t])
	fx.amount=57 if large else 13
	fx.explosiveness=1.
	fx.one_shot=true
	fx.lifetime=.62 if large else .32
	fx.direction=Vector3.UP if large else normal
	fx.spread=128 if large else 73
	fx.initial_velocity_min=1.3
	fx.initial_velocity_max=5.6 if large else 3.5
	fx.scale_amount_min=.026
	fx.scale_amount_max=.245 if large else .092
	add_child(fx)
	fx.position=point
	fx.finished.connect(fx.queue_free)
	fx.emitting=true
func mark_jersey(p,point,team):
	var local=p.model.to_local(point)
	var n=MeshInstance3D.new()
	p.model.add_child(n)
	n.mesh=ink_quad
	n.material_override=load_ink(team,randi()%3)
	n.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var face=1. if local.z>0 else -1.
	n.position=Vector3(clampf(local.x*.38,-.098,.098),clampf(local.y,1.073,1.33),face*.185)
	n.rotation.y=0. if face>0 else PI
	n.rotate_object_local(Vector3.BACK,randf()*TAU)
	n.scale=Vector3.ONE*randf_range(.19,.325)
	p.marks.append(n)
	if p.marks.size()>4:p.marks.pop_front().queue_free()
