extends Node
var clips=[]
var pool=[]
var index=0
func _ready():
	for j in 5:
		var wav=AudioStreamWAV.new()
		wav.format=AudioStreamWAV.FORMAT_16_BITS
		wav.mix_rate=22050
		var buf=PackedByteArray()
		var n=[2800,4200,1800,7900,14000][j]
		buf.resize(n*2)
		for i in n:
			var t=i/22050.
			var a=1.-float(i)/n
			var v=[sin(t*TAU*(450-1720*t))*.7+randf_range(-.22,.22),sin(t*TAU*(180+sin(t*99)*80))*.35+randf_range(-.63,.63),randf_range(-.45,.45),sin(t*TAU*660)*.4,sin(t*TAU*(440 if t<.2 else 660))*.48][j]
			buf.encode_s16(i*2,int(v*a*a*30500))
		wav.data=buf
		clips.append(wav)
	for i in 22:
		var p=AudioStreamPlayer3D.new()
		add_child(p)
		p.max_distance=48
		p.unit_size=5
		pool.append(p)
func play_at(i,pos,vol):
	if not vol:return
	var p=pool[index]
	index=(index+1)%pool.size()
	p.global_position=pos
	p.stream=clips[i]
	p.pitch_scale=randf_range(.93,1.06)
	p.volume_db=linear_to_db(vol*.053)
	p.play()
var song
func music(on,volume):
	if not song:
		song=AudioStreamPlayer.new()
		add_child(song)
		song.stream=load("res://anthem.wav")
		song.stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
		song.stream.loop_end=song.stream.get_length()*song.stream.mix_rate
	if on and volume>0:
		song.volume_db=linear_to_db(.043*volume)
		if not song.playing:song.play()
	elif song.playing:song.stop()
