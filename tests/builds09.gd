extends "res://tests/balance.gd"

# Обычные карточки и ящики. Приоритеты влияют только на выбор из выпавшего.
const PLANS={
	"Урон":[2,4,10,11,3,6,5],
	"Контроль":[9,2,1,4,6,5,3],
	"Защита":[9,5,12,10,1,6,3],
	"Смешанный":[2,9,4,10,1,6,12]
}
var plan=[]
var random_pick=false

func pick_upgrade(g):
	if random_pick:
		g.choice_cursor=randi()%g.level_choices.size()
	else:
		var wanted=[g.CHOICE_WEAPON+g.hero]+plan
		for id in wanted:
			if g.level_choices.has(id):
				g.choice_cursor=g.level_choices.find(id)
				break
	press(g,KEY_ENTER)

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
		random_pick=false
		for hero in 3:
			for s in [7,17,42]:
				var r=await simulate(g,hero,s,"natural")
				planned_runs+=1
				if r.won: planned_wins+=1; plan_wins[key]+=1
				print(key," ",g.HERO[hero]," seed ",s," ",r.mode," w",r.wave)
	var random_wins=0
	var random_runs=0
	random_pick=true
	for hero in 3:
		for s in [7,17,42]:
			var r=await simulate(g,hero,s,"natural")
			random_runs+=1
			if r.won: random_wins+=1
			print("Случайный ",g.HERO[hero]," seed ",s," ",r.mode," w",r.wave)
	var winning_plans=0
	for key in plan_wins:
		if plan_wins[key]>0: winning_plans+=1
	print("Сборки 0.9.5: план %d/%d, случайно %d/%d, по планам %s" % [planned_wins,planned_runs,random_wins,random_runs,plan_wins])
	# Несколько разных планов должны побеждать; случайный набор не должен тривиально
	# закрывать все 20 волн; в среднем продуманный выбор не хуже случайного.
	var ok=winning_plans>=2 and random_wins<random_runs and planned_wins>=random_wins
	print("ИТОГ: builds %s" % ("OK" if ok else "FAILED"))
	g.queue_free()
	await create_timer(0.35).timeout
	quit(0 if ok else 1)
