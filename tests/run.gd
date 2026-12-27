extends SceneTree
func _initialize():
	call_deferred("check")
func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)
func click(g,at):
	var e=InputEventMouseButton.new()
	e.button_index=1
	e.pressed=true
	e.position=at
	g._input(e)
func dummy(g,at,kind=0,life=100.0):
	var m={"p":at,"kind":kind,"life":life,"max":life,"flash":0.0,"cd":2.5,"aim":at}
	g.mobs.append(m)
	return m
func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"
	root.add_child(g)
	g.test_mode=true
	g.record=0
	g.boss10=false
	g.set_process(false)
	g.start()
	assert(not g.inventory_open and g.owned_items()==0)
	press(g,KEY_T)
	assert(g.inventory_open)
	var frozen_pos=g.pos
	var frozen_safe=g.safe
	g._process(0.5)
	assert(g.pos==frozen_pos and g.safe==frozen_safe and g.mobs.is_empty())
	g.queue_redraw()
	await process_frame
	press(g,KEY_ESCAPE)
	assert(not g.inventory_open and g.mode=="run")
	press(g,KEY_ESCAPE)
	assert(g.mode=="pause")
	press(g,KEY_T)
	assert(g.inventory_open and g.mode=="pause")
	press(g,KEY_T)
	assert(not g.inventory_open and g.mode=="pause")
	press(g,KEY_ESCAPE)
	assert(g.mode=="run")
	press(g,KEY_Q)
	assert(g.mode=="run")
	press(g,KEY_ESCAPE)
	assert(g.mode=="pause")
	g.queue_redraw()
	await process_frame
	click(g,Vector2(354,349))
	assert(g.mode=="run")
	press(g,KEY_ESCAPE)
	g.kills=4
	g.wave=7
	press(g,KEY_Q)
	assert(g.mode=="menu" and not g.inventory_open and g.record==4)
	assert(g.boxes.is_empty() and g.mobs.is_empty() and g.drops.is_empty() and g.effects.is_empty())
	g.record=0
	g.start()
	assert(g.mode=="run" and g.wave==1 and g.kills==0 and not g.inventory_open)
	press(g,KEY_T)
	assert(g.inventory_open)
	g.kills=3
	press(g,KEY_Q)
	assert(g.mode=="menu" and not g.inventory_open and g.record==3)
	g.record=0
	g.start()
	press(g,KEY_ESCAPE)
	g.kills=2
	click(g,Vector2(606,349))
	assert(g.mode=="menu" and g.record==2)
	g.record=0
	g.start()
	assert(g.mode=="run" and g.kills==0 and g.wave==1)
	seed(1234)
	g.pos=g.boxes[0]
	g.buy()
	if g.crate_rank>0: g.choose_item(0)
	assert(g.coins==0 and g.boxes.size()==3)
	assert(g.opened==1 and (g.owned_items()==1 or g.weapons[1]>=0 or g.pending_weapon>=0))
	if g.pending_weapon>=0: g.resolve_weapon(2)
	g.inventory_open=true
	g.queue_redraw()
	await process_frame
	g.inventory_open=false
	g.hurt(999)
	assert(g.mode=="dead" and not g.inventory_open)
	g.start()
	assert(not g.inventory_open and g.owned_items()==0)
	# Цена ящика 0.6.2: целая, 7 монет в начале забега и +8 после каждого открытия.
	g.start()
	assert(g.price()==7 and typeof(g.price())==TYPE_INT and g.money(g.price())=="7")
	g.left=0
	g.mobs.clear()
	g.drops.clear()
	g.coins=6
	g.boxes=[g.pos]
	g.buy()
	if g.crate_rank>0: g.choose_item(0)
	assert(g.opened==0 and g.price()==7 and g.boxes.size()==1 and g.coins==6)
	g.coins=1000
	var prices=[7,15,23,31,39,47,55]
	for i in prices.size():
		g.boxes=[g.pos]
		var before_coins=g.coins
		assert(g.price()==prices[i] and typeof(g.price())==TYPE_INT and g.money(g.price())==str(prices[i]))
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		assert(g.opened==i+1 and g.coins==before_coins-prices[i])
		if g.pending_weapon>=0: g.resolve_weapon(2)
		for row in g.boxes: assert(g.money(g.price())==str(g.price()) and not g.money(g.price()).contains(","))
	assert(g.price()==63)
	g.start()
	assert(g.price()==7 and g.opened==0 and g.coins==7)
	# Уведомления о луте: верхняя очередь, данные карточки, плавный показ около трёх секунд.
	var found_item=false
	for trial_seed in range(1,40):
		g.start()
		g.left=0
		g.mobs.clear()
		g.note_time=0.0
		g.coins=1000
		g.pos=g.boxes[0]
		seed(trial_seed)
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(g.weapons.find(g.pending_weapon))
		if not g.loot_current.is_empty() and g.loot_current["type"]=="item":
			found_item=true
			break
	assert(found_item and g.note_time==0.0)
	var card=g.loot_current.duplicate()
	var item_rank=int(g.gear[card["id"]])
	assert(card["name"]==g.LOOT[card["id"]] and card["color"]==[g.WHITE,g.WHITE,g.BLUE,g.RARITY_EPIC][card["keys"].size()])
	assert(card["rarity"] in ["ОБЫЧНЫЙ","РЕДКИЙ","ЭПИЧЕСКИЙ"] and card["badge"]=="Ур. %d"%item_rank)
	assert(card["bonus"].begins_with("+") and card["bonus"].length()>5)
	assert(is_equal_approx(g.LOOT_SHOW_TIME,3.0) and g.loot_feed.is_empty() and g.loot_elapsed==0.0)
	g.update_loot(0.12)
	assert(is_equal_approx(g.loot_alpha(),0.5))
	g.update_loot(0.12)
	assert(is_equal_approx(g.loot_alpha(),1.0))
	g.queue_redraw()
	await process_frame
	var fixed_notice=Rect2(g.LOOT_CARD_X,g.LOOT_CARD_Y,g.LOOT_CARD_W,g.LOOT_CARD_H+17*card["keys"].size())
	assert(g.loot_card_rect()==fixed_notice and g.loot_card_rect().position.y==g.MODULE_NOTICE.position.y and not g.loot_card_rect().intersects(g.MODULE_NOTICE))
	g.pos=Vector2(g.WORLD_W/2.0,100.0)
	g.update_camera()
	assert(g.loot_card_rect()==fixed_notice)
	g.mobs=[{"kind":3,"p":g.cam+Vector2(480.0/g.ZOOM,150.0/g.ZOOM)}]
	assert(g.loot_card_rect()==fixed_notice)
	g.mobs.clear()
	g.pos=Vector2(g.WORLD_W/2.0,g.WORLD_H/2.0)
	g.update_camera()
	assert(g.loot_card_rect()==fixed_notice)
	var second=card.duplicate()
	second["name"]="Вторая находка"
	g.enqueue_loot(second)
	assert(g.loot_current["name"]==card["name"] and g.loot_feed.size()==1)
	g.update_loot(g.loot_duration()-0.6)
	assert(g.loot_alpha()>0.0 and g.loot_alpha()<1.0 and g.loot_current["name"]==card["name"])
	g.queue_redraw()
	await process_frame
	g.update_loot(0.4)
	assert(g.loot_current["name"]=="Вторая находка" and g.loot_feed.is_empty() and g.loot_elapsed==0.0)
	g.update_loot(0.24)
	assert(is_equal_approx(g.loot_alpha(),1.0))
	g.update_loot(g.loot_duration())
	assert(g.loot_current.is_empty() and g.loot_alpha()==0.0 and g.note_time==0.0)
	# У карточки оружия свой значок, редкость и изменение характеристик; все девять предметов дают текст бонусов.
	var found_weapon=false
	for trial_seed in range(1,80):
		g.start()
		g.left=0
		g.mobs.clear()
		g.note_time=0.0
		g.coins=1000
		g.pos=g.boxes[0]
		seed(trial_seed)
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(g.weapons.find(g.pending_weapon))
		if not g.loot_current.is_empty() and g.loot_current["type"]=="weapon":
			found_weapon=true
			break
	assert(found_weapon and g.loot_current["name"]==g.WEAPONS[g.loot_current["id"]])
	assert(g.loot_current["bonus"].contains("Урон") and g.loot_current["badge"].begins_with("Ур."))
	g.queue_redraw()
	await process_frame
	g.start()
	for item in g.LOOT.size():
		g.gear[item]+=1
		var text=g.loot_item_bonus(item,1)
		assert(text.begins_with("+") and text.length()>5)
	g.start()
	# Опыт 0.6.2: отдельно от монет, слабее у обычных мобов, сильнее у опасных и растёт с волной.
	var old_xp=[1.0,1.0,2.0,8.0,4.0]
	var new_xp=[0.75,0.80,1.60,8.00,3.00]
	for kind in 5:
		assert(is_equal_approx(g.enemy_xp(kind,1),new_xp[kind]))
		if kind!=3:
			var reduction=1.0-g.enemy_xp(kind,1)/old_xp[kind]
			assert(reduction>=0.195 and reduction<=0.255)
		assert(g.enemy_xp(kind,10)>g.enemy_xp(kind,1) and g.enemy_xp(kind,20)>g.enemy_xp(kind,10))
		assert(is_equal_approx(g.enemy_xp(kind,10)/g.enemy_xp(kind,1),g.xp_wave_scale(10)))
		assert(is_equal_approx(g.enemy_xp(kind,20)/g.enemy_xp(kind,10),g.xp_wave_scale(20)/g.xp_wave_scale(10)))
	assert(g.enemy_xp(0,1)<g.enemy_xp(1,1) and g.enemy_xp(1,1)<g.enemy_xp(2,1) and g.enemy_xp(2,1)<g.enemy_xp(4,1) and g.enemy_xp(4,1)<g.enemy_xp(3,1))
	assert(is_equal_approx(g.xp_wave_scale(1),1.0) and is_equal_approx(g.xp_wave_scale(10),1.18) and is_equal_approx(g.xp_wave_scale(20),1.38))
	var coin_drop=[1,1,2,8,4]
	for kind in 5:
		g.start()
		g.left=0
		g.mobs.clear()
		g.drops.clear()
		g.wave=7
		g.spawn(kind)
		g.hit(g.mobs[0],1000000000.0)
		assert(g.drops.size()==2 and g.drops[0][1]==coin_drop[kind] and g.drops[0][2]==0)
		assert(g.drops[1][1]==0 and is_equal_approx(g.drops[1][2],g.enemy_xp(kind,7)))
		assert(g.drops[0][0].distance_to(g.drops[1][0])>=18)
	g.start()
	g.left=1
	g.spawn_cd=100
	g.hp=50
	g.gear[5]=1
	g.drops=[[g.pos+Vector2.RIGHT*89,1,0.0],[g.pos,0,1.5]]
	g.tick(0.033,Vector2.ZERO)
	assert(g.hp==50 and g.coins==7 and g.xp==1.5 and g.drops.size()==1)
	assert(is_equal_approx(g.pickup_radius(),94.38))
	g.gear[0]=1
	assert(is_equal_approx(g.pickup_radius(),113.74))
	for i in 6: g.tick(0.033,Vector2.ZERO)
	assert(g.drops.is_empty() and g.coins==8 and g.xp==1.5 and is_equal_approx(g.hp,50.095))
	g.perks.heal=1
	g.drops=[[g.pos,4,0.0]]
	g.tick(0.033,Vector2.ZERO)
	assert(is_equal_approx(g.hp,50.31))
	# С 85% ОЗ вдвое снижаются и базовое лечение, и бонус карты.
	g.hp=g.cap*0.85
	g.drops=[[g.pos,1,0.0]]
	g.tick(0.033,Vector2.ZERO)
	assert(is_equal_approx(g.hp,g.cap*0.85+0.1075))
	g.hp=g.cap-0.01
	g.drops=[[g.pos,1,0.0]]
	g.tick(0.033,Vector2.ZERO)
	assert(g.hp==g.cap)
	g.perks.pull=1
	assert(is_equal_approx(g.pickup_radius(),104.0*1.10*1.10))
	g.gear[0]=5
	assert(is_equal_approx(g.pickup_radius(),224.0*1.10*1.10))
	g.start()
	g.left=0
	g.mobs.clear()
	g.coins=7
	g.xp=0.0
	g.drops=[[g.pos,2,0.0],[g.pos,0,1.6]]
	g.tick(0.033,Vector2.ZERO)
	assert(g.coins==9 and is_equal_approx(g.xp,1.6) and g.level==1)
	g.start()
	g.left=0
	g.mobs.clear()
	g.coins=7
	g.xp=0.0
	g.perks["extra"]=1
	g.drops=[[g.pos,2,0.0],[g.pos,0,1.6]]
	g.tick(0.033,Vector2.ZERO)
	assert(g.coins==9 and is_equal_approx(g.xp,1.76) and g.resources==20)
	g.start()
	assert(g.xp_need()==g.level+6)
	# Уровень: игра встаёт на паузу и предлагает три разные карточки.
	g.left=0
	g.drops=[[g.pos,0,8.0]]
	var cap_before=g.cap
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==2 and g.cap==cap_before+4 and g.hp==g.cap)
	assert(g.level_choices.size()==3)
	assert(g.level_choices[0]!=g.level_choices[1] and g.level_choices[0]!=g.level_choices[2] and g.level_choices[1]!=g.level_choices[2])
	for item in g.level_choices: assert((item>=0 and item<g.LOOT.size()) or item in [g.CHOICE_WEAPON+g.hero,g.CHOICE_WEAPON+3,g.CHOICE_WEAPON+4])
	var offered=g.level_choices.duplicate()
	var before_upgrade=g.gear.duplicate()
	g.queue_redraw()
	await process_frame
	var hold_pos=g.pos
	var hold_xp=g.xp
	g._process(0.5)
	assert(g.pos==hold_pos and g.xp==hold_xp and g.level_choices.size()==3)
	press(g,KEY_RIGHT)
	assert(g.choice_cursor==1)
	press(g,KEY_2)
	assert(g.level_choices.is_empty())
	for i in g.LOOT.size():
		assert(g.gear[i]==before_upgrade[i]+(1 if i==offered[1] else 0))
	# Второй выбор: стрелка влево зацикливается, выбор можно сделать мышкой.
	g.xp=g.level+6-1
	g.drops=[[g.pos,0,2.0]]
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==3 and g.level_choices.size()==3)
	var offered_mouse=g.level_choices.duplicate()
	var before_mouse=g.gear.duplicate()
	g.queue_redraw()
	await process_frame
	press(g,KEY_LEFT)
	assert(g.choice_cursor==2)
	click(g,Vector2(762,299))
	assert(g.level_choices.is_empty())
	for i in g.LOOT.size():
		assert(g.gear[i]==before_mouse[i]+(1 if i==offered_mouse[2] else 0))
	# Аптечка лечит по 0.095 за уровень, новый уровень — +8 HP и +4 к запасу.
	g.start()
	g.left=0
	g.mobs.clear()
	g.drops=[[g.pos,1,0.0],[g.pos,0,1.0]]
	g.hp=50.0
	g.gear[5]=10
	g.xp=6
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==2 and g.cap==104 and is_equal_approx(g.hp,58.95))
	assert(g.gear[8]==0 and g.gear[7]==0)
	press(g,KEY_1)
	assert(g.level_choices.is_empty())
	# Оружие на повышении уровня: один бросок на уровень, 1% рельсотрона, 3% плазмы.
	for forced in [[0.0,g.CHOICE_WEAPON+3],[0.00999,g.CHOICE_WEAPON+3],[0.01,g.CHOICE_WEAPON+4],[0.03999,g.CHOICE_WEAPON+4]]:
		for trial in 8:
			var rolled=g.roll_choices(forced[0])
			assert(rolled.size()==3)
			var special=0
			var normals=0
			for value in rolled:
				if value>=g.CHOICE_WEAPON:
					special+=1
					assert(value==forced[1])
				else:
					normals+=1
					assert(value>=0 and value<g.LOOT.size())
			assert(special==1 and normals==2)
			assert(rolled[0]!=rolled[1] and rolled[0]!=rolled[2] and rolled[1]!=rolled[2])
	for trial in 30:
		assert(g.roll_choices(0.04).has(g.CHOICE_WEAPON+g.hero))
		for value in g.roll_choices(0.40): assert(value<g.CHOICE_WEAPON and value>=0)
		for value in g.roll_choices(0.99): assert(value<g.CHOICE_WEAPON and value>=0)
	# Новый рельсотрон занимает свободный второй слот.
	g.start()
	g.upgrades=0
	g.level_choices=[g.CHOICE_WEAPON+3,0,1]
	g.offers=[[],[],[]]
	g.choice_cursor=0
	g.queue_redraw()
	await process_frame
	press(g,KEY_1)
	assert(g.weapons==[0,3] and g.ranks[3]==1 and g.rail_level==1 and g.pending_weapon==-1)
	assert(g.upgrades==1 and g.level_choices.is_empty() and g.loot_current.is_empty() and g.loot_feed.is_empty())
	# Повторная плазма улучшает имеющийся экземпляр в его слоте; затем открывается следующее ожидающее повышение.
	g.start()
	g.offer_weapon(4)
	assert(g.weapons==[0,4] and g.ranks[4]==1 and g.pending_weapon==-1)
	g.loot_current={}; g.loot_feed.clear()
	g.level_choices=[g.CHOICE_WEAPON+4,0,1]
	g.offers=[[],[],[]]
	g.pending_choices=1
	g.upgrades=0
	press(g,KEY_1)
	assert(g.upgrades==1)
	assert(g.pending_weapon==-1 and g.weapons==[0,4] and g.ranks[4]==2 and g.pending_choices==0 and g.level_choices.size()==3 and g.loot_current.is_empty() and g.loot_feed.is_empty())
	# Новая плазма при двух занятых слотах: отказ сохраняет оба оружия, замена разрешена только в выбранный слот.
	g.start()
	g.offer_weapon(3)
	assert(g.weapons==[0,3] and g.rail_level==1)
	g.loot_current={}; g.loot_feed.clear()
	g.level_choices=[g.CHOICE_WEAPON+4,0,1]
	g.offers=[[],[],[]]
	g.upgrades=0
	press(g,KEY_1)
	assert(g.pending_weapon==4 and g.weapons==[0,3] and g.rail_level==1 and g.level_choices.is_empty())
	g.queue_redraw()
	await process_frame
	g.resolve_weapon(2)
	assert(g.pending_weapon==-1 and g.weapons==[0,3] and g.rail_level==1 and g.upgrades==1)
	g.level_choices=[g.CHOICE_WEAPON+4,0,1]
	g.offers=[[],[],[]]
	press(g,KEY_1)
	assert(g.pending_weapon==4 and g.weapons==[0,3])
	g.resolve_weapon(1)
	assert(g.pending_weapon==-1 and g.weapons==[0,4] and g.ranks[4]==1 and g.rail_level==0)
	assert(g.loot_current.is_empty() and g.loot_feed.is_empty())
	assert(g.RAIL_DROP_RATE==0.03 and g.PLASMA_DROP_RATE==0.08)
	# Фиолетовый стрелок не стреляет сразу, пуля летит медленнее героя.
	g.start()
	g.gun=999.0
	g.left=0
	g.mobs.clear()
	g.bullets.clear()
	g.spawn(2)
	var shooter=g.mobs[0]
	assert(shooter.kind==2 and is_equal_approx(shooter.cd,2.8))
	shooter.p=g.pos+Vector2(180,0)
	var start_hp=g.hp
	for i in 50: g.tick(0.05,Vector2.ZERO)
	assert(g.bullets.is_empty() and g.hp==start_hp)
	assert(shooter.p.x<g.pos.x+179.0 and abs(shooter.p.y-g.pos.y)>20.0)
	for i in 10: g.tick(0.05,Vector2.ZERO)
	assert(g.bullets.size()==1)
	var shot=g.bullets[0]
	assert(is_equal_approx(shot.v.length(),150.0) and shot.v.x<0 and shot["damage"]==10)
	assert(shooter.cd>3.0 and shooter.cd<=3.4)
	for i in 60:
		g.tick(0.05,Vector2.ZERO)
		if g.hp<start_hp: break
	assert(g.hp==start_hp-10 and g.bullets.is_empty() and g.safe>0)
	g.start()
	g.gear[1]=1
	g.gear[2]=1
	g.spawn(0)
	g.mobs[0].p=g.pos+Vector2(30,0)
	g.combat(0.1)
	assert(g.kills==1)
	# Кристалл: попавшие в зону мобы получают холодный синеватый оттенок.
	g.start()
	var base=[Color("b74158"),Color("95bb48"),Color("8260bd"),Color("eb423d"),Color("d9773a")]
	var ice=Color("7dccff")
	assert(g.gear[1]==0)
	for kind in 5:
		var warm={"kind":kind,"p":g.pos+Vector2(60,0),"flash":0.0}
		assert(not g.is_chilled(warm) and g.monster_tint(warm)==base[kind])
	g.gear[1]=1
	for kind in 5:
		var cold_mob={"kind":kind,"p":g.pos+Vector2(60,0),"flash":0.0}
		var cold=g.monster_tint(cold_mob)
		assert(g.is_chilled(cold_mob) and cold==base[kind].lerp(ice,0.48))
		assert(cold.b>base[kind].b and cold.r<base[kind].r)
		cold_mob.flash=0.05
		assert(g.monster_tint(cold_mob)==Color("edf4eb"))
	var outside={"kind":2,"p":g.pos+Vector2(g.ice_radius()+1,0),"flash":0.0}
	assert(not g.is_chilled(outside) and g.monster_tint(outside)==base[2])
	outside.p=g.pos+Vector2(g.ice_radius()-1,0)
	assert(g.is_chilled(outside))
	g.gear[1]=2
	outside.p=g.pos+Vector2(110,0)
	assert(g.is_chilled(outside))
	g.mobs=[{"kind":2,"p":g.pos+Vector2(60,0),"life":50.0,"max":50.0,"flash":0.0,"cd":1.2,"aim":g.pos}]
	g.queue_redraw()
	await process_frame
	assert(g.HERO_IDLE.size()==12)
	for row in g.HERO_IDLE: assert(row.length()==11)
	var coats={}
	for hi in 3:
		var old_pal=g.hero_palette(hi)
		assert(old_pal.size()==6 and old_pal[0]==g.DARK and old_pal[4]==g.CYAN and old_pal[5]==Color("977261"))
		assert(old_pal[1]==g.HERO_COAT[hi] and old_pal[2]==g.HERO_COAT[hi].lightened(0.45) and old_pal[3]==Color("435466"))
		coats[old_pal[1]]=true
	assert(coats.size()==3)
	g.start()
	assert(g.pos==Vector2(720,420) and g.cam.is_equal_approx(g.pos-Vector2(g.VIEW_W,g.VIEW_H)/2))
	g.pos=Vector2(1410,762)
	g.update_camera()
	assert(g.cam.is_equal_approx(Vector2(g.WORLD_W-g.VIEW_W,g.WORLD_H-g.VIEW_H)))
	g.pos=Vector2(30,88)
	g.update_camera()
	assert(g.cam==Vector2.ZERO)
	g.pos=Vector2(720,420)
	g.update_camera()
	assert(g.BOXES.size()==12)
	for bp in g.BOXES:
		assert(bp.x>=100 and bp.x<=g.WORLD_W-100 and bp.y>=100 and bp.y<=g.WORLD_H-100)
	g.start()
	g.left=0
	g.mobs.clear()
	g.drops.clear()
	g.tick(0.05,Vector2.RIGHT)
	assert(g.moving and g.walk_phase>0.0)
	g.tick(0.05,Vector2.ZERO)
	assert(not g.moving)
	# Герои 0.2: доступность, условия открытия и выбор мышкой.
	g.mobs.clear()
	g.mode="menu"
	g.hero=0
	g.record=0
	g.boss10=false
	assert(g.hero_unlocked(0) and not g.hero_unlocked(1) and not g.hero_unlocked(2))
	assert(g.unlocked_heroes()==1)
	g.queue_redraw()
	await process_frame
	press(g,KEY_RIGHT)
	assert(g.hero==1)
	press(g,KEY_ENTER)
	assert(g.mode=="menu")
	click(g,Vector2(120,406))
	assert(g.hero==2)
	click(g,Vector2(200,320))
	assert(g.hero==0)
	g.record=149
	assert(not g.hero_unlocked(1) and g.unlocked_heroes()==1)
	g.record=150
	assert(g.hero_unlocked(1) and not g.hero_unlocked(2) and g.unlocked_heroes()==2)
	g.boss10=true
	assert(g.hero_unlocked(2) and g.unlocked_heroes()==3)
	g.boss10=false
	g.hero=0
	click(g,Vector2(120,357))
	assert(g.hero==1)
	click(g,Vector2(200,456))
	assert(g.mode=="run" and g.hero==1)
	assert(g.cap==100 and g.hp==100 and g.gear.count(0)==13)
	g.queue_redraw()
	await process_frame
	# Сохранение прогресса: убийства и победа над боссом 10-й волны переживают перезапуск.
	var temp_save="user://shift_test.cfg"
	if FileAccess.file_exists(temp_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_save))
	var saver=load("res://shift.gd").new()
	saver.save_path=temp_save
	saver.test_mode=false
	root.add_child(saver)
	assert(saver.record==0 and not saver.boss10 and saver.unlocked_heroes()==1)
	saver.start()
	saver.kills=149
	saver.bank_kills()
	assert(saver.record==149 and not saver.hero_unlocked(1))
	saver.kills=0
	saver.wave=10
	saver.spawn(3)
	assert(saver.mobs.size()==1 and saver.mobs[0].kind==3)
	saver.hit(saver.mobs[0],99999.0)
	assert(saver.boss10 and saver.hero_unlocked(2))
	saver.finish(false)
	assert(saver.mode=="dead" and saver.record==150 and saver.hero_unlocked(1) and saver.hero_unlocked(2))
	root.remove_child(saver)
	saver.free()
	var restarted=load("res://shift.gd").new()
	restarted.save_path=temp_save
	restarted.test_mode=true
	root.add_child(restarted)
	assert(restarted.record==150 and restarted.boss10 and restarted.unlocked_heroes()==3)
	root.remove_child(restarted)
	restarted.free()
	if FileAccess.file_exists(temp_save):
		DirAccess.remove_absolute(ProjectSettings.globalize_path(temp_save))
	assert(not FileAccess.file_exists(temp_save))
	# Пистолет Охранника: одиночная автоматическая атака ближайшей цели.
	g.record=0
	g.boss10=false
	g.hero=0
	g.start()
	assert(g.rail_level==0 and g.cap==100 and g.owned_items()==0)
	g.mobs.clear()
	g.effects.clear()
	var pistol_target=dummy(g,g.pos+Vector2(100,0))
	var pistol_other=dummy(g,g.pos+Vector2(-100,0))
	g.combat(0.01)
	assert(is_equal_approx(pistol_target.life,100.0-14*0.93) and pistol_other.life==100.0)
	assert(is_equal_approx(g.gun,0.36/(1.0+0.032)) and g.beams.is_empty())
	# Дробовик Грузчика: конус вблизи, не больше четырёх целей за выстрел.
	g.record=150
	g.hero=1
	g.start()
	g.mobs.clear()
	g.effects.clear()
	var sg1=dummy(g,g.pos+Vector2(100,0))
	var sg2=dummy(g,g.pos+Vector2(130,25))
	var sg3=dummy(g,g.pos+Vector2(140,-35))
	var sg4=dummy(g,g.pos+Vector2(180,10))
	var sg_out_arc=dummy(g,g.pos+Vector2(40,100))
	var sg_out_arc2=dummy(g,g.pos+Vector2(120,110))
	var sg_out_range=dummy(g,g.pos+Vector2(230,0))
	g.combat(0.01)
	var shotgun_damage=14.2*0.93
	assert(is_equal_approx(sg1.life,100.0-shotgun_damage) and is_equal_approx(sg2.life,100.0-shotgun_damage))
	assert(is_equal_approx(sg3.life,100.0-shotgun_damage) and is_equal_approx(sg4.life,100.0-shotgun_damage))
	assert(sg_out_arc.life==100.0 and sg_out_arc2.life==100.0 and sg_out_range.life==100.0)
	assert(is_equal_approx(g.gun,0.72/(1.0+0.032)) and g.effects.size()==5)
	# Автомат Наёмника: летящие снаряды, пониженный темп и повышенный урон за попадание.
	g.record=0
	g.boss10=true
	g.hero=2
	g.start()
	assert(g.cap==100 and g.boss10)
	assert(is_equal_approx(g.RIFLE_CD,0.15) and is_equal_approx(g.RIFLE_SHOT_SPEED,560.0))
	g.left=0
	g.mobs.clear()
	g.effects.clear()
	g.shots.clear()
	var rifle_target=dummy(g,g.pos+Vector2(150,0))
	var rifle_far=dummy(g,g.pos+Vector2(200,0))
	g.combat(0.01)
	var rifle_damage=(4.4+0.55*1)*0.93
	assert(rifle_target.life==100.0 and rifle_far.life==100.0)
	assert(g.shots.size()==1 and is_equal_approx(g.gun,0.15/1.032))
	assert(g.attack_kick>0.0)
	var rifle_shot=g.shots[0]
	assert(is_equal_approx(rifle_shot.v.length(),560.0) and rifle_shot.v.x>0.0 and is_equal_approx(rifle_shot.v.y,0.0))
	assert(is_equal_approx(rifle_shot.damage,rifle_damage))
	g.gun=999.0
	g.combat(0.05)
	assert(rifle_target.life==100.0 and g.shots.size()==1)
	for step in 20:
		g.tick(0.05,Vector2.ZERO)
		if rifle_target.life<100.0: break
	assert(is_equal_approx(rifle_target.life,100.0-rifle_damage) and rifle_far.life==100.0)
	assert(g.shots.is_empty())
	g.start()
	g.left=0
	g.mobs.clear()
	g.effects.clear()
	g.gear[7]=2
	g.gear[8]=2
	g.gear[3]=2
	var rifle_buffed=dummy(g,g.pos+Vector2(150,0))
	g.combat(0.01)
	assert(rifle_buffed.life==100.0 and g.shots.size()==1)
	assert(is_equal_approx(g.shots[0].damage,(4.4+0.55*1)*0.93))
	assert(is_equal_approx(g.gun,0.15/(1.0+0.11*2+0.032)))
	# Рельсотрон: второй слот, пробитие линии, улучшение повтора и анимация.
	g.record=0
	g.boss10=false
	g.hero=0
	g.start()
	g.left=0
	g.mobs.clear()
	g.effects.clear()
	g.beams.clear()
	g.gun=999.0
	g.offer_weapon(3)
	assert(g.rail_level==1 and is_equal_approx(g.rail_pop,0.75))
	g.queue_redraw()
	await process_frame
	g.tick(0.05,Vector2.ZERO)
	assert(is_equal_approx(g.rail_pop,0.70) and g.beams.is_empty())
	var rail_targets=[]
	for k in 5:
		rail_targets.append(dummy(g,g.pos+Vector2(40+50*k,0)))
	var rail_off=dummy(g,g.pos+Vector2(90,30))
	g.combat(0.01)
	var rail_damage=29*0.93
	for k in 4:
		assert(is_equal_approx(rail_targets[k].life,100.0-rail_damage))
	assert(rail_targets[4].life==100.0 and rail_off.life==100.0)
	assert(g.beams.size()==1 and is_equal_approx(g.rail_cd,1.05/1.032) and g.gun>998.0)
	assert(is_equal_approx(g.rail_show,0.28))
	g.offer_weapon(3)
	g.resolve_weapon(1)
	assert(g.rail_level==2 and is_equal_approx(g.rail_pop,0.75))
	for m in rail_targets:
		m.life=100.0
		m.flash=0.0
	rail_off.life=100.0
	g.rail_cd=0.0
	g.beams.clear()
	g.combat(0.01)
	var rail_damage2=39*0.93
	for k in 5:
		assert(is_equal_approx(rail_targets[k].life,100.0-rail_damage2))
	assert(rail_off.life==100.0 and g.beams.size()==1)
	g.start()
	g.mobs.clear()
	g.effects.clear()
	g.beams.clear()
	g.offer_weapon(3)
	var both_front=dummy(g,g.pos+Vector2(110,0))
	var both_back=dummy(g,g.pos+Vector2(230,0))
	g.combat(0.01)
	assert(is_equal_approx(both_front.life,100.0-43*0.93))
	assert(is_equal_approx(both_back.life,100.0-29*0.93))
	assert(g.gun>0.0 and g.rail_cd>0.0 and g.beams.size()==1)
	# Модули рельсотрона: без оружия не выпадают и не предлагаются.
	g.start()
	g.mobs.clear()
	g.effects.clear()
	seed(99)
	for trial in 60:
		for item in g.roll_choices():
			if item>=g.CHOICE_WEAPON: continue
			assert(item in g.STANDARD_POOL)
	seed(2024)
	for trial in 140:
		g.coins=g.price()
		g.boxes=[g.pos]
		var had_rail=g.rail_level>0
		var mods_before=[g.gear[7],g.gear[8]]
		var available=g.item_pool()
		var purchases=g.opened
		g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(2)
		if g.opened==purchases:
			assert(available.is_empty() and g.coins==g.price() and g.boxes.size()==1)
		else:
			assert(g.opened==purchases+1 and g.coins==0 and g.boxes.is_empty())
		if not had_rail and g.rail_level==0:
			assert(g.gear[7]==mods_before[0] and g.gear[8]==mods_before[1])
	# После получения рельсотрона доступны оба эксклюзивных модуля.
	g.start()
	g.mobs.clear()
	g.effects.clear()
	g.gun=999.0
	g.offer_weapon(3)
	seed(31337)
	var mod_offers=0
	for trial in 120:
		for item in g.roll_choices():
			if item>=g.CHOICE_WEAPON: continue
			assert(item>=0 and item<g.LOOT.size())
			if item in [7,8]: mod_offers+=1
	assert(mod_offers>0)
	g.gear[7]=2
	g.gear[8]=3
	for k in 3:
		dummy(g,g.pos+Vector2(90+90*k,0))
	g.combat(0.01)
	var laser_rail_damage=41*0.93
	assert(is_equal_approx(g.mobs[0].life,100.0-laser_rail_damage))
	assert(is_equal_approx(g.mobs[1].life,100.0-laser_rail_damage))
	assert(is_equal_approx(g.rail_cd,1.05/(1.032*(1.0+0.09*3.0))))
	# Громила: появляется только с 11-й волны, доля растёт, удар по области можно переждать вне круга.
	g.start()
	g.wave=10
	assert(g.brute_chance()==0.0)
	g.wave=11
	var brute_share_11=g.brute_chance()
	g.wave=15
	var brute_share_15=g.brute_chance()
	g.wave=20
	assert(brute_share_11>0.0 and brute_share_15>brute_share_11 and g.brute_chance()>brute_share_15)
	assert(g.brute_chance()<=0.24)
	g.start()
	g.left=0
	g.mobs.clear()
	g.bursts.clear()
	g.gun=999.0
	g.wave=11
	g.spawn(4)
	var brute=g.mobs[0]
	brute.p=g.pos+Vector2(380,0)
	brute.cd=g.BRUTE_FIRST
	var brute_start=brute.p
	var brute_hp=g.hp
	for step in 80:
		g.tick(0.05,Vector2.ZERO)
		if brute.cd<=g.BRUTE_WINDUP: break
	assert(brute.cd<=g.BRUTE_WINDUP and brute.cd>0.0)
	assert(brute.p.distance_to(brute_start)>100.0 and brute.aim==g.pos)
	var brute_locked=brute.p
	g.tick(0.05,Vector2.ZERO)
	assert(brute.p.distance_to(brute_locked)<0.001)
	for step in 40:
		g.tick(0.05,Vector2.ZERO)
		if not g.bursts.is_empty(): break
	assert(g.bursts.size()==1 and is_equal_approx(g.bursts[0].r,g.BRUTE_RADIUS))
	assert(is_equal_approx(g.hp,brute_hp-g.BRUTE_DAMAGE) and g.hurt_anim>0.0 and brute.cd>g.BRUTE_WINDUP)
	g.start()
	g.left=0
	g.mobs.clear()
	g.bursts.clear()
	g.gun=999.0
	g.wave=11
	g.spawn(4)
	var dodger=g.mobs[0]
	dodger.p=g.pos+Vector2(260,0)
	dodger.cd=g.BRUTE_FIRST
	var dodge_hp=g.hp
	for step in 80:
		g.tick(0.05,Vector2.ZERO)
		if dodger.cd<=g.BRUTE_WINDUP: break
	var locked_aim=dodger.aim
	g.pos=g.pos+Vector2(0,180)
	g.update_camera()
	assert(g.pos.distance_to(locked_aim)>g.BRUTE_RADIUS)
	for step in 40:
		g.tick(0.05,Vector2.ZERO)
		if not g.bursts.is_empty(): break
	assert(g.bursts.size()==1 and is_equal_approx(g.hp,dodge_hp))
	# Боссы 0.6.1: здоровье и весь игровой урон усилены, растут от 5-й волны к финальной 20-й.
	var boss_base_factors={5:1.55,10:1.65,15:1.60,20:1.55}
	var previous_boss_hp=0.0
	var previous_slam=0.0
	var previous_cross=0.0
	var previous_dash=0.0
	var previous_energy=0.0
	var previous_contact=0.0
	var boss_hp_list=[]
	var slam_list=[]
	for boss_wave in [5,10,15,20]:
		g.start()
		g.left=0
		g.mobs.clear()
		g.bullets.clear()
		g.wave=boss_wave
		g.spawn(3)
		var boss=g.mobs[0]
		assert(is_equal_approx(boss.cd,2.25))
		var old_boss_hp=410*g.wave_health_scale(boss_wave)*boss_base_factors[boss_wave]
		assert(g.BOSS_HEALTH_BUFF[boss_wave]>1.0 and g.BOSS_DAMAGE_BUFF[boss_wave]>1.0)
		assert(is_equal_approx(boss.life,old_boss_hp*1.14*g.BOSS_HEALTH_BUFF[boss_wave]))
		assert(is_equal_approx(boss.max,boss.life) and boss.life>previous_boss_hp and boss.life>old_boss_hp)
		previous_boss_hp=boss.life
		boss_hp_list.append(boss.life)
		var slam=g.boss_damage(28)
		var cross=g.boss_damage(29)
		var dash=g.boss_damage(32)
		var energy=g.boss_damage(10.0)
		var contact=g.boss_damage(26)
		assert(slam>previous_slam and cross>previous_cross and dash>previous_dash and energy>previous_energy and contact>previous_contact)
		assert(is_equal_approx(slam,round(28*g.BOSS_DAMAGE_BUFF[boss_wave]*10)/10.0))
		previous_slam=slam
		previous_cross=cross
		previous_dash=dash
		previous_energy=energy
		previous_contact=contact
		slam_list.append(slam)
		g.energy_wave(boss)
		assert(g.bullets.size()==12 and is_equal_approx(g.bullets[0]["damage"],energy))
	assert(boss_hp_list[0]<boss_hp_list[1] and boss_hp_list[1]<boss_hp_list[2] and boss_hp_list[2]<boss_hp_list[3])
	assert(slam_list[0]<slam_list[1] and slam_list[1]<slam_list[2] and slam_list[2]<slam_list[3])
	g.record=0
	g.boss10=false
	g.hero=0
	seed(13)
	g.start()
	var bosses=0
	var expected_kills=0
	var last=0
	var picks=0
	var stalled=0
	for i in 60000:
		if g.wave!=last:
			last=g.wave
			expected_kills+=g.left+g.mobs.size()
			print("wave ",last," hp ",g.hp," gear ",g.gear)
			if last%5==0:
				assert(g.mobs[0].kind==3 and g.intro==g.INTRO_SECONDS)
				g._process(g.INTRO_SECONDS)
				bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(g.WORLD_W/2.0+400.0*cos(i*0.024),g.WORLD_H/2.0+180.0*sin(i*0.024))
		var only_stragglers=false
		if g.left==0 and not g.mobs.is_empty():
			only_stragglers=true
			for enemy in g.mobs:
				if enemy.kind==3: only_stragglers=false
		if only_stragglers and (g.mobs.size()<=3 or stalled>240):
			var quarry=g.mobs[0]
			for enemy in g.mobs:
				if g.pos.distance_to(enemy.p)<g.pos.distance_to(quarry.p): quarry=enemy
			goal=quarry.p+quarry.p.direction_to(g.pos)*125
		if g.nearby_boss_chest()!=null: g.open_boss_chest(g.nearby_boss_chest())
		if g.events.battery_waiting():
			if not g.events.interact(g): goal=g.events.ground.back().p
		if g.rest>0 and not g.boss_chests.is_empty(): goal=g.boss_chests[0]["p"]
		elif g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
		elif g.rest>0 and not g.drops.is_empty():
			var loot_target=g.drops[0][0]
			for drop in g.drops:
				if g.pos.distance_to(drop[0])<g.pos.distance_to(loot_target): loot_target=drop[0]
			goal=loot_target
		if g.nearby()!=null and g.coins>=g.price(): g.buy()
		if g.crate_rank>0: g.choose_item(0)
		if g.pending_weapon>=0: g.resolve_weapon(g.weapons.find(g.pending_weapon) if g.weapons.has(g.pending_weapon) else 2)
		var move_dir=g.pos.direction_to(goal)
		if g.hp<g.cap*0.48 or only_stragglers:
			var escape=Vector2.ZERO
			for enemy in g.mobs:
				var away=g.pos-enemy.p
				var gap=away.length()
				var margin=175.0 if g.hp<g.cap*0.48 else 90.0
				if gap>0.01 and gap<margin: escape+=away/gap*(margin-gap)
			if escape.length()>0.01: move_dir=(move_dir+escape.normalized()*1.35).normalized()
		if g.core_phase2_active():
			var boundary=g.CORE_SAFE_RECT.grow(-16)
			var next=g.pos+move_dir*22
			if not boundary.has_point(next):
				move_dir=g.pos.direction_to(next.clamp(boundary.position,boundary.end))
		g.tick(0.033,move_dir)
		if only_stragglers: stalled+=1
		else: stalled=0
		while not g.level_choices.is_empty():
			if g.rerolls>0 and not g.level_choices.has(g.SHIELD) and not g.level_choices.has(g.CHOICE_WEAPON+g.hero):
				var old_cards=g.level_choices.duplicate()
				press(g,KEY_R)
				for new_card in g.level_choices: assert(not old_cards.has(new_card))
			var offer=g.level_choices.duplicate()
			assert(offer.size()==3 and offer[0]!=offer[1] and offer[0]!=offer[2] and offer[1]!=offer[2])
			# Подбираем защиту, оружие и контроль в полном забеге.
			for priority in [g.SHIELD,g.CHOICE_WEAPON+g.hero,g.CHOICE_WEAPON+3,2,1,6,5,4,3]:
				if offer.has(priority):
					g.choice_cursor=offer.find(priority)
					break
			var item=offer[g.choice_cursor]
			if item>=g.CHOICE_WEAPON:
				var wid=item-g.CHOICE_WEAPON
				var had=g.weapons.has(wid)
				var free=g.weapons.has(-1)
				var old_rank=g.ranks[wid]
				press(g,KEY_ENTER)
				if g.pending_weapon>=0:
					g.resolve_weapon(g.weapons.find(g.pending_weapon) if had else 2)
				if had:
					assert(g.ranks[wid]==old_rank+1)
				elif free:
					assert(g.weapons.has(wid) and g.ranks[wid]==max(1,old_rank))
				else:
					assert(not g.weapons.has(wid))
			else:
				var old=g.gear[item]
				press(g,KEY_ENTER)
				assert(g.gear[item]==old+1)
			picks+=1
		if g.mode!="run": break
	assert(g.level==1+picks)
	print("boxes ",g.opened," coins ",g.coins," choices ",picks)
	print("railgun level ",g.rail_level)
	print(g.mode," kills ",g.kills," bosses ",bosses," ",g.death_cause)
	quit(0 if g.mode=="won" and g.wave==20 and bosses==4 and g.kills>=expected_kills and picks>0 else 1)
