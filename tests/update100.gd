extends SceneTree

var g

func _initialize():
	call_deferred("check")

func state():
	return [g.hp,g.cap,g.coins,g.level,g.xp,g.gear.duplicate(),g.ranks.duplicate(),g.weapons.duplicate(),g.kills,g.loadout.combat.duplicate(),g.rewards.spent]

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.test_mode=true
	g.save_path="user://unused_release100.cfg"
	root.add_child(g)
	g.set_process(false)
	seed(2026)
	g.start()
	assert(g.loadout.valid() and not g.build.keycard)
	g.grant_boss_reward("reactor")
	g.safe=0
	g.hurt(999)
	assert(g.hp==25 and g.rewards.spent)
	g.wave=20
	g.begin_wave()
	g.intro=0
	g.offer_weapon(4)
	g.coins=101
	g.safe=50
	for i in 400:
		for m in g.mobs.duplicate(): g.hit(m,10000000)
		if g.mobs.is_empty(): break
		g.tick(.05,Vector2.ZERO)
	assert(g.build.keycard and g.boss_chests.size()==1)
	print("Core OK")
	g.open_boss_chest(g.boss_chests.front())
	for i in 50:
		if g.events.battery_waiting():
			g.pos=g.events.ground.back().p
			g.events.interact(g)
		g.tick(.05,Vector2.ZERO)
		if g.junction: break
	assert(g.junction)
	g.branch(true)
	assert(g.overtime and g.wave==20 and g.left>0 and g.current_boss()==null)
	g.left=0
	g.tick(.05,Vector2.ZERO)
	assert(g.junction and g.completed_extra==1)
	var keep=state()
	g.branch(false)
	assert(state()==keep and g.wave==21 and not g.overtime and g.WORLD_W==1920)
	print("Travel OK")
	var arena=preload("res://arena.gd").new()
	arena.configure(true,[])
	for radius in [14,16,25]:
		var p=Vector2(115.0637,735.5446)
		var goal=Vector2(1778.516,372.4164)
		for step in 480:
			p=arena.slide(p,arena.steer(p,goal,radius)*6,radius)
			assert(not arena.obstacle(p,radius).has_area())
			if p.distance_to(goal)<60: break
		assert(p.distance_to(goal)<60)
	for i in 4:
		g.grant_boss_reward([g.VEST_ID,g.BACKPACK_ID,g.DRONE_ID,g.CORE_ID][i])
		var id=g.rewards.IDS[i]
		g.grant_boss_reward(id)
		assert(g.rewards.pending==id)
		g.rewards.equip(g,id)
	assert(g.rewards.chip and not g.rewards.core and not g.vest_owned and not g.drone_owned and g.back_item=="")
	g.wave=40
	g.begin_wave()
	g.intro=0
	for i in 90:
		var b=g.current_boss()
		if b==null: break
		g.hit(b,1e8)
		g.tick(.05,Vector2.ZERO)
	assert(g.boss_chests.size()==1 and g.terminal.shutdown>0)
	g.open_boss_chest(g.boss_chests.front())
	for i in 60:
		if g.events.battery_waiting():
			g.pos=g.events.ground.back().p
			g.events.interact(g)
		g.tick(.05,Vector2.ZERO)
		if g.junction: break
	assert(g.junction)
	g.branch(true)
	assert(g.wave==40 and g.overtime)
	var converted=false
	for i in 100:
		g.tick(.05,Vector2.ZERO)
		if g.mobs.any(func(m):return m.get("allied",0)>0): converted=true
	assert(converted)
	g.left=0
	g.mobs.clear()
	g.tick(.05,Vector2.ZERO)
	g.branch(false)
	assert(g.mode=="won")
	g.start()
	assert(g.wave==1 and not g.overtime and not g.build.keycard and not g.rewards.spent and not g.rewards.chip)
	print("Release 1.0 OK")
	quit()
