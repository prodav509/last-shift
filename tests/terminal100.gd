extends SceneTree
func _initialize(): call_deferred("go")
func go():
	var game=load("res://warehouse.tscn").instantiate()
	game.test_mode=true
	game.save_path="user://unused_terminal100.cfg"
	root.add_child(game)
	game.set_process(false)
	game.start()
	seed(9999)
	for w in range(21,41):
		game.mobs.clear()
		game.wave=w
		game.begin_wave()
		game.intro=0
		game.hero=0
		game.hp=100000
		game.cap=100000
		game.weapons=[-1,-1]
		game.left=9999
		game.spawn_cd=99999
		game.pos=Vector2(780,480)
		var stage=game.terminal
		var b
		var attacks={}
		if w not in [25,30,35,40]:
			for i in 100:
				if game.mobs.size()>=26: game.mobs.clear()
				game.spawn(stage.pick(game))
				var m=game.mobs.back()
				var r=stage.radius(m)
				assert(game.arena.bounds.grow(-r).has_point(m.p) and not game.arena.obstacle(m.p,r).has_area())
				assert(m.p.distance_to(game.pos)>=255)
				m.life*=0.4
		else: b=game.current_boss()
		for i in (1100 if b!=null else 120):
			game.tick(0.05,Vector2.RIGHT.rotated(i*0.047))
			if i in [370,740] and w in [35,40]:
				game.hit(b,b.max*2)
				if w==35 and i==740:
					assert(game.mobs.size()==1)
					b=game.current_boss()
			for m in game.mobs:
				if m.attack!="": attacks[m.attack]=1
				if m.kind!=4 and game.arena.obstacle(m.p,stage.radius(m)).has_area():
					print("invalid ",m.p)
					quit(1)
					return
			if i%10==0:
				game.queue_redraw()
				await process_frame
		if b!=null:
			game.hit(b,b.max*2)
			assert(game.mobs.size()==0 and game.boss_chests.size()==1)
			game.boss_chests.clear()
			game.queue_redraw()
			await process_frame
		print("Wave ",w," attacks ",attacks.keys()," hp ",game.hp," remaining ",stage.hazards.size())
	print("Finished")
	quit()
