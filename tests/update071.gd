extends SceneTree

func _initialize():
	call_deferred("check")

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	var w=g.workshop
	g.hero=2
	g.boss10=false
	g.wave=12
	w.gun=2
	w.unlock(g,0,"test")
	for i in 200: w.box_reward(g)
	assert(w.owned[2]==0)
	# Полученная в старой версии деталь остаётся в профиле, но её нельзя ставить раньше времени.
	w.owned[2]=1
	w.toggle(g)
	assert(w.active[2]==0)
	g.boss10=true
	w.toggle(g)
	assert(w.active[2]==1)
	g.hero=0
	g.start()
	for i in 200: w.box_reward(g)
	assert(w.owned[0]==0)
	g.wave=5
	g.spawn(3)
	g.hit(g.mobs.back(),99999)
	assert(w.owned[0]==0)
	for id in [3,4]:
		for slot in [0,1]:
			g.start()
			g.offer_weapon(id)
			if slot==0:
				g.offer_weapon(7-id)
				g.resolve_weapon(0)
				g.weapons.reverse()
			var slots=g.weapons.duplicate()
			g.level_choices=[g.CHOICE_WEAPON+id,0,1]
			g.offers=[[],[],[]]
			g.choose_item(0)
			assert(g.pending_weapon==-1 and g.weapons==slots and g.weapons[slot]==id)
			assert(g.ranks[id]==2 and g.upgrades==1 and g.level_choices.is_empty())
			if id==3: assert(g.rail_level==2)
	g.start()
	g.level_choices=[g.SHIELD,0,1]
	g.offers=[["plating","recharge"],[],[]]
	g.choose_item(0)
	assert(g.shield==11 and g.shield_max()==11)
	g.hurt(6)
	assert(g.hp==g.cap and g.shield==5)
	g.safe=0
	g.hurt(9)
	assert(g.hp==g.cap-4 and g.shield==0)
	g.kills=19
	g.spawn(0)
	g.hit(g.mobs.back(),10000)
	assert(g.shield==2)
	g.begin_wave()
	assert(g.shield==2 and g.hp==g.cap-4)
	# 0.8: Щит не сбрасывается на волне, ждёт после урона и восстанавливается постепенно.
	g.left=0
	g.mobs.clear()
	g.drops.clear()
	g.rest=999.0
	g.tick(4.8,Vector2.ZERO)
	assert(g.shield==2 and g.shield_delay>0.0)
	g.tick(0.3,Vector2.ZERO)
	assert(g.shield==2 and g.shield_delay==0.0)
	g.tick(0.5,Vector2.ZERO)
	assert(g.shield>2 and g.shield<11 and is_equal_approx(g.shield,2.0+11.0/g.SHIELD_REFILL_TIME*0.5))
	for i in 60: g.tick(0.5,Vector2.ZERO)
	assert(g.shield==11)
	g.start()
	assert(g.shield==0 and g.shield_max()==0)
	seed(71)
	for i in 100:
		g.coins=g.price()
		g.boxes=[g.pos]
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(2)
		if g.shield>0: break
	assert(g.shield>0 and g.shield==g.shield_max())
	for wave in [10,15,20]:
		for variant in 2:
			g.start()
			g.wave=wave
			g.spawn(3)
			var m=g.mobs.front()
			m.p=g.pos+Vector2.RIGHT*225
			m.pattern=2 if wave==10 else 3
			if wave==20: m.phase=1+variant
			m.cd=1.0
			g.boss_tick(m,0.1,100)
			assert(m.attack=={10:"lanes",15:"ring",20:"spiral"}[wave] and g.hp==g.cap)
			if variant and wave!=20: g.pos.x+=55 if wave==10 else 110
			g.boss_tick(m,0.91,100)
			if wave==20:
				assert(g.bullets.size()==8+4*variant)
				var v=g.bullets[0].v
				g.tick(0.03,Vector2.ZERO)
				assert(g.bullets[0].v!=v)
			else:
				assert((g.hp==g.cap)==bool(variant))
	print("0.7.1 OK")
	quit()
