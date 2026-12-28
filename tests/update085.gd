extends SceneTree
func _initialize(): call_deferred("check")
func press(g,key):
	var e=InputEventKey.new(); e.physical_keycode=key; e.pressed=true; g._input(e)
func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"; g.test_mode=true; g.mute=true
	root.add_child(g); g.set_process(false)
	# 1. Ящики уменьшены примерно на высоту головы (12 px), форма и подписи сохранены.
	assert(g.CARGO_DRAW_SIZE==44.0 and 56.0-g.CARGO_DRAW_SIZE==12.0)
	assert(g.BOSS_CHEST_SCALE==2.4 and 15.0*3.0-15.0*g.BOSS_CHEST_SCALE==9.0)
	g.start(); g.left=0; g.mobs.clear(); g.boxes=[g.pos+Vector2(90,0)]; g.boss_chests=[{"p":g.pos+Vector2(-90,0),"wave":10,"pulse":0.0}]
	g.queue_redraw(); await process_frame
	# 2. Уведомления закреплены на одной высоте и не пересекаются.
	assert(g.LOOT_CARD_Y==52.0 and g.LOOT_CARD_Y==g.MODULE_NOTICE.position.y and g.LOOT_CARD_H==g.MODULE_NOTICE.size.y)
	var fix=Rect2(g.LOOT_CARD_X,g.LOOT_CARD_Y,g.LOOT_CARD_W,g.LOOT_CARD_H)
	assert(not fix.intersects(g.MODULE_NOTICE) and fix.end.x<=960 and g.MODULE_NOTICE.position.x>=0)
	g.enqueue_loot({"type":"item","id":0,"name":"Магнит","color":g.WHITE,"rarity":"ОБЫЧНЫЙ","badge":"Ур. 2","bonus":"Тест"}); g.enqueue_module_notice(0,2,"ТЕСТ")
	assert(g.loot_card_rect()==fix and g.module_current["part"]==2)
	g.pos=Vector2(900,700); g.update_camera()
	assert(g.loot_card_rect()==fix)
	g.queue_redraw(); await process_frame
	# 3. Карточка добычи только из ящиков; улучшение за уровень не создаёт карточку.
	g.start(); g.loot_feed.clear(); g.loot_current={}
	g.level_choices=[0,1,2]; g.offers=[["pull"],[],[]]; g.choose_item(0)
	assert(g.loot_feed.is_empty() and g.loot_current.is_empty())
	g.level_choices=[g.CHOICE_WEAPON+3,0,1]; g.offers=[[],[],[]]; g.choose_item(0)
	assert(g.weapons.has(3) and g.loot_feed.is_empty() and g.loot_current.is_empty())
	g.start(); g.offer_weapon(3); g.offer_weapon(4)
	g.loot_feed.clear(); g.loot_current={}
	g.level_choices=[g.CHOICE_WEAPON+3,0,1]; g.offers=[[],[],[]]; g.choose_item(0)
	assert(g.loot_feed.is_empty() and g.loot_current.is_empty() and g.pending_weapon==-1)
	# Обычный ящик всё ещё показывает добычу; боссовый тоже.
	g.start(); g.coins=100; g.boxes=[g.pos]; g.buy()
	if g.crate_rank>0: g.choose_item(0)
	assert(not g.loot_current.is_empty() or g.pending_weapon>=0)
	g.loot_feed.clear(); g.loot_current={}; g.grant_boss_reward(g.VEST_ID)
	assert(not g.loot_current.is_empty() and g.loot_current["type"]=="unique")
	# Переход уровня оружия — только справа; в описании снизу его уже нет.
	assert(g.weapon_loot_bonus(0,1,2,false).find("Ур.")==-1)
	assert(g.weapon_loot_bonus(0,1,2,false).contains("Темп +11,5%"))
	g.start(); g.wave=7; g.spawn(0); g.hit(g.mobs.back(),99999); g.drops.clear(); g.level_choices=[0,1,2]; g.offers=[["pull"],[],[]]
	g.gear[0]=4; g.choose_item(0); assert(g.gear[0]==5 and g.loot_feed.is_empty())
	# 4. Магнит: весь радиус притяжения ×1.10, бонус монет/опыта не изменён.
	assert(g.PICKUP_RADIUS_MULT==1.10)
	g.start(); assert(is_equal_approx(g.pickup_radius(),94.38))
	g.gear[0]=1; assert(is_equal_approx(g.pickup_radius(),113.74))
	g.gear[0]=2; assert(is_equal_approx(g.pickup_radius(),150.04))
	g.perks["pull"]=2; g.perks["extra"]=3
	assert(is_equal_approx(g.pickup_radius(),(78.0+16.0+30.0+20.0)*1.10*1.10))
	assert(g.bonus("extra")==3 and g.item_stat_rows(0)[1]["current"]==30.0)
	assert(g.stat_text(g.item_stat_rows(0)[0]["current"],"radius").ends_with(" px"))
	# 5. Мыши: обычное столкновение и периодический короткий быстрый рывок.
	assert(g.HOVER==0.34 and g.HOVER<0.61 and g.DIVE_SPEED==780.0 and g.DIVE_SPEED>612.0)
	assert(is_equal_approx(g.DIVE_SPEED*g.DIVE_TIME,117.0) and g.DIVE_TIME*g.DIVE_SPEED>96.9)
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=5; g.spawn(1)
	var bat=g.mobs[0]; bat.p=g.pos+Vector2(12,0); bat.hover=0.0; bat.lunge=0.0; bat.ai_cd=1.0; var hp0=g.hp
	g.tick(0.01,Vector2.ZERO)
	assert(is_equal_approx(g.hp,hp0-g.mob_contact_damage(1)) and bat.ai_cd>0.0 and bat.get("hover",0.0)==0.0)
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=9; g.spawn(1)
	bat=g.mobs[0]; bat.p=g.pos+Vector2(150,0); bat.hover=0.0; bat.lunge=0.0; bat.recover=0.0; bat.ai_cd=0.0
	g.mob_move(bat,0.01,g.mob_speed(1)); assert(is_equal_approx(bat.hover,g.HOVER) and bat.lunge==0.0)
	for i in 40: g.mob_move(bat,0.01,g.mob_speed(1))
	assert(bat.lunge>0.0 and bat.aim.distance_to(g.pos)<120.0)
	var before=bat.p; g.mob_move(bat,0.05,g.mob_speed(1)); assert(is_equal_approx(before.distance_to(bat.p),0.05*g.DIVE_SPEED))
	for i in 6: g.mob_move(bat,0.05,g.mob_speed(1))
	assert(bat.get("lunge",0.0)==0.0 and bat.ai_cd>0.0)
	# 6. Умеренный поздний урон; первый босс не усилен.
	assert(g.mob_pressure_damage(6)==0 and g.mob_pressure_damage(7)==1 and g.mob_pressure_damage(11)==2 and g.mob_pressure_damage(15)==3)
	g.start(); g.wave=10; var c10=g.mob_contact_damage(0); var b10=g.mob_bullet_damage(10)
	g.wave=14; var c14=g.mob_contact_damage(0); var b14=g.mob_bullet_damage(14)
	g.wave=15; var c15=g.mob_contact_damage(0); var b15=g.mob_bullet_damage(15)
	assert(c14>c10 and c15>c14 and b14>=b10 and b15>b14)
	assert(g.BOSS_DAMAGE_BUFF[5]==1.34 and g.BOSS_ATTACK_INTERVAL_P1==2.052 and g.BOSS_HEALTH_BUFF[5]==1.64)
	# Полосовая атака Тарана: усиленная телеграмма рисуется без ошибок.
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=10; g.spawn(3)
	var tarant=g.mobs[0]; tarant.attack="lanes"; tarant.aim=g.pos; tarant.cd=0.55
	g.queue_redraw(); await process_frame
	# 7. Ядро: темп, энергощит, фиксированный урон и опасная зона II фазы.
	assert(is_equal_approx(g.CORE_PHASE1_INTERVAL,2.052*0.93))
	assert(g.CORE_PHASE1_INTERVAL<2.052 and g.CORE_RHYTHM.max()<1.22 and g.CORE_RHYTHM.max()<1.485)
	g.start(); g.left=0; g.mobs.clear(); g.gun=999.0; g.wave=20; g.spawn(3)
	var boss=g.mobs[0]; boss.p=g.pos+Vector2.RIGHT*220
	g.hit(boss,boss.max*0.6)
	assert(is_equal_approx(boss.life,boss.max*0.5) and boss.phase==1)
	var old_life=boss.life
	g.boss_tick(boss,0.01,100)
	assert(boss.phase==2 and is_equal_approx(boss.energy_shield,boss.max*g.CORE_SHIELD_RATIO) and boss.energy_shield_max==boss.energy_shield)
	assert(g.music.current=="core_overload")
	g.hit(boss,100.0)
	assert(is_equal_approx(boss.life,old_life) and is_equal_approx(boss.energy_shield,boss.energy_shield_max-100.0))
	g.hit(boss,boss.energy_shield)
	assert(is_equal_approx(boss.life,old_life) and boss.energy_shield==0.0)
	g.hit(boss,100.0); assert(is_equal_approx(boss.life,old_life-100.0))
	# Темп атак Ядра: отдельные значения для I и II фазы; урон атак прежний.
	boss.energy_shield=boss.energy_shield_max; boss.attack="slam"; boss.cd=0.01; boss.transition=0.0; boss.pattern=0; g.safe=0
	g.boss_tick(boss,0.02,100)
	assert(is_equal_approx(boss.cd,g.CORE_RHYTHM[1]))
	assert(is_equal_approx(g.boss_damage(28),round(28.0*g.BOSS_DAMAGE_BUFF[20]*10)/10.0))
	# Опасная зона: граница проходима, вне неё копится урон, внутри — нет; щит героя не расходуется.
	g.gear[g.SHIELD]=5; g.shield=g.shield_max(); var shield_before=g.shield; g.hp=g.cap; g.safe=0.0; g.pos=g.CORE_SAFE_RECT.get_center(); boss.transition=0.0
	g.update_core_hazard(0.4); assert(g.hp==g.cap)
	g.pos=g.CORE_SAFE_RECT.end+Vector2(25,25); g.update_core_hazard(0.49); assert(g.hp==g.cap)
	g.update_core_hazard(0.02)
	var tick_damage=maxf(g.CORE_HAZARD_MIN_DAMAGE,g.cap*g.CORE_HAZARD_HP_PER_TICK)
	assert(is_equal_approx(g.hp,g.cap-tick_damage) and g.shield==shield_before and g.core_zone_timer<0.1)
	g.update_core_hazard(0.5); assert(is_equal_approx(g.hp,g.cap-2*tick_damage))
	g.pos=g.CORE_SAFE_RECT.get_center(); g.update_core_hazard(0.6); assert(g.hp==g.cap-2*tick_damage and g.core_zone_timer==0.0)
	# Визуальная отрисовка опасной зоны и щита не падает и рисуется в II фазе.
	g.pos=g.CORE_SAFE_RECT.get_center(); boss.transition=0.0; boss.energy_shield=boss.energy_shield_max
	g.queue_redraw(); await process_frame
	# 8. Четыре разные оригинальные темы боссов, общая тема и напряжённая II фаза.
	assert(g.music.current=="core_overload")
	assert(g.music.tracks.size()==13)
	var signatures={}
	for key in ["run","boss5","boss10","boss15","boss20","core_overload"]:
		var stream=g.music.tracks.get(key)
		assert(stream is AudioStreamOggVorbis and stream.loop and stream.loop_offset==0.0)
		assert(g.music.track_length(key)>(239.0 if key=="run" else 55.0))
		signatures[FileAccess.get_sha256("res://audio/%s.ogg"%key)]=key
	assert(signatures.size()==6 and g.music.TITLES["boss5"]!=g.music.TITLES["boss10"] and g.music.TITLES["boss10"]!=g.music.TITLES["boss15"])
	for w in [5,10,15]:
		g.start(); assert(g.music.current=="run")
		g.wave=w; g.begin_wave(); assert(g.music.current=="boss%d"%w)
		if w in [5,10]:
			g.hit(g.mobs[0],99999999.0)
			assert(g.music.current=="boss%d"%w and g.mobs[0].energy_shield==0)
		g.hit(g.mobs[0],99999999.0); assert(g.music.current=="run")
	g.start(); assert(g.music.current=="run"); g.wave=20; g.begin_wave(); assert(g.music.current=="boss20")
	var cb=g.mobs[0]; g.hit(cb,cb.max*0.6); g.boss_tick(cb,0.01,100); assert(g.music.current=="core_overload")
	g.hit(cb,99999999.0); g.hit(cb,99999999.0); assert(not g.mobs.has(cb) and g.music.current=="run")
	g.finish(false); assert(g.music.current=="")
	g.start(); assert(g.music.current=="run")
	print("0.8.5 OK")
	quit(0)
