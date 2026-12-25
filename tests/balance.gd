extends SceneTree
const SEEDS=[1,2,3,4,5,7,11,42]
const RECORD=[0,150,300]
const NO_RAIL_BUILDS=[
	{"name":"Крио-шторм","gear":[0,25,25,22,0,22,18,0,0,0]},
	{"name":"Мясорубка","gear":[0,15,0,12,22,20,16,0,0,0]},
	{"name":"Универсал","gear":[14,14,14,14,14,14,14,0,0,0]},
]
const RAIL_VARIANTS=[
	{"name":"Пехота (без рельсотрона)","gear":[10,15,10,15,10,12,12,0,0,0],"key":"base"},
	{"name":"Рельсотрон +2","gear":[10,15,10,15,10,12,12,0,0,2],"key":"rail"},
	{"name":"Рельсотрон +2, Лазер 15","gear":[10,15,10,15,10,12,12,15,0,2],"key":"laser"},
	{"name":"Рельсотрон +2, Импульс 15","gear":[10,15,10,15,10,12,12,0,15,2],"key":"impulse"},
	{"name":"Рельсотрон +2, оба модуля 15","gear":[10,15,10,15,10,12,12,15,15,2],"key":"both"},
]
func _initialize():
	call_deferred("run")
func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)
func simulate(g,index,seed_value,mode,preset=[]):
	g.test_mode=true
	g.record=RECORD[index]
	g.boss10=index==2
	g.hero=index
	g.set_process(false)
	seed(seed_value)
	g.start()
	if mode=="build":
		for j in 9:
			g.gear[j]=preset[j]
		if preset[9]>0:
			g.offer_weapon(3)
			g.ranks[3]=preset[9]
			g.rail_level=preset[9]
		g.rail_pop=0.0
	var bosses=0
	var last=0
	var picks=0
	var min_hp=g.hp
	var full_ticks=0
	var low_ticks=0
	var alive_sum=0
	var max_alive=0
	var ticks=0
	var upgrading=mode=="natural"
	for i in 100000:
		if g.wave!=last:
			last=g.wave
			if last%5==0: bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(g.WORLD_W/2.0+400.0*cos(i*0.024),g.WORLD_H/2.0+180.0*sin(i*0.024))
		if upgrading:
			if g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
			if g.nearby()!=null and g.coins>=g.price(): g.buy()
			if g.pending_weapon>=0:
				g.resolve_weapon(g.weapons.find(g.pending_weapon) if g.weapons.has(g.pending_weapon) else 2)
		g.tick(0.033,g.pos.direction_to(goal))
		ticks+=1
		alive_sum+=g.mobs.size()
		max_alive=max(max_alive,g.mobs.size())
		min_hp=min(min_hp,g.hp)
		if g.hp>=g.cap-0.01: full_ticks+=1
		if g.hp<g.cap*0.5: low_ticks+=1
		while not g.level_choices.is_empty():
			if upgrading:
				press(g,KEY_ENTER)
			else:
				g.level_choices.clear()
				g.choice_cursor=0
				g.pending_choices=0
				g.notify("Уровень %d"%g.level,g.CYAN)
			picks+=1
		if g.mode!="run": break
	return {
		"opened":g.opened,"coins":g.coins,"won":g.mode=="won","mode":g.mode,"wave":g.wave,"kills":g.kills,"bosses":bosses,"level":g.level,
		"rail":g.rail_level,"hp":g.hp,"cap":g.cap,"min_hp":min_hp,"full":full_ticks/float(max(1,ticks)),
		"low":low_ticks/float(max(1,ticks)),"time":ticks*0.033,"max_alive":max_alive,"avg_alive":alive_sum/float(max(1,ticks))
	}
func print_result(name,label,r):
	print("  %-9s %-32s %-5s волна %2d | убийств %3d | боссов %d | ур. %2d | HP %6.1f/%3d | мин %5.1f | на 100%% %4.0f%% | ниже 50%% %4.1f%% | %.0f с | живых макс %2d, сред %4.1f"%[name,label,r.mode,r.wave,r.kills,r.bosses,r.level,r.hp,r.cap,r.min_hp,r.full*100.0,r.low*100.0,r.time,r.max_alive,r.avg_alive])
func run():
	var g=load("res://warehouse.tscn").instantiate()
	root.add_child(g)
	var ok=true
	print("1. БЕЗ УЛУЧШЕНИЙ: стартовое оружие и базовые уровни, без ящиков, предметов и модулей")
	for index in 3:
		var worst=0
		var lost=0
		for s in SEEDS:
			var r=await simulate(g,index,s,"bare")
			worst=max(worst,r.wave)
			if not r.won and r.wave<g.MAX_WAVES: lost+=1
		print("  %-9s: провалено %d/8, максимальная волна %d"%[g.HERO[index],lost,worst])
		if lost!=8: ok=false
	print("2. ШТАТНАЯ ПРОКАЧКА: ящики, выбор при уровне, естественный шанс рельсотрона 3%")
	var natural_wins=0
	var natural_total=0
	var by_hero=[0,0,0]
	var full_max=0.0
	var full_min=1.0
	var crowd_max=0
	var winner_full=[]
	for s in SEEDS:
		for index in 3:
			var r=await simulate(g,index,s,"natural")
			natural_total+=1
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
	# У бота должны быть и победы, и поражения. Каждый герой должен пройти хотя бы половину забегов.
	if natural_wins<16 or natural_wins>=natural_total or by_hero.min()<4 or full_max>=0.9 or crowd_max>55: ok=false
	print("3. РАЗНЫЕ СБОРКИ БЕЗ РЕЛЬСОТРОНА: полный вклад предметов, модули не выдаются")
	var no_rail_wins=0
	for b in NO_RAIL_BUILDS:
		for index in 3:
			var r=await simulate(g,index,42,"build",b.gear)
			print_result(g.HERO[index],b.name,r)
			if r.won and r.rail==0 and r.bosses==4 and r.kills>=904:
				no_rail_wins+=1
			else: ok=false
	print("  Побед без рельсотрона: %d/9"%no_rail_wins)
	print("4. РЕЛЬСОТРОН И ЕГО МОДУЛИ: одинаковая база, меняются только рельсотрон и модули")
	var averages={}
	for variant in RAIL_VARIANTS:
		var sum_time=0.0
		var variant_wins=0
		for index in 3:
			var r=await simulate(g,index,42,"build",variant.gear)
			print_result(g.HERO[index],variant.name,r)
			sum_time+=r.time
			if r.won and r.bosses==4 and r.kills>=904: variant_wins+=1
			else: ok=false
		averages[variant.key]=sum_time/3.0
		print("  %-34s побед %d/3, среднее время забега %.1f с" % [variant.name,variant_wins,averages[variant.key]])
	var base_time=averages["base"]
	print("  Ускорение зачистки относительно «Пехоты»: рельсотрон +2 — %.1f%%, с Лазером — %.1f%%, с Импульсом — %.1f%%, с обоими модулями — %.1f%%."%[(1.0-averages["rail"]/base_time)*100.0,(1.0-averages["laser"]/base_time)*100.0,(1.0-averages["impulse"]/base_time)*100.0,(1.0-averages["both"]/base_time)*100.0])
	if averages["rail"]>=base_time or averages["laser"]>=base_time or averages["impulse"]>=base_time or averages["both"]>=averages["laser"] or averages["both"]>=averages["impulse"] or averages["both"]>=averages["rail"]: ok=false
	print("ИТОГ: balance %s" % ("OK" if ok else "FAILED"))
	quit(0 if ok else 1)
