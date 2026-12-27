extends SceneTree

func _initialize():
	call_deferred("check")

func press(g,key):
	var event=InputEventKey.new()
	event.physical_keycode=key
	event.pressed=true
	g._input(event)

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"
	root.add_child(g)
	g.test_mode=true
	assert(g.icons.size()+3==g.LOOT.size())
	for id in [10,11,12]: assert(g.kit.ART[id].size()==12)
	for texture in g.icons+[g.cargo_art]:
		assert(texture!=null and texture.get_size()==Vector2(128,128))
		assert(texture.get_image().get_used_rect().has_area())
	g.set_process(false)
	g.record=180
	g.boss10=true
	seed(511)
	g.start()
	g.coins=0
	g.pos=g.boxes.front()
	g.buy()
	if g.crate_rank>0: g.choose_item(0)
	assert(g.price()==7 and g.boxes.size()==4)
	g.coins=1000
	for i in 3:
		g.wave=i+1
		g.begin_wave()
		assert(g.price()==[7,15,23][i] and typeof(g.price())==TYPE_INT)
		g.pos=g.boxes[0]
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(2)
		assert(g.price()==[15,23,31][i])
	assert(g.coins==955 and g.price()==31)
	g.start()
	assert(g.price()==7 and g.coins==7)
	var doubles=0
	var rail=0
	var plasma=0
	var basic=0
	for i in 18000:
		var id=g.box_weapon(randf())
		if id==3: rail+=1
		elif id==4: plasma+=1
		elif id>=0: basic+=1
		var b=g.roll_bonus(i%9)
		assert(b.size() in [1,2])
		for key in b: assert(key in g.BONUS_POOLS[i%9] and g.ROLLS.has(key))
		if b.size()==2:
			assert(b[0]!=b[1])
			doubles+=1
	print("18000 rolls: double ",doubles," rail ",rail," plasma ",plasma," basic ",basic)
	assert(abs(doubles-3600)<240 and abs(rail-540)<100 and abs(plasma-1440)<140 and abs(basic-1620)<160)
	# Шанс оружия на повышении уровня: один бросок на уровень, 1% / 3% / 96%, из ящиков шансы прежние.
	assert(g.RAIL_DROP_RATE==0.03 and g.PLASMA_DROP_RATE==0.08)
	var level_rail=0
	var level_plasma=0
	var level_normal=0
	for i in 30000:
		var specials=0
		for value in g.roll_choices():
			if value==g.CHOICE_WEAPON+3:
				specials+=1
				level_rail+=1
			elif value==g.CHOICE_WEAPON+4:
				specials+=1
				level_plasma+=1
		assert(specials<=1)
		if specials==0: level_normal+=1
	print("30000 level offers: rail ",level_rail," plasma ",level_plasma," normal ",level_normal)
	assert(level_rail>220 and level_rail<380 and level_plasma>750 and level_plasma<1050 and level_normal>28000 and level_normal<29500)
	for i in 3:
		g.level_choices=[4,0,1]
		g.offers=[["blade","saw_crit"],["pull"],["slow"]]
		g.choose_item(0)
	assert(g.bonus("blade")==3 and g.bonus("saw_crit")==3)
	for i in 500: assert(not "blade" in g.roll_bonus(4))
	for h in 3:
		g.hero=h
		g.start()
		for roll in 1000:
			var id=g.box_weapon(roll/1000.0)
			assert(id in [-1,h,3,4])
		for other in 3:
			if other==h: continue
			g.offer_weapon(other)
			assert(g.pending_weapon==-1 and g.weapons==[h,-1])
			g.pending_weapon=other
			g.resolve_weapon(0)
			assert(g.weapons==[h,-1] and g.pending_weapon==-1)
		g.offer_weapon(h)
		g.resolve_weapon(0)
		g.offer_weapon(3)
		g.offer_weapon(4)
		g.resolve_weapon(0)
		assert(g.weapons==[4,3])
		g.offer_weapon(g.box_weapon(0.15))
		g.resolve_weapon(1)
		assert(g.weapons==[4,h] and g.ranks[h]==2)
	g.hero=1
	g.start()
	g.offer_weapon(3)
	g.gear[7]=3
	g.perks.laser=1
	g.offer_weapon(4)
	assert(g.weapons==[1,3] and g.pending_weapon==4)
	g.queue_redraw()
	await process_frame
	g._process(0.05)
	assert(g.mobs.is_empty())
	press(g,KEY_1)
	assert(g.weapons==[4,3] and g.held_id==4)
	g.offer_weapon(4)
	press(g,KEY_ESCAPE)
	assert(g.ranks[4]==1)
	g.offer_weapon(4)
	press(g,KEY_1)
	assert(g.ranks[4]==2)
	g.offer_weapon(1)
	press(g,KEY_2)
	assert(g.weapons==[4,1] and g.rail_level==0)
	for i in 100:
		for item in g.roll_choices():
			if item>=g.CHOICE_WEAPON: continue
			assert(item in g.STANDARD_POOL)
	g.offer_weapon(3)
	press(g,KEY_1)
	assert(g.weapons==[3,1] and is_equal_approx(g.weapon_damage(3,1),57*0.93))
	g.offer_weapon(4)
	press(g,KEY_2)
	assert(g.weapons==[3,4])
	g.left=0
	for offset in [Vector2(75,0),Vector2(75,42),Vector2(75,130)]:
		g.spawn(0)
		g.mobs.back().life=500
		g.mobs.back().p=g.pos+offset
	g.combat(0.01)
	assert(g.shots.size()==1 and g.beams.size()==1 and is_equal_approx(g.mobs[0].life,500-57*0.93))
	for i in 6: g.tick(0.04,Vector2.ZERO)
	assert(g.mobs[0].life<500-57*0.93 and g.mobs[1].life<500 and g.mobs[2].life==500)
	assert(g.bursts.front().plasma)
	for w in [5,10,15,20]:
		g.start()
		g.wave=w
		g.spawn(3)
		var m=g.mobs.front()
		m.p=g.pos+Vector2(200,0)
		m.cd=1.0
		g.boss_tick(m,0.1,100)
		assert(m.attack=={5:"slam",10:"dash",15:"summon",20:"slam"}[w])
		g.queue_redraw()
		await process_frame
		var aim=m.aim
		g.boss_tick(m,0.5,100)
		assert(m.aim==aim and g.hp==100)
		g.boss_tick(m,0.41,100)
		assert(is_equal_approx(m.cd,g.CORE_PHASE1_INTERVAL if w==20 else g.BOSS_ATTACK_INTERVAL_P1))
		if w==5: assert(is_equal_approx(g.hp,100-g.boss_damage(28)))
		if w==10:
			assert(m.dash)
			g.boss_tick(m,0.4,100)
			assert(is_equal_approx(g.hp,100-g.boss_damage(32)) and m.p==aim)
		if w==15: assert(g.mobs.size()==2 and g.mobs[1].role=="portal" and g.bullets.size()==12)
		if w==20:
			g.hit(m,m.max)
			g.boss_tick(m,0.2,100)
			assert(m.phase==2 and m.attack=="dash")
			g.boss_tick(m,0.91,100)
			assert(m.dash and g.bullets.size()==18 and is_equal_approx(m.cd,g.CORE_RHYTHM[1]))
	for i in 3:
		g.hero=i
		g.start()
		g.gun=999
		g.left=0
		g.spawn(4)
		var brute=g.mobs[0]
		brute.p=g.pos+Vector2(270,0)
		for frame in 235:
			var p=brute.p
			var prev=g.gait
			var lift=brute.lift
			g.tick(1.0/60,Vector2.LEFT if frame<60 else Vector2.ZERO)
			assert(brute.p.distance_to(p)<1.55 and abs(prev-g.gait)<0.12 and abs(lift-brute.lift)<0.075)
			if frame%15==0:
				g.queue_redraw()
				await process_frame
		assert(g.gait==0 and brute.stride>0 and brute.lift==0)
	g.start()
	g.upgrades=40
	g.wave=10
	assert(g.threat()==0)
	g.wave=11
	assert(g.threat()==1)
	g.wave=20
	assert(g.threat()==10)
	g.hurt(10)
	assert(is_equal_approx(g.safe,0.48))
	g.upgrades=12
	assert(g.threat()==3)
	g.start()
	assert(g.upgrades==0 and g.threat()==0)
	for direction in [Vector2.UP,Vector2.LEFT,Vector2.RIGHT,Vector2.DOWN]:
		g.start()
		g.left=0
		g.spawn(0)
		g.mobs[0].p=g.pos-direction*90
		g.tick(0.016,direction)
		assert(g.facing==direction and g.face.dot(direction)<-0.99)
		assert(g.upper_facing==-direction and g.gun_dir.dot(g.face)>0.99)
		g.tick(0.016,Vector2.ZERO)
		assert(g.facing==direction)
		g.queue_redraw()
		await process_frame
	# Пока враг за спиной, корпус удерживает цель даже между выстрелами.
	g.hero=1
	g.start()
	g.left=1
	g.spawn_cd=10
	g.spawn(0)
	g.mobs[0].life=500
	g.mobs[0].p=g.pos+Vector2.DOWN*80
	for n in 26:
		g.tick(0.016,Vector2.UP)
		assert(g.facing==Vector2.UP and g.upper_facing==Vector2.DOWN)
	assert(g.aim_time==0 and g.gun_dir.y>0.99)
	g.mobs.clear()
	for n in 12:
		var old_dir=g.gun_dir
		g.tick(0.016,Vector2.UP)
		assert(abs(old_dir.angle_to(g.gun_dir))<0.36)
	assert(g.upper_facing==Vector2.UP)
	for entry in [[5,1,"cross"],[10,1,"fan"],[15,2,"mines"],[20,2,"cross"]]:
		g.start()
		g.wave=entry[0]
		g.spawn(3)
		var boss=g.mobs[0]
		assert(boss.max>410*g.wave_health_scale(g.wave)*1.5)
		boss.p=g.pos+Vector2(230,0)
		boss.pattern=entry[1]
		boss.cd=1.0
		g.boss_tick(boss,0.10,100)
		assert(boss.attack==entry[2] and g.hp==g.cap)
		g.queue_redraw()
		await process_frame
		g.boss_tick(boss,0.91,100)
		var zone_damage=g.boss_damage(29)
		if entry[2]=="fan":
			assert(g.bullets.size()==7 and g.hp==g.cap)
		else:
			assert(is_equal_approx(g.hp,g.cap-zone_damage))
			assert(g.bursts.size()==(2 if entry[2]=="cross" else 5))
			g.safe=0
			boss.pattern=entry[1]
			boss.cd=1.0
			g.boss_tick(boss,0.1,100)
			g.pos+=Vector2(80,80)
			g.boss_tick(boss,0.91,100)
			assert(is_equal_approx(g.hp,g.cap-zone_damage))
	g.start()
	for i in 20:
		g.opened=i
		g.coins=g.price()
		g.boxes=[g.pos]
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		assert(g.coins==0 and g.opened==i+1)
		if g.pending_weapon>=0: g.resolve_weapon(2)
	print("0.7 OK")
	quit(0)
