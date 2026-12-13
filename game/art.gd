extends Node3D
var contact=ShaderMaterial.new()
const INK="152236"
const DARK="080f1d"
const ICE="eff7ff"
const GOLD="ffc43b"
const TEAM=["0074ff","ff500a"]
var mats={}
var geo={}
func mat(c):
	if c is Material:return c
	if not mats.has(c):
		var m=StandardMaterial3D.new()
		m.albedo_color=Color(c)
		m.roughness=.59
		mats[c]=m
	return mats[c]
func mesh(kind):
	if geo.has(kind):return geo[kind]
	var m
	if kind=="box":m=BoxMesh.new()
	elif kind=="ball":
		m=SphereMesh.new()
		m.height=1
		m.radial_segments=16
		m.rings=9
	elif kind=="leaf":
		m=SphereMesh.new()
		m.height=1
		m.radial_segments=7
		m.rings=4
	else:
		m=CylinderMesh.new()
		m.height=1
		m.radial_segments=16
	geo[kind]=m
	return m
func node(parent,p=Vector3.ZERO):
	var n=Node3D.new()
	parent.add_child(n)
	n.position=p
	return n
func part(parent,p,s,c,k="box",r=Vector3.ZERO):
	var n=MeshInstance3D.new()
	n.mesh=mesh(k)
	n.material_override=mat(c)
	parent.add_child(n)
	n.position=p
	n.rotation_degrees=r
	n.scale=s
	return n
func label(parent,t,p,size,c=ICE,y=0):
	var n=Label3D.new()
	parent.add_child(n)
	n.font=preload("res://title.ttf")
	n.font_size=72
	n.outline_size=0
	n.text=t
	n.pixel_size=size/72.
	n.rotation_degrees.y=y
	n.position=p
	n.modulate=Color(c)
	return n
func steel(c):
	var m=mat(c)
	m.metallic=.84
	m.roughness=.14
	return m
# A loft joins rounded cross sections. Each row specifies height, half width,
# half depth and an optional offset along Z.
func shell(parent,p,rows,c,power=.68,steps=20):
	var pts=PackedVector3Array()
	var idx=PackedInt32Array()
	var ns=PackedVector3Array()
	for row in rows:
		for j in steps:
			var a=j*TAU/steps
			var x=sin(a)
			var z=-cos(a)
			pts.append(Vector3(sign(x)*pow(abs(x),power)*row[1],row[0],sign(z)*pow(abs(z),power)*row[2]+(row[3] if row.size()>3 else 0.)))
	for k in rows.size():
		for j in steps:
			var id=k*steps+j
			var right=k*steps+(j+1)%steps
			var across=pts[right]-pts[k*steps+posmod(j-1,steps)]
			var up=pts[mini(k+1,rows.size()-1)*steps+j]-pts[maxi(k-1,0)*steps+j]
			ns.append(up.cross(across).normalized())
			if k<rows.size()-1:idx.append_array(PackedInt32Array([id,right,id+steps,right,right+steps,id+steps]))
	for j in range(1,steps-1):
		var top=pts.size()-steps
		idx.append_array(PackedInt32Array([0,j+1,j,top,top+j,top+j+1]))
	var data=[]
	data.resize(Mesh.ARRAY_MAX)
	data[Mesh.ARRAY_VERTEX]=pts
	data[Mesh.ARRAY_NORMAL]=ns
	data[Mesh.ARRAY_INDEX]=idx
	var inst=MeshInstance3D.new()
	inst.mesh=ArrayMesh.new()
	inst.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,data)
	parent.add_child(inst)
	inst.position=p
	inst.material_override=mat(c)
	return inst
func link(parent,a,b,w,c,depth=1.):
	var n=part(parent,(a+b)*.5,Vector3(w,a.distance_to(b),w*depth),c,"tube")
	n.quaternion=Quaternion(Vector3.UP,a.direction_to(b))
	return n
func gauntlet(parent,wrist,elbow,c,trim):
	var d=elbow-wrist
	var ax=d.normalized()
	var n=shell(parent,wrist,[[0,.055,.05],[.04,.064,.056],[.072,.065,.062],[.095,.061,.058],[d.length()*.7,.091,.078],[d.length(),.074,.077]],c)
	n.quaternion=Quaternion(Vector3.UP,ax)
	for j in 4:
		var p=wrist+ax*(.008+.023*j)
		link(parent,p,p+ax*(.017 if j!=1 else .024),.137,trim if j==2 else DARK,.96)
	for j in 3:
		var p=wrist+d*(.42+j*.095)
		link(parent,p,p+ax*.012,.154+j*.008,INK if j!=0 else trim)
	part(parent,wrist,Vector3(.141,.134,.149),DARK,"ball")
func glove(parent,p,d,c):
	part(parent,p,Vector3(.136,.15,.161),INK,"ball")
	for j in 4:
		var kn=p+Vector3(.04*d,.042-j*.026,-.037)
		part(parent,kn,Vector3(.061,.033,.115-j*.008),DARK,"ball")
		part(parent,kn+Vector3(d*.022,.003,-.005),Vector3(.029,.022,.051),c if j==0 else "485970","ball")
	part(parent,p+Vector3(-d*.035,.052,.002),Vector3(.057,.055,.112),DARK,"ball",Vector3(-27,0,d*10))
func marker(parent,t,i=0):
	var n=node(parent)
	var c=[TEAM[t],"a0ed25","f22ccd",GOLD,"23eed1","8157fa","ff363e",ICE,"32c8ff","cc66ff","ffb620"][i]
	var edge=["66faff",GOLD,ICE,"32ffcd"][i%4]
	var width=.049+(i%3)*.004
	var length=.49+.021*(i%5)
	shell(n,Vector3(0,0,0),[[-.064,.038,.128],[-.046,.057,.154],[-.014,.062,.176],[.047,.054,.154],[.061,.042,.144]],INK,.43)
	shell(n,Vector3(0,0,0),[[-.026,.062,.14],[.006,.066,.163],[.023,.067,.165],[.056,.056,.151],[.072,.041,.131]],c,.4)
	for side in [-1,1]:
		part(n,Vector3(side*.062,.017,.008),Vector3(.011,.04,.182),DARK,"box",Vector3(7,0,0))
		for j in 4:
			part(n,Vector3(side*.069,.017-j*.002,.054-j*.024),Vector3(.006,.021,.012),edge,"box",Vector3(32,0,0))
		part(n,Vector3(side*.043,.058,0),Vector3(.014,.013,.235),ICE)
	part(n,Vector3(0,-.092,.077),Vector3(.073,.175,.072),DARK,"box",Vector3(-13,0,0))
	link(n,Vector3(0,.023,-.12),Vector3(0,.023,-length),.064,"414f6a")
	for j in range(6+i%3):
		var z=-.16-j*.023
		link(n,Vector3(0,.023,z),Vector3(0,.023,z-.017),width*1.81,INK if j%2 else c)
	for j in 3:
		var z=-length+j*.018
		link(n,Vector3(0,.023,z),Vector3(0,.023,z+.015),.091-j*.004,[c,DARK,edge][j])
	var pod=node(n,Vector3(.075,.187,-.006))
	pod.rotation_degrees.z=-9
	shell(pod,Vector3(0,0,0),[[-.121,.025,.023],[-.066,.033,.041],[-.052,.064,.108],[-.011,.084,.156],[.026,.081,.14],[.052,.061,.106]],DARK,.84)
	shell(pod,Vector3(0,0,0),[[-.012,.086,.16],[.002,.091,.164],[.018,.09,.161],[.046,.076,.137],[.061,.052,.101],[.065,.035,.072]],c,.77)
	shell(pod,Vector3(0,0,0),[[-.012,.087,.161],[-.006,.091,.165]],edge,.77)
	for d in [-1,1]:
		for j in 3:part(pod,Vector3(.087*d,.019,.024*j),Vector3(.008,.024,.014),ICE,"box",Vector3(36,0,0))
	for j in 3:
		var z=.148+j*.009
		link(pod,Vector3(0,.008,z),Vector3(0,.008,z+.009),[.102,.088,.07][j],[INK,edge,DARK][j])
	var display=label(pod,"%02d"%(i+1),Vector3(0,.009,.179),.039,ICE)
	n.set_meta("display",display)
	for j in range(i%4):
		var pos=Vector3(0,.059,-.172-.035*j)
		part(n,pos,Vector3(.094,.027,.017),edge,"box",Vector3(21,0,0))
	if i in [6,8,9,10]:
		pod.scale=Vector3(1.12,1.15,1.04)
	elif i in [1,7]:
		pod.scale=Vector3(.86,.91,.89)
	if i in [4,5,9,10]:
		for side in [-1,1]:
			var logo=label(n,"SC",Vector3(.068*side,.012,-.056),.021,ICE,90*side)
			logo.rotation_degrees.z=-7
	for j in 4:part(pod,Vector3(.024*j-.036,.063,.008),Vector3(.016,.005,.059),INK)
	var pack=shell(n,Vector3(0,-.048,.216),[[-.123,.051,.045],[-.097,.073,.068],[.05,.077,.071],[.096,.068,.062],[.11,.051,.047]],c,.84)
	pack.rotation_degrees.x=90
	for j in 4:
		var z=.148+j*.031
		link(n,Vector3(0,-.048,z),Vector3(0,-.048,z+.018),.158,INK if j!=1 else edge)
	part(n,Vector3(0,-.055,.32),Vector3(.117,.109,.034),DARK,"ball")
	merge_rigid(pod)
	merge_rigid(n)
	return n
func athlete(parent,t,i):
	var a=node(parent)
	var c=TEAM[t]
	var trim=[ICE,GOLD,"32ffcd","ff6396","bcff32"][i%5]
	var pad="344663"
	for d in [-1,1]:
		var leg=node(a,Vector3(d*.116,.89,0))
		shell(leg,Vector3(0,0,0),[[-.803,.072,.081],[-.733,.082,.094],[-.70,.07,.09],[-.57,.092,.112],[-.47,.079,.094,-.025],[-.41,.093,.109,-.044],[-.31,.103,.115,-.031],[-.287,.092,.106,-.023],[-.11,.117,.138],[.01,.112,.128]],INK,.78,14)
		part(leg,Vector3(.088*d,-.185,-.006),Vector3(.048,.331,.139),c,"ball",Vector3(-6,0,0))
		part(leg,Vector3(0,-.433,-.115),Vector3(.184,.246,.145),DARK,"ball")
		part(leg,Vector3(0,-.432,-.149),Vector3(.153,.179,.086),pad,"ball")
		for j in 3:part(leg,Vector3(0,-.47+j*.033,-.192),Vector3(.087,.009,.009),c)
		for j in 2:part(leg,Vector3(0,-.69+j*.037,0),Vector3(.163,.024,.194),trim if j else c,"tube")
		shell(leg,Vector3(0,0,0),[[-.887,.085,.164,-.05],[-.847,.094,.176,-.05],[-.816,.091,.163,-.05],[-.745,.078,.097,.012]],DARK,.55)
		part(leg,Vector3(0,-.849,-.054),Vector3(.183,.029,.352),trim,"tube")
		for j in 3:part(leg,Vector3(0,-.787+j*.013,-.135+j*.025),Vector3(.109,.012,.019),c)
		merge_rigid(leg)
	shell(a,Vector3(0,0,0),[[.834,.214,.148],[.934,.221,.156],[1.04,.202,.132],[1.1,.208,.138],[1.23,.249,.156],[1.363,.265,.153],[1.41,.238,.134],[1.457,.129,.113]],c,.73)
	shell(a,Vector3(0,0,0),[[.926,.228,.161],[.98,.233,.165],[1.015,.224,.148]],DARK,.6)
	shell(a,Vector3(0,0,0),[[1.045,.205,.138],[1.102,.215,.15],[1.26,.251,.176],[1.33,.245,.164],[1.398,.199,.145]],INK,.63)
	for d in [-1,1]:
		for j in 3:part(a,Vector3(.184*d,1.101+j*.036,-.124),Vector3(.077,.014,.037),trim if j==2 else pad,"box",Vector3(0,-19*d,23*d))
		for face in [-1,1]:
			part(a,Vector3(.166*d,1.325,.136*face),Vector3(.046,.193,.034),DARK,"box",Vector3(0,0,-d*14))
			part(a,Vector3(.166*d,1.341,.156*face),Vector3(.031,.071,.013),trim,"box",Vector3(0,0,-d*14))
		for j in 2:part(a,Vector3((.077+.101*j)*d,.998,.159),Vector3(.081,.199,.084),pad,"tube")
		var upper=Vector3(.262*d,1.35,-.016)
		var elbow=Vector3(.32*d,1.083,-.104)
		var wrist=Vector3(.114 if d==1 else -.071,1.194,-.274 if d==1 else -.481)
		part(a,upper,Vector3(.205,.229,.239),c,"ball")
		var axis=upper.direction_to(elbow)
		link(a,upper,elbow,.176,c,1.08)
		for j in 3:link(a,upper+axis*(.072+j*.032),upper+axis*(.093+j*.032),.186,trim if j==0 else INK,1.09)
		part(a,elbow,Vector3(.183,.182,.184),INK,"ball")
		gauntlet(a,wrist,elbow,INK,trim)
		glove(a,wrist+Vector3(-d*.027,.016,-.035),d,c)
	label(a,"%02d"%(i+7),Vector3(0,1.211,.18),.166)
	label(a,["CURRENT","BLAZE"][t],Vector3(0,1.341,.176),.046,trim)
	label(a,"%02d"%(i+7),Vector3(0,1.28,-.179),.114,ICE,180)
	label(a,"CHICAGO",Vector3(0,1.37,-.167),.035,trim,180)
	part(a,Vector3(0,1.478,-.021),Vector3(.232,.147,.242),DARK,"tube")
	var head=node(a,Vector3(0,1.644,-.044))
	head.name="Helmet"
	shell(head,Vector3(0,0,0),[[-.154,.107,.114],[-.088,.15,.16],[.073,.159,.17],[.123,.143,.157],[.161,.093,.098],[.173,.04,.054]],DARK,.82)
	shell(head,Vector3(0,0,0),[[.065,.168,.181],[.105,.166,.179],[.152,.127,.146],[.181,.081,.106],[.19,.033,.052]],c,.85)
	part(head,Vector3(0,.083,-.111),Vector3(.371,.043,.289),c,"ball",Vector3(-6,0,0))
	for d in [-1,1]:
		part(head,Vector3(.157*d,-.014,.002),Vector3(.05,.169,.146),pad,"ball")
		part(head,Vector3(.178*d,.002,-.005),Vector3(.028,.117,.109),c,"ball")
		part(head,Vector3(.188*d,.007,-.013),Vector3(.015,.062,.06),trim,"ball")
		part(head,Vector3(.089*d,.16,-.012),Vector3(.026,.041,.207),trim,"ball",Vector3(0,d*14,-24*d))
		for j in 3:part(head,Vector3(.124*d,.13,.046-j*.049),Vector3(.019,.016,.031),INK)
	shell(head,Vector3(0,0,0),[[-.162,.072,.076,-.135],[-.123,.114,.092,-.113],[-.052,.149,.123,-.071],[.028,.162,.127,-.056]],pad,.8)
	for j in range(-5,6):
		part(head,Vector3(j*.019,-.114+abs(j)*.004,-.213+.00126*j*j),Vector3(.011,.062,.011),DARK,"box",Vector3(-8,-j*6,-j*5))
	for d in [-1,1]:part(head,Vector3(.117*d,-.095,-.14),Vector3(.029,.108,.061),c,"box",Vector3(-24,-d*26,-d*28))
	part(head,Vector3(0,.009,-.11),Vector3(.368,.196,.235),DARK,"ball")
	var lens=ShaderMaterial.new()
	lens.shader=preload("res://lens.gdshader")
	lens.set_shader_parameter("panorama",load("res://reflection.jpg"))
	lens.set_shader_parameter("accent",Color("ff9715" if t==0 else "40deff"))
	part(head,Vector3(0,.014,-.128),Vector3(.351,.153,.221),lens,"ball")
	label(head,"SC",Vector3(0,.123,-.18),.042,ICE,180)
	var kit=marker(a,t,0)
	kit.name="Gear"
	kit.position=Vector3(.087,1.254,-.38)
	kit.scale=Vector3.ONE*.82
	kit.rotation_degrees=Vector3(-17,30,8)
	merge_rigid(head)
	merge_rigid(a)
	var shade=part(a,Vector3(0,.016,0),Vector3(1.04,1,.83),contact,"shadow")
	shade.cast_shadow=GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return a
# Merge rigid components with vertex colors. Animated legs stay on separate pivots.
var combined_material
func merge_rigid(parent):
	if not combined_material:
		combined_material=StandardMaterial3D.new()
		combined_material.vertex_color_use_as_albedo=true
		combined_material.vertex_color_is_srgb=true
		combined_material.roughness=.52
	var vertices=PackedVector3Array()
	var normals=PackedVector3Array()
	var colors=PackedColorArray()
	var indices=PackedInt32Array()
	for m in parent.get_children():
		if not m is MeshInstance3D:continue
		if m.material_override==combined_material or not m.material_override is StandardMaterial3D or m.material_override.metallic>.5:continue
		var arr=m.mesh.surface_get_arrays(0)
		var offset=vertices.size()
		var col=m.material_override.albedo_color
		var normal_transform=m.transform.basis.inverse().transposed()
		vertices.append_array(m.transform*arr[Mesh.ARRAY_VERTEX])
		for n in arr[Mesh.ARRAY_NORMAL]:
			normals.append((normal_transform*n).normalized())
			colors.append(col)
		for k in arr[Mesh.ARRAY_INDEX]:indices.append(k+offset)
		m.free()
	if vertices.is_empty():return
	var surface=[]
	surface.resize(Mesh.ARRAY_MAX)
	surface[Mesh.ARRAY_VERTEX]=vertices
	surface[Mesh.ARRAY_NORMAL]=normals
	surface[Mesh.ARRAY_COLOR]=colors
	surface[Mesh.ARRAY_INDEX]=indices
	var combined=MeshInstance3D.new()
	combined.mesh=ArrayMesh.new()
	combined.mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES,surface)
	combined.material_override=combined_material
	parent.add_child(combined)
