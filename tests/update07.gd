extends SceneTree

func _initialize():
	call_deferred("check")

func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)

func click(g,r):
	var e=InputEventMouseButton.new()
	e.position=r.get_center()
	e.button_index=1
	e.pressed=true
	g._input(e)

func load_game(path):
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path=path
	g.mute=true
	root.add_child(g)
	g.set_process(false)
	return g

func check():
	var path="user://workshop_test_%d.cfg"%Time.get_ticks_usec()
	var legacy=ConfigFile.new()
	legacy.set_value("stats","kills",172)
	legacy.set_value("stats","boss10",true)
	var result=legacy.save(path)
	assert(result==OK)
	var g=load_game(path)
	var w=g.workshop
	assert(g.record==172 and g.boss10 and w.owned==[0,0,0,0,0])
	press(g,KEY_U)
	assert(g.mode=="workshop")
	press(g,KEY_ENTER)
	assert(w.active[0]==0)
	press(g,KEY_ESCAPE)
	g.start()
	g.boxes=[g.pos]
	g.coins=0
	g.buy()
	if g.crate_rank>0: g.choose_item(0)
	assert(w.owned[0]==0 and g.opened==0)
	# Находим воспроизводимый бросок, не меняя генератор обычного лута.
	for n in 1000:
		w.rng.seed=n
		if w.rng.randf()<w.CHANCE:
			w.rng.seed=n
			break
	g.wave=5
	g.coins=7
	g.buy()
	if g.crate_rank>0: g.choose_item(0)
	assert(g.opened==1 and w.count_parts(0)==1 and w.rewards.size()==1)
	assert(g.pending_weapon>=0 or not g.loot_current.is_empty() or g.weapons[1]>=0)
	assert(w.active[0]==0)
	g.offer_weapon(0)
	assert(g.pending_weapon==0)
	g.finish(false)
	press(g,KEY_ENTER)
	click(g,w.BUTTON)
	assert(g.mode=="workshop")
	press(g,KEY_D)
	assert(w.gun==1)
	click(g,w.BACK)
	for id in 3:
		g.hero=id
		g.start()
		assert(w.brutes==0 and w.shooters==0)
		for n in [160,6,20][id]:
			g.spawn([0,4,2][id])
			g.hit(g.mobs.back(),999)
		assert(w.owned[id] & 1)
		if id==0:
			g.opened=6
			g.boxes=[g.pos]
			g.coins=100
			g.buy()
			if g.crate_rank>0: g.choose_item(0)
		elif id==1:
			g.kills=199
			g.spawn(0)
			g.hit(g.mobs.back(),999)
		else:
			g.level=17
			g.drops=[[g.pos,0,g.xp_need()]]
			g.tick(0.01,Vector2.ZERO)
		assert(w.owned[id] & 2)
		g.opened=12
		for wave in [5,10,15,20]:
			g.wave=wave
			g.spawn(3)
			var m=g.mobs.back()
			m.p=g.pos+Vector2.RIGHT*100
			if wave==20: m.phase=2
			g.hit(m,999999)
		assert(w.count_parts(id)==(6 if id==2 else 5))
		var prev=w.rewards.size()
		w.unlock(g,2,"test")
		assert(w.rewards.size()==prev)
		g.start()
		g.leave_to_menu()
		press(g,KEY_U)
		assert(w.gun==id)
		var base=g.weapon_damage(id,1)
		var cd=g.weapon_interval(id,1)
		for part in [0,1,2]: click(g,w.row(part))
		assert(w.active[id]==7 and is_equal_approx(g.weapon_damage(id,1),base*1.1))
		assert(is_equal_approx(g.weapon_interval(id,1),cd/1.08))
		press(g,KEY_DOWN)
		press(g,KEY_ENTER)
		assert(w.active[id]==11 and g.weapon_damage(id,1)==base)
		assert(is_equal_approx(g.weapon_damage(id,1,true),base*1.25))
		click(g,w.row(4))
		assert(w.active[id]==19 and is_equal_approx(g.weapon_interval(id,1),cd/1.22))
		click(g,w.row(4))
		assert(w.active[id]==3)
		click(g,w.row(3))
		press(g,KEY_ESCAPE)
		g.start()
		g.left=1
		g.spawn_cd=100
		var origin=g.pos
		g.tick(0.05,Vector2.RIGHT)
		assert(is_equal_approx(g.pos.x-origin.x,190*0.05*1.05))
		g.offer_weapon(3)
		g.offer_weapon(4)
		g.resolve_weapon(0)
		origin=g.pos
		g.tick(0.05,Vector2.RIGHT)
		assert(is_equal_approx(g.pos.x-origin.x,190*0.05))
		for other in [3,4]:
			assert(w.rate(other)==1.0 and w.damage(other,true)==1.0)
		g.offer_weapon(id)
		g.resolve_weapon(0)
		assert(w.active[id]==11 and g.weapons[0]==id)
		g.finish(false)
		press(g,KEY_ENTER)
	g.free()
	g=load_game(path)
	assert(g.record==172 and g.boss10)
	assert(g.workshop.owned==[31,31,95,1,1] and g.workshop.active==[11,11,11,0,0])
	# Бронебойный бонус применяется к фактически поражённому боссу.
	for id in 3:
		g.hero=id
		g.start()
		g.left=1
		g.spawn_cd=100
		g.wave=5
		g.spawn(3)
		var boss=g.mobs.back()
		boss.p=g.pos+Vector2.RIGHT*80
		var amount=g.weapon_damage(id,1)*1.25
		g.combat(0.01)
		assert(is_equal_approx(g.cooldown[id],g.weapon_interval(id,g.attack_pace())))
		if id==2:
			for n in 4: g.tick(0.033,Vector2.ZERO)
		assert(is_equal_approx(boss.max-boss.life,amount))
	for dodge in [false,true]:
		g.start()
		g.wave=5
		g.spawn(3)
		var m=g.mobs.back()
		m.p=g.pos+Vector2.RIGHT*75
		var at=m.p
		g.boss_tick(m,0.1,100)
		assert(m.attack=="sweep" and m.p==at and g.hp==g.cap)
		if dodge: g.pos+=Vector2.LEFT*60
		g.boss_tick(m,0.56,100)
		assert(is_equal_approx(g.hp,g.cap if dodge else g.cap-g.boss_damage(25)))
		assert(m.swept and m.pattern==0 and g.bursts.back().r==g.SWEEP_RADIUS)
		g.boss_tick(m,0.1,100)
		assert(m.attack=="")
	g.free()
	DirAccess.remove_absolute(ProjectSettings.globalize_path(path))
	print("0.7 workshop, profile and melee OK")
	quit()
