extends "res://tests/balance.gd"

# Обычные карточки и ящики. Приоритеты влияют только на выбор из выпавшего.
const PLANS={
	"Урон":[14,4,2,10,3,6,5],
	"Контроль":[13,1,2,11,6,5,3],
	"Защита":[15,9,5,12,10,6,3],
	"Мобильность":[16,6,4,1,2,5,3],
	"Смешанный":[14,9,13,4,3,6,5]
}
var plan=[]
var random_pick=false

func pick_crate(g):
	if not random_pick and g.level_choices.front() not in plan:
		g.choice_action(2)
	else: g.choose_item(0)

func pick_upgrade(g):
	if random_pick:
		g.choice_cursor=randi()%g.level_choices.size()
	else:
		var wanted=[g.CHOICE_WEAPON+g.hero]+plan
		if not g.level_choices.any(func(i): return i in wanted) and g.rerolls>0: g.choice_action(1)
		for id in wanted:
			if g.level_choices.has(id):
				g.choice_cursor=g.level_choices.find(id)
				break
	g.choose_item(g.choice_cursor)

func run():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_builds09.cfg"
	g.test_mode=true
	root.add_child(g)
	dodge_enabled=true
	var planned_wins=0
	var planned_runs=0
	var plan_wins={}
	for key in PLANS:
		plan_wins[key]=0
		plan=PLANS[key]
		g.loadout.combat=plan.filter(func(id): return id in g.COMBAT_ITEMS)
		for id in g.COMBAT_ITEMS:
			if id not in g.loadout.combat and g.loadout.combat.size()<7: g.loadout.combat.append(id)
		random_pick=false
		for hero in 3:
			for s in [7,17]:
				var r=await simulate(g,hero,s,"natural")
				planned_runs+=1
				if r.won: planned_wins+=1; plan_wins[key]+=1
				print(key," ",g.HERO[hero]," seed ",s," ",r.mode," w",r.wave," ",g.gear," ",g.ranks," ",g.death_cause)
	var random_wins=0
	var random_runs=0
	random_pick=true
	g.loadout.combat=[1,2,4,9,13,14,16]
	for hero in 3:
		for s in [7,17]:
			var r=await simulate(g,hero,s,"natural")
			random_runs+=1
			if r.won: random_wins+=1
			print("Случайный ",g.HERO[hero]," seed ",s," ",r.mode," w",r.wave," ",g.gear," ",g.ranks," ",g.death_cause)
	var winning_plans=0
	for key in plan_wins:
		if plan_wins[key]>0: winning_plans+=1
	print("Сборки 1.0: план %d/%d, случайно %d/%d, по планам %s" % [planned_wins,planned_runs,random_wins,random_runs,plan_wins])
	# Несколько разных планов должны побеждать; случайный набор не должен тривиально
	# закрывать все 40 волн; в среднем продуманный выбор не хуже случайного.
	var ok=winning_plans>=2 and random_wins<random_runs and planned_wins*random_runs>=random_wins*planned_runs
	print("ИТОГ: builds %s" % ("OK" if ok else "FAILED"))
	g.queue_free()
	await create_timer(0.35).timeout
	quit(0 if ok else 1)
