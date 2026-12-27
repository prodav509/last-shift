extends SceneTree
func _initialize(): call_deferred("check")
func press(g,key):
	var e=InputEventKey.new(); e.physical_keycode=key; e.pressed=true; g._input(e)
func dummy(g,at):
	var m={"p":at,"kind":0,"life":100.0,"max":100.0,"flash":0.0,"cd":2.5,"aim":at}
	g.mobs.append(m); return m
func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	var w=g.workshop
	# 1. Примерка: закрытая деталь видна в модели, но не открыта и не даёт бонусов.
	for id in 3:
		w.owned[id]=0; w.active[id]=0
	g.hero=0; g.open_workshop(); w.cursor=2
	assert(w.owned[0]==0 and w.active[0]==0 and w.preview_part==-1)
	var base_rate=w.rate(0); var base_damage=w.damage(0)
	press(g,KEY_F)
	assert(w.preview_part==2)
	assert(w.visual_installed(0,2) and not w.installed(0,2))
	assert(w.owned[0]==0 and w.active[0]==0 and w.rate(0)==base_rate and w.damage(0)==base_damage)
	g.queue_redraw(); await process_frame
	w.preview_gun=0; w.preview_part=3
	assert(w.visual_mask(0)==(1<<3) and w.active[0]==0)
	g.mode="menu"
	g.start()
	assert(w.preview_part==-1 and w.preview_gun==-1)
	w.owned[0]|=1; w.active[0]|=1; g.hero=0
	g.start()
	# 2. Лимит 20 и отсутствие максимальных предметов в предложениях.
	assert(g.MAX_LEVEL==20 and g.COMBAT_ITEMS==[1,2,4,g.SHIELD,10,11,12])
	g.start(); g.left=0; g.mobs.clear(); g.note_time=0.0
	g.gear[6]=19
	assert(g.can_offer_item(6) and g.add_item_rank(6,3)==1 and g.gear[6]==20)
	assert(not g.can_offer_item(6) and g.add_item_rank(6,1)==0 and g.gear[6]==20)
	g.rail_level=1
	seed(808)
	for i in 120:
		for c in g.roll_choices(0.5): assert(c!=6 and g.can_offer_item(c))
	for c in g.roll_choices(0.005): assert(c<g.CHOICE_WEAPON or (c-g.CHOICE_WEAPON) in [3,4])
	# Несколько ящиков не поднимают уровень выше 20.
	for i in 40:
		g.coins=g.price(); g.boxes=[g.pos]; g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(2)
		assert(g.gear[6]<=20)
	assert(g.gear[6]==20)
	# 3. Категории: первые четыре боевых предмета занимают слоты, пятый новый недоступен по правилу лимита.
	g.start()
	for idx in [1,2,4,g.SHIELD]: g.gear[idx]=0
	assert(g.combat_count()==0)
	for idx in g.COMBAT_ITEMS.slice(0,4): assert(g.add_item_rank(idx,1)==1)
	assert(g.combat_count()==4 and g.COMBAT_ITEMS.size()==7)
	for idx in g.COMBAT_ITEMS: assert(g.can_offer_item(idx)==(g.gear[idx]>0))
	for idx in [10,11,12]: assert(g.add_item_rank(idx,1)==0)
	# 4. Инвентарь: базовый, текущий и суммарный прирост.
	g.start(); g.gear[6]=10; g.perks.clear()
	var rows=g.item_stat_rows(6)
	assert(rows[0]["label"]=="Скорость движения" and is_equal_approx(rows[0]["base"],10.0) and is_equal_approx(rows[0]["current"],100.0) and is_equal_approx(rows[0]["gain"],90.0))
	assert(g.stat_text(rows[0]["base"],rows[0]["unit"])=="+10 px/с" and g.stat_text(rows[0]["current"],rows[0]["unit"])=="+100 px/с")
	g.gear[g.SHIELD]=5; g.perks["plating"]=2; g.perks["ward"]=1; g.perks["recharge"]=2
	var sr=g.item_stat_rows(g.SHIELD)
	assert(sr[1]["current"]==10 and sr[2]["current"]==4)
	assert(sr.size()==3 and is_equal_approx(sr[0]["base"],8.0) and is_equal_approx(sr[0]["current"],g.shield_max()) and sr[0]["gain"]>0)
	g.inventory_open=true; g.inventory_cursor=6; g.queue_redraw(); await process_frame
	g.inventory_cursor=g.SHIELD; g.queue_redraw(); await process_frame
	g.inventory_open=false
	# 5. Щит: в начале волны не полный, после урона пауза, затем плавное восстановление.
	assert(g.SHIELD_RECHARGE_DELAY==5.0 and g.SHIELD_REFILL_TIME==25.0)
	g.start(); g.level_choices=[g.SHIELD,0,1]; g.offers=[["plating"],[],[]]; g.choose_item(0)
	assert(g.shield==11 and g.shield_max()==11)
	g.hurt(6); assert(g.shield==5 and g.safe>0)
	g.safe=0; g.hurt(9); assert(g.shield==0 and g.hp==g.cap-4 and g.shield_delay==g.SHIELD_RECHARGE_DELAY)
	g.left=0; g.mobs.clear(); g.drops.clear(); g.rest=999.0
	g.tick(4.8,Vector2.ZERO); assert(g.shield==0 and g.shield_delay>0.0)
	g.tick(0.3,Vector2.ZERO); assert(g.shield==0 and g.shield_delay==0)
	g.tick(0.5,Vector2.ZERO); assert(g.shield>0 and g.shield<g.shield_max())
	g.hurt(1); assert(g.shield_delay==g.SHIELD_RECHARGE_DELAY)
	var before=g.shield
	g.tick(1.0,Vector2.ZERO); assert(g.shield==before)
	for i in 70: g.tick(0.5,Vector2.ZERO)
	assert(g.shield==g.shield_max())
	g.begin_wave(); assert(g.shield==g.shield_max())
	# 6. Громила: меньше и слабее, доля ниже; дальняя атака с упреждением, затем фиксируется и уклониема.
	assert(g.BRUTE_BASE_HP==126.0)
	g.start(); g.wave=11; g.spawn(4); assert(is_equal_approx(g.mobs.back().life,g.BRUTE_BASE_HP*g.wave_health_scale(11)))
	assert(is_equal_approx(g.brute_chance(),0.05))
	g.wave=20; assert(is_equal_approx(g.brute_chance(),0.095) and g.brute_chance()<0.24)
	g.wave=10; assert(g.brute_chance()==0.0)
	# Дальний удар по движущейся влево цели: точка впереди, после фиксации не следует за разворотом.
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=11; g.spawn(4)
	var brute=g.mobs[0]; brute.p=g.pos+Vector2(260,0); brute.cd=g.BRUTE_FIRST
	for i in 100:
		g.tick(0.05,Vector2.LEFT)
		if brute["batk"]!="": break
	assert(brute["batk"]=="far" and brute.aim.x<g.pos.x-100.0 and brute.aim.x>g.pos.x-220.0)
	var locked=brute.aim
	var hp_locked=g.hp
	for i in 30:
		g.tick(0.05,Vector2.RIGHT)
	var center=locked
	assert(g.bursts.size()>=1 and center.distance_to(g.bursts[0]["p"])<0.01)
	assert(g.hp==hp_locked)
	# Ближний размах: выбирается вблизи, бьёт по сектору, сзади безопасно.
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=11; g.spawn(4)
	brute=g.mobs[0]; brute.p=g.pos+Vector2(80,0); brute.cd=g.BRUTE_WINDUP+0.01
	g.tick(0.05,Vector2.ZERO)
	assert(brute["batk"]=="near" and brute["bdir"]==Vector2.LEFT)
	for i in 30: g.tick(0.05,Vector2.ZERO)
	assert(g.bursts.size()==1 and g.bursts[0].has("sweep") and is_equal_approx(g.hp,g.cap-g.BRUTE_SWEEP_DAMAGE) and brute["batk"]=="")
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=11; g.spawn(4)
	brute=g.mobs[0]; brute.p=g.pos+Vector2(80,0); brute.cd=g.BRUTE_WINDUP+0.01
	g.tick(0.05,Vector2.ZERO); assert(brute["batk"]=="near")
	g.pos=brute.p+Vector2(80,0); g.update_camera(); var dodge_hp=g.hp
	for i in 30: g.tick(0.05,Vector2.ZERO)
	assert(g.hp==dodge_hp and g.bursts.size()==1 and g.bursts[0].has("sweep"))
	# 7. Босс-ящики: отдельные таблицы, веса, бесплатность, сохранность цены.
	var all_ids={}
	for bw in g.BOSS_WAVES:
		var table=g.BOSS_REWARD_TABLES[bw]
		assert(table.size()>=3)
		assert(not g.BOSS_REWARD_INFO.has(table[0]))
		for id in table.slice(1):
			assert(not all_ids.has(id) and g.BOSS_REWARD_INFO.has(id) and not g.LOOT.has(id))
			all_ids[id]=true
		assert(g.roll_boss_reward(bw,0.0)==table[0] and g.roll_boss_reward(bw,0.599)==table[0])
		assert(g.roll_boss_reward(bw,0.6)==table[1] and g.roll_boss_reward(bw,0.899)==table[1])
		assert(g.roll_boss_reward(bw,0.9)==table[2] and g.roll_boss_reward(bw,1.0)==table[2])
	assert(g.BOSS_REWARD_TABLES[10][2]==g.BACKPACK_ID and g.BOSS_REWARD_INFO[g.BACKPACK_ID]["rarity"]=="ЭПИЧЕСКИЙ")
	var bp_hits=0
	for i in 10000:
		if g.roll_boss_reward(10,randf())==g.BACKPACK_ID: bp_hits+=1
	assert(bp_hits>850 and bp_hits<1150)
	g.start(); g.left=0; g.mobs.clear(); g.drops.clear(); g.gun=999.0; g.wave=10; g.spawn(3)
	var boss=g.mobs[0]; var chest_center=g.pos.distance_to(boss.p); g.hit(boss,1000000000.0)
	assert(g.boss_chests.size()==1 and g.boss_chests[0]["wave"]==10)
	var coins_before=g.coins; var opened_before=g.opened; var price_before=g.price(); var normal_boxes=g.boxes.size()
	for i in 3: g.tick(0.05,Vector2.ZERO)
	assert(g.wave==10 and g.boss_chests.size()==1)
	g.pos=g.boss_chests[0]["p"]; g.update_camera()
	var chest=g.nearby_boss_chest(); assert(chest!=null)
	g.open_boss_chest(chest)
	assert(g.boss_chests.is_empty() and g.coins==coins_before and g.opened==opened_before and g.price()==price_before and g.boxes.size()==normal_boxes)
	# 8. Рюкзак: отдельный слот, не меняет оружие, автоатака независима.
	g.start(); g.left=0; g.mobs.clear(); g.drops.clear(); g.gun=999.0
	var guns_before=g.weapons.duplicate(); g.grant_boss_reward(g.BACKPACK_ID)
	assert(g.back_item==g.BACKPACK_ID and g.weapons==guns_before and g.gear.has(0))
	g.queue_redraw(); await process_frame
	g.weapons=[-1,-1]; g.backpack_cd=0.0
	var victim=dummy(g,g.pos+Vector2(120,0))
	g.combat(0.01)
	assert(g.shots.size()==1 and g.shots[0].has("backpack") and is_equal_approx(g.shots[0]["damage"],g.BACKPACK_DAMAGE+g.BACKPACK_LEVEL_DAMAGE*g.level))
	var shot_damage=g.shots[0]["damage"]
	for i in 20:
		g.tick(0.03,Vector2.ZERO)
		if victim.life<100.0: break
	assert(is_equal_approx(victim.life,100.0-shot_damage) and victim.life<100.0)
	g.mode="run"; g.pos=g.pos+Vector2(0,120); g.update_camera()
	for facing_vec in [Vector2.DOWN,Vector2.UP,Vector2.LEFT,Vector2.RIGHT]:
		g.upper_facing=facing_vec; g.queue_redraw(); await process_frame
	g.start()
	assert(g.back_item=="" and g.boss_chests.is_empty())
	print("0.8 OK")
	quit(0)
