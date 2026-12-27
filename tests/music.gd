extends SceneTree

func _initialize():
	call_deferred("check")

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
	for key in music.TITLES:
		if key.begins_with("boss"):
			g.wave=int(key.trim_prefix("boss"))
			g.spawn(3)
		elif key=="core_overload":
			g.mobs.front().phase=2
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
		if key in ["boss5","boss10","boss15","core_overload"]:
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
