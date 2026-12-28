extends SceneTree

class Fixture extends Node:
	var mute=false
	var test_mode=false
	var wave=1

func isolated():
	var host=Fixture.new()
	root.add_child(host)
	var m=load("res://music.gd").new()
	m.attach(host)
	m.set_process(false)
	assert(m.tracks.size()==13 and m.banks.size()==9)
	var voices={}
	for wave in m.banks:
		for i in m.SIGNALS.size():
			var sample=m.banks[wave][i]
			assert(absf(sample.get_length()-m.LENGTHS[i])<0.0001)
			var signature=hash(sample.data)
			assert(not voices.has(signature))
			voices[signature]=true
	for wave in range(5,41,5):
		host.wave=wave
		m.play("run")
		m._process(2)
		for phase in range(1,m.PHASES.get(wave,[""]).size()+1):
			var key=m.boss_key(wave,phase)
			assert(m.track_length(key)>55)
			m.play(key)
			var player=m.players[key]
			assert(player.playing)
			m._process(.34)
			var sum=0.0
			for weight in m.weights.values(): sum+=weight
			assert(is_equal_approx(sum,1))
			m.set_context(false,true,false)
			m._process(2)
			assert(is_equal_approx(db_to_linear(player.volume_db-m.BASE_DB),.45))
			await create_timer(.125).timeout
			assert(not player.stream_paused and player.get_playback_position()>0)
			m.set_context(false,false,false)
			m._process(1)
			assert(is_equal_approx(player.volume_db,m.BASE_DB))
			m.cue("warn")
			assert(m.voices.warn.playing)
			m.set_context(true,false,false)
			assert(m.voices.warn.stream_paused and player.stream_paused)
			m.set_context(false,false,true)
			assert(not m.voices.warn.playing)
			m.set_context(false,false,false)
			print(key," OK ",m.track_length(key))
	for action in m.ROBOTS:
		m.cue(action)
		assert(m.voices[action].playing)
	m.stop()
	m._process(1)
	for player in m.players.values(): assert(not player.playing)
	host.queue_free()
	await create_timer(0.25).timeout
	print("Music OK, ",voices.size()," distinct samples")
	quit()

func _initialize():
	call_deferred("isolated" if "--isolated" in OS.get_cmdline_user_args() else "check")

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://soundtrack_test_%d.cfg"%Time.get_ticks_usec()
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	var music=g.music
	music.set_process(false)
	g.start()
	g.test_mode=false
	g.left=1
	g.spawn_cd=9999
	g.mobs.clear()
	music.stop()
	g.mute=true
	g._process(.01)
	music.play("run")
	assert(not music.players.run.playing)
	var event=InputEventKey.new()
	event.physical_keycode=KEY_M
	event.pressed=true
	g._input(event)
	g._process(.01)
	assert(music.players.run.playing)
	music._process(2)
	assert(music.tracks.size()==13)
	for key in music.TITLES:
		if key.begins_with("boss"):
			g.wave=int(key.trim_prefix("boss"))
			g.mobs.clear()
			g.begin_wave()
			g.sync_music()
		elif key!="run":
			g.mobs.front().phase+=1
			g.sync_music()
		assert(music.current==key)
		var p=music.players[key]
		music._process(.34)
		var power=0.0
		for weight in music.weights.values(): power+=weight
		assert(is_equal_approx(power,1.0))
		g.pending_choices=1
		g.open_level_choice()
		g._process(.01)
		music._process(.16)
		assert(music.duck_gain>0.45 and music.duck_gain<1.0)
		g._process(.01)
		music._process(2)
		assert(is_equal_approx(music.duck_gain,.45))
		assert(p.playing and not p.stream_paused)
		assert(is_equal_approx(db_to_linear(p.volume_db-music.BASE_DB),.45))
		var pos=p.get_playback_position()
		var deadline=Time.get_ticks_msec()+1200
		while p.get_playback_position()<=pos+0.05 and Time.get_ticks_msec()<deadline:
			await process_frame
		print(key," playback ",pos," -> ",p.get_playback_position()," paused ",p.stream_paused," playing ",p.playing)
		assert(p.get_playback_position()>pos)
		g.level_choices=[]
		g.pending_weapon=3
		g._process(.01)
		assert(music.duck_target==.45 and not p.stream_paused)
		g.pending_weapon=-1
		g._process(.01)
		music._process(.65)
		assert(is_equal_approx(p.volume_db,music.BASE_DB))
		g.inventory_open=true
		g._process(.01)
		assert(p.stream_paused)
		g.inventory_open=false
		g._process(.01)
		assert(not p.stream_paused)
		print(key," OK ",music.track_length(key))
		if key in ["boss5","boss10","boss15","core_overload","boss25","boss30","twin_split","dispatch_critical"]:
			g.mobs.clear()
			g.sync_music()
			assert(music.current=="run" and music.resume_run>0)
			music._process(2)
			var limit=Time.get_ticks_msec()+1200
			while music.players.run.get_playback_position()<music.resume_run and Time.get_ticks_msec()<limit:
				await process_frame
			assert(music.players.run.get_playback_position()>=music.resume_run)
	music.play("boss5")
	music._process(.4)
	music.play("run")
	music._process(.3)
	music.play("boss15")
	music._process(2)
	for key in music.players:
		assert(music.players[key].playing==(key=="boss15"))
	g._input(event)
	g._process(.01)
	assert(music.players.boss15.stream_paused)
	g._input(event)
	g._process(.01)
	assert(not music.players.boss15.stream_paused)
	g.test_mode=true
	g.finish(false)
	g._process(.01)
	music._process(.7)
	assert(music.current=="")
	for player in music.players.values(): assert(not player.playing)
	g.queue_free()
	await create_timer(.3).timeout
	print("Music OK")
	quit()
