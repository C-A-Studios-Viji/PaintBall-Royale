extends Control
var g
const H=preload("res://title.ttf")
const F=preload("res://body.ttf")
const B=Color("167aff")
const O=Color("ff641a")
const W=Color("f5f9ff")
const L=Color("b9cde6")
const K=Color("081122")
const D=Color("0a1529ee")
const T=[B,O]
const RANKS=["ROOKIE","AMATEUR","BRONZE","SILVER","GOLD","PLATINUM","DIAMOND","ELITE","MASTER","CHICAGO LEGEND"]
var buttons=[]
var shortcuts={}
var drawn_screen=""
var option_index=0
const MAIN_KEYS={"play":"1","watch":"2","career":"3","controls":"4","settings":"5","quit":"6"}
func shortcut(key):
	if drawn_screen!=g.screen:return false
	if key==KEY_KP_ENTER:key=KEY_ENTER
	if key==KEY_ENTER and g.screen=="menu":key=KEY_1
	if not shortcuts.has(key):return false
	click(shortcuts[key])
	return true
func badge(key,r,x,y):
	var code=OS.find_keycode_from_string(key)
	shortcuts[code]=r.get_center()
	var title={"Escape":"Esc","Enter":"Enter","Backspace":"Bksp"}.get(key,key)
	var width=24 if title.length()==1 else 41
	rect(x-width*.5,y-11,width,22,K)
	mid(title,x,y+6,17,W)
func button_key(id):
	if id.begins_with("bind"):return "ABCDEFGHIJKLMNOPQRSTUVWXYZ1234567890".substr(g.BINDS.keys().find(int(id.substr(4))),1)
	if id.begins_with("kit"):return "1234567890Q".substr(int(id.substr(3)),1)
	if id.begins_with("item"):return str(int(id.substr(4))+1)
	if id=="menu":return "H" if g.screen in ["pause","shop"] else "Escape"
	if id=="game":return "Enter" if g.screen=="pause" else "B"
	return {"start":"Enter","advance":"Enter","rematch":"Enter","setup":"S","keys":"K","controls":"Backspace","resetkeys":"0","custom":"R","supplies":"U","add":"E","buy":"E","refund":"R","previous":"P","ready":"Enter"}[id]
var pads={}
var fade
var hover=""
func _ready():
	fade=GradientTexture2D.new()
	fade.gradient=Gradient.new()
	fade.gradient.offsets=PackedFloat32Array([0,.31,.67,1])
	fade.gradient.colors=PackedColorArray([Color("030916ff"),Color("050e20e8"),Color("06102a33"),Color("04102900")])
func rect(x,y,w,h,c):draw_rect(Rect2(x,y,w,h),c)
func txt(t,x,y,s=24,c=W,f=F,align=0):
	var w=f.get_string_size(str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,s).x
	draw_string(f,Vector2(x-w*align*.5,y),str(t),HORIZONTAL_ALIGNMENT_LEFT,-1,s,c)
func mid(t,x,y,s=24,c=W,f=F):txt(t,x,y,s,c,f,1)
func slab(x,y,w,h,c,sk=10):
	draw_colored_polygon(PackedVector2Array([Vector2(x+sk,y),Vector2(x+w+sk,y),Vector2(x+w,y+h),Vector2(x,y+h)]),c)
func stripes(x,y,h,c):
	for j in 3:slab(x+j*14,y,9,h,c,h*.28)
func btn(id,t,x,y,w,h,accent=false):
	var r=Rect2(x,y,w,h)
	buttons.append([r,id])
	var over=r.has_point(get_global_mouse_position())
	slab(x,y,w,h,W if over else (B if accent else Color("1c304bee")))
	var key=button_key(id)
	var space=38 if key.length()==1 else 56
	var size=24
	while size>14 and H.get_string_size(t,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x>w-space-8:size-=1
	mid(t,x+(w-space)*.5+9,y+h*.5+size*.37,size,K if over else W,H)
	badge(key,r,x+w-space*.5+1,y+h*.5)
func button_at(p):
	for key in pads:
		if pads[key].has_point(p):return key
	return ""
func click(p):
	for b in buttons:
		if b[0].has_point(p):
			var id=b[1]
			match id:
				"play","watch":
					g.watch=id=="watch"
					g.page("setup")
				"start":g.launch()
				"advance":g.advance_cup()
				"rematch":g.launch()
				"resetkeys":
					g.cfg.keys.clear()
					g.binding=0
					g.profile.save()
				"buy":g.purchase(g.shop_select)
				"supplies":g.supplies=not g.supplies
				"add":
					var cost=g.COST[g.item_select]
					var available=g.me.cash+(g.COST[g.me.item] if g.me.item>=0 else 0)
					if available>=cost:
						g.me.cash=available-cost
						g.me.item=g.item_select
				"previous":g.purchase(g.last_kit)
				"refund":
					g.me.cash=g.shop_start[0]
					g.me.kit=g.shop_start[1]
					g.me.item=-1
					g.rebuild()
				"ready":g.ready_up()
				"quit":get_tree().quit()
				_:
					if id.begins_with("kit"):g.shop_select=int(id.substr(3))
					elif id.begins_with("bind"):g.binding=int(id.substr(4))
					elif id.begins_with("item"):g.item_select=int(id.substr(4))
					elif id.begins_with("@"):
						var args=id.split(":")
						var key=args[1]
						g.cfg[key]=posmod(g.cfg[key]+int(args[2]),int(args[3]))
						if key in ["look","team"]:g.dress()
						g.settings()
						g.profile.save()
					else:g.page(id)
			return
func _draw():
	if g==null:return
	buttons.clear()
	shortcuts.clear()
	drawn_screen=g.screen
	option_index=0
	pads.clear()
	match g.screen:
		"menu":menu()
		"game":hud()
		"shop":shop()
		"result":results()
		"pause":
			rect(0,0,1440,810,Color("050b19cd"))
			mid("TIME OUT",720,315,83,W,H)
			btn("game","RESUME",555,372,320,62,true)
			btn("menu","LEAVE MATCH",555,456,320,62)
		_:panel()
func menu():
	draw_texture_rect(fade,Rect2(0,0,1440,810),false)
	rect(0,754,1440,56,D)
	rect(0,752,1440,2,Color("52759a"))
	draw_circle(Vector2(75,782),5,Color("44ffad"))
	txt("OFFLINE",91,789,20)
	txt(" /    LOCAL PROFILE",166,789,20,L)
	txt("MILLENNIUM MAYHEM    /    CHICAGO, IL",1369,789,21,W,F,2)
	stripes(66,62,18,O)
	txt("5V5    /    PAINTBALL  LEAGUE",124,79,21,W)
	var rng=RandomNumberGenerator.new()
	rng.seed=723
	for j in 95:
		var d=Vector2.from_angle(rng.randf()*TAU)
		var p=Vector2(458,182)+d*Vector2(160,100)*rng.randf()
		draw_circle(p,rng.randf_range(1,6),B)
	slab(61,196,453,37,B,44)
	draw_set_transform_matrix(Transform2D(Vector2(1,-.043),Vector2(-.135,1),Vector2(60,225)))
	txt("SPLAT CITY",3,6,116,K,H)
	txt("SPLAT CITY",0,0,116,W,H)
	draw_set_transform_matrix(Transform2D.IDENTITY)
	txt("C  H  I  C  A  G  O",74,277,36,W,H)
	for i in 4:star(Vector2(329+i*35,262),13,O)
	var options=[["play","PLAY"],["watch","AI  VS  AI"],["career","CAREER"],["controls","CONTROLS"],["settings","SETTINGS"]]
	if not OS.has_feature("web"):options.append(["quit","QUIT"])
	for j in options.size():
		var y=337+j*63
		var r=Rect2(69,y,349,57)
		var over=r.has_point(get_global_mouse_position())
		buttons.append([r,options[j][0]])
		if j==0 or over:
			slab(67,y,349,57,W if over else B,13)
			slab(59,y,5,57,O,13)
			
		else:rect(73,y+20,4,18,Color("5985b5"))
		badge(MAIN_KEYS[options[j][0]],r,383,y+29)
		txt(options[j][1],98+(9 if over else 0),y+42,34,K if over else W,H)
	slab(1070,41,306,52,D)
	stripes(1096,56,22,B)
	txt("LV. %02d"% (1+g.cfg.xp/250),1150,76,24,W,H)
	txt("%d XP"%g.cfg.xp,1354,76,24,O,H,2)
func star(p,r,c):
	var a=PackedVector2Array()
	for j in 12:a.append(p+Vector2.UP.rotated(j*PI/6.)*r*(.48 if j%2 else 1.))
	draw_colored_polygon(a,c)
func row(key,title,options,x,y,w=516):
	rect(x,y,w,54,Color("162841ed"))
	txt(title,x+17,y+35,22,L)
	mid(str(options[g.cfg[key]]).to_upper(),x+w-154,y+36,23,W)
	for d in [-1,1]:
		var a=x+w-154+d*126
		var r=Rect2(a-24,y,48,54)
		buttons.append([r,"@:%s:%s:%s"%[key,d,options.size()]])
		if r.has_point(get_global_mouse_position()):rect(a-24,y,48,54,B)
		mid("‹" if d<0 else "›",a-13*d,y+38,30,W,H)
		badge("ABCDEFGHIJKLMNOPQRSTUVWXYZ".substr(option_index,1),r,a+10*d,y+27)
		option_index+=1
func header(t):
	rect(0,0,1440,810,Color("050e21ed"))
	stripes(99,61,26,B)
	txt("SPLAT CITY    /    CHICAGO",156,84,24,L)
	txt(t,98,173,69,W,H)
	btn("menu","‹   MAIN MENU",1110,74,217,56)
	rect(100,199,1236,2,Color("294160"))
func panel():
	var c=g.cfg
	if g.screen=="setup":
		header("AI  VS  AI" if g.watch else "MATCH SETUP")
		row("mode","MODE",g.MODES,100,240,599)
		row("team","YOUR SIDE" if not g.watch else "FIRST SIDE",["Current","Blaze"],100,308,599)
		row("friend","FRIENDLY AI",g.SKILLS,100,376,599)
		row("enemy","OPPONENT AI",g.SKILLS,100,444,599)
		row("weather","CONDITIONS",g.WEATHER,100,512,599)
		if c.mode==0:row("goal","FIRST TO",["1 round","3 rounds","7 rounds"],100,580,599)
		else:txt(["","50 tags   /   10 minutes","250 points   /   Control the center","5 minutes   /   Paint the most tiles","3 captures   /   Bring their flag home"][c.mode],104,618,26)
		for t in 2:
			var x=753+300*t
			slab(x,240,276,54,T[t])
			mid(["CHICAGO CURRENT","CHICAGO BLAZE"][t],x+140,277,26,W,H)
			for j in 5:
				var y=339+j*45
				var you=t==c.team and not g.watch and j==0
				txt("%02d"%(7+j+t*5+10*c.roster),x+12,y,21,T[t])
				txt("YOU" if you else g.NAMES[t*5+j+10*c.roster].to_upper(),x+69,y,26,W,H)
				if you:star(Vector2(x+243,y-11),12,O)
		if g.watch and c.mode==0:
			row("cup","TOURNAMENT",["Single match"]+g.CUPS,755,580,578)
			if c.cup:
				rect(745,217,608,350,D)
				mid("FOUR CLUBS   /   KNOCKOUT",1047,273,30,W,H)
				for i in 4:
					txt(g.CLUBS[i],780,344+i*54,24,T[i%2],H)
					txt("  ".join(g.NAMES.slice(i*5,i*5+5)),929,344+i*54,21,W)
		else:row("roster","ROSTER",["Original","Rivals"],755,580,578)
		btn("custom","MATCH RULES",99,677,254,63)
		txt("MILLENNIUM MAYHEM    /    5V5",389,718,23,L)
		btn("start","START MATCH     ››",907,673,419,71,true)
	elif g.screen=="custom":
		header("MATCH RULES")
		row("start_cash","STARTING CREDITS",["1,000","2,000","4,000","99,999"],100,247,665)
		row("period","CHAMPIONSHIP CLOCK",["120 seconds","60 seconds","90 seconds","180 seconds"],100,319,665)
		if not g.watch:row("assist","AIM ASSIST",["Off","On • 50% rewards"],100,391,665)
		txt("Aim assist halves earned credits only." if not g.watch else "Both sides use the same rules.",102,523,25,L)
		btn("setup","BACK TO SETUP   ››",96,620,364,64,true)
	elif g.screen=="settings":
		header("SETTINGS")
		row("quality","GRAPHICS",["Performance","Balanced","High"],100,240)
		row("fov","FIELD OF VIEW",["65°","73°","81°","89°"],100,310)
		row("fps","SHOW FPS",["Off","On"],100,380)
		row("shake","EQUIPMENT MOTION",["Off","On"],100,450)
		row("zoom","MAP ZOOM",["Wide","Standard","Close"],100,520)
		row("sens","LOOK SENSITIVITY",["Low",1,2,3,4,5,6,7,8,9,10],775,240)
		row("volume","EFFECTS",range(11),775,310)
		row("touch","TOUCH HUD",["Auto","Always"],775,380)
		row("aim","CROSSHAIR",["White","Lime","Pink"],775,450)
		row("music","MENU MUSIC",range(11),775,520)
		row("assist","AIM ASSIST",["Off","On • 50% rewards"],100,590)
	elif g.screen=="keys":
		header("KEY BINDINGS")
		for j in g.BINDS.size():
			var code=g.BINDS.keys()[j]
			var x=104+(j/8)*314
			var y=226+(j%8)*55
			txt(g.BINDS[code].to_upper(),x,y+31,21,L)
			btn("bind"+str(code),"..." if g.binding==code else OS.get_keycode_string(g.physical(code)),x+138,y,137,46,g.binding==code)
		txt("Select an action and press a key. Conflicting keys swap.",102,723,24,L)
		btn("resetkeys","RESET",806,680,233,62)
		btn("controls","BACK",1063,680,246,62,true)
	elif g.screen=="career":
		header("CAREER")
		txt(RANKS[mini(9,c.xp/1000)],100,313,58,B,H)
		txt("LEVEL %d   /   %d XP"%[1+c.xp/250,c.xp],103,369,32,W)
		rect(101,402,440,10,Color("253b5b"))
		rect(101,402,440*(c.xp%250)/250.,10,O)
		txt("%d MATCHES      %d WINS      %d TAGS"%[c.matches,c.wins,c.tags],101,500,30,W)
		var skins=["Ice","Gold","Mint","Rose","Volt"].slice(0,mini(5,1+c.xp/250))
		row("look","TEAM TRIM",skins,100,573)
		txt("Unlock a trim each level through level 5.",103,670,23,L)
		txt("RECENT MATCHES",715,282,32,W,H)
		if not c.history:txt("Play a match to record your first result.",715,353,26,L)
		for i in c.history.size():txt(c.history[i],715,353+i*51,26,L)
	else:
		header("CONTROLS")
		btn("keys","REBIND KEYS",795,74,270,56,true)
		var keys=["W A S D   /   Move      UP, DOWN   /   Forward, back","MOUSE   /   Look      LEFT, RIGHT   /   Turn","LEFT CLICK   /   Paint      HOLD Z   /   Continuous","RIGHT CLICK or X   /   Precision    •    I / K   /   Look up / down","R    /    Refill     •     1    /    Utility","SHIFT    /    Sprint","CTRL    /    Crouch     +     SHIFT    /    Slide","SPACE    /    Jump over low cover","Q   E    /    Lean","B    /    Shop during countdown","ENTER    /    Skip countdown","HOLD C    /    Commands","HOLD O   /   Orbit     •     Click or F   /   Ping","M    /    Map     •     TAB    /    Scoreboard","ESC    /    Pause","V    /    Change spectator view","SPACE    /    Next athlete","T    /    Spectator speed"]
		txt("DEFAULT LAYOUT",105,227,18,B)
		for i in keys.size():txt(keys[i],105+625*(i/9),267+54*(i%9),27,W)
func shop():
	header("EQUIPMENT     /     %02ds"%ceil(g.timer))
	btn("supplies","MARKERS" if g.supplies else "UTILITIES",819,74,251,56)
	if g.supplies:
		for i in g.ITEMS.size():btn("item"+str(i),g.ITEMS[i].to_upper()+"    "+str(g.COST[i]),100,234+i*75,490,60,g.item_select==i)
		var i=g.item_select
		txt(g.ITEMS[i].to_upper(),725,312,45,W,H)
		txt(["Launch a burst of paint.","Restore up to 40 health.","Instantly top up paint.","Move faster for 10 seconds.","Reduce paint damage for 7 seconds."][i],725,387,30,L)
		txt("Single use    /    Press 1 during play",725,448,24,L)
		if g.me.cash+(g.COST[g.me.item] if g.me.item>=0 else 0)>=g.COST[i]:btn("add","EQUIP",744,544,222,60,true)
		else:txt("NEED MORE CR",742,578,24,O)
		btn("refund","REFUND ALL",1006,544,231,60)
		txt(("NO ITEM" if g.me.item<0 else g.ITEMS[g.me.item].to_upper())+"    /    %d CR"%g.me.cash,101,723,27,W)
		btn("game","BACK",747,683,202,64)
		btn("ready","READY UP   ››",968,683,333,64,true)
		return
	for i in g.KITS.size():
		var x=98+298*(i/6)
		var y=226+i%6*77
		btn("kit"+str(i),g.KITS[i].to_upper()+"    "+str(g.PRICE[i]),x,y,278,63,g.shop_select==i)
	var k=g.shop_select
	var funds=g.shop_start[0]-(g.COST[g.me.item] if g.me.item>=0 else 0)
	txt(g.KITS[k].to_upper(),746,293,45,W,H)
	txt("%d CR    /    %d AVAILABLE"%[g.PRICE[k],funds],748,343,28,O)
	for j in 3:
		var y=402+j*49
		txt(["PACE","CAPACITY","PAINT POWER"][j],750,y,23,L)
		rect(927,y-16,380,13,Color("253b56"))
		rect(927,y-16,380*[g.RATE[k]/10.,g.CAP[k]/58.,g.POWER[k]/50.][j],13,B)
	if g.PRICE[k]<=funds:btn("buy","EQUIP",743,548,180,60,true)
	else:txt("NEED MORE CR",741,588,24,O)
	btn("previous","PREVIOUS",942,548,176,60)
	btn("refund","REFUND",1141,548,174,60)
	txt("EQUIPPED    /    "+g.KITS[g.me.kit].to_upper()+"     •     %d CR"%g.me.cash,100,732,24,L)
	btn("game","BACK",741,681,193,68)
	btn("ready","READY UP   ››",959,681,357,68,true)
func minimap():
	var big=g.show_map
	var center=Vector2(720,412) if big else Vector2(129,132)
	var radius=350 if big else 101
	var z=9. if big else [2.57,3.19,4.2][g.cfg.zoom]
	var follow=g.players[g.subject] if g.watching() else g.me
	var origin=center if big else center-follow.pos*z*.56
	if big:rect(0,0,1440,810,Color("030914bb"))
	draw_circle(center,radius+3,Color("c5ddffab"))
	draw_circle(center,radius,D)
	for key in g.territory:
		var a=origin+Vector2(key)*z
		if center.distance_to(a)<radius-6:draw_circle(a,z*.55,T[g.territory[key]])
	for b in g.blocks:
		var r=Rect2(origin+b[0].position*z,b[0].size*z)
		if b[1]==2.6:
			var a=r.position
			var step=r.size.normalized()*2
			for i in int(r.size.length()/2):
				if a.distance_to(center)<radius-2:draw_circle(a,1.55,L)
				a+=step
		elif r.get_center().distance_to(center)<radius-r.size.length()*.42:draw_rect(r,Color("65809a"))
	if center.distance_to(origin)+8*z<radius:draw_arc(origin,8*z,0,TAU,50,O,2)
	for p in g.players:
		var enemy=p.t!=g.me.t and not g.watch
		if enemy and (g.elapsed-p.seen>1.4 or p.hp<=0):continue
		var a=origin+(p.last if enemy else p.pos)*z
		a=center+(a-center).limit_length(radius-9)
		var col=T[p.t] if p.hp>0 else L
		draw_circle(a,6 if big else 4.5,col)
		if p==follow:
			draw_line(a,a+Vector2.UP.rotated(-p.dir)*15,W,3)
			draw_circle(a,5,W)
		if big and not enemy:txt(p.name,a.x+9,a.y,17,W)
	if g.expires>g.elapsed and g.order>=6 and g.order<8:star(center+(origin+g.ping*z-center).limit_length(radius-8),10,W)
	if not big:
		slab(34,241,183,33,D)
		mid("BEAN PLAZA" if follow.pos.length()<9 else ("GARDENS" if follow.pos.x>10 else ("THE L" if follow.pos.x< -10 else "PARKWAY")),129,265,20,W,H)
		if g.cfg.fps:mid("%d FPS"%Engine.get_frames_per_second(),130,303,22)
func table(y):
	for t in 2:
		var x=139+t*596
		rect(x,y,566,363,D)
		rect(x,y,566,5,T[t])
		txt(g.team_name(t),x+26,y+48,25,T[t],H)
		txt("TAGS      OUT      ACC.      OBJ",x+280,y+47,21,L)
		for j in 5:
			var p=g.players[j+5*t]
			var a=y+107+54*j
			txt(p.name,x+26,a,24,W,H)
			txt(p.activity.left(12),x+122,a,19,L)
			for i in 4:mid([p.tags,p.outs,"%d%%"%roundi(100.*p.hits/maxi(1,p.shots)),p.points][i],x+304+70*i,a,22,W)
func results():
	rect(0,0,1440,810,Color("040c1ddb"))
	mid(g.result+"     %d – %d"%g.score,720,122,68,W,H)
	var top=g.players[0]
	for p in g.players:
		if p.tags*5+p.points>top.tags*5+top.points:top=p
	mid("MVP   /   "+top.name.to_upper()+("       +%d XP"%g.awarded if not g.watch else ""),720,175,29,O)
	table(214)
	btn("menu","MAIN MENU",225,653,301,69)
	btn("setup","CHANGE SETUP",561,653,301,69)
	if g.tourney:
		mid("     /     ".join(g.cup_results),720,623,22,L)
	if g.tourney and g.cup_stage<2:btn("advance","NEXT MATCH   "+str(ceili(g.auto_next)),897,653,301,69,true)
	else:btn("rematch","REMATCH   ››",897,653,301,69,true)
func hud():
	if g.sky_id in [3,5]:
		for i in 158:
			var point=Vector2(fposmod(741*i+g.menu_time*44,1440),fposmod(317*i+g.menu_time*(788 if g.sky_id==3 else 93),810))
			if g.sky_id==3:draw_line(point,point+Vector2(1,16),Color("ccecff55"),1.3)
			else:draw_circle(point,1.8,Color("ffffffbb"))
	var p=g.me
	if g.cfg.mode==4:
		for t in 2:
			if not g.flags[t].visible:mid(g.team_name(t)+" FLAG TAKEN",551+t*338,149,21,T[t],H)
	var y=29
	slab(501,y,428,62,D)
	for t in 2:
		var count=0
		for a in g.players:
			if a.t==t and a.hp>0:count+=1
		slab(499+t*350,y,80,62,T[t])
		mid(g.score[t],544+t*350,75,37,W,H)
		for j in 5:slab(387+565*t+j*19,46,13,27,T[t] if count>j else Color("38465a"))
	if g.tourney:
		slab(496,126,440,33,D)
		mid(g.stage_name()+"    /    "+g.team_name(0)+"   v   "+g.team_name(1),720,150,21,W)
	var sec=maxi(0,ceili(g.timer))
	mid("%02d:%02d"%[sec/60,sec%60],720,72,35,W,H)
	slab(592,91,246,32,D)
	mid("ROUND %02d"%g.round_no if g.cfg.mode==0 else g.MODES[g.cfg.mode].to_upper(),720,114,20,L)
	for i in g.feed.size():
		var e=g.feed[i]
		if e[1]<g.elapsed:continue
		slab(1118,32+i*39,277,34,D)
		mid(e[0],1260,57+i*39,21)
	if g.watching():
		slab(410,696,610,79,D)
		mid(g.players[g.subject].name.to_upper()+"    /    "+g.VIEWS[g.view].to_upper()+"    •    "+str(g.speed)+"×",720,730,25,W,H)
		mid("V   VIEW       SPACE   NEXT"+("       T   SPEED" if g.watch else ""),720,760,20,L)
	else:
		slab(42,682,263,93,D)
		slab(42,682,8,93,T[p.t])
		txt("YOU    /    "+["CURRENT","BLAZE"][p.t],72,714,21,T[p.t],H)
		if g.cfg.assist:txt("AIM ASSIST   /   50% CR",66,667,21,O,H)
		txt("%d CR"%p.cash,287,714,20,L,F,2)
		txt(max(0,p.hp),69,761,35,W,H)
		rect(142,736,143,15,Color("46506b"))
		rect(142,736,1.43*max(0,p.hp),15,T[p.t])
		slab(1127,682,262,93,D)
		txt(g.KITS[p.kit].to_upper(),1368,715,24,W,H,2)
		txt("REFILLING" if p.reload>0 else "%02d   /   %02d"%[p.ammo,g.CAP[p.kit]],1368,761,34,O if p.reload>0 else W,H,2)
		var a=Vector2(720,405)
		for j in 4:
			var d=Vector2.UP.rotated(PI*.5*j+(.78 if g.hit>0 else 0.))
			draw_line(a+d*6,a+d*16,K,5)
			draw_line(a+d*6,a+d*16,O if g.hit>0 else [W,Color.GREEN_YELLOW,Color.HOT_PINK][g.cfg.aim],2)
		draw_circle(a,2,W)
		if g.hurt>0:draw_rect(Rect2(0,0,1440,810),Color(1,.25,.04,g.hurt),false,34)
		if p.item>=0 or p.guard>g.elapsed or p.boost>g.elapsed:
			slab(573,718,284,49,D)
			mid("1    "+g.ITEMS[p.item].to_upper() if p.item>=0 else "ACTIVE    %ds"%ceili(maxf(p.guard,p.boost)-g.elapsed),720,751,23,W,H)
		if p.flag:mid("FLAG   /   RETURN HOME",720,594,32,O,H)
	if g.phase=="buy":
		slab(454,169,524,82,D)
		mid("WARMUP" if g.watch else "EQUIPMENT PHASE",720,204,26,W,H)
		mid(("B    SHOP         " if not g.watch else "")+"ENTER    START ROUND",720,235,22,L)
	if g.phase=="end":
		slab(430,326,566,124,D)
		mid(["CURRENT WIN","BLAZE WIN","DRAW"][g.winner],720,411,56,W,H)
	if g.board:table(222)
	if g.touchscreen():touch_hud()
	minimap()
	if g.wheel:
		draw_circle(Vector2(720,405),269,Color("081124ee"))
		for j in 9:
			var a=Vector2(720,405)+Vector2.UP.rotated(TAU*j/9)*182
			mid(str(j+1)+"  "+g.COMMANDS[j],a.x,a.y,20,O if g.cursor.length()>45 and posmod(roundi((g.cursor.angle()+PI*.5)*9/TAU),9)==j else W,H)
		draw_circle(Vector2(720,405)+g.cursor,8,O)
func pad(t,x,y,r=35):
	pads[t]=Rect2(x-r,y-r,r*2,r*2)
	draw_circle(Vector2(x,y),r,Color("102441ac"))
	draw_arc(Vector2(x,y),r,0,TAU,48,Color("ffffff99"),2.)
	mid(t,x,y+7,19,W)
func touch_hud():
	pads.MAP=Rect2(20,18,220,221) if not g.show_map else Rect2(0,0,1440,810)
	pad("II",1370,228)
	if g.phase=="buy":
		pad("READY",846,302,42)
		if not g.watch:pad("SHOP",590,302,42)
	if g.watching():
		pad("VIEW",1114,620)
		pad("NEXT",1214,620)
		if g.watch:pad("SPEED",1314,620)
		return
	pad("RUN",109,366)
	pad("LOW",207,366)
	pad("CMD",318,366)
	pad("PING",318,463)
	pad("Q",1123,377)
	pad("E",1210,377)
	pad("AIM",1341,389)
	pad("PAINT",1279,518,64)
	pad("JUMP",1151,539,42)
	if g.me.item>=0:pad("ITEM",1040,589)
	pad("REFILL",1362,610,42)
	var a=g.stick_base if g.touch.values().has("stick") else Vector2(185,546)
	draw_circle(a,89,Color("13284277"))
	draw_circle(a+g.stick*72,34,Color("ffffff77"))
