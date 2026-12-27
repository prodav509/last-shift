extends SceneTree

var g

func _initialize():
	call_deferred("check")

func fresh():
	g.start()
	g.left=0
	g.mobs.clear()
	g.weapons=[-1,-1]
	g.rest=100

func click(r):
	var e=InputEventMouseButton.new()
	e.position=r.get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._input(e)

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_091.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	seed(91001)
	fresh()
	var counts=[0,0,0,0]
	for i in 30000:
		var id=g.STANDARD_POOL[i%g.STANDARD_POOL.size()]
		var rolled=g.roll_bonus(id,true)
		counts[rolled.size()]+=1
		for k in rolled:
			assert(g.ROLLS.has(k) and rolled.count(k)==1)
	print("Bonuses ",counts)
	assert(counts[0]==0 and abs(counts[1]-18000)<400 and abs(counts[2]-9000)<400 and abs(counts[3]-3000)<300)
	for id in g.STANDARD_POOL:
		fresh()
		g.rail_level=1
		g.give_item(id,3,true)
		assert(g.gear[id]==1 and g.item_color(id)==g.RARITY_EPIC)
		assert(g.loot_current.color==g.item_color(id))
		for key in g.loot_current["keys"]: assert(is_equal_approx(g.bonus(key.key)*g.ROLLS[key.key][2],float(key.value)))
		g.give_item(id,1,true)
		assert(g.rarities[id]==3)
	fresh()
	g.perks={"blade":3,"orbit":8,"saw_crit":20,"links":8,"slow":10}
	var triple=false
	for i in 500:
		var saw=g.roll_bonus(4,true)
		triple=triple or saw.size()==3
		assert(not "orbit" in saw and not "blade" in saw and not "saw_crit" in saw)
		assert(not "links" in g.roll_bonus(2,true) and not "slow" in g.roll_bonus(1,true))
	assert(triple)
	assert(g.saw_count()==4 and g.saw_radius()==100)
	g.add_item_rank(4,1)
	g.spawn(0)
	var m=g.mobs.back()
	m.p=g.pos+Vector2(98,0)
	var before=m.life
	g.combat(0.01)
	assert(m.life<before)
	fresh()
	g.pending_choices=2
	g.open_level_choice()
	for j in 3:
		var old=g.level_choices.duplicate()
		click(g.choice_action_rect(1))
		for id in old: assert(id not in g.level_choices)
		assert(g.rerolls==2-j)
	var kept=g.level_choices.duplicate()
	click(g.choice_action_rect(1))
	assert(kept==g.level_choices)
	for i in 3:
		var banned=g.level_choices[1]
		click(g.choice_action_rect(0))
		assert(g.excluding and g.bans==3-i)
		click(g.choice_rect(1))
		assert(g.bans==2-i and banned in g.excluded)
		for j in 50: assert(banned not in g.roll_choices())
	click(g.choice_action_rect(2))
	assert(g.pending_choices==0 and g.level_choices.size()>0)
	click(g.choice_action_rect(2))
	assert(g.upgrades==0 and g.level_choices.is_empty())
	fresh()
	assert(g.rerolls==3 and g.bans==3 and g.excluded.is_empty())
	for id in ["plate","boots","sphere",g.VEST_ID,g.DRONE_ID,g.BACKPACK_ID,g.CORE_ID,"reactor"]: g.grant_boss_reward(id)
	g.ui.tab=1
	assert(g.ui.entries(g)==["plate","boots","sphere"])
	g.ui.tab=2
	assert(g.ui.entries(g).size()==5 and not "plate" in g.ui.entries(g))
	assert(g.combat_count()==0)
	for w in g.BOSS_WAVES:
		fresh()
		g.wave=w
		g.begin_wave()
		assert(g.mobs[0].p==Vector2(g.WORLD_W,g.WORLD_H)/2)
		g._process(1.4)
		g.hurt(999)
		assert(g.hp==100 and g.intro>0 and g.intro<g.ARRIVAL)
		g._process(2.1)
		assert(g.intro==0 and g.music.current=="boss%d"%w)
	fresh()
	for id in [2,10,12]: g.add_item_rank(id,5)
	assert(g.synergy_active("overload") and g.synergy_active("return"))
	g.spawn(0)
	m=g.mobs.back()
	m.p=g.pos+Vector2(110,0)
	m.life=1000000
	g.kit.pulse_cd=1.5
	g.hurt(8,m)
	assert(is_equal_approx(g.kit.pulse_cd,0.7))
	var procs=0
	for i in 1000:
		g.kit.pulse_cd=0
		before=m.life
		g.kit.tick(g,0.05)
		if before-m.life>g.kit.pulse_damage(g)+1: procs+=1
	assert(procs>240 and procs<360)
	fresh()
	g.add_item_rank(1,5)
	g.add_item_rank(11,5)
	g.spawn(0)
	m=g.mobs.back()
	m.p=g.pos+Vector2(80,0)
	m.life=100
	g.kit.tick(g,0.01)
	assert(is_equal_approx(100-m.life,g.kit.acid(g)*1.4))
	g.wave=9
	g.accident_planned_wave=9
	g.begin_wave()
	g.update_accident(3)
	g.hp=5
	g.shield=4
	g.hurt(15,g.mobs[3],"bullet")
	assert(g.death_amount==11 and g.death_cause.contains("Призма") and g.wave_remaining==5)
	print("0.9.1 OK, overload ",procs,"/1000")
	g.queue_free()
	await create_timer(.3).timeout
	quit()
