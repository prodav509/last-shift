extends SceneTree
func _initialize(): call_deferred("check")
func press(g,key):
	var e=InputEventKey.new(); e.physical_keycode=key; e.pressed=true; g._input(e)
func quiet(g):
	g.start(); g.left=0; g.mobs.clear(); g.boxes.clear(); g.drops.clear(); g.hearts.clear(); g.bullets.clear(); g.shots.clear(); g.energy_zones.clear(); g.note_time=0.0; g.gun=999.0; g.accident_planned_wave=-1
func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"; g.test_mode=true; g.mute=true
	root.add_child(g); g.set_process(false)
	# 1. Выделенный столбец «Сейчас» и отсутствие двойного плюса.
	quiet(g)
	g.gear=[5,5,5,5,5,5,5,0,0,5,0,0,0,0,0,0,0]
	var radius_rows=g.item_stat_rows(1)
	assert(radius_rows[0]["unit"]=="radius" and radius_rows[0]["gain"]>0)
	for row in radius_rows:
		assert(not g.stat_gain_text(row).contains("++"))
		if row["gain"]>0.0001: assert(g.stat_gain_text(row).begins_with("+"))
	assert(g.stat_gain_text(radius_rows[0]).ends_with(" px"))
	g.inventory_open=true; g.inventory_cursor=1; g.queue_redraw(); await process_frame
	g.inventory_cursor=0; g.queue_redraw(); await process_frame
	# 2. Отдельная панель статистики фактического урона; обнуление и сортировка.
	g.inventory_open=false
	quiet(g); g.wave=8; g.spawn(0); var mob=g.mobs[0]; mob.life=5.0; mob.max=5.0; mob.p=g.pos+Vector2(30,0); g.weapons=[0,-1]; g.cooldown=[0,0,0,0,0]; g.aim_time=0; g.safe=0
	assert(g.fire_pistol(1.032))
	assert(is_equal_approx(g.damage_stats.get("Пистолет",0.0),5.0))
	g.hit(mob,10.0,"Пила"); assert(is_equal_approx(g.damage_stats.get("Пила",0.0),0.0))
	quiet(g); g.wave=8; g.spawn(0); mob=g.mobs[0]; g.hit(mob,3.0,"Пила"); g.hit(mob,5.0,"Кристалл"); g.hit(mob,1.0,"Пила")
	assert(g.damage_ranked()[0]["name"]=="Кристалл" and g.damage_ranked()[1]["name"]=="Пила")
	assert(is_equal_approx(g.damage_stats["Пила"],4.0))
	g.damage_ranked(); g.damage_panel_open=true; g.queue_redraw(); await process_frame
	quiet(g); g.accident_planned_wave=-1; press(g,KEY_H); assert(g.damage_panel_open and g.mode=="pause")
	g.queue_redraw(); await process_frame
	press(g,KEY_H); assert(not g.damage_panel_open and g.mode=="run")
	g.finish(false); assert(not g.damage_panel_open and g.mode=="dead"); press(g,KEY_H); assert(g.damage_panel_open); g.queue_redraw(); await process_frame; press(g,KEY_H); assert(not g.damage_panel_open)
	quiet(g); assert(g.damage_stats.is_empty() and g.damage_ranked().is_empty())
	# 3. Ограничение разгона автомата: мягкое насыщение и минимальный интервал.
	assert(g.RIFLE_SOFT_PACE>=4.0 and g.RIFLE_SOFT_PACE<=6.0 and g.RIFLE_MIN_INTERVAL>0.0)
	quiet(g); g.wave=17; g.weapons=[2,-1]; g.ranks[2]=10; g.gear[3]=20; g.perks={"amplify":5,"haste":5}; g.spawn(0); g.mobs[0].p=g.pos+Vector2(120,0)
	var raw=g.attack_pace(); assert(raw>g.RIFLE_SOFT_PACE)
	g.cooldown[2]=0.0; assert(g.fire_rifle(raw)); var cd_raw=g.cooldown[2]
	var eff_raw=minf(raw,g.RIFLE_SOFT_PACE)+g.RIFLE_EXTRA_PACE_GAIN*maxf(0.0,raw-g.RIFLE_SOFT_PACE)
	assert(is_equal_approx(cd_raw,maxf(g.RIFLE_MIN_INTERVAL,g.weapon_interval(2,eff_raw))) and cd_raw>=g.RIFLE_MIN_INTERVAL-0.00001)
	# Даже за пределом мягкого порога дополнительные бонусы всё ещё дают прирост, но ограниченный.
	var eff4=minf(4.8,g.RIFLE_SOFT_PACE)+g.RIFLE_EXTRA_PACE_GAIN*maxf(0.0,4.8-g.RIFLE_SOFT_PACE)
	var eff5=minf(5.0,g.RIFLE_SOFT_PACE)+g.RIFLE_EXTRA_PACE_GAIN*maxf(0.0,5.0-g.RIFLE_SOFT_PACE)
	assert(eff5>eff4 and g.weapon_interval(2,eff5)<g.weapon_interval(2,eff4))
	for i in 20: g.cooldown[2]=0.0; g.fire_rifle(30.0); g.combat(0.001); assert(g.cooldown[2]>=g.RIFLE_MIN_INTERVAL-0.0011)
	# 4. Автоатака по движущейся фиолетовой цели немного упреждает, но не гарантирует попадание.
	quiet(g); g.wave=9; g.spawn(2); var purple=g.mobs[0]; g.weapons=[2,-1]; g.ranks[2]=1; g.shots.clear(); g.cooldown[2]=0.0; purple.p=g.pos+Vector2(200,0); purple.frame_vel=Vector2(0,120); g.player_vel=Vector2.ZERO; g.fire_rifle(1.032)
	var lead_shot=g.shots.back(); assert(lead_shot.v.y>0.0 and lead_shot.v.y<100.0)
	g.shots.clear(); purple.frame_vel=Vector2.ZERO; g.cooldown[2]=0.0; g.fire_rifle(1.032); assert(is_equal_approx(g.shots.back().v.y,0.0))
	assert(g.RIFLE_LEAD>0.0 and g.RIFLE_LEAD<1.0)
	# 5. Броня поздних мобов: видимая, умеренная, только часть обычных врагов.
	quiet(g); g.wave=15; for i in 18: g.spawn(0)
	var armored_count=0; for m in g.mobs: if m.get("armored",false): armored_count+=1
	assert(armored_count>0 and armored_count<g.mobs.size())
	for m in g.mobs:
		if m.get("armored",false):
			var before=m.life; g.hit(m,100.0,"Тест"); assert(is_equal_approx(before-m.life,90.0) and m.get("armor",0.0)==0.10); break
	g.queue_redraw(); await process_frame
	# 6. Ядро: барьер выше HP, не пропускает переполнение в здоровье; зона стала просторнее.
	assert(g.CORE_SAFE_RECT.get_area()>840.0*460.0)
	quiet(g); g.wave=20; g.weapons=[0,-1]; g.gun=999.0; g.spawn(3); var boss=g.mobs[0]; boss.p=g.pos+Vector2(200,0); g.hit(boss,boss.max*0.6)
	g.boss_tick(boss,0.01,100); assert(boss.phase==2 and boss.energy_shield>0.0)
	var hp_before=boss.life; var shield_before=boss.energy_shield
	g.hit(boss,shield_before+9999.0,"Тест")
	assert(is_equal_approx(boss.life,hp_before) and boss.energy_shield==0.0)
	g.hit(boss,100.0,"Тест"); assert(is_equal_approx(boss.life,hp_before-100.0))
	g.queue_redraw(); await process_frame
	# 7. Синергии: автоматическое включение на 5+5, уведомление и эффекты.
	quiet(g); g.add_item_rank(1,5); g.add_item_rank(2,5)
	assert(g.synergy_active("storm") and g.synergy_notice.name=="Ледяная молния" and g.synergy_notice_time>0.0)
	assert(g.SYNERGIES.size()==8)
	g.weapons=[-1,-1]; g.gear=[0,5,5,0,0,0,0,0,0,0,0,0,0,0,0,0,0]; g.perks.clear(); g.zap=0.0; g.left=0; g.wave=7; g.spawn(0); g.mobs[0].p=g.pos+Vector2(240,0); var frost_target=g.mobs[0]
	g.combat(0.01); assert(g.zap>0.0 and float(frost_target.get("frost_stun",0.0))>0.0)
	g.queue_redraw(); await process_frame
	quiet(g); g.gear[4]=5; g.gear[6]=5; g.perks.clear(); g.active_synergies.clear(); g.refresh_synergies(); assert(g.synergy_active("whirl"))
	g.saw=100.0; g.zap=100.0; g.ice_cd=100.0; g.back_item=""; g.cooldown=[0,0,0,0,0]
	var a0=g.saw_angle; g.combat(0.1); var whirl_delta=g.saw_angle-a0
	g.active_synergies["whirl"]=false; g.saw=100.0; g.zap=100.0; g.ice_cd=100.0; var a1=g.saw_angle; g.combat(0.1); var plain_delta=g.saw_angle-a1
	assert(is_equal_approx(whirl_delta,plain_delta*1.18))
	quiet(g); g.add_item_rank(g.SHIELD,5); g.add_item_rank(5,5); assert(g.synergy_active("regen"))
	g.cap=200; g.hp=100; g.shield=g.shield_max(); g.wave=2; g.left=0; g.mobs.clear(); g.drops=[[g.pos,1,0.0]]; g.safe=100.0
	g.tick(0.016,Vector2.ZERO); var regen_gain=g.hp-100.0
	assert(regen_gain>0.0)
	quiet(g); g.add_item_rank(0,5); g.add_item_rank(3,5); assert(g.synergy_active("collect"))
	g.wave=2; g.left=0; g.mobs.clear(); g.drops=[[g.pos+Vector2(70,0),0,1.0]]
	var d0=g.drops[0][0]; g.tick(0.01,Vector2.ZERO); var fast=g.pos.distance_to(g.drops[0][0]) if not g.drops.is_empty() else 0.0
	assert(fast<70.0)
	g.inventory_open=true; g.inventory_synergy_open=true; g.queue_redraw(); await process_frame; g.inventory_open=false; g.inventory_synergy_open=false
	# 8. Авария: предупреждение, тьма, пять разных существ, бесплатный ящик и следующая волна.
	assert(g.ACCIDENT_CHANCE==0.20 and g.ENERGY_NAMES.size()==5)
	quiet(g); g.accident_planned_wave=3; g.wave=3; g.accident_stage=0; g.boxes=[]; g.begin_wave()
	assert(g.accident_stage==1 and g.mobs.is_empty() and g.boxes.is_empty() and g.left==0)
	g.queue_redraw(); await process_frame
	g.tick(0.02,Vector2.ZERO); assert(g.accident_stage==1)
	g.accident_timer=0.001; g.tick(0.01,Vector2.ZERO); assert(g.accident_stage==2 and g.mobs.size()==5 and g.accident_chest.is_empty())
	var types={}; for m in g.mobs: assert(m.kind==5 and m.life>0.0); types[int(m.energy_type)]=m
	assert(types.size()==5)
	assert(g.accident_dark() and is_equal_approx(g.attack_range(2),g.AIM_RANGES[2]*0.5))
	g.queue_redraw(); await process_frame
	# Ранняя авария слабее поздней по здоровью и урону.
	quiet(g); g.wave=3; g.spawn_energy(0); var early_hp=g.mobs[0].max; var early_dmg=g.energy_damage(); quiet(g); g.wave=16; g.spawn_energy(0); assert(g.mobs[0].max>early_hp and g.energy_damage()>early_dmg)
	quiet(g); g.accident_planned_wave=4; g.wave=4; g.accident_stage=0; g.begin_wave(); g.accident_timer=0.001; g.tick(0.01,Vector2.ZERO); types={}; for m in g.mobs: types[int(m.energy_type)]=m
	assert(types.size()==5)
	g.bullets.clear(); g.energy_zones.clear(); var z0=types[0]; z0.energy_cd=0.0; g.energy_tick(z0,0.01); assert(z0.energy_release>0 and g.bullets.is_empty()); g.energy_tick(z0,0.6); assert(g.bullets.size()==1)
	types[1].energy_cd=0.0; g.energy_tick(types[1],0.01); assert(g.energy_zones.size()==3 and is_equal_approx(g.energy_zones[0].r,46.0))
	types[2].energy_cd=0.0; g.energy_tick(types[2],0.01); assert(g.energy_zones.size()==4 and g.energy_zones[3].inner==54 and g.energy_zones[3].r==132)
	g.bullets.clear(); types[3].energy_cd=0.0; g.energy_tick(types[3],0.01); assert(types[3].energy_release>0); g.energy_tick(types[3],0.6); assert(g.bullets.size()==6)
	types[4].p=g.pos+Vector2(95,0); types[4].energy_cd=0.0; g.energy_tick(types[4],0.01); assert(g.energy_zones.size()==5 and is_equal_approx(g.energy_zones[4].r,145.0))
	g.queue_redraw(); await process_frame
	for e in g.mobs.duplicate(): g.hit(e,99999999.0,"Тест")
	assert(g.mobs.is_empty()); g.update_accident(0.0); assert(g.accident_stage==3 and not g.accident_chest.is_empty())
	g.queue_redraw(); await process_frame
	g.pos=g.accident_chest.p; var coins_before=g.coins; var opened_before=g.opened
	press(g,KEY_E)
	assert(g.coins==coins_before and not g.loot_current.is_empty() or g.pending_weapon>=0)
	assert(g.accident_stage==0 and g.accident_chest.is_empty() and g.opened==opened_before)
	if g.pending_weapon>=0:
		g.resolve_weapon(g.weapons.find(g.pending_weapon) if g.weapons.has(g.pending_weapon) else 0)
	for i in 15: g.tick(0.05,Vector2.ZERO)
	assert(g.wave==5)
	print("0.8.6 OK")
	quit(0)
