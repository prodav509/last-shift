extends SceneTree

func _initialize():
	call_deferred("check")

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://modules_%d.cfg"%Time.get_ticks_usec()
	g.test_mode=true
	g.mute=true
	root.add_child(g)
	g.set_process(false)
	g.record=180
	var w=g.workshop
	seed(812)
	for id in 2:
		g.hero=id
		g.start()
		assert(w.part_count(id)==7)
		var base=g.attack_range(id)
		for part in 7:
			var a=g.weapon_art.module_icon(id,part,false)
			var b=g.weapon_art.module_icon(id,part,true)
			assert(a.get_image().get_data()!=b.get_image().get_data())
		var kind=2 if id==0 else 4
		for i in (24 if id==0 else 11): w.killed(g,{"kind":kind})
		assert(not (w.owned[id]&32))
		w.killed(g,{"kind":kind})
		assert(w.owned[id]&32)
		g.wave=15
		g.kills=[299,349][id]
		w.killed(g,{"kind":3})
		assert(not (w.owned[id]&64))
		g.kills+=1
		w.killed(g,{"kind":3})
		assert(w.owned[id]&64)
		g.start()
		g.spawn(0)
		var m=g.mobs.back()
		m.p=g.pos+Vector2.RIGHT*(base+10)
		assert(not (g.fire_pistol(1) if id==0 else g.fire_shotgun(1)))
		w.select_gun(id)
		for i in [5,6]:
			w.cursor=i
			w.toggle(g)
		assert(w.active[id]==96 and is_equal_approx(g.attack_range(id),base*1.15))
		var crits=0
		for i in 2000:
			m.life=10000.0
			var fired=g.fire_pistol(1) if id==0 else g.fire_shotgun(1)
			assert(fired)
			var ratio=(10000.0-m.life)/g.weapon_damage(id,g.ranks[id])
			assert(is_equal_approx(ratio,1) or is_equal_approx(ratio,2))
			if ratio>1.5: crits+=1
			g.effects.clear()
		assert(crits>60 and crits<140)
		print("Gun ",id," critical hits ",crits,"/2000")
	g.test_mode=false
	w.save(g)
	var cfg=ConfigFile.new()
	assert(cfg.load(g.save_path)==OK)
	w.active=[0,0,0,0,0]
	w.read_profile(cfg)
	assert(w.active==[96,96,0,0,0])
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	print("Weapon modules OK")
	quit()
