extends RefCounted
func run(g):
	seed(94023)
	g.set_physics_process(false)
	g.cfg.volume=0
	g.cfg.team=0
	g.cfg.roster=0
	g.cfg.music=0
	g.cfg.start_cash=0
	g.cfg.period=0
	for i in (range(7,8) if "--flag" in OS.get_cmdline_user_args() else range(8)):
		g.cfg.goal=0
		g.cfg.mode=maxi(i-3,0)
		g.cfg.friend=[0,5,2,2,3,3,3,3][i]
		g.cfg.enemy=[5,0,2,2,3,3,3,3][i]
		g.cfg.weather=i%6
		g.watch=true
		g.start()
		g.ready_up()
		var start=Time.get_ticks_msec()
		for j in range(60*650):
			if g.screen=="result":break
			g.simulate(1./60)
			if j%300==0:
				await g.get_tree().process_frame
				g.view=(g.view+1)%5
		print("Match ",i," ",g.MODES[g.cfg.mode]," ",g.screen," score ",g.score," seconds ",snapped(g.live,.01)," wall ms ",Time.get_ticks_msec()-start)
		assert(g.screen=="result")
	g.cfg.team=1
	g.cfg.mode=0
	g.watch=false
	g.start()
	assert(g.players.size()==10 and g.me.id==5 and g.me.human)
	g.action(KEY_B)
	assert(g.screen=="shop")
	g.purchase(1)
	assert(g.me.cash==200 and g.me.kit==1)
	g.action(KEY_B)
	g.action(KEY_ENTER)
	g.command(0)
	for item in g.ITEMS.size():
		g.me.item=item
		g.use_item(g.me)
		assert(g.me.item==-1)
	g.action(KEY_SPACE)
	tap_arrow(KEY_Z,true)
	for j in 30:g.simulate(1./60)
	assert(g.me.shots>0 and g.me.height>0)
	tap_arrow(KEY_Z,false)
	g.action(KEY_ESCAPE)
	assert(g.screen=="pause")
	g.page("menu")
	g.watch=true
	g.cfg.cup=1
	g.cfg.goal=0
	g.cfg.team=0
	g.launch()
	for j in 3:
		assert(g.cup_stage==j and g.clubs[0]!=g.clubs[1])
		g.ready_up()
		for frame in range(60*250):
			if g.screen=="result":break
			g.simulate(1./60)
			if frame%300==0:await g.get_tree().process_frame
		assert(g.screen=="result")
		if j<2:g.advance_cup()
	print("Cup ",g.cup_results," ",g.result)
	g.page("menu")
	print("SUITE PASS")
	await g.get_tree().process_frame
	g.get_tree().quit()
func tap_arrow(code,down):
	var e=InputEventKey.new()
	e.keycode=code
	e.pressed=down
	Input.parse_input_event(e)
	Input.flush_buffered_events()
func arrows(g):
	g.set_physics_process(false)
	g.cfg.volume=0
	g.cfg.music=0
	g.cfg.keys={}
	g.cfg.team=0
	g.cfg.mode=0
	g.start()
	g.ready_up()
	var start=g.me.pos
	for code in [KEY_LEFT,KEY_RIGHT,KEY_UP,KEY_DOWN]:
		tap_arrow(code,true)
		for j in 15:g.human(1./60)
		tap_arrow(code,false)
		for j in 15:g.human(1./60)
		if code==KEY_LEFT:assert(g.me.dir>.5 and g.me.pos==start)
		if code==KEY_RIGHT:assert(abs(g.me.dir)<.001 and g.me.pos==start)
		if code==KEY_UP:assert(g.me.pos.y<start.y-1.)
		if code==KEY_DOWN:assert(g.me.pos.distance_to(start)<.002)
	tap_arrow(KEY_LEFT,true)
	tap_arrow(KEY_UP,true)
	for j in 21:g.human(1./60)
	assert(g.me.pos.x<start.x-.25 and g.me.pos.y<start.y-1. and g.me.dir>.5)
	tap_arrow(KEY_LEFT,false)
	tap_arrow(KEY_UP,false)
	g.watch=true
	g.view=4
	var pos=g.camera.position
	tap_arrow(KEY_RIGHT,true)
	tap_arrow(KEY_UP,true)
	for j in 15:g.camera_update(1./60)
	tap_arrow(KEY_RIGHT,false)
	tap_arrow(KEY_UP,false)
	assert(g.yaw<-.4 and g.camera.position.distance_to(pos)>2.)
	print("ARROWS PASS")
	g.get_tree().quit()
func changes(g):
	g.set_physics_process(false)
	g.cfg.volume=0
	g.cfg.music=0
	g.cfg.keys={}
	g.cfg.assist=1
	g.cfg.team=0
	g.cfg.mode=0
	g.cfg.start_cash=0
	g.start()
	g.ready_up()
	assert(g.me.cash==1000)
	g.award(g.me,250)
	assert(g.me.cash==1125)
	var bot=g.players[5]
	var before=bot.cash
	g.award(bot,250)
	assert(bot.cash==before+250)
	tap_arrow(KEY_UP,true)
	for i in 9:g.human(1./60)
	tap_arrow(KEY_UP,false)
	var stopped=g.me.pos
	g.human(1./60)
	assert(stopped==g.me.pos and g.deadzone(Vector2(.02,-.08))==Vector2.ZERO)
	tap_arrow(KEY_W,true)
	g.stick=Vector2.UP
	g._notification(Node.NOTIFICATION_APPLICATION_FOCUS_OUT)
	assert(g.screen=="pause" and g.stick==Vector2.ZERO)
	g.page("game")
	g.human(1./60)
	assert(stopped==g.me.pos)
	tap_arrow(KEY_W,false)
	var button=InputEventMouseButton.new()
	button.button_index=3
	button.pressed=true
	g._input(button)
	var motion=InputEventMouseMotion.new()
	motion.relative=Vector2(110,18)
	g._input(motion)
	g.human(1./60)
	assert(g.dragging and g.me.model.visible and g.camera.position.distance_to(g.eye(g.me))>2)
	button.pressed=false
	g._input(button)
	g.human(1./60)
	assert(not g.dragging and g.camera.position==g.eye(g.me))
	bot.pos=g.me.pos+Vector2(.25,-4)
	g.mouse2=true
	g.human(1./60)
	assert(g.me.dir<0)
	g.cfg.assist=0
	var direction=g.me.dir
	g.human(1./60)
	assert(g.me.dir==direction)
	g.award(g.me,250)
	assert(g.me.cash==1375)
	print("MOVEMENT, ORBIT, ASSIST AND REWARDS PASS")
	g.get_tree().quit()
func pointer(g):
	g.set_physics_process(false)
	g.cfg.music=0
	g.cfg.volume=0
	g.cfg.team=0
	g.cfg.mode=0
	g.start()
	g.ready_up()
	var b=InputEventMouseButton.new()
	b.button_index=1
	var m=InputEventMouseMotion.new()
	m.relative=Vector2(85,-55)
	g._input(m)
	g.human(.016)
	assert(g.me.dir<0 and g.pitch>0 and g.me.shots==0)
	m.relative=Vector2(-120,90)
	g._input(m)
	g.human(.016)
	assert(g.me.dir>0 and g.pitch<0 and g.me.shots==0)
	g.me.cool=0.
	b.pressed=true
	g._input(b)
	b.pressed=false
	g._input(b)
	g.human(.016)
	assert(g.me.shots==1)
	print("POINTER PASS")
	g.get_tree().quit()
func shortcuts(g):
	g.cfg.quality=0
	g.cfg.music=0
	g.cfg.volume=0
	g.cfg.mode=0
	g.settings()
	g.set_physics_process(false)
	for screen in ["menu","setup","settings","custom","career","controls","keys","shop","supplies","pause","result"]:
		if screen=="shop":g.start()
		g.supplies=screen=="supplies"
		g.page("shop" if g.supplies else screen)
		for j in 2:await RenderingServer.frame_post_draw
		print(screen," ",g.ui.buttons.size()," ",g.ui.shortcuts.keys())
		assert(g.ui.buttons.size()==g.ui.shortcuts.size() and not g.ui.shortcuts.has(0))
		if screen in ["setup","keys","menu","settings"]:g.get_viewport().get_texture().get_image().save_png("/tmp/five"+screen+".png")
		if screen=="menu":
			assert(g.ui.shortcut(KEY_1) and g.screen=="setup")
		if screen=="setup":
			assert(g.ui.shortcut(KEY_ENTER) and g.screen=="game")
	print("SHORTCUTS PASS")
	g.get_tree().quit()
