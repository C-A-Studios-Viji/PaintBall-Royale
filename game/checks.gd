extends SceneTree
# Run with a disposable XDG_DATA_HOME.
func _initialize():
	var file=preload("res://profile.gd")
	var p=file.new()
	assert(not FileAccess.file_exists(p.PATH))
	p.data.xp=725
	p.save()
	p.data.xp=915
	p.save()
	assert(file.new().data.xp==915)
	var corrupt=FileAccess.open(p.PATH,FileAccess.WRITE)
	corrupt.store_string('{"team":25,"history":[]}')
	corrupt.close()
	assert(file.new().data.xp==725)
	print("RECOVERY PASS")
	quit()
