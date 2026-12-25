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
	assert(g.coins==0 and g.boxes.size()==3)
	assert((g.owned_items()==1 and g.rail_level==0) or (g.owned_items()==0 and g.rail_level==1 and g.rail_pop>0))
	g.inventory_open=true
	g.queue_redraw()
	await process_frame
	g.inventory_open=false
	g.hurt(999)
	assert(g.mode=="dead" and not g.inventory_open)
	g.start()
	assert(not g.inventory_open and g.owned_items()==0)
	# Уровень: игра встаёт на паузу и предлагает три разных предмета.
	g.left=0
	g.drops=[[g.pos,8]]
	var cap_before=g.cap
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==2 and g.cap==cap_before+4 and g.hp==g.cap)
	assert(g.level_choices.size()==3)
	assert(g.level_choices[0]!=g.level_choices[1] and g.level_choices[0]!=g.level_choices[2] and g.level_choices[1]!=g.level_choices[2])
	for item in g.level_choices: assert(item>=0 and item<=6)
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
	for i in 9:
		assert(g.gear[i]==before_upgrade[i]+(1 if i==offered[1] else 0))
	# Второй выбор: стрелка влево зацикливается, выбор можно сделать мышкой.
	g.xp=g.level+6-1
	g.drops=[[g.pos,2]]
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
	for i in 9:
		assert(g.gear[i]==before_mouse[i]+(1 if i==offered_mouse[2] else 0))
	# Здоровье 0.4: Аптечка лечит по 0.10 за уровень, новый уровень — +8 HP и +4 к запасу.
	g.start()
	g.left=0
	g.mobs.clear()
	g.drops=[[g.pos,1]]
	g.hp=50.0
	g.gear[5]=10
	g.xp=6
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==2 and g.cap==144 and is_equal_approx(g.hp,59.0))
	assert(g.gear[8]==0 and g.gear[7]==0)
	press(g,KEY_1)
	assert(g.level_choices.is_empty())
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
	assert(abs(shooter.p.x-(g.pos.x+180))<0.01)
	for i in 10: g.tick(0.05,Vector2.ZERO)
	assert(g.bullets.size()==1)
	var shot=g.bullets[0]
	assert(is_equal_approx(shot.v.length(),150.0) and shot.v.x<0 and abs(shot.v.y)<0.01)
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
	# Прежняя компактная модель 11×12 у всех героев; окраска своя, кадры ходьбы — под старый силуэт.
	assert(g.HERO_FRAMES.size()==3 and g.HERO_FRAMES[0]==g.HERO_IDLE)
	for fr in 3:
		assert(g.HERO_FRAMES[fr].size()==12)
		for row in g.HERO_FRAMES[fr]: assert(row.length()==11)
	for fr in [1,2]:
		assert(g.HERO_FRAMES[fr].slice(0,10)==g.HERO_IDLE.slice(0,10))
		assert(g.HERO_FRAMES[fr].slice(10)!=g.HERO_IDLE.slice(10))
	assert(g.HERO_FRAMES[1].slice(10)!=g.HERO_FRAMES[2].slice(10))
	var coats={}
	for hi in 3:
		var old_pal=g.hero_palette(hi)
		assert(old_pal.size()==6 and old_pal[0]==g.DARK and old_pal[4]==g.CYAN and old_pal[5]==Color("977261"))
		assert(old_pal[1]==g.HERO_COAT[hi] and old_pal[2]==g.HERO_COAT[hi].lightened(0.45) and old_pal[3]==Color("435466"))
		coats[old_pal[1]]=true
	assert(coats.size()==3)
	g.start()
	assert(g.pos==Vector2(590,330) and g.cam==Vector2(110,60))
	g.pos=Vector2(1150,582)
	g.update_camera()
	assert(g.cam==Vector2(220,120))
	g.pos=Vector2(30,88)
	g.update_camera()
	assert(g.cam==Vector2.ZERO)
	g.pos=Vector2(590,330)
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
	assert(g.cap==135 and g.hp==135 and g.gear==[0,0,0,0,0,0,0,0,0])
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
	assert(g.rail_level==0 and g.cap==140 and g.owned_items()==0)
	g.mobs.clear()
	g.effects.clear()
	var pistol_target=dummy(g,g.pos+Vector2(100,0))
	var pistol_other=dummy(g,g.pos+Vector2(-100,0))
	g.combat(0.01)
	assert(is_equal_approx(pistol_target.life,100.0-(13.0+1.0)) and pistol_other.life==100.0)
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
	var shotgun_damage=13.0+1.2*1.0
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
	var rifle_damage=4.4+0.55*1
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
	assert(is_equal_approx(g.shots[0].damage,4.4+0.55*1))
	assert(is_equal_approx(g.gun,0.15/(1.0+0.12*2+0.032)))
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
	g.grant_railgun()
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
	var rail_damage=18.0+10.0*1+1.0
	for k in 4:
		assert(is_equal_approx(rail_targets[k].life,100.0-rail_damage))
	assert(rail_targets[4].life==100.0 and rail_off.life==100.0)
	assert(g.beams.size()==1 and is_equal_approx(g.rail_cd,1.05/1.032) and g.gun>998.0)
	assert(is_equal_approx(g.rail_show,0.28))
	g.grant_railgun()
	assert(g.rail_level==2 and is_equal_approx(g.rail_pop,0.75))
	for m in rail_targets:
		m.life=100.0
		m.flash=0.0
	rail_off.life=100.0
	g.rail_cd=0.0
	g.beams.clear()
	g.combat(0.01)
	var rail_damage2=18.0+10.0*2+1.0
	for k in 5:
		assert(is_equal_approx(rail_targets[k].life,100.0-rail_damage2))
	assert(rail_off.life==100.0 and g.beams.size()==1)
	g.start()
	g.mobs.clear()
	g.effects.clear()
	g.beams.clear()
	g.grant_railgun()
	var both_front=dummy(g,g.pos+Vector2(110,0))
	var both_back=dummy(g,g.pos+Vector2(230,0))
	g.combat(0.01)
	assert(is_equal_approx(both_front.life,100.0-14.0-29.0))
	assert(is_equal_approx(both_back.life,100.0-29.0))
	assert(g.gun>0.0 and g.rail_cd>0.0 and g.beams.size()==1)
	# Модули рельсотрона: без оружия не выпадают и не предлагаются.
	g.start()
	g.mobs.clear()
	g.effects.clear()
	seed(99)
	for trial in 60:
		for item in g.roll_choices():
			assert(item>=0 and item<g.GENERAL_ITEMS)
	seed(2024)
	for trial in 140:
		g.coins=1000
		g.boxes=[g.pos]
		var had_rail=g.rail_level>0
		var mods_before=[g.gear[7],g.gear[8]]
		g.buy()
		if not had_rail and g.rail_level==0:
			assert(g.gear[7]==mods_before[0] and g.gear[8]==mods_before[1])
	# После получения рельсотрона доступны оба эксклюзивных модуля.
	g.start()
	g.mobs.clear()
	g.effects.clear()
	g.gun=999.0
	g.grant_railgun()
	seed(31337)
	var mod_offers=0
	for trial in 120:
		for item in g.roll_choices():
			assert(item>=0 and item<g.LOOT.size())
			if item>=g.GENERAL_ITEMS: mod_offers+=1
	assert(mod_offers>0)
	g.gear[7]=2
	g.gear[8]=3
	for k in 3:
		dummy(g,g.pos+Vector2(90+90*k,0))
	g.combat(0.01)
	var laser_rail_damage=18.0+10.0*1+1.0+2.0*6.0
	assert(is_equal_approx(g.mobs[0].life,100.0-laser_rail_damage))
	assert(is_equal_approx(g.mobs[1].life,100.0-laser_rail_damage))
	assert(is_equal_approx(g.rail_cd,1.05/(1.032*(1.0+0.10*3.0))))
	# Ящики: рельсотрон выпадает примерно в 3% случаев, иначе — обычный пассивный предмет.
	g.start()
	g.mobs.clear()
	g.effects.clear()
	assert(is_equal_approx(g.RAIL_DROP_RATE,0.03))
	seed(777)
	var rail_drops=0
	for trial in 300:
		g.coins=1000
		g.boxes=[g.pos]
		var rail_before=g.rail_level
		var gear_before=g.gear.duplicate()
		g.buy()
		if g.rail_level>rail_before:
			rail_drops+=1
			assert(g.gear==gear_before)
		else:
			assert(g.rail_level==rail_before)
	assert(g.rail_level==rail_drops and rail_drops>=2 and rail_drops<=20)
	assert(g.gear[7]+g.gear[8]>0)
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
	brute.p=g.pos+Vector2(260,0)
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
	g.record=0
	g.boss10=false
	g.hero=0
	seed(42)
	g.start()
	var bosses=0
	var last=0
	var picks=0
	for i in 60000:
		if g.wave!=last:
			last=g.wave
			print("wave ",last," hp ",g.hp," gear ",g.gear)
			if last%5==0:
				assert(g.mobs[0].kind==3)
				bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(g.WORLD_W/2.0+400.0*cos(i*0.024),g.WORLD_H/2.0+180.0*sin(i*0.024))
		if g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
		if g.nearby()!=null and g.coins>=g.price(): g.buy()
		g.tick(0.033,g.pos.direction_to(goal))
		while not g.level_choices.is_empty():
			var offer=g.level_choices.duplicate()
			assert(offer.size()==3 and offer[0]!=offer[1] and offer[0]!=offer[2] and offer[1]!=offer[2])
			var item=offer[0]
			var old=g.gear[item]
			press(g,KEY_ENTER)
			assert(g.gear[item]==old+1)
			picks+=1
		if g.mode!="run": break
	assert(g.level==1+picks)
	print("level choices ",picks)
	print("railgun level ",g.rail_level)
	print(g.mode," kills ",g.kills," bosses ",bosses)
	quit(0 if g.mode=="won" and g.wave==20 and bosses==4 and g.kills==904 and picks==47 and g.level==48 and g.rail_level==3 else 1)
