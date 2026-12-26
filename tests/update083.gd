extends SceneTree

func _initialize():
	call_deferred("check")

func click(g,r):
	var e=InputEventMouseButton.new()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	e.position=r.get_center()
	g._input(e)

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://workshop083_%d.cfg"%Time.get_ticks_usec()
	g.test_mode=true
	g.mute=true
	root.add_child(g)
	g.set_process(false)
	g.boss10=true
	g.record=180
	var w=g.workshop
	for id in 3:
		g.hero=id
		g.start()
		assert(g.hp==100 and g.cap==100 and g.weapons[0]==id)
		g.open_workshop()
		click(g,w.tab(id))
		assert(w.preview_part==-1)
		var base=g.weapon_art.texture(id,0).get_image().get_data()
		for i in w.part_count(id):
			click(g,w.row(i))
			assert(w.visual_mask(id)==1<<i and w.active[id]==0 and w.owned[id]==0)
			assert(g.weapon_art.texture(id,w.visual_mask(id)).get_image().get_data()!=base)
			assert(g.attack_range(2)==310)
		click(g,w.tab((id+1)%3))
		assert(w.visual_mask(id)==0)
		click(g,w.row(0))
		click(g,w.BACK)
		assert(g.mode=="menu" and w.preview_part==-1)
	g.start()
	var prev=0
	for n in range(1,51):
		g.level=n
		assert(g.xp_need()>prev)
		prev=g.xp_need()
		if n==1: assert(prev==7)
		if n==39: assert(prev>55 and prev<56)
		if n==40: assert(prev==57.5)
	for n in range(1,21):
		g.wave=n
		assert(is_equal_approx(g.mob_speed(1),g.mob_speed(0)*1.1))
	g.start()
	g.spawn(1)
	var flyer=g.mobs[0]
	flyer.p=g.pos+Vector2.RIGHT*120
	flyer.ai_cd=0
	g.mob_move(flyer,0.01,100)
	assert(is_equal_approx(flyer.hover,g.HOVER) and flyer.hover==0.34 and flyer.hover<0.61)
	var origin=flyer.p
	var target=flyer.aim
	g.pos.y+=60
	g.mob_move(flyer,g.HOVER,100)
	assert(flyer.p==origin and flyer.aim==target)
	g.mob_move(flyer,g.DIVE_TIME,100)
	assert(flyer.p.is_equal_approx(target) and flyer.recover>0)
	# Конфигурация до появления прицелов должна загружаться без потери деталей.
	var legacy=ConfigFile.new()
	legacy.set_value("workshop","owned2",31)
	legacy.set_value("workshop","active2",11)
	w.read_profile(legacy)
	assert(w.owned[2]==31 and w.active[2]==11)
	w.read_profile(ConfigFile.new())
	w.shooters=28
	w.killed(g,{"kind":2})
	assert(not (w.owned[2]&32))
	w.killed(g,{"kind":2})
	assert(w.owned[2]&32)
	g.wave=15
	g.opened=9
	w.killed(g,{"kind":3})
	assert(not (w.owned[2]&64))
	g.opened=10
	w.killed(g,{"kind":3})
	assert(w.owned[2]&64)
	g.start()
	g.spawn(0)
	g.mobs[0].p=g.pos+Vector2.RIGHT*340
	assert(not g.fire_rifle(1))
	g.open_workshop()
	w.owned[2]=127
	for i in [0,1,3,5,6]: click(g,w.row(i))
	assert(w.active[2]==107)
	w.owned[2]&=~16
	click(g,w.row(4))
	assert(w.visual_mask(2)==115 and w.active[2]==107 and w.owned[2]==111)
	click(g,w.tab(0))
	assert(w.visual_mask(2)==107)
	click(g,w.tab(2))
	w.owned[2]=127
	click(g,w.row(4))
	assert(w.active[2]==115)
	g.test_mode=false
	w.save(g)
	g.test_mode=true
	var cfg=ConfigFile.new()
	assert(cfg.load(g.save_path)==OK)
	w.active[2]=0
	w.read_profile(cfg)
	assert(w.active[2]==115 and is_equal_approx(g.attack_range(2),356.5))
	DirAccess.remove_absolute(ProjectSettings.globalize_path(g.save_path))
	g.mode="run"
	seed(83)
	var crits=0
	for i in 3000:
		assert(g.fire_rifle(1))
		var shot=g.shots.pop_back()
		g.effects.clear()
		if shot.critical:
			crits+=1
			assert(shot.damage==2*g.weapon_damage(2,g.ranks[2]))
			assert(shot.boss_damage==2*g.weapon_damage(2,g.ranks[2],true))
	assert(crits>100 and crits<200)
	g.start()
	g.wave=20
	g.spawn(3)
	var boss=g.mobs[0]
	boss.life=boss.max*0.49
	g.boss_tick(boss,0.1,100)
	assert(boss.phase==2 and boss.transition>0)
	boss.pattern=4
	boss.cd=1.0
	boss.attack=""
	boss.p=g.pos+Vector2.RIGHT*106
	g.boss_tick(boss,0.1,100)
	assert(boss.attack=="surge" and boss.aim==boss.p)
	g.boss_tick(boss,0.91,100)
	g.mobs.clear()
	g.left=1
	g.spawn_cd=999
	g.gun=999
	for i in 26: g.tick(0.05,Vector2.ZERO)
	assert(is_equal_approx(g.hp,100.0-g.boss_damage(20)))
	g.safe=0.0
	var before=g.hp
	g.bursts.append({"p":g.pos+Vector2.RIGHT*365,"surge":true,"t":1.20,"max":1.20,"struck":false})
	for i in 26: g.tick(0.05,Vector2.ZERO)
	assert(g.hp==before)
	print("0.8.3 OK, critical hits ",crits,"/3000")
	quit()
