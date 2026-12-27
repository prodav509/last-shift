extends SceneTree

var g

func _initialize():
	call_deferred("check")

func quiet(hero=0):
	g.hero=hero
	g.record=180
	g.boss10=true
	g.start()
	g.left=0
	g.boxes.clear()
	g.weapons=[-1,-1]
	g.rest=100

func target(kind,distance):
	g.spawn(kind)
	var m=g.mobs.back()
	m.p=g.pos+Vector2(distance,0)
	m.life=10000
	m.max=m.life
	m.armor=0.0
	return m

# Сравниваем равные по уровню комплекты на одной и той же группе и одиночной цели.
func compare_builds():
	for w in [4,18]:
		for ids in [[2,4,10,11],[1,2,9,10],[1,9,11,12]]:
			for count in [1,12]:
				quiet()
				g.wave=w
				g.weapons=[0,-1]
				g.ranks[0]=2 if w==4 else 8
				for id in ids: g.add_item_rank(id,2 if w==4 else 9)
				seed(90+w)
				for i in count:
					g.spawn(0)
					var m=g.mobs.back()
					m.p=g.pos+Vector2.RIGHT.rotated(TAU*i/count)*(45+7*i)
					m.life=100000.0
					m.max=m.life
				for frame in 300: g.combat(1.0/60)
				var damage=0.0
				for m in g.mobs: damage+=m.max-m.life
				assert(damage>0)
				print("wave ",w," gear ",ids," targets ",count," damage in 5s ",roundi(damage)," shield ",g.shield)

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://isolated09.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	seed(839)
	for hero in 3:
		quiet(hero)
		assert(g.hp==100 and g.cap==100)
		assert(is_equal_approx(g.pickup_radius(),94.38 if hero==0 else 85.8))
		var m=target(0,0)
		g.tick(0.01,Vector2.ZERO)
		assert(is_equal_approx(100-g.hp,g.mob_contact_damage(0)*(0.9 if hero==1 else 1.0)))
		g.promote(m)
		assert(m.life>10000)
		g.hit(m,20000)
		assert(g.drops[0][1]==2 and is_equal_approx(g.drops[1][2],g.enemy_xp(0)*(2.3 if hero==2 else 2)))
		for gun in [hero,3,4]:
			g.weapons=[gun,-1]
			g.ranks[gun]=19
			g.offer_weapon(gun)
			g.resolve_weapon(0)
			assert(g.ranks[gun]==20 and not g.can_roll_weapon(gun))
			for roll in [0.0,0.02,0.12]:
				assert(not g.roll_choices(roll).has(g.CHOICE_WEAPON+gun))
	quiet(2)
	var close_target=target(0,5)
	g.weapons=[2,-1]
	assert(g.fire_rifle(1))
	var bullet=g.shots[0]
	bullet.p+=bullet.v*0.05
	assert(g.shot_victim(bullet,0.05)==close_target)
	quiet(1)
	g.wave=5
	var boss=target(3,g.SHOTGUN_RANGE+15)
	assert(g.fire_shotgun(1) and boss.life<10000)
	for id in [3,4]:
		var art=g.weapon_art.texture(id,0).get_image()
		assert(art.get_used_rect().size.x>70 and art.get_used_rect().size.y>24)
		assert(g.weapon_art.held_texture(id,0).get_image().get_used_rect().has_area())
	assert(g.weapon_art.texture(3,0)!=g.weapon_art.texture(3,24))
	for bw in g.BOSS_WAVES:
		quiet()
		g.wave=bw
		g.accident_planned_wave=bw
		g.begin_wave()
		assert(g.intro==g.INTRO_SECONDS and g.ARRIVAL>=2 and g.ARRIVAL<=3 and g.mobs[0].kind==3)
		var count=g.left
		g._process(g.INTRO_SECONDS)
		assert(g.left==count and g.intro==0)
		assert(g.roll_boss_rewards(bw,0.29,1)==[g.BOSS_REWARD_TABLES[bw][1]])
		assert(g.roll_boss_rewards(bw,1,0.09)==[g.BOSS_REWARD_TABLES[bw][2]])
	quiet()
	for i in [1,2,4,9,0,3,5,6]:
		assert(g.add_item_rank(i,20)==20)
	assert(g.item_pool().is_empty() and g.combat_count()==4)
	for i in [10,11,12]: assert(not g.can_offer_item(i))
	var failed=false
	var success=false
	g.weapons=[0,-1]
	g.boxes=[g.pos]
	g.coins=100
	for s in 100:
		seed(s)
		if randf()>=0.2:
			seed(s)
			break
	for i in 200:
		var price=g.price()
		var wallet=g.coins
		var before=g.opened
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.boxes.is_empty():
			assert(g.price()==price+8 and g.opened==before+1 and g.coins==wallet-price)
			success=true
			break
		failed=true
		assert(g.price()==price and g.opened==before and g.coins==wallet)
	assert(success and failed and g.money(g.coins)=="93",str([success,failed,g.money(g.coins)]))
	quiet()
	assert(g.ui.entries(g).is_empty())
	for i in [10,11,12,2]: assert(g.add_item_rank(i,1)==1)
	assert(g.ui.entries(g).size()==4 and not g.can_offer_item(4))
	assert(g.add_item_rank(5,1)==1)
	g.inventory_open=true
	g.ui.click(g,g.ui.category(1).get_center())
	assert(g.ui.entries(g)==[5])
	g.ui.click(g,g.ui.SYNC.get_center())
	assert(g.inventory_synergy_open)
	g.ui.click(g,g.ui.CLOSE.get_center())
	assert(not g.inventory_open)
	var victim=target(0,115)
	g.kit.tick(g,0.01)
	assert(is_equal_approx(10000-victim.life,g.kit.pulse_damage(g)+g.kit.acid(g)))
	var hp=victim.life
	g.kit.tick(g,0.5)
	assert(is_equal_approx(hp-victim.life,g.kit.acid(g)))
	g.grant_boss_reward("plate")
	g.grant_boss_reward("plate")
	assert(g.cap==120 and g.hp==120)
	g.grant_boss_reward("boots")
	g.grant_boss_reward("sphere")
	assert(g.combat_count()==4)
	hp=victim.life
	g.hurt(10,victim)
	assert(is_equal_approx(hp-victim.life,3.1) and g.kit.boots==3 and g.hp==110)
	g.safe=0
	for i in 2:
		g.bullets.append({"p":g.pos,"v":Vector2.ZERO,"life":1,"damage":12})
		g.tick(0.01,Vector2.ZERO)
		assert(g.hp==110-i*12)
	assert(g.kit.sphere_cd>19)
	g.kit.tick(g,20)
	assert(g.kit.sphere_cd==0 and g.kit.boots_cd==0)
	quiet()
	assert(g.boss_trophies.is_empty() and g.cap==100)
	g.add_item_rank(2,10)
	for i in 12: target(0,35+i*6)
	for i in 100: assert("links" not in g.roll_bonus(2))
	g.combat(0.01)
	assert(g.coil_targets()==10 and g.mobs.filter(func(m): return m.life<10000).size()==10)
	quiet()
	g.add_item_rank(4,5)
	g.add_item_rank(6,5)
	g.perks={"blade":3,"spin":2}
	var saw_target=target(0,42)
	for i in 1000: g.combat(0.01)
	var actual=(10000-saw_target.life)/10
	assert(absf(actual-g.item_stat_rows(4)[1].current)<g.saw_damage()/10+0.001)
	g.add_item_rank(0,5)
	g.add_item_rank(3,5)
	assert(g.synergy_notice.id=="whirl" and g.synergy_queue.size()==1)
	g.update_synergy(4)
	assert(g.synergy_notice.id=="collect")
	var old_pos=g.pos
	g.pos=g.cam+g.loot_card_rect().get_center()/g.ZOOM
	assert(g.ui.blocked(g,g.loot_card_rect()))
	g.pos=old_pos
	assert(g.elite_chance()==0)
	g.wave=3
	var initial=g.elite_chance()
	g.wave=19
	assert(g.elite_chance()>initial and g.mob_speed(0)<=205 and g.mob_speed(1)<=226)
	for w in [4,11,19]:
		quiet()
		g.wave=w
		g.accident_planned_wave=w
		g.begin_wave()
		g.update_accident(3)
		var dmg=g.energy_damage()
		for i in 5:
			assert(is_equal_approx(g.energy_damage(),dmg*(1+i*0.05)))
			g.hit(g.mobs[0],100000)
			g.update_accident(0.5)
			assert(is_equal_approx(g.spirit_light,i*0.2+0.1))
			g.update_accident(0.5)
			assert(is_equal_approx(g.spirit_light,(i+1)*0.2))
		assert(g.accident_stage==3)
		var chest=g.accident_chest
		var coins=g.coins
		g.open_accident_chest(chest)
		g.open_accident_chest(chest)
		assert(g.loot_current.rarity in ["РЕДКИЙ","ЭПИЧЕСКИЙ"] and g.loot_feed.size()==(2 if w==19 else 1))
		assert(g.coins==coins and g.opened==0)
		assert(is_equal_approx(g.accident_epic_chance(),{4:0.0,11:0.1,19:0.5}[w]))
	compare_builds()
	g.test_mode=false
	g.profile=ConfigFile.new()
	g.reactor=false
	g.grant_boss_reward("reactor")
	g.kills=27
	g.record=50
	g.leave_to_menu()
	var config=ConfigFile.new()
	assert(config.load(g.save_path)==OK and config.get_value("stats","reactor"))
	assert(config.get_value("stats","last_kills")==27 and config.get_value("stats","kills")==77)
	g.queue_free()
	await create_timer(0.3).timeout
	print("0.9 OK")
	quit()
