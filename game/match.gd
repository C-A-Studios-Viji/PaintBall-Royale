extends "res://players.gd"
var suite_runner=preload("res://suite.gd").new()
const MODES=["Championship","Team Deathmatch","Capture the Bean","Turf Takeover","Capture the Flag"]
const SKILLS=["Rookie","Casual","Competitive","Advanced","Elite","Chicago Legend","Mixed"]
const WEATHER=["Sunny afternoon","Golden hour","Cloudy morning","Rainy evening","Neon night","Snowy winter","Random"]
const GOALS=[1,3,7]
const VIEWS=["Director","First person","Chase","Overhead","Free"]
var ui
var screen="menu"
var phase=""
var timer=0.
var round_no=1
var winner=-1
var speed=1.
var view=0
var subject=0
var cut=0.
var pitch=0.
var lean=0.
var slide=0.
var yaw=0.
var gun
var hero
var menu_time=0.
var menu_actor
var show_map=false
var board=false
var wheel=false
var cursor=Vector2.ZERO
var mouse1=false
var click_paint=false
var mouse2=false
var touch={}
var stick=Vector2.ZERO
var stick_base=Vector2.ZERO
var sky_id=0
var shop_start=[]
var shop_select=0
var last_kit=0
var supplies=false
var item_select=0
var result=""
var steps=0.
var awarded=0
var particles
var cup_stage=0
var cup_results=[]
var auto_next=0.
var cup_slot=0
const CUPS=["Park Open","Lakefront Cup","Windy City","Grand Championship"]
func launch():
	tourney=watch and cfg.mode==0 and cfg.cup!=0
	bracket=[0,1,2,3]
	bracket.shuffle()
	cup_stage=0
	cup_results=[]
	start()
func advance_cup():
	cup_stage+=1
	start()
func stage_name():return ["SEMIFINAL 1","SEMIFINAL 2","FINAL"][cup_stage]
func _ready():
	build()
	physics_map()
	camera=Camera3D.new()
	camera.near=.035
	camera.far=260
	add_child(camera)
	camera.current=true
	sfx=preload("res://audio.gd").new()
	add_child(sfx)
	var layer=CanvasLayer.new()
	add_child(layer)
	ui=preload("res://hud.gd").new()
	ui.g=self
	layer.add_child(ui)
	menu_actor=athlete(self,cfg.team,cfg.look)
	menu_actor.position=Vector3(3.46,.02,11.09)
	menu_actor.rotation.y=-.55
	for t in 2:
		var f=node(self)
		part(f,Vector3(0,1.6,0),Vector3(.1,3.2,.1),ICE)
		part(f,Vector3(.8,2.7,0),Vector3(1.6,.96,.09),TEAM[t])
		flags.append(f)
		f.visible=false
	settings()
	weather(0)
	if OS.is_debug_build() and "--bake" in OS.get_cmdline_user_args():
		bake()
		return
	menu_camera()
	if not OS.is_debug_build():return
	if "--bench" in OS.get_cmdline_user_args():benchmark()
	if "--ink" in OS.get_cmdline_user_args():impact_check()
	if "--suite" in OS.get_cmdline_user_args():suite_runner.run(self)
	if "--shortcuts" in OS.get_cmdline_user_args():suite_runner.shortcuts(self)
	if "--pointer" in OS.get_cmdline_user_args():suite_runner.pointer(self)
	if "--changes" in OS.get_cmdline_user_args():suite_runner.changes(self)
	if "--arrows" in OS.get_cmdline_user_args():suite_runner.arrows(self)
	if "--snaps" in OS.get_cmdline_user_args():snaps()
func dress():
	var pos=menu_actor.position
	menu_actor.queue_free()
	menu_actor=athlete(self,cfg.team,cfg.look)
	menu_actor.position=pos
func settings():
	get_viewport().msaa_3d=Viewport.MSAA_DISABLED if cfg.quality==0 else Viewport.MSAA_2X
	get_viewport().scaling_3d_scale=[.64,.85,1.][cfg.quality]
	sun.shadow_enabled=cfg.quality>0
	probe.visible=cfg.quality==2
	Engine.max_fps=[60,120,120][cfg.quality]
func menu_camera():
	camera.fov=47
	camera.position=Vector3(3.52+sin(menu_time*.19)*.22,1.29,13.62)
	camera.look_at(Vector3(1.57,1.63,8.6))
	menu_actor.rotation.y=PI+.28+sin(menu_time*.56)*.14
	menu_actor.get_node("Helmet").rotation.y=-.29+sin(menu_time*.7)*.135
	menu_actor.get_node("Gear").rotation.x=deg_to_rad(-19.)+sin(menu_time*2.)*.036
	menu_actor.position.y=.013+.012*sin(menu_time*2)
var down_keys={}
var orbit=Vector2.ZERO
var dragging=false
var middle=false
var travel=0.
func reset_inputs():
	down_keys.clear()
	stick=Vector2.ZERO
	touch.clear()
	slide=0.
	mouse1=false
	click_paint=false
	mouse2=false
	wheel=false
	board=false
	end_drag()
	if me!=null and me.human:me.vel=Vector2.ZERO
func _notification(what):
	if what in [NOTIFICATION_APPLICATION_FOCUS_OUT,NOTIFICATION_WM_WINDOW_FOCUS_OUT] and is_node_ready():
		reset_inputs()
		if screen in ["game","shop"]:page("pause")
func end_drag():
	if dragging and me!=null and me.human:me.model.visible=false
	dragging=false
	middle=false
	travel=0.
	orbit=Vector2.ZERO
func drag_camera(delta):
	travel+=delta.length()
	if travel<4:return
	dragging=true
	orbit.x-=delta.x*.008
	orbit.y=clampf(orbit.y+delta.y*.007,-.18,.99)
func orbit_around(p):
	var focus=xyz(p.pos,p.height+(.74 if p.duck else 1.26))
	var offset=Vector3(0,0,3.6).rotated(Vector3.RIGHT,-.21-orbit.y).rotated(Vector3.UP,p.dir+orbit.x)
	var wall=ray(focus,focus+offset)
	camera.position=wall.position+wall.normal*.1 if wall else focus+offset
	p.model.visible=camera.position.distance_to(focus)>.61
	camera.fov=66
	camera.look_at(focus)
func page(s):
	screen=s
	binding=0
	reset_inputs()
	show_map=false
	wheel=false
	Input.mouse_mode=Input.MOUSE_MODE_CAPTURED if s=="game" and not DisplayServer.is_touchscreen_available() else Input.MOUSE_MODE_VISIBLE
	if s=="menu":
		phase=""
		menu_actor.visible=true
		tourney=false
		for p in players:p.model.visible=false
		for f in flags:f.visible=false
		if gun:gun.visible=false
		clean()
		weather(0)
		menu_camera()
func touchscreen():return DisplayServer.is_touchscreen_available() or cfg.touch
func clean():
	for b in balls:b[1].queue_free()
	balls.clear()
	for n in stains:n.queue_free()
	stains.clear()
	territory.clear()
func start():
	if tourney:clubs=bracket.slice(cup_stage*2,cup_stage*2+2)
	profile.save()
	menu_actor.visible=false
	speed=1.
	view=0
	cut=0.
	round_no=1
	score=[0,0]
	sides=1
	sky_id=randi()%6 if cfg.weather==6 else cfg.weather
	weather(sky_id)
	init_players()
	begin()
func begin():
	clean()
	expires=0.
	feed.clear()
	order=8
	hit=0.
	hurt=0.
	pitch=0.
	lean=0.
	slide=0.
	live=0.
	phase="buy"
	timer=20.
	if round_no==GOALS[cfg.goal] and round_no>1:sides=-1
	for p in players:
		spawn(p)
		if not p.human:
			var k=0
			for j in PRICE.size():
				if PRICE[j]<=p.cash and j>p.kit:k=j
			if k:equip(p,k)
			var item=randi()%ITEMS.size()
			if p.cash>=COST[item]:
				p.item=item
				p.cash-=COST[item]
	shop_start=[me.cash,me.kit]
	supplies=false
	shop_select=me.kit
	for t in 2:
		flags[t].position=xyz(home(t))
		flags[t].visible=cfg.mode==4
	rebuild()
	page("game")
	camera_update(.016)
func rebuild():
	if gun:gun.queue_free()
	gun=marker(camera,me.t,me.kit)
	for d in [-1,1]:
		var wrist=Vector3(-.077 if d<0 else .062,-.098,-.182 if d<0 else .105)
		var elbow=Vector3(-.371 if d<0 else .275,-.35,.31 if d<0 else .52)
		gauntlet(gun,wrist,elbow,TEAM[me.t],[ICE,GOLD,"32ffcd","ff6396","bcff32"][cfg.look])
		glove(gun,wrist,d,TEAM[me.t])
	merge_rigid(gun)
	gun.visible=false
func purchase(k):
	var available=shop_start[0]-(COST[me.item] if me.item>=0 else 0)
	if PRICE[k]<=available:
		me.cash=available
		equip(me,k)
		last_kit=k
		rebuild()
func ready_up():
	phase="live"
	timer=[[120.,60.,90.,180.][cfg.period],600.,600.,300.,600.][cfg.mode]
	page("game")
	sound(3,camera.position)
func end_round(t):
	winner=t
	if cfg.mode==0 and t>=0:score[t]+=1
	for p in players:award(p,900 if p.t==t else 500)
	phase="end"
	timer=3.5
	sound(4,camera.position)
func finish():
	result="DRAW" if winner<0 else ("CURRENT" if winner==0 else "BLAZE")+" WIN"
	if not watch and winner>=0:result="VICTORY" if winner==me.t else "DEFEAT"
	awarded=0
	if tourney:
		bracket.append(clubs[winner])
		cup_results.append(team_name(0)+"   %d – %d   "%score+team_name(1))
		result=team_name(winner)+("   /   CHAMPIONS" if cup_stage==2 else " ADVANCE")
		auto_next=8.
	if not watch:
		cfg.matches+=1
		cfg.tags+=me.tags
		if winner==me.t:cfg.wins+=1
		awarded=50+me.tags*20+me.points*2+(100 if winner==me.t else 0)
		cfg.xp+=awarded
		cfg.history.push_front(MODES[cfg.mode]+"    "+result+"    %d – %d"%score)
		cfg.history.resize(min(6,cfg.history.size()))
		profile.save()
	page("result")
func rules(dt):
	var count=[0,0]
	var zone=[0,0]
	for p in players:
		if p.hp<=0:continue
		count[p.t]+=1
		if p.pos.length()<8:zone[p.t]+=1
		if cfg.mode==4:
			if not p.flag and flags[1-p.t].visible and p.pos.distance_to(home(1-p.t))<2.2:
				p.flag=true
				p.route_time=0.
				flags[1-p.t].visible=false
				announce(p.name+"   HAS THE FLAG")
			if p.flag and p.pos.distance_to(home(p.t))<2.2:
				score[p.t]+=1
				p.points+=25
				award(p,350)
				p.flag=false
	if cfg.mode==4:
		for t in 2:flags[t].visible=not players.any(func(p):return p.t!=t and p.flag)
	if cfg.mode==0:
		if count.min()==0 or timer<=0:
			if count[0]==count[1] and count[0]>0:
				timer=30.
				announce("OVERTIME   +30")
			else:end_round(-1 if count[0]==count[1] else count.find(count.max()))
		return
	if cfg.mode==2 and int(live)!=int(live-dt) and zone[0]!=zone[1]:
		var t=zone.find(zone.max())
		score[t]+=5
		for p in players:
			if p.hp>0 and p.t==t and p.pos.length()<8:p.points+=5
	if cfg.mode==3 and territory.size():
		score[0]=roundi(100.*territory.values().count(0)/territory.size())
		score[1]=100-score[0]
	if timer<=0 or score.max()>=[7,50,250,101,3][cfg.mode]:end_round(-1 if score[0]==score[1] else score.find(score.max()))
const BINDS={KEY_W:"Forward",KEY_S:"Back",KEY_A:"Left",KEY_D:"Right",KEY_SPACE:"Jump / Next",KEY_SHIFT:"Sprint",KEY_CTRL:"Crouch",KEY_Q:"Lean left",KEY_E:"Lean right",KEY_R:"Refill",KEY_1:"Use item",KEY_B:"Shop",KEY_C:"Command",KEY_F:"Ping",KEY_TAB:"Scores",KEY_M:"Map",KEY_V:"View",KEY_T:"Speed",KEY_ENTER:"Ready",KEY_ESCAPE:"Pause",KEY_UP:"Advance",KEY_DOWN:"Reverse",KEY_LEFT:"Turn left",KEY_RIGHT:"Turn right",KEY_Z:"Paint",KEY_X:"Precision",KEY_I:"Look up",KEY_K:"Look down",KEY_O:"Orbit"}
var binding=0
func physical(code):return cfg.keys.get(str(code),code)
func pressed(code):return down_keys.has(physical(code))
func logical(code):
	for id in BINDS:
		if physical(id)==code:return id
	return 0
func held(code,name):return pressed(code) or touch.values().has(name)
func look(delta):
	if wheel:
		cursor=(cursor+delta).limit_length(240)
		return
	if watching() and view!=4:return
	var dx=delta*(.00042*(.5+cfg.sens))
	if watching():yaw-=dx.x
	else:me.dir-=dx.x
	pitch=clampf(pitch-dx.y,-1.48,1.48)
func watching():return watch or (me!=null and me.hp<=0)
func jump():
	if me.vy==0:me.vy=7.35
func arrow_motion():
	return Vector2(int(pressed(KEY_LEFT))-int(pressed(KEY_RIGHT)),int(pressed(KEY_DOWN))-int(pressed(KEY_UP)))
func deadzone(v):
	if v.length()<=.2:return Vector2.ZERO
	return v.normalized()*minf(1.,(v.length()-.2)/.8)
func assist_view(dt):
	var forward=-camera.basis.z
	var best=cos(deg_to_rad(7.))
	var target=Vector3.ZERO
	for p in players:
		if p.t==me.t or p.hp<=0:continue
		var center=eye(p)-Vector3.UP*.25
		var dir=camera.position.direction_to(center)
		if forward.dot(dir)>best and ray(camera.position,center).is_empty():
			best=forward.dot(dir)
			target=dir
	if target!=Vector3.ZERO:
		var turn=dt*1.1
		me.dir=rotate_toward(me.dir,atan2(-target.x,-target.z),turn)
		pitch=rotate_toward(pitch,asin(target.y),turn)
		camera.rotation=Vector3(pitch,me.dir,-lean*.135)
func human(dt):
	var arrows=arrow_motion()
	me.dir+=dt*arrows.x*(1.24 if mouse2 or pressed(KEY_X) else 2.48)
	pitch=clampf(pitch+dt*1.65*(int(pressed(KEY_I))-int(pressed(KEY_K))),-1.48,1.48)
	var fwd=Vector2.UP.rotated(-me.dir)
	var right=Vector2.RIGHT.rotated(-me.dir)
	var a=Vector2(0,arrows.y)+deadzone(stick)
	a+=Vector2(int(pressed(KEY_D))-int(pressed(KEY_A)),int(pressed(KEY_S))-int(pressed(KEY_W)))
	if Input.get_connected_joypads().size():
		a+=deadzone(Vector2(Input.get_joy_axis(0,JOY_AXIS_LEFT_X),Input.get_joy_axis(0,JOY_AXIS_LEFT_Y)))
		var r=Vector2(Input.get_joy_axis(0,JOY_AXIS_RIGHT_X),Input.get_joy_axis(0,JOY_AXIS_RIGHT_Y))
		if r.length()>.16:look(r*dt*970)
	var run=held(KEY_SHIFT,"RUN")
	var low=held(KEY_CTRL,"LOW")
	if run and low and not me.duck:slide=.51
	slide-=dt
	me.duck=low or slide>0
	var v=(right*a.x-fwd*a.y).limit_length(1.)
	if v.is_zero_approx():me.vel=Vector2.ZERO
	walk(me,v*(9.3 if slide>0 else (2.73 if low else (7.9 if run else 5.25))),dt)
	if me.vel.length()>1 and me.height==0:
		steps+=dt*me.vel.length()
		if steps>2.2:
			steps=0
			sound(2,eye(me))
	lean=lerpf(lean,float(int(held(KEY_E,"E"))-int(held(KEY_Q,"Q"))),min(1.,dt*12))
	camera_update(dt)
	if show_map or wheel or dragging:return
	var painting=click_paint or mouse1 or pressed(KEY_Z) or touch.values().has("PAINT") or Input.get_joy_axis(0,JOY_AXIS_TRIGGER_RIGHT)>.4
	click_paint=false
	if cfg.assist and (painting or mouse2 or pressed(KEY_X) or touch.values().has("AIM")):assist_view(dt)
	if painting:paint(me,camera.position,-camera.basis.z)
func camera_update(dt):
	gun.visible=not watching() and not dragging
	if dragging and not watching():
		orbit_around(me)
		return
	gun.get_meta("display").text="%02d"%me.ammo
	if not watching():
		var offset=xyz(Vector2.RIGHT.rotated(-me.dir)*lean*.49)
		camera.position=eye(me)
		if offset.length()>.01 and ray(camera.position,camera.position+offset*1.24).is_empty() and clear_at(me.pos+flat(offset),.12,me.height):camera.position+=offset
		camera.rotation=Vector3(pitch,me.dir,-lean*.135)
		var zoom=mouse2 or pressed(KEY_X) or touch.values().has("AIM")
		camera.fov=lerpf(camera.fov,47 if zoom else 65+cfg.fov*8,minf(dt*13,1))
		var bob=sin(steps*TAU/2.2)*.009*cfg.shake
		gun.position=Vector3(.134 if zoom else .295,-.264+bob,-.49+me.cool*.23)
		gun.rotation=Vector3(me.cool*.17, .212,-.063-.4*me.reload)
		return
	camera.fov=71
	for p in players:p.model.visible=p.hp>0
	cut-=dt
	if view==0 and cut<=0:
		subject=(subject+1)%10
		cut=5.
	for j in 10:
		if players[subject].hp>0 and (watch or players[subject].t==me.t):break
		subject=(subject+1)%10
	var p=players[subject]
	var focus=eye(p)
	if dragging:
		orbit_around(p)
		return
	if view==4:
		var arrows=arrow_motion()
		yaw+=arrows.x*dt*2.48
		camera.rotation=Vector3(pitch,yaw,0)
		camera.position+=camera.basis*Vector3(int(pressed(KEY_D))-int(pressed(KEY_A)),int(pressed(KEY_SPACE))-int(pressed(KEY_CTRL)),arrows.y+int(pressed(KEY_S))-int(pressed(KEY_W)))*dt*10
	elif view==3:
		camera.position=Vector3(0,46,.01)
		camera.look_at(Vector3.ZERO)
	elif view==1:
		p.model.visible=false
		camera.position=focus
		camera.rotation=Vector3(0,p.dir,0)
	else:
		var pos=focus+Vector3(0,1.48,4.2).rotated(Vector3.UP,p.dir+(sin(elapsed*.65)*.64 if view==0 else 0.))
		var wall=ray(focus,pos)
		camera.position=wall.position+wall.normal*.18 if wall else pos
		camera.look_at(focus)
func _physics_process(dt):
	if screen!="game" and screen!="shop":return
	var ticks=roundi(max(1.,speed))
	for i in ticks:
		if screen in ["game","shop"]:simulate(dt*speed/ticks)
func simulate(dt):
	elapsed+=dt
	timer-=dt
	hit-=dt
	hurt-=dt
	if phase=="buy":
		if timer<=0 or (tourney and timer<17):ready_up()
		camera_update(dt)
		return
	if phase=="end":
		if timer<=0:
			if cfg.mode!=0 or score.max()>=GOALS[cfg.goal]:finish()
			else:
				round_no+=1
				begin()
		return
	live+=dt
	for p in players:
		if p.hp<=0:
			p.dead-=dt
			p.model.visible=p.dead>(5.5 if cfg.mode==4 else 2.5) and not p.human
			p.model.scale.y=maxf(.01,clampf((p.dead-(5.5 if cfg.mode==4 else 2.5))*2.,0.,1.))
			if p.dead<=0 and cfg.mode!=0:spawn(p)
			continue
		p.cool-=dt
		if p.reload>0:
			p.reload-=dt
			if p.reload<=0:p.ammo=CAP[p.kit]
		if p.human:
			p.model.visible=false
			human(dt)
		else:think(p,dt)
		p.model.position=xyz(p.pos)
		p.model.rotation.y=p.dir
		p.model.get_node("Gear").rotation.x=lerp_angle(p.model.get_node("Gear").rotation.x,-.56 if p.reload>0 else (-.035 if p.target>=0 else -.22),dt*8.)
		p.model.get_node("Helmet").rotation.y=0. if p.target>=0 else sin(elapsed*2+p.id)*.21
		p.model.scale.y=.7 if p.duck else 1.
		for j in 2:p.model.get_child(j).rotation.x=sin(elapsed*12+j*PI)*p.vel.length()*.105
	projectiles(dt)
	if watching():camera_update(dt)
	rules(dt)
func _process(dt):
	menu_time+=dt
	for signboard in jumbo:signboard.text="%d   –   %d"%score
	sfx.music(phase=="",cfg.music)
	if screen=="result" and tourney and cup_stage<2:
		auto_next-=dt
		if auto_next<=0:advance_cup()
	train.position.z=fmod(menu_time*9,190)-110
	if phase=="":menu_camera()
	ui.queue_redraw()
func command(i):
	if watching():return
	order=i
	expires=elapsed+14
	if i>=6:
		var a=camera.position
		var b=a-camera.basis.z*40
		var w=ray(a,b)
		ping=flat(w.position if w else b)
	callout=players[me.id+1].name+"   ›   "+("Copy. "+COMMANDS[i] if i!=8 else "Back to lanes")
	announce(callout)
	for p in players:p.route_time=0.
func wheel_end():
	if cursor.length()>45:command(posmod(roundi((cursor.angle()+PI*.5)*9/TAU),9))
	wheel=false
func action(k):
	if screen=="shop" and k in [KEY_B,KEY_ESCAPE]:page("game")
	elif screen!="game":
		if k==KEY_ESCAPE:
			if screen=="pause":page("game")
			else:page("menu")
	elif k==KEY_ESCAPE:
		if show_map:show_map=false
		else:page("pause")
	elif k==KEY_M:show_map=not show_map
	elif k==KEY_ENTER and phase=="buy":ready_up()
	elif k==KEY_B and phase=="buy" and not watch:page("shop")
	elif watching():
		if k==KEY_V:view=(view+1)%(5 if watch else 3)
		if k==KEY_SPACE:subject=(subject+1)%10
		if k==KEY_T and watch:speed={1.:2.,2.:4.,4.:.5,.5:1.}[speed]
	else:
		if k==KEY_C:
			wheel=true
			cursor=Vector2.ZERO
		if k==KEY_R:refill(me)
		if k==KEY_1 and phase=="live":use_item(me)
		if k==KEY_SPACE:jump()
		if k==KEY_F:command(7)
func _input(e):
	if e is InputEventKey:
		if not e.pressed or e.is_canceled():down_keys.erase(e.keycode)
		elif not e.echo and screen=="game":down_keys[e.keycode]=true
		if binding and e.pressed and not e.echo:
			var previous=logical(e.keycode)
			if previous:cfg.keys[str(previous)]=physical(binding)
			cfg.keys[str(binding)]=e.keycode
			binding=0
			profile.save()
			return
		if e.pressed and not e.echo and screen!="game" and ui.shortcut(e.keycode):return
		if wheel and e.pressed and not e.echo and e.keycode>=KEY_1 and e.keycode<=KEY_9:
			command(e.keycode-KEY_1)
			wheel=false
			return
		var key=logical(e.keycode)
		if screen=="game" and key==KEY_O and not e.echo:
			if e.pressed:middle=true
			else:end_drag()
		if e.pressed and not e.echo:action(key)
		if not e.pressed and key==KEY_C and wheel:wheel_end()
		if key==KEY_TAB:board=e.pressed
	if e is InputEventJoypadButton and e.pressed:
		action({JOY_BUTTON_A:KEY_SPACE,JOY_BUTTON_X:KEY_R,JOY_BUTTON_START:KEY_ESCAPE,JOY_BUTTON_Y:KEY_ENTER}.get(e.button_index,0))
	if e is InputEventMouseMotion and screen=="game" and e.device!=-1:
		if middle or (watching() and mouse1 and view!=4):drag_camera(e.relative)
		else:look(e.relative)
	if e is InputEventMouseButton and e.device!=-1:
		if screen!="game":
			if e.pressed and e.button_index==1:ui.click(e.position)
		else:
			if e.button_index==1:
				if e.pressed and e.alt_pressed:
					middle=true
					return
				if not e.pressed and middle:end_drag()
				if not e.pressed and mouse1 and not watching() and phase=="live" and not wheel and not show_map and not e.is_canceled():
					click_paint=true
				mouse1=e.pressed
				if watching() and not mouse1 and not middle:end_drag()
			if e.button_index==2:mouse2=e.pressed
			if e.button_index==3:
				if e.pressed:middle=true
				else:
					if middle and not dragging and not watching():command(7)
					end_drag()
	if e is InputEventScreenTouch:
		if not e.pressed or e.is_canceled():
			if touch.get(e.index)=="stick":stick=Vector2.ZERO
			if touch.get(e.index)=="CMD":wheel_end()
			touch.erase(e.index)
		elif screen!="game":ui.click(e.position)
		else:
			var name=ui.button_at(e.position)
			if name=="":
				name="stick" if e.position.x<600 else "look"
				if name=="stick":stick_base=e.position
			touch[e.index]=name
			action({"ITEM":KEY_1,"JUMP":KEY_SPACE,"REFILL":KEY_R,"CMD":KEY_C,"PING":KEY_F,"MAP":KEY_M,"II":KEY_ESCAPE,"SHOP":KEY_B,"READY":KEY_ENTER,"VIEW":KEY_V,"NEXT":KEY_SPACE,"SPEED":KEY_T}.get(name,0))
	if e is InputEventScreenDrag:
		if touch.get(e.index)=="stick":stick=((e.position-stick_base)/90).limit_length(1.)
		elif touch.get(e.index) in ["look","CMD","PAINT"]:look(e.relative)
func snaps():
	cfg.team=0
	cfg.mode=0
	cfg.goal=2
	cfg.weather=0
	cfg.quality=1
	settings()
	dress()
	set_physics_process(false)
	for s in ["menu","game","action"]:
		if s=="game":
			watch=false
			start()
			ready_up()
			for j in 113:simulate(.016)
		elif s=="action":
			set_physics_process(false)
			me.pos=Vector2(0,22.83)
			pitch=-.197
			camera_update(.1)
			for j in 3:
				var pt=Vector3(-1.19+j*1.12,.65,19.8)
				splash(pt,Vector3.BACK,1 if j!=1 else 0)
				splash(Vector3(1.21-j*.91,0,20.5),Vector3.UP,j%2)
		elif s=="shop":
			begin()
			page(s)
		else:page(s)
		for j in 4:await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("/tmp/"+s+".png")
	get_tree().quit()
func bake():
	menu_actor.visible=false
	bean.visible=false
	probe.visible=false
	ui.visible=false
	get_viewport().content_scale_mode=Window.CONTENT_SCALE_MODE_DISABLED
	get_viewport().scaling_3d_scale=1.
	camera.fov=90
	phase="bake"
	camera.position=Vector3(0,3.2,0)
	for i in 6:
		camera.rotation_degrees=[Vector3.ZERO,Vector3(0,-90,0),Vector3(0,180,0),Vector3(0,90,0),Vector3(90,0,0),Vector3(-90,0,0)][i]
		for j in 3:await get_tree().process_frame
		get_viewport().get_texture().get_image().save_png("/tmp/side%d.png"%i)
	get_tree().quit()
func benchmark():
	cfg.quality=0
	cfg.mode=0
	cfg.weather=0
	cfg.team=0
	cfg.volume=0
	settings()
	watch=false
	start()
	ready_up()
	for i in 6:await RenderingServer.frame_post_draw
	var t=Time.get_ticks_msec()
	for i in 24:await RenderingServer.frame_post_draw
	print("BENCH ",get_viewport().size," 24 gameplay frames in ",Time.get_ticks_msec()-t," ms, ",Performance.get_monitor(Performance.RENDER_TOTAL_DRAW_CALLS_IN_FRAME)," draw calls")
	get_tree().quit()
func impact_check():
	cfg.team=0
	cfg.volume=0
	cfg.weather=0
	cfg.quality=1
	settings()
	watch=false
	start()
	ready_up()
	set_physics_process(false)
	me.pos=Vector2(0,23)
	pitch=-.26
	camera_update(.1)
	for p in players:
		if not p.human:p.model.visible=false
	for j in 4:await get_tree().process_frame
	for j in 4:
		me.cool=0.
		var at=Vector3(-1.14+j*.79,.48+sin(j)*.18,19.8)
		paint(me,eye(me),eye(me).direction_to(at))
		for k in 6:projectiles(1./60)
	for i in range(4):splash(Vector3(i*.72-1.25,0,20.71),Vector3.UP,i%2)
	for j in 6:await get_tree().process_frame
	get_viewport().get_texture().get_image().save_png("/tmp/ink.png")
	get_tree().quit()
