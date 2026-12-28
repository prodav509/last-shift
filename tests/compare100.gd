extends "res://tests/builds09.gd"

# Одинаковый герой, оружие, число уровней и траектория. Без наград боссов.
func run():
	var g=load("res://warehouse.tscn").instantiate()
	g.test_mode=true
	g.save_path="user://unused_compare100.cfg"
	root.add_child(g)
	g.set_process(false)
	for w in [9,25]:
		for key in PLANS:
			seed(748)
			g.hero=0
			g.start()
			g.wave=w
			g.accident_planned_wave=-1
			g.level=15 if w==9 else 40
			g.ranks[0]=8 if w==9 else 18
			for id in PLANS[key]: g.gear[id]=5 if w==9 else 10
			g.refresh_synergies()
			g.shield=g.shield_max()
			g.pos=Vector2(720,550) if w==9 else Vector2(960,740)
			g.begin_wave()
			g.intro=0
			var elapsed=0.0
			var distance=0.0
			var hurt=0.0
			var slow=0.0
			for i in 1200:
				var direction=Vector2.RIGHT.rotated(i*.04)
				var pos=g.pos
				var hp=g.hp
				if g.gear[16]>0 and i%180==0: g.build.dash(g,direction)
				g.tick(.033,direction)
				elapsed+=.033
				distance+=g.pos.distance_to(pos)
				hurt+=maxf(0,hp-maxf(g.hp,0))
				for m in g.mobs:
					if g.is_slowed(m): slow+=.033
				while not g.level_choices.is_empty(): g.choice_action(2)
				if g.mode!="run" or g.rest>0 or g.wave!=w: break
			var total=0.0
			for v in g.damage_stats.values(): total+=v
			print(w," ",key," t=%.1f DPS=%.1f HP lost=%.1f speed=%.1f slow=%.1f "%[elapsed,total/elapsed,hurt,distance/elapsed,slow],g.mode," kills=",g.kills)
	quit()
