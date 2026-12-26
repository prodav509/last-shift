extends SceneTree
func _initialize(): call_deferred("check")
func mob(g,kind,at):
	var m={"p":at,"kind":kind,"life":100.0,"max":100.0,"flash":0.0,"cd":2.0,"aim":at,"stride":0.0,"lift":0.0,"side":1.0,"ai_phase":0.0,"lunge":0.0,"ai_cd":0.0,"batk":"","bdir":Vector2.RIGHT}
	g.mobs.append(m); return m
func quiet(g,wave=1):
	g.start(); g.left=0; g.mobs.clear(); g.drops.clear(); g.hearts.clear(); g.boxes.clear(); g.boss_chests.clear(); g.rest=999.0; g.wave=wave; g.update_camera()
func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"; g.test_mode=true
	root.add_child(g); g.set_process(false)
	# 1. Рюкзак: почти в 3,5 раза чаще, с сохранением прежнего DPS.
	assert(g.BACKPACK_INTERVAL==0.085 and g.BACKPACK_DAMAGE==0.68 and is_equal_approx(g.BACKPACK_LEVEL_DAMAGE,0.034))
	for lv in [1,15,30,45]:
		var old_dps=(2.4+0.12*lv)/0.30
		var new_dps=(g.BACKPACK_DAMAGE+g.BACKPACK_LEVEL_DAMAGE*lv)/g.BACKPACK_INTERVAL
		assert(abs(new_dps-old_dps)<0.02)
	g.start(); g.left=0; g.mobs.clear(); g.drops.clear(); g.hearts.clear(); g.weapons=[-1,-1]; g.back_item=""
	assert(g.back_item=="" and not g.has_method("backpack_owned"))
	g.grant_boss_reward(g.BACKPACK_ID); assert(g.back_item==g.BACKPACK_ID)
	var target=mob(g,0,g.pos+Vector2(160,0)); g.backpack_cd=0.0; g.shots.clear()
	for i in 100: g.combat(0.01)
	assert(g.shots.size()>=11 and g.shots.size()<=13)
	for shot in g.shots:
		assert(shot.has("backpack") and shot.life>0.45 and shot.life<0.56 and is_equal_approx(shot.damage,g.BACKPACK_DAMAGE+g.BACKPACK_LEVEL_DAMAGE*g.level))
	assert(g.shots[0].p!=g.shots[1].p)
	# 2. Слот спины: пустой ID, нейтральная заглушка, рюкзак только после получения, точка расширения.
	g.start(); assert(g.back_item=="")
	g.queue_redraw(); await process_frame
	g.back_item="future_back_test"
	g.queue_redraw(); await process_frame
	assert(g.back_item=="future_back_test")
	g.back_item=""; g.grant_boss_reward(g.BACKPACK_ID)
	g.queue_redraw(); await process_frame
	assert(g.back_item==g.BACKPACK_ID)
	g.start(); assert(g.back_item=="")
	# 3. Громила: решение по прогнозируемой позиции, а не только по текущей дистанции.
	g.start(); g.left=0; g.mobs.clear(); g.wave=12; g.gun=999.0
	var brute=mob(g,4,g.pos+Vector2(80,0)); g.player_vel=Vector2.ZERO
	assert(g.brute_choose_attack(brute)=="near")
	brute.p=g.pos+Vector2(100,0); g.player_vel=Vector2(-190,0)
	assert(g.brute_choose_attack(brute)=="far")
	g.player_vel=Vector2(190,0)
	assert(g.brute_choose_attack(brute)=="near")
	g.player_vel=Vector2(0,190)
	assert(g.brute_choose_attack(brute)=="far")
	# Предупреждение и уклонение от ближнего сектора остаются как в 0.8.
	g.start(); g.left=0; g.mobs.clear(); g.wave=12; g.gun=999.0
	brute=mob(g,4,g.pos+Vector2(80,0)); brute.cd=g.BRUTE_WINDUP+0.01
	g.tick(0.05,Vector2.ZERO); assert(brute["batk"]=="near")
	g.pos=brute.p+Vector2(80,0); g.update_camera(); var hp0=g.hp
	for i in 30: g.tick(0.05,Vector2.ZERO)
	assert(g.hp==hp0 and g.bursts.size()==1 and g.bursts[0].has("sweep"))
	# 4. Щит: 5 секунд паузы, 25 секунд на полный заряд, удар сбрасывает паузу.
	assert(g.SHIELD_RECHARGE_DELAY==5.0 and g.SHIELD_REFILL_TIME==25.0)
	quiet(g,1); g.gear[g.SHIELD]=5; g.shield=g.shield_max(); g.shield_delay=0.0
	var max_shield=g.shield_max()
	g.hurt(3); assert(g.shield_delay==5.0)
	var s0=g.shield; g.tick(4.9,Vector2.ZERO); assert(g.shield==s0 and g.shield_delay>0.0)
	g.tick(0.2,Vector2.ZERO); assert(g.shield==s0 and g.shield_delay==0.0)
	g.tick(1.0,Vector2.ZERO); assert(g.shield>s0 and is_equal_approx(g.shield,s0+max_shield/25.0))
	g.hurt(1); assert(g.shield_delay==5.0)
	var after_hit=g.shield; g.tick(4.9,Vector2.ZERO); assert(g.shield==after_hit)
	for i in 60: g.tick(0.5,Vector2.ZERO)
	assert(g.shield==max_shield)
	g.begin_wave(); assert(g.shield==max_shield)
	# 5. Сердечки: шансы, размеры лечения, только подбор, без щита и перехила.
	assert(g.heart_drop_chance(0)>=0.01 and g.heart_drop_chance(0)<=0.02)
	assert(g.heart_drop_chance(2)>=0.01 and g.heart_drop_chance(2)<=0.02)
	assert(g.heart_drop_chance(4)==0.03 and g.heart_drop_chance(3)==0.0 and g.heart_drop_chance(2)==g.heart_drop_chance(0))
	assert(g.heart_heal_ratio(0)==0.05 and g.heart_heal_ratio(4)==0.10)
	seed(8101); var normal_drops=0; var brute_drops=0
	for i in 20000:
		if g.roll_heart_drop(0): normal_drops+=1
	for i in 10000:
		if g.roll_heart_drop(4): brute_drops+=1
	assert(normal_drops>350 and normal_drops<450)
	assert(brute_drops>250 and brute_drops<360)
	# Фактическое выпадение из обычного врага и Громилы.
	quiet(g,16); g.wave=16; g.hearts.clear(); g.kills=0
	for i in 600:
		g.spawn(0); g.hit(g.mobs.back(),100000.0); g.drops.clear()
	assert(g.hearts.size()>5 and g.hearts.size()<20)
	for h in g.hearts: assert(h["ratio"]==0.05 and not h["full"])
	g.hearts.clear()
	for i in 400:
		g.spawn(4); g.hit(g.mobs.back(),1000000.0); g.drops.clear()
	assert(g.hearts.size()>6 and g.hearts.size()<24)
	for h in g.hearts: assert(h["ratio"]==0.10 and h["full"])
	# Подбор: пол не трогает сердце; ранение лечит ровно процент максимума, не щит и не выше cap.
	quiet(g,16); g.gear[g.SHIELD]=5; g.shield=g.shield_max(); g.shield_delay=0.0
	var shield_before=g.shield; g.hp=g.cap
	g.hearts=[{"p":g.pos,"ratio":0.05,"age":0.0,"full":false}]
	g.tick(0.01,Vector2.ZERO); assert(g.hearts.size()==1 and g.hp==g.cap)
	g.hp=g.cap-50.0; var low_hp=g.hp
	g.tick(0.01,Vector2.ZERO)
	assert(g.hearts.is_empty() and is_equal_approx(g.hp,low_hp+g.cap*0.05) and g.shield==shield_before)
	g.hp=g.cap-2.0; g.hearts=[{"p":g.pos,"ratio":0.10,"age":0.0,"full":true}]
	g.tick(0.01,Vector2.ZERO)
	assert(g.hearts.is_empty() and is_equal_approx(g.hp,g.cap) and g.shield==shield_before)
	assert(is_equal_approx(g.heart_healed,g.cap*0.05+2.0) and g.hearts_picked==2)
	# 6. ИИ обычных врагов: упреждение/фланг, рывок, стрелок со стрейфом и упреждением пули; поздний урон/скорость.
	quiet(g,18); g.hp=g.cap
	var red=mob(g,0,g.pos+Vector2(220,0)); g.player_vel=Vector2(0,190)
	var p0=red.p; g.mob_move(red,0.2,80.0); var delta=red.p-p0
	assert(abs(delta.y)>0.15 and delta.x<-1.0)
	var tank=mob(g,1,g.pos+Vector2(120,0)); tank["ai_cd"]=0.0; p0=tank.p; g.mob_move(tank,0.2,130.0)
	assert(tank.hover==g.HOVER and tank.p==p0)
	g.mob_move(tank,g.HOVER,130.0)
	assert(tank.lunge>0.0 and tank.p==p0)
	g.mob_move(tank,0.1,130.0)
	assert(tank.p.x<p0.x)
	var shooter=mob(g,2,g.pos+Vector2(185,0)); shooter["ai_cd"]=0.0; p0=shooter.p; g.mob_move(shooter,0.2,55.0)
	assert(abs(shooter.p.y-p0.y)>1.0 and abs(shooter.p.x-p0.x)<abs(shooter.p.y-p0.y))
	# Разделение стаи: два почти совпавших врага расходятся.
	g.mobs.clear(); var a=mob(g,0,g.pos+Vector2(220,0)); var b=mob(g,0,g.pos+Vector2(221,0)); g.player_vel=Vector2.ZERO
	var sep0=a.p.distance_to(b.p); g.mob_move(a,0.1,80.0); g.mob_move(b,0.1,80.0)
	assert(a.p.distance_to(b.p)>sep0)
	# Поздняя скорость выше прежней формулы 14/волну; урон растёт только на поздних волнах.
	assert(g.wave_speed_bonus(20)>20*4+10*14 and g.wave_speed_bonus(10)==10*4)
	assert(g.late_mob_damage(10)==0 and g.late_mob_damage(20)==2 and g.late_mob_damage(15)==1)
	assert(g.mob_contact_damage(0)>12 and g.mob_bullet_damage(20)>g.mob_bullet_damage(10))
	quiet(g,1); g.wave=20; g.player_vel=Vector2(0,190); var shooter2=mob(g,2,g.pos+Vector2(180,0)); g.bullets.clear(); g.fire_bullet(shooter2)
	assert(g.bullets.size()==1 and g.bullets[0]["damage"]==g.mob_bullet_damage(20) and g.bullets[0].v.normalized().y>0.05)
	# 7. Боссы: усилен урон каждого, три луча Тарана и предупреждения на месте.
	var old={5:1.15,10:1.16,15:1.18,20:1.20}
	for w in g.BOSS_WAVES: assert(g.BOSS_DAMAGE_BUFF[w]>old[w])
	for w in [5,10,15,20]:
		quiet(g,w); g.wave=w; g.spawn(3); var boss_preview=g.mobs[0]
		assert(is_equal_approx(g.boss_damage(29),round(29*g.BOSS_DAMAGE_BUFF[w]*10)/10.0))
		if w==10:
			boss_preview.attack="lanes"; boss_preview.aim=g.pos; var zones=g.attack_zones(boss_preview)
			assert(zones.size()==3 and g.boss_damage(29)>36.0)
		if w==20: boss_preview.phase=2
	# Изолированный удар усиленной атаки снимает ощутимую часть полного здоровья.
	quiet(g,10); g.wave=10; g.spawn(3); var boss=g.mobs[0]; boss.attack="lanes"; boss.aim=g.pos; boss.cd=0.0; g.boss_tick(boss,0.01,1.0); g.tick(0.01,Vector2.ZERO)
	assert(g.hp<g.cap-36.0)
	g.mode="run"; g.back_item=g.BACKPACK_ID; g.gear[g.SHIELD]=5; g.shield=g.shield_max(); g.wave=10; g.boss_chests=[{"p":g.pos+Vector2(75,0),"wave":10,"pulse":0.0}]; g.hearts=[{"p":g.pos+Vector2(-40,10),"ratio":0.05,"age":0.2,"full":false},{"p":g.pos+Vector2(50,-20),"ratio":0.10,"age":0.2,"full":true}]
	g.queue_redraw(); await process_frame
	print("0.8.1 OK")
	quit(0)
