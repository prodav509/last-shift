extends SceneTree
var g
func _initialize(): call_deferred("check")

func begin(w):
	g.start()
	g.wave=w
	g.begin_wave()
	g.intro=0
	g.note_time=0

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_094.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	seed(9401)
	var spread={}
	for id in g.STANDARD_POOL:
		var low=INF
		var high=0.0
		for i in 80:
			g.start()
			g.rail_level=1
			for n in 20:
				var rank=3 if i<40 else 1+i%3
				var offer=g.roll_offer(id,rank)
				assert(offer.size()==rank,str([id,n,offer]))
				var keys=[]
				for e in offer:
					assert(e.key not in keys and e.value>0 and e.value<=g.bonus_limit(e.key))
					assert(not g.bonus_text(e).is_empty())
					keys.append(e.key)
				g.give_item(id,rank,true,offer)
				assert(g.gear[id]==n+1)
				assert(g.saw_count()<=4 and g.saw_radius()<=100 and g.coil_targets()<=10 and g.kit.ratio(g)<=0.95)
			assert(not g.can_offer_item(id))
			assert(g.item_bonus_lines(id).size()<=7)
			var stat=[g.pickup_radius(),g.ice_radius(),g.item_stat_rows(2)[0].current,g.attack_pace(),g.item_stat_rows(4)[1].current,g.cap,g.item_stat_rows(6)[0].current,g.base_damage(3,1),0.0,g.bonus("recharge"),g.kit.pulse_radius(g),g.kit.acid(g),g.kit.cooldown(g),g.build.radius(g),g.build.power(g),g.build.reduction(g),g.build.distance(g)][id]
			low=minf(low,stat)
			high=maxf(high,stat)
		assert(high>low,str([id,high,low]))
		spread[id]=[low,high]
	print("24,000 rolls ",spread)
	for pair in g.SYNERGIES:
		g.start()
		for n in 5:
			g.give_item(pair.a,2,true)
			g.give_item(pair.b,3,true)
			assert(g.synergy_active(pair.id)==(n==4))
	g.start()
	var counts=[0,0,0,0]
	for i in 30000:
		var rewards=g.roll_boss_rewards(5,randf(),randf(),randf())
		for j in 3:
			if rewards.has(g.BOSS_REWARD_TABLES[5][j]): counts[j]+=1
		if rewards.size()==3: counts[3]+=1
	print("Reward counts ",counts)
	assert(abs(counts[0]-18000)<400 and abs(counts[1]-9000)<400 and abs(counts[2]-3000)<300 and counts[3]>400)
	g.hp=10
	g.grant_boss_reward("medbox")
	assert(g.hp==10 and g.events.interact(g) and g.hp==35 and not g.events.interact(g))
	g.add_item_rank(g.SHIELD,1)
	g.shield=0
	g.grant_boss_reward("battery")
	assert(g.events.interact(g) and g.hp==65 and g.shield==8 and g.boss_trophies.is_empty())
	var pace=g.attack_pace()
	g.grant_boss_reward("booster")
	g.grant_boss_reward("module")
	var p=g.pos
	g.move_hero(0.1,Vector2.RIGHT)
	assert(is_equal_approx(g.pos.x-p.x,19.95) and is_equal_approx(g.attack_pace(),pace*1.05))
	g.ui.tab=1
	assert(g.ui.entries(g)==["booster","module"])
	g.start()
	g.events.totem=g.pos
	assert(g.events.interact(g) and g.mobs.size()==3)
	for m in g.mobs.duplicate():
		assert(m.trial and m.elite)
		g.hit(m,100000)
	assert(g.events.remaining==0 and g.events.free.size()==1)
	g.pos=g.events.free.front()
	g.coins=0
	g.excluded=[0,3,5,6,g.CHOICE_WEAPON+g.hero,g.CHOICE_WEAPON+3,g.CHOICE_WEAPON+4]
	assert(g.events.interact(g) and g.events.free.is_empty() and g.opened==0 and g.price()==7 and g.crate_rank>0)
	g.choose_item(0)
	assert(g.combat_count()==1)
	for w in g.BOSS_WAVES:
		begin(w)
		var boss=g.mobs.front()
		assert(g.left==0 and g.mobs.size()==(4 if w==20 else 3) and g.events.totem==null)
		for unit in g.mobs.slice(1):
			for other in g.mobs:
				if unit!=other: assert(unit.p.distance_to(other.p)>90)
			assert(unit.birth>0)
			unit.birth=0
			g.hit(unit,1000000)
			assert(unit.life>0)
		if w==10:
			g.hit(boss,1000000)
			assert(boss.life==boss.max and boss.energy_shield==0)
			g.hit(boss,10)
			assert(boss.life==boss.max-10)
		if w==15:
			g.squad.portal(g,boss)
			var portal=g.mobs.back()
			assert(portal.role=="portal")
			portal.birth=0
			g.hit(portal,1000000)
			assert(not g.mobs.has(portal))
			g.squad.portal(g,boss)
			portal=g.mobs.back()
			portal.birth=0
			g.squad.tick(g,portal,portal.cd+0.01)
			assert(g.mobs.back().role=="wisp")
		if w==20:
			boss.life=boss.max*0.7
			for i in 10: g.squad.support(g,g.mobs[1],boss)
			assert(is_equal_approx(boss.life,boss.max*0.74))
			g.squad.support(g,g.mobs[2],boss)
			g.squad.support(g,g.mobs[3],boss)
			assert(boss.guard_time>0 and boss.boost_time>0)
			boss.route=[g.pos,g.pos,g.pos+Vector2.RIGHT*100]
			boss.attack="split"
			assert(g.squad.in_corridor(g,g.pos+Vector2.RIGHT*50,g.mobs[1]))
	g.start()
	g.record_damage("test",150)
	assert(g.events.total==150)
	g.events.tick(3.1)
	assert(g.events.total==0)
	print("0.9.4 OK")
	quit()
