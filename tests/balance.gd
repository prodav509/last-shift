extends SceneTree
const SEEDS=[1,2,3,4,5,7,11,42]
const RECORD=[0,150,300]
const BUILDS=[
	{"name":"Ледяная буря","gear":[0,25,25,22,0,22,18,0]},
	{"name":"Мясорубка","gear":[0,15,0,12,22,20,16,0]},
	{"name":"Универсал","gear":[14,14,14,14,14,14,14,14]},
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
	if mode=="railgun":
		g.rail_level=2
		g.rail_pop=0.0
	if mode=="build":
		for j in 8:
			g.gear[j]=preset[j]
	var bosses=0
	var last=0
	var picks=0
	var min_hp=g.hp
	var upgrading=mode=="natural" or mode=="railgun"
	for i in 60000:
		if g.wave!=last:
			last=g.wave
			if last%5==0: bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(480+320*cos(i*0.024),270+140*sin(i*0.024))
		if upgrading:
			if g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
			if g.nearby()!=null and g.coins>=g.price(): g.buy()
		g.tick(0.033,g.pos.direction_to(goal))
		min_hp=min(min_hp,g.hp)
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
	return {"won":g.mode=="won","mode":g.mode,"wave":g.wave,"kills":g.kills,"bosses":bosses,"level":g.level,"rail":g.rail_level,"hp":g.hp,"cap":g.cap,"min_hp":min_hp}
func line(name,seed_value,label,r):
	return "  %-9s seed %2d %-24s %-5s волна %2d | убийств %3d | боссов %d | ур. %2d | HP %6.1f/%3d | рельсотрон +%d"%[name,seed_value,label,r.mode,r.wave,r.kills,r.bosses,r.level,r.hp,r.cap,r.rail]
func run():
	var g=load("res://warehouse.tscn").instantiate()
	root.add_child(g)
	var passed=0
	var total=0
	print("1. Без улучшений: только базовый уровень героя и стартовое оружие")
	for index in 3:
		var best_wave=0
		for s in SEEDS:
			var r=await simulate(g,index,s,"bare")
			total+=1
			if not r.won and r.wave<g.MAX_WAVES: passed+=1
			best_wave=max(best_wave,r.wave)
		print("  %-9s: 8 из 8 забегов провалены, дальше всего дошёл до волны %d"%[g.HERO[index],best_wave])
	print("2. Штатная прокачка: ящики, выбор предметов при уровне и естественный шанс рельсотрона")
	for s in SEEDS:
		for index in 3:
			var r=await simulate(g,index,s,"natural")
			total+=1
			if r.won and r.bosses==4 and r.kills==959: passed+=1
			print(line(g.HERO[index],s,"штатный забег",r))
	print("3. Разные сборки без рельсотрона (полностью вложенные предметы, без покупок в ящиках)")
	for b in BUILDS:
		for index in 3:
			var r=await simulate(g,index,42,"build",b.gear)
			total+=1
			if r.won and r.bosses==4 and r.kills==959 and r.rail==0: passed+=1
			print(line(g.HERO[index],42,b.name,r))
	print("4. Контроль: старт с уже выданным рельсотроном +2 и штатной прокачкой")
	for index in 3:
		var r=await simulate(g,index,42,"railgun")
		total+=1
		if r.won and r.bosses==4 and r.kills==959: passed+=1
		print(line(g.HERO[index],42,"рельсотрон +2 на старте",r))
	print("balance checks %d / %d"%[passed,total])
	quit(0 if passed==total else 1)
