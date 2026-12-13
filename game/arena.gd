extends "res://art.gd"
var blocks=[]
var grid=AStarGrid2D.new()
var train
var sun
var env
var plaza
var probe
var bean
var rng=RandomNumberGenerator.new()
func batch():
	var groups={}
	for n in plaza.get_children():
		if n is MeshInstance3D:
			var key=[n.mesh,n.material_override]
			if not groups.has(key):groups[key]=[]
			groups[key].append(n.transform)
			n.free()
	for k in groups:
		var mm=MultiMesh.new()
		mm.transform_format=MultiMesh.TRANSFORM_3D
		mm.mesh=k[0]
		mm.instance_count=groups[k].size()
		for i in mm.instance_count:mm.set_instance_transform(i,groups[k][i])
		var inst=MultiMeshInstance3D.new()
		inst.multimesh=mm
		inst.material_override=k[1]
		plaza.add_child(inst)
func block(x,z,w,h,l,c,style=0):
	blocks.append([Rect2(x-w/2.,z-l/2.,w,l),h])
	var p=Vector3(x,h*.5,z)
	if style==2:return
	if style==0:part(plaza,p,Vector3(w,h,l),c)
	else:
		bumper(x,z,w,h,l,c)
func clear_at(p,r=.38,y=0.):
	for b in blocks:
		if b[1]>y and b[0].grow(r).has_point(p):return false
	return true
func route(p,q):
	var a=Vector2i(p.round())
	var b=Vector2i(q.round())
	if not grid.is_in_boundsv(a) or not grid.is_in_boundsv(b):return []
	if grid.is_point_solid(a):
		for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
			if grid.is_in_boundsv(a+d) and not grid.is_point_solid(a+d):
				a+=d
				break
	return grid.get_point_path(a,b,true)
func sculpture():
	var m=SphereMesh.new()
	m.radius=1
	m.height=2
	m.radial_segments=96
	m.rings=60
	var arr=m.get_mesh_arrays()
	var pts=arr[Mesh.ARRAY_VERTEX]
	for i in pts.size():
		var p=pts[i]
		var arch=exp(-p.x*p.x*6.85)
		pts[i]=Vector3(p.x*6.9,2.46+p.y*3.55+arch*(1.94-1.36*p.y),p.z*3.7+.96*arch)
	arr[Mesh.ARRAY_VERTEX]=pts
	arr[Mesh.ARRAY_NORMAL]=null
	arr[Mesh.ARRAY_TANGENT]=null
	var st=SurfaceTool.new()
	st.create_from_arrays(arr,Mesh.PRIMITIVE_TRIANGLES)
	st.generate_normals()
	bean=MeshInstance3D.new()
	bean.mesh=st.commit()
	add_child(bean)
	bean.material_override=ShaderMaterial.new()
	bean.material_override.shader=preload("res://chrome.gdshader")
	bean.material_override.set_shader_parameter("panorama",load("res://reflection.jpg"))
	bean.create_trimesh_collision()
	probe=ReflectionProbe.new()
	probe.size=Vector3(17,10,12)
	probe.position=Vector3(0,3,0)
	probe.cull_mask=1
	bean.layers=2
	add_child(probe)
	for d in [-1,1]:block(4.12*d,.2,4.46,4.,4.79,INK,2)
var facade=[]
var stone=ShaderMaterial.new()
var jumbo=[]
func surfaces():
	stone.shader=preload("res://pavement.gdshader")
	stone.set_shader_parameter("stone",load("res://limestone.png"))
	stone.set_shader_parameter("tone",Color("98a9b6"))
	contact.shader=preload("res://contact.gdshader")
	for i in 3:
		var m=ShaderMaterial.new()
		m.shader=preload("res://windows.gdshader")
		m.set_shader_parameter("facade",load("res://tower%d.png"%i))
		facade.append(m)
	geo["shadow"]=PlaneMesh.new()
	geo["shadow"].size=Vector2.ONE
	var light=mat("fff8da")
	light.emission_enabled=true
	light.emission=Color("ffebc1")
	light.emission_energy_multiplier=1.24
func pad_shadow(x,z,w,l):
	var shade=part(plaza,Vector3(x,.009,z),Vector3(w+1.25,1,l+.83),contact,"shadow")
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
func bumper(x,z,w,h,l,c):
	# Curved shoulder, piping and welded seams on inflatable sports cover.
	var o=Vector3(x,0,z)
	var fabric=["074aba","e23208"][TEAM.find(c)] if c in TEAM else c
	var body=shell(plaza,o,[[.04,.44,.425],[.10,.487,.484],[.17,.493,.494],[h*.45,.501,.501],[h-.17,.493,.494],[h-.082,.48,.481],[h-.025,.45,.434],[h,.38,.366]],fabric,.285,36)
	body.scale=Vector3(w,1,l)
	for y in [.174,h-.16]:
		var edge=shell(plaza,o,[[y-.063,.495,.496],[y-.046,.498,.499],[y+.042,.498,.499],[y+.055,.495,.496]],INK if y<.3 else ICE,.285,36)
		edge.scale=Vector3(w,1,l)
		var seam=shell(plaza,o,[[y-.087,.495,.496],[y-.073,.497,.498]],GOLD,.285,36)
		seam.scale=Vector3(w,1,l)
	pad_shadow(x,z,w,l)
	for d in [-1,1]:
		var a=Vector3(x,h*.5,z+d*(l*.5+.014))
		var y=90-90*d
		if w>=2.5:
			label(plaza,"SPLAT CITY",a+Vector3(0,.045,0),min(.365,h*.212),ICE,y)
			label(plaza,"C H I C A G O    /    5 V 5",a+Vector3(0,-.164,0),.09,ICE,y)
		else:label(plaza,"SC",a,.34,ICE,y)
		if w>2.7:
			for j in 3:
				for side in [-1,1]:
					part(plaza,a+Vector3(side*w*.265+.098*j-.098,0,0),Vector3(.043,h*.36,.025),GOLD if j==0 else ICE,"box",Vector3(0,0,-19))
		if h>1.32:
			label(plaza,"CHI • 26",Vector3(x+d*(w*.5+.009),h*.48,z),.238,ICE,90*d)
		for side in [-1,1]:
			part(plaza,Vector3(x+side*w*.34,.082,z+l*.484*d),Vector3(.127,.134,.072),INK)
func tower(x,z,h,w,c):
	var style=posmod(roundi(x+z),3)
	var tall=h>62
	var skin=facade[style]
	var cap=INK if style!=2 else "855f51"
	var base=Vector3(x,h*.5,z)
	part(plaza,base,Vector3(w,h,w),skin)
	for d in [-1,1]:
		for e in [-1,1]:
			part(plaza,base+Vector3(d*.494*w,0,e*.494*w),Vector3(.37,h,.37),cap)
	for j in range(9,int(h),12):
		part(plaza,Vector3(x,j,z),Vector3(w+.17,.4,w+.17),cap)
	part(plaza,Vector3(x,h,z),Vector3(w+.35,.75,w+.35),cap)
	part(plaza,Vector3(x,h+.84,z),Vector3(w*.75,1.46,w*.75),skin)
	if tall:
		part(plaza,Vector3(x,h+4,z),Vector3(w*.66,8,w*.66),skin)
		for d in [-1,1]:
			part(plaza,Vector3(x+d*2,h+12,z),Vector3(.25,20,.25),ICE)
			part(plaza,Vector3(x+d*2,h+22,z),Vector3(.36,.66,.36),"ff511f")
	elif style==2:
		for j in 4:part(plaza,Vector3(x,h+1+j*1.67,z),Vector3(w*(.89-j*.173),1.7,w*(.89-j*.173)),skin)
		part(plaza,Vector3(x,h+8,z),Vector3(1,7,1),cap)
	else:
		for j in range(2,roundi(w),4):part(plaza,Vector3(x,h+1,z+j-w*.5),Vector3(w*.47,2.,1.5),INK)
func tree(x,z):
	part(plaza,Vector3(x,2,z),Vector3(.32,4,.32),"553b35","tube")
	for j in 6:
		var a=j*2.4
		var p=Vector3(x+1.46*cos(a),rng.randf_range(3.8,6.1),z+1.46*sin(a))
		link(plaza,Vector3(x,2,z),p,.137,"513936")
		for k in 5:
			var b=rng.randf()*TAU
			var q=p+Vector3(cos(b),rng.randf_range(-.72,.72),sin(b))
			var color=["2e6044","4f833d","80a73b","a6c944"][clampi(roundi(q.y-3.2),0,3)]
			part(plaza,q,Vector3(2.36,2.31,2.12),color,"leaf",Vector3(k*24,k*33,0))
func stadium():
	# Trussed light towers, striped canopies, bleachers and LED displays.
	for d in [-1,1]:
		for x in [-16,16]:
			for dx in [-.51,.51]:
				part(plaza,Vector3(x+dx,6,d*31),Vector3(.155,12,.155),INK,"tube")
			for j in 10:
				for side in [-1,1]:
					link(plaza,Vector3(x+.5*side,j+1,d*31),Vector3(x-.5*side,j+2,d*31),.075,"6f899c")
			part(plaza,Vector3(x,12,31*d),Vector3(4.6,2,.53),INK)
			for j in 7:
				for k in 3:
					part(plaza,Vector3(x-1.812+j*.604,11.4+k*.58,d*30.71),Vector3(.48,.49,.123),"fff8da","tube",Vector3(90,0,0))
		var y=90+d*90
		part(plaza,Vector3(0,7.71,d*31),Vector3(15.5,3.9,.53),DARK)
		for x in [-1,1]:
			part(plaza,Vector3(x*5.23,7.65,d*30.707),Vector3(4.52,3.39,.13),TEAM[int(d*x<0)])
			label(plaza,["CURRENT","BLAZE"][int(d*x<0)],Vector3(x*5.23,7.62,d*30.62),.82,ICE,y)
		jumbo.append(label(plaza,"0   –   0",Vector3(0,7.78,d*30.66),1.74,ICE,y))
		for z in [-20,-10,10,20]:
			var c=TEAM[int(z<0)]
			for j in 4:
				part(plaza,Vector3(d*(21.32+.78*j),2.25+.55*j,z),Vector3(.826,.59,9.7),INK)
				for k in 13:
					var p=Vector3(d*(21.32+.78*j),2.92+.55*j,z+k*.716-4.32)
					part(plaza,p,Vector3(.426,.67,.46),[c,ICE,GOLD,INK][rng.randi()%4],"leaf")
					part(plaza,p+Vector3(0,.409,0),Vector3(.296,.313,.297),["b07c5f","69473d","f2bd8c"][rng.randi()%3],"leaf")
			part(plaza,Vector3(24.2*d,4.16,z+4.56),Vector3(.17,6,.17),INK)
			part(plaza,Vector3(23*d,6.72,z),Vector3(5.4,.23,9.96),c,"box",Vector3(0,0,-d*8))
			for j in 5:part(plaza,Vector3(23*d,6.744,z-4.61+j*2),Vector3(5.44,.26,.48),ICE,"box",Vector3(0,0,-d*8))
		for j in range(-46,48,3):
			for k in [-1,1]:
				link(plaza,Vector3(25.2*d,7.29,j),Vector3(25.2*d,8.06,j+k*1.5),.075,"45556b")
		part(plaza,Vector3(25.2*d,7.26,0),Vector3(.15,.17,99),INK)
		for z in [-4,4]:
			for side in [-1,1]:
				for j in range(15):
					var a=(j-7)*.133
					var xx=d*(24+side*.62)
					link(plaza,Vector3(xx,4+5*cos(a),z+5*sin(a)),Vector3(xx,4+5*cos(a+.133),z+5*sin(a+.133)),.205,"8dabb9")
func build():
	rng.seed=761
	plaza=node(self)
	env=Environment.new()
	env.background_mode=Environment.BG_SKY
	env.sky=Sky.new()
	var sky=ShaderMaterial.new()
	sky.shader=preload("res://sky.gdshader")
	sky.set_shader_parameter("clouds",load("res://clouds.png"))
	env.sky.sky_material=sky
	env.ambient_light_source=Environment.AMBIENT_SOURCE_COLOR
	env.ambient_light_color=Color("deeaff")
	env.ambient_light_energy=.62
	env.fog_enabled=true
	env.fog_sky_affect=.14
	env.fog_density=.004
	env.fog_light_color=Color("b8d7f5")
	var world=WorldEnvironment.new()
	world.environment=env
	add_child(world)
	sun=DirectionalLight3D.new()
	sun.rotation_degrees=Vector3(-43,-34,0)
	sun.shadow_enabled=true
	sun.directional_shadow_max_distance=65
	sun.light_color=Color("fff0d7")
	sun.light_energy=1.44
	add_child(sun)
	part(plaza,Vector3(0,-.22,0),Vector3(210,.36,210),"727e8d")
	surfaces()
	part(plaza,Vector3(0,-.066,0),Vector3(46,.132,68),stone)
	for i in 32:
		var a=i*TAU/32
		part(plaza,Vector3(sin(a)*8,.004,cos(a)*8),Vector3(1.52,.008,.21),ICE,"box",Vector3(0,rad_to_deg(a),0))
	for d in [-1,1]:
		var c=TEAM[int(d<0)]
		block(0,d*31,41,2.6,1,INK)
		block(20*d,0,1,2.6,62,INK)
		for z in range(-28,30,7):
			part(plaza,Vector3(19.41*d,1.31,z),Vector3(.18,2.36,6.83),TEAM[int(z<0)])
			label(plaza,"SPLAT CITY   ///   CHICAGO",Vector3(19.3*d,1.31,z),.49,ICE,d*-90)
			if abs(z)<8:tree(22*d,z)
			part(plaza,Vector3(d*19,3.58,z),Vector3(.105,7.16,.105),DARK)
			part(plaza,Vector3(d*19,5.65,z+1),Vector3(.1,3,1.96),TEAM[int(z<0)])
			label(plaza,"SC",Vector3(d*18.92,5.65,z+1),.87,ICE,-d*90)
		highrise(d*24,d*88,76.)
		for j in range(-5,6):
			tower(j*14, d*rng.randf_range(66,90),rng.randf_range(19,59) if abs(j)>2 else rng.randf_range(18,32),13,["295178","4e7790",INK,"726d71"][rng.randi()%4])
			tower(d*rng.randf_range(48,69),j*13,rng.randf_range(17,52),12,["587788","274567","857775"][rng.randi()%3])
		for x in range(-18,19,6):
			tree(x,d*36)
			part(plaza,Vector3(x,3,d*30),Vector3(.28,6,.28),INK)
		part(plaza,Vector3(0,5,d*30),Vector3(36,2,1),c)
		label(plaza,"★   CHICAGO  "+("CURRENT" if d>0 else "BLAZE")+"   ★",Vector3(0,5,d*29.46),1.42,ICE,90+90*d)
		for x in [-15,-8,8,15]:
			block(x,d*21,3,1.55,2,c,1)
			part(plaza,Vector3(x,.004,d*25),Vector3(.18,.007,10),c)
		block(0,19*d,5,1.15,1.6,c,1)
		for x in [-11,11]:
			block(x,d*12,2.6,2.36,3.1,c,1)
			block(x*.48,d*10,3.6,1.04,2,INK,1)
			block(x*1.56,d*7,3,1.,5,"d8cbac")
			for j in 10:part(plaza,Vector3(x*1.56+rng.randf_range(-1,1),1,d*7+rng.randf_range(-2,2)),Vector3(1,.78,1),"7cac38","leaf")
		block(12*d,0,3,1.51,4,"ffbd19",1)
		block(2*d,14*d,2,2.48,2,c,1)
		for x in [-9,9]:block(x,d*4,2,1.3,2,INK,1)
		for z in range(-36,37,12):part(plaza,Vector3(27*d,4,z),Vector3(.63,8,.73),INK)
		part(plaza,Vector3(27*d,8,0),Vector3(4,.63,114),INK)
		for z in [-14,14]:
			part(plaza,Vector3(34*d,6,z),Vector3(5,12,5),"28bed3")
			for j in 15:part(plaza,Vector3(34*d,j*.8,z),Vector3(5.1,.06,5.1),ICE)
	stadium()
	train=node(self,Vector3(-27,9.8,0))
	for i in 4:
		part(train,Vector3(0,0,i*10),Vector3(3,3,9.8),"b0c4cb")
		part(train,Vector3(0,-.77,i*10),Vector3(3.04,.29,9.8),TEAM[0])
		for j in 5:part(train,Vector3(0,.39,i*10+j*1.8-3.6),Vector3(3.1,1,1.36),INK)
	sculpture()
	batch()
	grid.region=Rect2i(-19,-30,39,61)
	grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
	grid.update()
	for x in range(-19,20):
		for z in range(-30,31):grid.set_point_solid(Vector2i(x,z),not clear_at(Vector2(x,z),.54))
func weather(i):
	stone.set_shader_parameter("wet",1. if i==3 else .0)
	for m in facade:m.set_shader_parameter("dusk",1. if i in [3,4] else 0.)
	sun.rotation_degrees.x=[-43,-17,-37,-24,-34,-39][i]
	sun.light_color=Color(["fff1d9","ffaf64","dae3ef","b9c6ff","7890ff","f1ffff"][i])
	bean.material_override.set_shader_parameter("tint",sun.light_color)
	sun.light_energy=[.82,1.12,.48,.4,.27,.68][i]
	env.ambient_light_energy=[.39,.39,.49,.31,.26,.62][i]
	env.sky.sky_material.set_shader_parameter("sky_top_color",Color(["1663bf","773470","647086","263056","080c37","a3bde5"][i]))
	var horizon=Color(["abd8fc","ff9247","d2dde8","686e9c","713ba6","ffffff"][i])
	env.sky.sky_material.set_shader_parameter("sky_horizon_color",horizon)
	env.fog_light_color=horizon
	env.fog_density=[.003,.006,.009,.014,.006,.017][i]
	for c in TEAM:
		mat(c).emission_enabled=i==4
		mat(c).emission=Color(c)*.55
func highrise(x,z,h):
	for j in range(6):
		var w=15.-j*1.38
		var y=10+j*h/6
		var height=h/6.
		var p=Vector3(x,y,z)
		part(plaza,p,Vector3(w,height+.04,w),facade[1])
		part(plaza,p+Vector3(0,height*.5,0),Vector3(w+.15,.34,w+.15),DARK)
		for side in [-1,1]:
			for d in [-1,1]:
				var a=Vector3(w*.5*d,height*.5,w*.501*side)
				var b=Vector3(-a.x,-a.y,a.z)
				link(plaza,p+a,p+b,.43,DARK)
				link(plaza,p+a,p+a*Vector3(1,-1,1),.51,DARK)
				link(plaza,p+Vector3(a.z,a.y,a.x),p+Vector3(b.z,b.y,b.x),.45,DARK)
	for d in [-1,1]:
		part(plaza,Vector3(x+d*2.6,h+10,z),Vector3(.27,23,.27),ICE)
		part(plaza,Vector3(x+d*2.6,h+21.6,z),Vector3(.54,.66,.54),"ff4822")
