extends RefCounted
const PATH="user://league"
var data={"assist":0,"keys":{},"start_cash":0,"period":0,"look":0,"aim":0,"cup":0,"team":0,"friend":2,"enemy":2,"mode":0,"goal":2,"weather":0,"music":3,"volume":6,"sens":5,"quality":1,"fps":0,"xp":0,"wins":0,"matches":0,"tags":0,"history":[],"roster":0,"touch":0,"color":0,"shake":1,"fov":1,"zoom":1,"kit":0}
func _init():
	if OS.has_feature("web") or OS.has_feature("mobile"):data.quality=0
	for f in [PATH,PATH+".bak"]:
		if not FileAccess.file_exists(f):continue
		var v=JSON.parse_string(FileAccess.get_file_as_string(f))
		if v is Dictionary and v.has("team") and v.get("history") is Array:
			var valid=true
			var limits={"assist":1,"cup":4,"start_cash":3,"period":3,"team":1,"friend":6,"enemy":6,"mode":4,"goal":2,"weather":6,"quality":2,"zoom":2,"roster":1,"fov":3,"look":4,"aim":2}
			for key in limits:
				if typeof(v.get(key,0)) not in [TYPE_INT,TYPE_FLOAT] or v.get(key,0)<0 or v.get(key,0)>limits[key]:valid=false
			if not valid:continue
			for k in data:
				if k=="history":data[k]=v[k]
				elif k=="keys" and v.get(k) is Dictionary:
					for key in v[k]:
						if typeof(v[k][key]) in [TYPE_INT,TYPE_FLOAT]:data[k][key]=int(v[k][key])
				elif typeof(v.get(k)) in [TYPE_INT,TYPE_FLOAT]:data[k]=int(v[k])
			break
func save():
	if OS.is_debug_build() and OS.get_cmdline_user_args().size()>0:return
	var f=FileAccess.open(PATH+".tmp",FileAccess.WRITE)
	if not f:return
	f.store_string(JSON.stringify(data))
	f.close()
	var dir=DirAccess.open("user://")
	if dir.file_exists("league"):dir.rename("league","league.bak")
	dir.rename("league.tmp","league")
