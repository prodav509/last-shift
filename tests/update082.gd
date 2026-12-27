extends SceneTree
func _initialize(): call_deferred("check")
func click(g,at):
	var e=InputEventMouseButton.new(); e.button_index=MOUSE_BUTTON_LEFT; e.pressed=true; e.position=at; g._input(e)
func dummy(g,kind,at):
	var m={"p":at,"kind":kind,"life":100.0,"max":100.0,"flash":0.0,"cd":2.0,"aim":at,"stride":0.0,"lift":0.0,"side":1.0,"ai_phase":0.0,"lunge":0.0,"ai_cd":0.0,"batk":"","bdir":Vector2.RIGHT}
	if kind==4: m["life"]=g.BRUTE_BASE_HP*g.wave_health_scale(g.wave); m["max"]=m["life"]; m["cd"]=g.BRUTE_FIRST
	g.mobs.append(m); return m
func quiet(g,wave=1):
	g.start(); g.left=0; g.mobs.clear(); g.drops.clear(); g.hearts.clear(); g.boxes.clear(); g.boss_chests.clear(); g.rest=999.0; g.wave=wave; g.gun=999.0; g.update_camera()
func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"; g.test_mode=true
	root.add_child(g); g.set_process(false)
	# 1. Добыча остаётся на арене, пока её не подберёт герой или магнит.
	quiet(g,1); g.rest=0.0; g.gun=0.0
	var coin_pos=g.pos+Vector2(250,0)
	g.drops=[[coin_pos,5,0.0],[coin_pos+Vector2(8,0),0,2.0]]
	g.tick(0.1,Vector2.ZERO)
	assert(g.rest>0.0 and g.drops.size()==2 and g.drops[0][0].distance_to(coin_pos)<0.001 and g.coins==7.0 and g.xp==0.0)
	g.rest=0.05; g.tick(0.1,Vector2.ZERO)
	assert(g.wave==2 and g.drops.size()==2 and g.drops[0][0].distance_to(coin_pos)<0.001)
	# В радиусе магнита монеты и опыт по-прежнему притягиваются и подбираются.
	quiet(g,1); g.drops=[[g.pos+Vector2(30,0),5,0.0]]
	g.tick(0.05,Vector2.ZERO)
	assert(g.drops.is_empty() and g.coins==12.0)
	quiet(g,1); g.drops=[[g.pos+Vector2(30,0),0,1.0]]
	g.tick(0.05,Vector2.ZERO)
	assert(g.drops.is_empty() and g.xp>0.9)
	assert(is_equal_approx(g.pickup_radius(),78.0*1.10*1.10))
	g.gear[0]=1; assert(is_equal_approx(g.pickup_radius(),94.0*1.10*1.10))
	g.gear[0]=2; assert(is_equal_approx(g.pickup_radius(),124.0*1.10*1.10))
	# 2. Клик по любой строке инвентаря и правильные единицы.
	quiet(g,1); g.gear=[3,4,5,6,7,8,10,0,0,9,0,0,0,0,0,0,0]; g.perks={"stride":2,"sprint":1,"frost":1}; g.gear[0]=5
	g.inventory_open=true; g.inventory_cursor=0
	for idx in [4,9,6,2,0]:
		click(g,g.ui.category(0 if idx in g.COMBAT_ITEMS else 1).get_center())
		click(g,g.ui.row(g.ui.entries(g).find(idx)).get_center())
		assert(g.inventory_cursor==idx)
	g.inventory_cursor=6; g.queue_redraw(); await process_frame
	g.inventory_cursor=1; g.queue_redraw(); await process_frame
	var rows_mag=g.item_stat_rows(0); assert(rows_mag[0]["unit"]=="radius")
	assert(g.stat_text(rows_mag[0]["base"],rows_mag[0]["unit"])=="+19,4 px")
	assert(g.stat_text(g.pickup_radius()-78.0*1.10*1.10,"radius").ends_with(" px") and not g.stat_text(16.0,"radius").contains("с"))
	assert(g.stat_text(g.item_stat_rows(1)[0]["current"],g.item_stat_rows(1)[0]["unit"]).ends_with(" px"))
	assert(g.stat_text(g.item_stat_rows(2)[2]["current"],g.item_stat_rows(2)[2]["unit"]).ends_with(" px"))
	assert(g.item_stat_rows(6)[0]["unit"]=="px" and g.stat_text(g.item_stat_rows(6)[0]["current"],"px").ends_with("px/с"))
	g.inventory_open=false
	# 3. Новые эпические награды, веса, отдельные слоты и эффекты.
	for pair in [[5,g.VEST_ID],[10,g.BACKPACK_ID],[15,g.DRONE_ID],[20,g.CORE_ID]]:
		assert(g.BOSS_REWARD_TABLES[pair[0]][2]==pair[1])
		assert(g.BOSS_REWARD_INFO[pair[1]]["rarity"]=="ЭПИЧЕСКИЙ")
		assert(g.roll_boss_rewards(pair[0],1,0.099)==[pair[1]] and g.roll_boss_rewards(pair[0],1,0.10).is_empty())
	var unique_ids={}
	for w in g.BOSS_WAVES:
		assert(g.BOSS_REWARD_TABLES[w].size()==3)
		for id in g.BOSS_REWARD_TABLES[w].slice(1):
			assert(not unique_ids.has(id) and g.BOSS_REWARD_INFO.has(id))
			unique_ids[id]=true
	# Жилет: отдельная экипировка, купол на 2 из 25 секунд, отталкивание и поглощение части урона.
	quiet(g,5); var guns=g.weapons.duplicate(); g.grant_boss_reward(g.VEST_ID)
	assert(g.vest_owned and g.back_item=="" and g.weapons==guns)
	var near=dummy(g,0,g.pos+Vector2(100,0)); var mid=dummy(g,0,g.pos+Vector2(150,0)); var far=dummy(g,0,g.pos+Vector2(260,0))
	var d1=near.p.distance_to(g.pos); var d2=mid.p.distance_to(g.pos); var d3=far.p.distance_to(g.pos)
	g.update_vest(0.01)
	assert(g.vest_time==g.VEST_DURATION and g.vest_cd==g.VEST_COOLDOWN)
	assert(near.p.distance_to(g.pos)>d1 and is_equal_approx(mid.p.distance_to(g.pos),d2) and is_equal_approx(far.p.distance_to(g.pos),d3))
	assert(g.VEST_DAMAGE_REDUCTION==0.2 and g.VEST_PUSH_RADIUS==144)
	g.gear[g.SHIELD]=0; g.shield=0.0; g.hp=g.cap; g.safe=0.0; g.vest_time=1.0
	g.hurt(20.0); assert(is_equal_approx(g.hp,g.cap-16.0))
	g.safe=0.0; g.hp=g.cap; g.vest_time=0.0; g.hurt(20.0); assert(is_equal_approx(g.hp,g.cap-20.0))
	g.vest_time=0.0; g.vest_cd=1.0; g.update_vest(0.1); assert(g.vest_time==0.0)
	# Дрон: отдельный слот, орбита, импульсы по трём ближайшим, независимый таймер.
	quiet(g,15); guns=g.weapons.duplicate(); g.grant_boss_reward(g.DRONE_ID)
	assert(g.drone_owned and g.weapons==guns and g.back_item=="")
	var targets=[]
	for i in 4: targets.append(dummy(g,0,g.pos+Vector2(35+i*27,0)))
	g.level=10; g.anim_time=0.0; g.drone_cd=0.0; g.effects.clear()
	g.update_drone(0.01)
	var struck=0
	for m in targets:
		if m.life<100.0: struck+=1
	assert(struck==3 and g.drone_cd==g.DRONE_INTERVAL and g.drone_flash>0.0 and g.effects.size()==3)
	assert(is_equal_approx(100.0-targets[0].life,g.DRONE_DAMAGE+g.DRONE_LEVEL_DAMAGE*g.level))
	var hp_after=[targets[0].life,targets[1].life,targets[2].life,targets[3].life]
	g.update_drone(0.1)
	assert([targets[0].life,targets[1].life,targets[2].life,targets[3].life]==hp_after)
	var dp=g.drone_position(); assert(dp.distance_to(g.pos)>35.0 and dp.distance_to(g.pos)<65.0)
	# Отрисовка экипировки и всех новых иконок добычи.
	g.back_item=g.BACKPACK_ID; g.queue_redraw(); await process_frame
	for id in [g.VEST_ID,g.DRONE_ID,g.CORE_ID]:
		g.loot_current={"type":"unique","id":id,"name":"Тест","color":g.BOSS_REWARD_INFO[id]["color"],"rarity":"ЭПИЧЕСКИЙ","badge":"ТЕСТ","bonus":"Проверка иконки"}
		g.loot_elapsed=1.0; g.queue_redraw(); await process_frame
	# Ядро склада сохраняется в профиле и остаётся доступным в следующем забеге.
	g.loot_current={}; g.loot_feed.clear()
	quiet(g,20); g.mute=true; g.test_mode=false; g.profile=ConfigFile.new(); g.save_path="user://unused_core082.cfg"; g.core_unlocked=false
	g.grant_boss_reward(g.CORE_ID)
	assert(g.core_unlocked)
	var saved=ConfigFile.new(); assert(saved.load("user://unused_core082.cfg")==OK and bool(saved.get_value("stats","core_unlocked",false)))
	DirAccess.remove_absolute(ProjectSettings.globalize_path("user://unused_core082.cfg"))
	g.test_mode=true; g.start(); assert(g.core_unlocked)
	# 4. Громила быстрее на 10%, боссы атакуют на 10% чаще, предупреждения не сокращены.
	quiet(g,11); var brute=dummy(g,4,g.pos+Vector2(420,0)); brute.p=g.pos+Vector2(420,0)
	var start_p=brute.p
	g.tick(0.1,Vector2.ZERO)
	var expected_speed=(40.0+11*2.6+(11-10)*11.0)*0.99
	assert(abs(start_p.distance_to(brute.p)-expected_speed*0.1)<0.05)
	assert(abs(g.BOSS_ATTACK_INTERVAL_P1/2.28-0.90)<0.001 and g.CORE_RHYTHM.max()<1.485 and g.CORE_RHYTHM.min()<1.1)
	# Урон Катушки, интервал рюкзака, шансы сердечек и параметры Щита не изменены.
	assert(g.BACKPACK_INTERVAL==0.085 and g.BACKPACK_DAMAGE==0.68 and g.BACKPACK_LEVEL_DAMAGE==0.034)
	assert(g.HEART_NORMAL_CHANCE==0.02 and g.HEART_BRUTE_CHANCE==0.03 and g.HEART_PICKUP_RADIUS==40.0)
	assert(g.SHIELD_RECHARGE_DELAY==5.0 and g.SHIELD_REFILL_TIME==25.0)
	assert(g.loot_item_bonus(2,1).contains("4,7") and g.gear[2]==0)
	# 5. Плашка модуля отделена от обычной добычи и не перекрывает карточку.
	workshop_reset(g.workshop); g.start(); g.note_time=0.0
	g.enqueue_loot({"type":"item","id":0,"name":"Магнит","color":g.WHITE,"rarity":"ОБЫЧНЫЙ","badge":"+1","bonus":"Тест"})
	var loot_before=g.loot_current.duplicate()
	assert(g.module_current.is_empty())
	g.enqueue_module_notice(0,2,"ДОСТИЖЕНИЕ")
	assert(not g.module_current.is_empty() and g.module_current["id"]==0 and g.module_current["part"]==2 and g.loot_current==loot_before)
	var mod_rect=g.MODULE_NOTICE; var loot_rect=g.loot_card_rect()
	assert(loot_rect!=null and not loot_rect.intersects(mod_rect) and g.module_notice_alpha()>=0.0)
	g.queue_redraw(); await process_frame
	g.update_module_notice(g.MODULE_NOTICE_TIME+0.1); assert(g.module_current.is_empty())
	# Интеграция с мастерской: разблокировка идёт в отдельную очередь, не в лут-карточку.
	g.start(); g.loot_feed.clear(); g.module_notices.clear(); g.module_current={}
	g.workshop.owned=[0,0,0,0,0]; g.workshop.active=[0,0,0,0,0]; g.workshop.gun=0; g.workshop.unlock(g,2,"ТЕСТ")
	assert(g.loot_feed.is_empty() and g.loot_current.is_empty())
	g.workshop.show_rewards(g); assert(g.module_current["id"]==0 and g.module_current["part"]==2 and g.loot_feed.is_empty())
	g.queue_redraw(); await process_frame
	# 6. Кликабельные кнопки результатов; старые горячие клавиши сохранены в коде ввода.
	quiet(g,4); g.finish(false); assert(g.mode=="dead")
	click(g,g.RESULT_AGAIN.get_center()); assert(g.mode=="run" and g.wave==1)
	g.finish(true); assert(g.mode=="won"); click(g,g.RESULT_HEROES.get_center()); assert(g.mode=="menu")
	g.queue_redraw(); await process_frame
	print("0.8.2 OK")
	quit(0)
func workshop_reset(w):
	w.owned=[0,0,0,0,0]; w.active=[0,0,0,0,0]; w.rewards=[]; w.preview_part=-1; w.preview_gun=-1
