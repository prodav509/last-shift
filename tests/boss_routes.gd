extends SceneTree

var g
func _initialize(): call_deferred("check")

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_boss_routes.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	g.start()
	g.wave=10
	g.spawn(3)
	var f=g.fields
	for x in [30,500,1410]:
		for y in [88,260,420,762]:
			var p=Vector2(x,y)
			g.pos=p
			f.prepare(g,"gate")
			assert(f.contains(p) and not f.contains(f.opening))
			assert(p.distance_to(f.opening)/190.0+0.32<f.clock)
			for z in f.zones:
				for q in [z.position,z.end-Vector2.ONE,z.end,z.position-Vector2.ONE,p,f.opening]:
					g.hp=100
					g.safe=0
					g.pos=q
					f.release(g)
					assert(g.hp==(100-g.boss_damage(16) if f.contains(q) else 100))
			g.hp=100
			g.safe=0
			g.pos=p
			f.release(g)
			f.update(g,0.05,p)
			assert(not f.contains(g.pos) and g.pos.x>=30 and g.pos.x<=1410)
			g.safe=0
			f.update(g,0.05,g.pos)
			assert(g.hp==100-g.boss_damage(16))
	print("Gate OK")
	g.start()
	g.wave=20
	g.spawn(3)
	var boss=g.mobs.front()
	var count=0
	var retried=0
	var times={}
	for phase in [1,2]:
		boss.phase=phase
		var limits=Rect2(30,88,1380,674) if phase==1 else g.CORE_SAFE_RECT.grow(-1)
		for p in [limits.position,limits.end,Vector2(limits.end.x,limits.position.y),Vector2(limits.position.x,limits.end.y),limits.get_center(),Vector2(470,251),Vector2(880,608)]:
			for angle in 12:
				for distance in [45,110,290]:
					for pattern in 6:
						f.clear()
						g.pos=p
						boss.p=(p+Vector2.RIGHT.rotated(angle*TAU/12)*distance).clamp(Vector2(30,88),Vector2(1410,762))
						if boss.p.distance_to(p)<35: continue
						boss.attack=""
						boss.cd=1.0
						boss.pattern=pattern
						g.boss_tick(boss,0.1,100)
						if boss.has("withdraw"):
							retried+=1
							for i in 16:
								g.boss_tick(boss,0.05,100)
								if boss.attack!="": break
						assert(boss.attack!="" and boss.pattern==pattern,str([phase,pattern,p,boss.p]))
						var path=boss.route
						var goal=path[2]
						assert(g.routes.valid(g,boss,goal))
						assert(g.routes.clear_path(p,path[1],boss.p) and g.routes.clear_path(path[1],goal,boss.p))
						assert(boss.cd>=(p.distance_to(path[1])+path[1].distance_to(goal))/190.0+0.35)
						if phase==2: assert(g.CORE_SAFE_RECT.has_point(goal))
						times[boss.attack]=maxf(boss.cd,times.get(boss.attack,0))
						count+=1
	print(count," paths, ",retried," repositioned, ",times)
	assert(count==2688)
	g.start()
	g.wave=20
	g.spawn(3)
	boss=g.mobs[0]
	boss.phase=2
	boss.p=g.pos+Vector2(130,0)
	boss.cd=1
	boss.pattern=4
	g.boss_tick(boss,0.1,100)
	var target=boss.route[2]
	assert(g.routes.intercept({"owner":boss,"p":target}))
	assert(not g.routes.intercept({"owner":{"kind":2},"p":target}))
	g.pos=target
	g.boss_tick(boss,boss.cd+0.01,100)
	g.left=1
	g.spawn_cd=999
	g.gun=999
	g.safe=0
	for i in 23:
		g.tick(0.05,Vector2.ZERO)
		assert(boss.attack=="" and g.hp==100)
	boss.used_casts=["dash","summon","split","spiral","surge"]
	g.tick(0.1,Vector2.ZERO)
	assert(boss.attack=="tide")
	g.pos=boss.route[2]
	g.boss_tick(boss,boss.cd+0.01,100)
	for i in 39:
		g.tick(0.05,Vector2.ZERO)
		assert(boss.attack=="" and g.hp==100)
	g.start()
	g.wave=20
	g.spawn(3)
	boss=g.mobs[0]
	g.pos=Vector2(30,88)
	boss.life=boss.max*0.49
	g.boss_tick(boss,0.016,100)
	assert(boss.transition>1.5 and boss.attack=="")
	# Базовая скорость, 0,30 с на реакцию, стрельба всех трёх стражей во время атаки.
	var dodges=0
	for phase in [1,2]:
		for pattern in 6:
			for anchor in [Vector2(720,420),Vector2(251,171),Vector2(1189,669)]:
				g.start()
				g.wave=20
				g.pos=anchor
				g.left=1
				g.spawn_cd=999
				g.gun=999
				g.safe=0
				g.spawn(3)
				boss=g.mobs[0]
				boss.p=anchor+Vector2(88,31)
				boss.phase=phase
				boss.cd=1
				boss.pattern=pattern
				g.squad.deploy(g,boss)
				for m in g.mobs.slice(1):
					m.birth=0
					m.cd=0.36
					m.support=0.12
				g.boss_tick(boss,0.1,100)
				assert(boss.has("route"))
				var path=boss.route
				var leg=1
				var cast=boss.attack
				for i in 200:
					if g.pos.distance_to(path[leg])<3: leg=2
					var delta=path[leg]-g.pos
					g.tick(0.025,Vector2.ZERO if i<12 else delta.limit_length(4.75)/4.75)
					assert(g.hp==100,str([phase,cast,anchor,i,g.pos,g.hp]))
					if boss.pattern!=pattern and not boss.dash and not g.core_area_active(): break
				assert(boss.pattern==pattern+1 and g.pos.distance_to(path[2])<4)
				dodges+=1
	print(dodges," live dodges")
	print("Boss routes OK")
	quit()
