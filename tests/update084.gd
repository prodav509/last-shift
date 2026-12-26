extends SceneTree

func _initialize():
	call_deferred("check")

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_visual084.cfg"
	g.test_mode=true
	g.mute=true
	root.add_child(g)
	g.set_process(false)
	g.start()
	g.mobs.clear()
	var margin=(g.get_viewport_rect().end-g.panel_origin()-g.PANEL_SIZE)*g.get_viewport_transform().get_scale()
	assert(margin.is_equal_approx(Vector2.ONE*10))
	for id in 3:
		var art=g.weapon_art
		var stock=art.held_texture(id,0).get_image().get_data()
		for part in 7:
			assert(art.held_texture(id,1<<part).get_image().get_data()!=stock)
	g.spawn(0)
	var target=g.mobs[0]
	target.life=500
	target.p=g.pos+Vector2.RIGHT*120
	g.drone_owned=true
	g.update_drone(0.01)
	var hp=target.life
	var damage=g.DRONE_DAMAGE+g.level*g.DRONE_LEVEL_DAMAGE
	assert(is_equal_approx(hp,500-damage))
	g.bomb_cd=0.1
	for dist in [30,86,87]:
		g.spawn(0)
		g.mobs.back().life=500
		g.mobs.back().p=target.p+Vector2.RIGHT*dist
	var prev=g.drone_position()
	var deployed=false
	var exploded=false
	for i in 190:
		g.anim_time+=0.01
		g.update_drone(0.01)
		var dp=g.flying_drone()
		assert(dp.distance_to(prev)<7)
		prev=dp
		if g.drone_flight:
			deployed=true
			assert(target.life==hp)
			if g.bomb_cd<g.FALL: assert(dp.is_equal_approx(target.p+Vector2(0,-39)))
		if g.bomb_flash>0:
			exploded=true
			assert(is_equal_approx(target.life,hp-g.BOMB_DAMAGE))
	assert(deployed and exploded and prev.is_equal_approx(g.drone_position()))
	for i in [1,2]: assert(g.mobs[i].life==500-g.BOMB_DAMAGE)
	assert(g.mobs[3].life==500 and g.bomb_cd>6.9)
	g.update_drone(0.4)
	assert(is_equal_approx(target.life,hp-g.BOMB_DAMAGE-damage))
	g.start()
	assert(not g.drone_flight and g.bomb_flash==0 and g.drone_return==0)
	for id in 5:
		g.start()
		var base=g.weapon_damage(id,1)
		var interval=g.weapon_interval(id,g.attack_pace(),1)
		for w in [1,9,20]:
			g.wave=w
			g.level=3*w
			g.begin_wave()
			assert(g.weapon_damage(id,1)==base)
			assert(g.weapon_interval(id,g.attack_pace(),1)==interval)
		assert(g.weapon_damage(id,2)>base and g.weapon_interval(id,g.attack_pace(),2)<interval)
	g.start()
	g.wave=18
	assert(is_equal_approx(g.brute_chance(),0.085))
	for i in 3:
		assert(g.can_spawn_brute())
		g.spawn(4)
	assert(not g.can_spawn_brute())
	g.mobs.pop_back()
	g.left=4
	assert(not g.can_spawn_brute())
	g.start()
	assert(g.DIVE_SPEED==780 and is_equal_approx(g.DIVE_TIME*g.DIVE_SPEED,117.0))
	assert(g.HOVER==0.34 and g.DIVE_TIME*g.DIVE_SPEED>96.9 and g.HOVER<0.61)
	var f=g.fields
	for entry in [[5,1,2,"press"],[10,1,3,"gate"],[15,1,4,"tide"],[20,1,1,"half"],[20,2,2,"split"],[20,2,5,"tide"]]:
		g.start()
		g.wave=entry[0]
		g.spawn(3)
		var boss=g.mobs[0]
		boss.p=g.pos+Vector2.RIGHT*225
		boss.phase=entry[1]
		boss.pattern=entry[2]
		boss.cd=1.0
		g.boss_tick(boss,0.1,100)
		assert(boss.attack==entry[3] and f.kind==entry[3] and not f.active)
		g.pos=f.opening
		g.boss_tick(boss,boss.cd+0.01,100)
		assert(f.active and g.hp==100)
		for i in 45: f.update(g,0.05,g.pos)
		assert(g.hp==100 and f.kind=="")
		for x in [30,385,720,1410]:
			for y in range(88,763,13):
				g.pos=Vector2(x,y)
				var duration=f.prepare(g,entry[3])
				assert(not f.contains(f.opening))
				assert(g.pos.distance_to(f.opening)<duration*190)
				assert(f.opening.x>=30 and f.opening.x<=1410 and f.opening.y>=88 and f.opening.y<=762)
		g.pos=Vector2(720,420)
		f.prepare(g,entry[3])
		g.safe=0
		f.release(g)
		if f.kind=="gate":
			var before_wall=Vector2(f.opening.x-26,200)
			g.pos=Vector2(f.opening.x,200)
			f.update(g,0.02,before_wall)
			assert(g.pos.x<f.opening.x-23)
			g.pos=f.opening
			f.update(g,0.02,before_wall)
			assert(g.pos==f.opening)
		else:
			if f.kind=="tide":
				for i in 40:
					g.safe=0
					f.update(g,0.05,g.pos)
				assert(is_equal_approx(g.hp,100-g.boss_damage(18)))
			else: assert(g.hp<100)
		g.hit(boss,999999)
		if g.mobs.has(boss):
			g.boss_tick(boss,0.01,100)
			assert(boss.phase==2)
			g.hit(boss,999999)
		assert(f.kind=="")
	print("0.8.4 OK")
	quit()
