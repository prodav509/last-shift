extends SceneTree
func _initialize(): call_deferred("check")

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_encounters.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	var art=g.boss_art
	assert(art.tiles.size()==15)
	seed(2786)
	for w in g.BOSS_WAVES:
		g.start()
		g.wave=w
		g.begin_wave()
		g.intro=0
		var b=g.mobs[0]
		assert(art.key_for(g,b)==w)
		assert(g.boss_radius(b)>=38)
		for a in art.voices:
			var clip=art.synthesize(w,a)
			assert(clip.get_length()>0.25 and clip.data.size()>10000)
		var roles=[]
		for m in g.mobs.slice(1):
			assert(not roles.has(m.role) and art.tiles.has(m.role))
			roles.append(m.role)
			m.birth=0
			m.age=5.8
			g.hit(m,m.max*8)
			assert(m.life>0)
			g.squad.support(g,m,b)
			m.cd=0.1
			g.squad.tick(g,m,0.2)
			assert(m.recoil>0)
		if w in [5,10]:
			var hp=b.life
			g.hit(b,hp*8)
			assert(b.life==hp and b.energy_shield==0)
			assert(art.debris.size()==(1 if w==5 else 0))
			g.hit(b,25)
			assert(b.life<hp and b.energy_shield==0)
			if w==5:
				assert(art.key_for(g,b)=="bare" and g.boss_radius(b)==34)
				assert(art.debris.size()==1)
		if w==15:
			for i in 5:
				g.squad.portal(g,b)
				if i<3:
					assert(g.mobs.back().role=="portal")
					g.hit(g.mobs.back(),1e6) # Анимация появления защищена.
					g.mobs.back().birth=0
					g.hit(g.mobs.back(),1e6)
			assert(b.portals==3 and g.mobs.size()==3)
		if w==20:
			for dir in [Vector2.LEFT,Vector2.UP,Vector2.RIGHT,Vector2.DOWN]:
				g.pos=b.p+dir*100
				art.advance(g,b,0.4,b.p)
				assert(b.look==dir)
			g.hit(b,b.max)
			g.boss_tick(b,0.01,0)
			assert(art.key_for(g,b)=="open" and b.transition>0)
		g.queue_redraw()
		await process_frame
	print("Encounters OK")
	quit()
