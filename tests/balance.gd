extends SceneTree
const SEEDS=[1,2,3,4,5,7,11,42]
const RECORD=[0,150,300]
func _initialize():
	call_deferred("run")
func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)
func simulate(g,index,seed_value,force_rail):
	g.test_mode=true
	g.record=RECORD[index]
	g.boss10=index==2
	g.hero=index
	g.set_process(false)
	seed(seed_value)
	g.start()
	if force_rail:
		g.rail_level=2
		g.rail_pop=0.0
	var bosses=0
	var last=0
	var picks=0
	for i in 30000:
		if g.wave!=last:
			last=g.wave
			if last%5==0: bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(480+320*cos(i*0.024),270+140*sin(i*0.024))
		if g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
		if g.nearby()!=null and g.coins>=g.price(): g.buy()
		g.tick(0.033,g.pos.direction_to(goal))
		while not g.level_choices.is_empty():
			press(g,KEY_ENTER)
			picks+=1
		if g.mode!="run": break
	var ok=g.mode=="won" and bosses==2 and g.kills==247
	print("  %-9s seed %2d%s: %s | wave %d | hp %.1f | level %d | railgun +%d"%[g.HERO[index],seed_value," (railgun +2)" if force_rail else "",g.mode,g.wave,g.hp,g.level,g.rail_level])
	return ok
func run():
	var g=load("res://warehouse.tscn").instantiate()
	root.add_child(g)
	var passed=0
	var total=0
	print("Баланс: штатные забеги на разных seed")
	for s in SEEDS:
		for index in 3:
			total+=1
			if await simulate(g,index,s,false): passed+=1
	print("Баланс: старт с рельсотроном +2")
	for index in 3:
		total+=1
		if await simulate(g,index,42,true): passed+=1
	print("balance ",passed," / ",total)
	quit(0 if passed==total else 1)
