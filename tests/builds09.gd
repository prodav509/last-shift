extends "res://tests/balance.gd"

# Обычные карточки и ящики. Приоритеты влияют только на выбор из выпавшего.
const PLANS={
	"Урон":[2,4,10,11,3,6,5],
	"Контроль":[9,2,1,4,6,5,3],
	"Защита":[9,5,12,10,1,6,3]
}
var plan=[]

func pick_upgrade(g):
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
	var played=0
	var won=0
	for key in PLANS:
		plan=PLANS[key]
		for hero in 3:
			for s in [7,17,42]:
				var r=await simulate(g,hero,s,"natural")
				played+=1
				won+=int(r.won)
				assert(r.mode in ["won","dead"] and g.combat_count()<=4)
				print(key," ",g.HERO[hero]," seed ",s," ",r.mode," w",r.wave," ranks ",g.ranks," gear ",g.gear," epics ",g.vest_owned," ",g.back_item," ",g.drone_owned)
	print("Сборки 0.9 ",won,"/",played)
	g.queue_free()
	await create_timer(0.35).timeout
	quit()
