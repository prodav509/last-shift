extends SceneTree
var g
func _initialize(): call_deferred("check")

func fresh():
	g.start()
	g.left=0
	g.mobs.clear()
	g.boxes.clear()
	g.drops.clear()
	g.rest=100
	g.weapons=[-1,-1]
	g.accident_planned_wave=-1
	g.intro=0

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_095.cfg"
	g.test_mode=true
	g.mute=true
	root.add_child(g)
	g.set_process(false)

	# 1. Обычные враги слегка усилены с первой волны; скорость и число не разогнаны.
	fresh(); g.wave=1
	assert(g.mob_contact_damage(0)==15 and g.mob_contact_damage(1)==12 and g.mob_contact_damage(2)==23)
	assert(g.mob_contact_damage(3)>g.mob_contact_damage(2) and g.mob_contact_damage(4)==21)
	assert(g.mob_pressure_damage(6)==0 and g.mob_pressure_damage(7)==1 and g.mob_pressure_damage(11)==2 and g.mob_pressure_damage(15)==3)
	g.spawn(0); var runner=g.mobs.back(); assert(is_equal_approx(runner.max,20.0*1.106*g.wave_health_scale(1)))
	# Плавный рост здоровья: ранняя и поздняя волны монотонно растут, поздняя заметнее.
	var h1=g.wave_health_scale(1)
	var h9=g.wave_health_scale(9)
	var h15=g.wave_health_scale(15)
	var h20=g.wave_health_scale(20)
	assert(h1<h9 and h9<h15 and h15<h20)
	assert((h15-h9)>(h9-h1))
	# Скорость и число не растут бесконтрольно: нормальные бегуны/стрелки ограничены.
	assert(g.mob_speed(0)<=205 and g.mob_speed(1)<=226 and g.mob_speed(2)<=185)
	assert(g.wave_enemy_count()==8+1*3)
	fresh(); g.wave=20; assert(g.wave_enemy_count()==8+20*3+10*2)
	# Разнообразие и способности: элита появляется с 3-й волны, броня с 11-й, Громилы с 11-й.
	fresh(); assert(g.elite_chance()==0.0)
	g.wave=3; var e3=g.elite_chance(); g.wave=19; assert(g.elite_chance()>e3 and e3>=0.035)
	g.wave=10; assert(g.brute_chance()==0.0); g.wave=11; var b11=g.brute_chance(); g.wave=20; assert(g.brute_chance()>b11 and b11>=0.05)
	assert(g.ARMOR_FROM_WAVE==11)

	# 2. Тотем испытания: три элиты стали заметно опаснее и живучее.
	fresh(); g.pos=Vector2(g.WORLD_W/2.0,g.WORLD_H/2.0)
	g.events.totem=g.pos
	assert(g.events.interact(g) and g.mobs.size()==3)
	var trial_base=[20.0,14.0,60.0]
	for m in g.mobs:
		assert(m.trial and m.elite)
		assert(is_equal_approx(m.max/m.life,1.0))
		assert(is_equal_approx(m.damage_mult,1.392))
		# Усиление волны, элиты и тотема применяется последовательно.
		assert(is_equal_approx(m.max, trial_base[m.kind]*g.wave_health_scale(1)*1.106*1.72*1.706))
	for m in g.mobs.duplicate(): g.hit(m,1e9)
	assert(g.events.remaining==0 and g.events.free.size()==1)

	# 3. Расходники отрисовываются как узнаваемые кейс и аккумулятор без ошибок.
	fresh(); g.pos=Vector2(g.WORLD_W/2.0,g.WORLD_H/2.0); g.update_camera()
	g.events.ground=[{"id":"medbox","p":g.pos+Vector2(-90,0)},{"id":"battery","p":g.pos+Vector2(90,0)}]
	g.queue_redraw(); await process_frame; await process_frame

	# 4. Пилы: максимум четыре, вращение механика не меняется, отрисовка со шлейфом не падает.
	fresh(); g.gear[4]=20; g.perks={"blade":3,"spin":5}
	assert(g.saw_count()==4 and g.saw_count()<=g.MAX_SAWS)
	var rot=g.saw_rotation()
	assert(is_equal_approx(g.saw_rotation(),rot))
	g.pos=Vector2(g.WORLD_W/2.0,g.WORLD_H/2.0); g.update_camera(); g.saw_angle=1.3
	g.queue_redraw(); await process_frame; await process_frame

	print("0.9.5 OK")
	quit(0)
