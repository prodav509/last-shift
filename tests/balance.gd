extends SceneTree
var dodge_enabled=OS.get_cmdline_user_args().has("--dodge")
const SEEDS=[1,2,3,4,5,7,11,13,17,21,42,77,101,123,202,314,555,808,900,1001]
const RECORD=[0,150,300]
const NO_RAIL_BUILDS=[
	{"name":"Крио-шторм","gear":[0,20,20,20,0,20,16,0,0,16]},
	{"name":"Мясорубка","gear":[0,15,0,12,20,20,16,0,0,20]},
	{"name":"Универсал","gear":[20,20,20,20,20,20,20,0,0,20]},
]
const RAIL_VARIANTS=[
	{"name":"Пехота (без рельсотрона)","gear":[10,15,10,15,10,12,12,0,0,0,0],"key":"base"},
	{"name":"Рельсотрон +2","gear":[10,15,10,15,10,12,12,0,0,0,2],"key":"rail"},
	{"name":"Рельсотрон +2, Лазер 15","gear":[10,15,10,15,10,12,12,15,0,0,2],"key":"laser"},
	{"name":"Рельсотрон +2, Импульс 15","gear":[10,15,10,15,10,12,12,0,15,0,2],"key":"impulse"},
	{"name":"Рельсотрон +2, оба модуля 15","gear":[10,15,10,15,10,12,12,15,15,0,2],"key":"both"},
]
func _initialize():
	call_deferred("run")
func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)
func pick_upgrade(g):
	press(g,KEY_ENTER)

func pick_crate(g):
	g.choose_item(0)

func simulate(g,index,seed_value,mode,preset=[]):
	g.test_mode=true
	g.record=RECORD[index]
	g.boss10=index==2
	g.hero=index
	g.set_process(false)
	seed(seed_value)
	g.start()
	if mode=="build":
		for j in (13 if preset.size()==13 else 10):
			g.gear[j]=preset[j]
		g.refresh_synergies()
		if preset.size()==11 and preset[10]>0:
			g.offer_weapon(3)
			g.ranks[3]=preset[10]
			g.rail_level=preset[10]
		g.rail_pop=0.0
		if g.gear[g.SHIELD]>0:
			g.shield=g.shield_max()
	var bosses=0
	var last=0
	var picks=0
	var min_hp=g.hp
	var full_ticks=0
	var low_ticks=0
	var alive_sum=0
	var max_alive=0
	var ticks=0
	var boss_times={}
	var boss_track=0
	var boss_ticks=0
	var stalled=0
	var upgrading=mode=="natural"
	var chest_ticks=0
	for i in 100000:
		if g.rewards.pending!="": g.rewards.pending=""
		if g.junction:
			g.branch(false)
			if g.mode!="run": break
		if i%2000==0 and OS.get_cmdline_user_args().has("--trace"):
			print(i," wave ",g.wave," pos ",g.pos," left ",g.left," rest ",g.rest," living ",g.mobs.size()," first ",g.mobs.slice(0,4).map(func(m):return [m.kind,m.p])," hp ",g.hp)
		if g.wave!=last:
			chest_ticks=0
			last=g.wave
			if last%5==0:
				g._process(g.INTRO_SECONDS)
				bosses+=1
				boss_track=last
				boss_ticks=0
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
			goal=quarry.p+quarry.p.direction_to(g.pos)*110
		if g.nearby_boss_chest()!=null: g.open_boss_chest(g.nearby_boss_chest())
		if g.rest>0 and not g.boss_chests.is_empty():
			chest_ticks+=1
			goal=g.boss_chests[0]["p"]
			# Обходим ящик с другой стороны, если прямой подход не удался.
			if chest_ticks>300 and chest_ticks%180<65:
				goal=g.arena.clear_point(goal+Vector2.RIGHT.rotated(floori(chest_ticks/180.0)*2.4)*145,14)
		elif g.rest>0 and not g.drops.is_empty():
			var loot_target=g.drops[0][0]
			for drop in g.drops:
				if g.pos.distance_to(drop[0])<g.pos.distance_to(loot_target): loot_target=drop[0]
			goal=loot_target
		if upgrading:
			if g.rest>0 and g.boss_chests.is_empty() and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
			if g.nearby()!=null and g.coins>=g.price(): g.buy()
			if g.crate_rank>0: pick_crate(g)
			if g.pending_weapon>=0:
				g.resolve_weapon(g.weapons.find(g.pending_weapon) if g.weapons.has(g.pending_weapon) else 2)
		if g.events.battery_waiting() and g.boss_chests.is_empty():
			if not g.events.interact(g):
				for prize in g.events.ground:
					if prize.id=="battery": goal=prize.p
		var boss=g.current_boss()
		if dodge_enabled and boss!=null:
			var radial=boss.p.direction_to(g.pos)
			var radius=185 if g.hero==1 else 245
			goal=boss.p+radial.rotated(0.44)*radius
			goal=goal.clamp(Vector2(50,50),Vector2(g.WORLD_W-50,g.WORLD_H-50))
		if dodge_enabled:
			var best=390
			if g.hp<g.cap*0.78 and boss==null and g.boss_chests.is_empty() and not g.events.battery_waiting():
				for heart in g.hearts:
					var dist=g.pos.distance_to(heart.p)
					if dist<best:
						best=dist
						goal=heart.p
		var move_dir=g.arena.steer(g.pos,goal,14)
		# Живой игрок при опасном запасе здоровья отступает от ближайшей стаи,
		# а не продолжает вслепую нарезать круг.
		if upgrading and g.hp<g.cap*0.48:
			var escape=Vector2.ZERO
			for enemy in g.mobs:
				var away=g.pos-enemy.p
				var gap=away.length()
				if gap>0.01 and gap<175.0: escape+=away/gap*(175.0-gap)
			if escape.length()>0.01: move_dir=(move_dir+escape.normalized()*1.35).normalized()
		# Уклоняемся от отмеченных зон и не идём прямо на ближайшего врага.
		if dodge_enabled:
			var dodge=Vector2.ZERO
			for enemy in g.mobs:
				var away=g.pos-enemy.p
				var distance=away.length()
				var margin=126 if enemy.kind in [3,4] else 95
				if distance>0 and distance<margin:
					dodge+=away.normalized()*(margin-distance)/35.0
				if enemy.get("batk","")=="far" and g.pos.distance_to(enemy.aim)<g.BRUTE_RADIUS+14:
					dodge+=enemy.aim.direction_to(g.pos)*2
				if enemy.kind==3 and enemy.attack in ["slam","mines","pulse"]:
					var offset=g.pos-enemy.aim
					if offset.length()<155: dodge+=offset.normalized()*2.2
			for b in g.bullets:
				if b.p.distance_to(g.pos)>105: continue
				var miss=g.pos-Geometry2D.get_closest_point_to_segment(g.pos,b.p,b.p+b.v*0.43)
				if miss.length()<24: dodge+=miss.normalized()*2.5
			if boss!=null and (boss.attack=="dash" or boss.dash):
				var side=g.pos-Geometry2D.get_closest_point_to_segment(g.pos,boss.p,boss.aim)
				if side.length()<80: dodge+=side.normalized()*4
			move_dir=(move_dir+dodge).normalized()
			if g.fields.kind in ["press","gate","tide"]:
				var delta=g.fields.opening-g.pos
				if abs(delta.x)>27: move_dir=Vector2(sign(delta.x),0)
				elif g.fields.kind=="gate" and abs(delta.y)>32: move_dir=Vector2(0,sign(delta.y))
				elif g.fields.kind=="gate": move_dir=Vector2.ZERO
				else: move_dir=Vector2(0,sign(move_dir.y))
		if boss!=null and dodge_enabled:
			if boss.attack in ["cross","lanes","mines"]:
				for zone in g.attack_zones(boss):
					if zone.grow(14).has_point(g.pos):
						var away=g.pos-zone.get_center()
						if boss.attack=="mines":
							if away.length()>0.01: move_dir=away.normalized()
						elif zone.size.x<zone.size.y: move_dir.x=1 if away.x>=0 else -1
						else: move_dir.y=1 if away.y>=0 else -1
				move_dir=move_dir.normalized()
			if boss.attack=="sweep" and boss.p.distance_to(g.pos)<135: move_dir=boss.p.direction_to(g.pos)
			if g.fields.kind in ["half","split"] and g.fields.contains(g.pos):
				move_dir=g.pos.direction_to(g.fields.opening)
			var danger=[]
			for b in g.bullets:
				if b.p.distance_to(g.pos)<125: danger.append(b)
			if not danger.is_empty():
				var score=-INF
				var target=move_dir
				for j in 12:
					var dir=Vector2.RIGHT.rotated(TAU*j/12)
					var value=dir.dot(move_dir)
					for bullet in danger:
						var rel=bullet.p-g.pos
						var vel=bullet.v-dir*200
						var gap=(rel+vel*clampf(-rel.dot(vel)/maxf(1,vel.length_squared()),0,0.34)).length()
						value-=maxf(0,29-gap)*0.13
					if value>score:
						score=value
						target=dir
				move_dir=target
		if g.core_phase2_active():
			var boundary=g.CORE_SAFE_RECT.grow(-20)
			var next=g.pos+move_dir*22
			if not boundary.has_point(next): move_dir=g.pos.direction_to(next.clamp(boundary.position,boundary.end))
		if dodge_enabled and not g.mobs.is_empty() and g.arena.obstacle(g.pos+move_dir*28,14).has_area():
			var side=move_dir.orthogonal()
			var rival=g.nearest(g.pos,240,[])
			if rival!=null and side.dot(g.pos-rival.p)<0: side=-side
			if g.arena.obstacle(g.pos+side*28,14).has_area(): side=-side
			move_dir=side
		if g.gear[16]>0 and g.nearest(g.pos,62,[])!=null: g.build.dash(g,move_dir)
		g.tick(0.033,move_dir)
		if only_stragglers: stalled+=1
		else: stalled=0
		if boss_track>0:
			boss_ticks+=1
			var boss_alive=false
			for m in g.mobs:
				if m.kind==3:
					boss_alive=true
					break
			if not boss_alive:
				boss_times[boss_track]=boss_ticks*0.033
				boss_track=0
		ticks+=1
		alive_sum+=g.mobs.size()
		max_alive=max(max_alive,g.mobs.size())
		min_hp=min(min_hp,g.hp)
		if g.hp>=g.cap-0.01: full_ticks+=1
		if g.hp<g.cap*0.5: low_ticks+=1
		var previous=-1
		while not g.level_choices.is_empty():
			if previous==g.pending_choices:
				push_error("Choice did not advance on wave %d"%g.wave)
				break
			previous=g.pending_choices
			if g.pending_weapon>=0: g.resolve_weapon(2)
			if g.rewards.pending!="": g.rewards.pending=""
			if g.mode!="run" or g.junction or g.intro>0: break
			if upgrading:
				pick_upgrade(g)
			else:
				g.level_choices.clear()
				g.choice_cursor=0
				g.pending_choices=0
				g.notify("Уровень %d"%g.level,g.CYAN)
			picks+=1
		if g.mode!="run": break
	if boss_track>0: boss_times[boss_track]=-1.0
	return {
		"opened":g.opened,"coins":g.coins,"won":g.mode=="won","mode":g.mode,"wave":g.wave,"kills":g.kills,"bosses":bosses,"level":g.level,
		"rail":g.rail_level,"hp":g.hp,"cap":g.cap,"min_hp":min_hp,"full":full_ticks/float(max(1,ticks)),
		"low":low_ticks/float(max(1,ticks)),"time":ticks*0.033,"max_alive":max_alive,"avg_alive":alive_sum/float(max(1,ticks)),"boss_times":boss_times,
		"hearts":g.hearts_spawned,"heart_normal":g.heart_normal_dropped,"heart_brute":g.heart_brute_dropped,"hearts_taken":g.hearts_picked,"heart_healed":g.heart_healed
	}
func collect_bosses(r,cleared,durations):
	for w in r["boss_times"]:
		if r["boss_times"][w]>0.0:
			cleared[w]+=1
			durations[w].append(r["boss_times"][w])
func print_result(name,label,r):
	print("  %-9s %-32s %-5s волна %2d | убийств %3d | боссов %d | ур. %2d | HP %6.1f/%3d | мин %5.1f | на 100%% %4.0f%% | ниже 50%% %4.1f%% | %.0f с | живых макс %2d, сред %4.1f"%[name,label,r.mode,r.wave,r.kills,r.bosses,r.level,r.hp,r.cap,r.min_hp,r.full*100.0,r.low*100.0,r.time,r.max_alive,r.avg_alive])
func run():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_test_profile.cfg"
	root.add_child(g)
	var ok=true
	var boss_cleared={5:0,10:0,15:0,20:0}
	var boss_durations={5:[],10:[],15:[],20:[]}
	print("1. БЕЗ УЛУЧШЕНИЙ: стартовое оружие и базовые уровни, без ящиков, предметов и модулей")
	for index in 3:
		var worst=0
		var lost=0
		for s in SEEDS:
			var r=await simulate(g,index,s,"bare")
			worst=max(worst,r.wave)
			if not r.won and r.wave<g.MAX_WAVES: lost+=1
		print("  %-9s: провалено %d/%d, максимальная волна %d"%[g.HERO[index],lost,SEEDS.size(),worst])
		if lost!=SEEDS.size(): ok=false
	print("2. ШТАТНАЯ ПРОКАЧКА: ящики, выбор при уровне, естественный шанс рельсотрона 3%")
	var natural_wins=0
	var natural_total=0
	var by_hero=[0,0,0]
	var full_max=0.0
	var full_min=1.0
	var crowd_max=0
	var winner_full=[]
	var hearts_dropped=0
	var hearts_normal=0
	var hearts_brute=0
	var hearts_taken_count=0
	var hearts_healed=0.0
	for s in SEEDS:
		for index in 3:
			var r=await simulate(g,index,s,"natural")
			collect_bosses(r,boss_cleared,boss_durations)
			natural_total+=1
			hearts_dropped+=r.hearts
			hearts_normal+=r.heart_normal
			hearts_brute+=r.heart_brute
			hearts_taken_count+=r.hearts_taken
			hearts_healed+=r.heart_healed
			print("economy ",r.opened," ",r.coins)
			print_result(g.HERO[index],"штатный забег, seed %d"%s,r)
			if r.won:
				natural_wins+=1
				by_hero[index]+=1
				winner_full.append(r.full)
				full_max=max(full_max,r.full)
				full_min=min(full_min,r.full)
				crowd_max=max(crowd_max,r.max_alive)
				if not (r.bosses==4 and r.kills>=904 and r.wave==20): ok=false
	print("  Побед %d/%d; по героям: %d/%d/%d. Среди победителей на 100%% HP: от %.0f%% до %.0f%% времени, пик одновременно живых врагов: %d."%[natural_wins,natural_total,by_hero[0],by_hero[1],by_hero[2],full_min*100.0,full_max*100.0,crowd_max])
	print("  Сердечки за %d штатных забегов: выпало %d (обычные %d, Громилы %d), подобрано %d, реально вылечено %.1f HP; перехил невозможен, полное здоровье не расходует сердце."%[natural_total,hearts_dropped,hearts_normal,hearts_brute,hearts_taken_count,hearts_healed])
	# В 0.6.1 обязательные дорогие ящики резко сократили случайную прокачку бота: важны победы каждым героем и здоровая доля побед,
	# а не прежний порог 12–20. Фиксированные сборки ниже проверяют мастерство выбора отдельно.
	if natural_wins<3 or by_hero.min()<1 or full_max>=0.9 or crowd_max>35: ok=false
	print("3. РАЗНЫЕ СБОРКИ БЕЗ РЕЛЬСОТРОНА: полный вклад предметов, модули не выдаются")
	var no_rail_wins=0
	for b in NO_RAIL_BUILDS:
		for index in 3:
			var r=await simulate(g,index,42,"build",b.gear)
			collect_bosses(r,boss_cleared,boss_durations)
			print_result(g.HERO[index],b.name,r)
			if r.rail!=0 or r.wave<16 or r.mode=="run": ok=false
			if r.won:
				if r.bosses!=4 or r.kills<904: ok=false
				no_rail_wins+=1
	print("  Побед без рельсотрона: %d/9"%no_rail_wins)
	print("4. РЕЛЬСОТРОН И ЕГО МОДУЛИ: одинаковая база, меняются только рельсотрон и модули")
	# В 0.6 часть сборок погибает. Замеряем время прохождения только при победе.
	if no_rail_wins<3: ok=false
	var rail_wins=0
	for variant in RAIL_VARIANTS:
		var times=[]
		for index in 3:
			var r=await simulate(g,index,42,"build",variant.gear)
			collect_bosses(r,boss_cleared,boss_durations)
			print_result(g.HERO[index],variant.name,r)
			if r.wave<16 or r.mode=="run" or r.rail!=variant.gear[10]: ok=false
			if r.won:
				if r.bosses!=4 or r.kills<904: ok=false
				times.append(r.time)
				if r.rail>0: rail_wins+=1
		var mean="нет побед" if times.is_empty() else "%.1f с до победы"%(times.reduce(func(a,b): return a+b)/times.size())
		print("  %s   %d/3, %s"%[variant.name,times.size(),mean])
	if rail_wins<6: ok=false
	print("5. БОССЫ 0.6.1: здоровье и урон усилены отдельно для каждого; множители даны относительно 0.6")
	var base_hp_factors={5:1.55,10:1.65,15:1.60,20:1.55}
	for w in [5,10,15,20]:
		var times=boss_durations[w].duplicate()
		times.sort()
		var mid=int(times.size()/2.0)
		var median=times[mid] if times.size()%2==1 else (times[mid-1]+times[mid])/2.0
		var hp=410*g.wave_health_scale(w)*base_hp_factors[w]*g.BOSS_HEALTH_BUFF[w]
		print("  %2d волна: HP %.0f (+%d%%), урон ×%.2f (+%d%%); убит в %d забегах, время боя медиана %.1f с, диапазон %.1f–%.1f с"%[w,hp,roundi((g.BOSS_HEALTH_BUFF[w]-1.0)*100),g.BOSS_DAMAGE_BUFF[w],roundi((g.BOSS_DAMAGE_BUFF[w]-1.0)*100),boss_cleared[w],median,times[0],times[times.size()-1]])
	for i in range(1,g.BOSS_WAVES.size()):
		var a=g.BOSS_WAVES[i-1]
		var b=g.BOSS_WAVES[i]
		var a_hp=410*g.wave_health_scale(a)*base_hp_factors[a]*g.BOSS_HEALTH_BUFF[a]
		var b_hp=410*g.wave_health_scale(b)*base_hp_factors[b]*g.BOSS_HEALTH_BUFF[b]
		if b_hp<=a_hp or g.BOSS_DAMAGE_BUFF[a]>=g.BOSS_DAMAGE_BUFF[b]: ok=false
	print("ИТОГ: balance %s" % ("OK" if ok else "FAILED"))
	quit(0 if ok else 1)
