extends SceneTree

func _initialize(): call_deferred("check")

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_096.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	seed(960)
	g.start()
	assert(g.WORLD_W==1440 and g.WORLD_H==840 and g.MAX_WAVES==20)
	assert(g.STANDARD_POOL.size()==15 and g.COMBAT_ITEMS.size()==11)
	for id in [7,8]: assert(not g.can_offer_item(id))
	for id in range(13,17): g.add_item_rank(id,5)
	assert(g.combat_count()==4 and not g.can_offer_item(4))
	var b=g.build
	g.add_item_rank(6,5)
	assert(g.synergy_active("slip"))
	b.dash(g,Vector2.ZERO)
	assert(b.dash_cd==0)
	b.dash(g,Vector2.LEFT)
	var v=b.move(g,Vector2.ZERO,0.16,190)
	assert(v.is_equal_approx(Vector2.LEFT*b.distance(g)) and b.after==1.6)
	b.dash(g,Vector2.RIGHT)
	assert(b.dash_left==0 and b.speed(g)>1)
	assert(b.protect(g,100)<100 and b.boost(g,100)>100)
	b.tick(g,2)
	assert(b.protect(g,100)==100 and b.field_cd>0)
	g.spawn(0)
	g.spawn(2)
	g.mobs[0].p=g.pos+Vector2(100,0)
	var unit=g.mobs[1]
	unit.p=g.pos+Vector2(170,0)
	b.tick(g,0.1)
	assert(unit.p.x<g.pos.x+170 and unit.stagger>0)
	g.start()
	assert(g.build!=b and not g.build.keycard and g.build.dash_cd==0)
	var w=g.workshop
	var cfg=ConfigFile.new()
	w.read_profile(cfg)
	for id in [3,4]:
		g.start()
		w.select_gun(id)
		w.set_preview(2)
		assert(w.visual_mask(id)==4 and w.active[id]==0 and not g.weapons.has(id))
		w.set_preview(-1)
		g.offer_weapon(id)
		assert(w.owned[id]==1 and g.weapons[1]==id)
		for j in 19:
			g.offer_weapon(id)
			g.resolve_weapon(1)
		assert(g.ranks[id]==20 and not g.can_roll_weapon(id) and w.owned[id]==3)
		w.check_special(g,true)
		for part in 3:
			w.cursor=part
			w.toggle(g)
		assert(w.active[id]==7 and w.rate(id)>1 and w.damage(id)>1)
		assert(g.weapon_art.held_texture(id,g.art_mask(id))!=null)
		cfg.set_value("workshop","owned%d"%id,w.owned[id])
		cfg.set_value("workshop","active%d"%id,w.active[id])
	w.read_profile(cfg)
	assert(w.active.slice(3)==[7,7] and g.rail_targets(1)==6 and is_equal_approx(g.plasma_radius(),88.8))
	g.start()
	g.wave=20
	g.begin_wave()
	g.intro=0
	var boss=g.current_boss()
	g.gear[13]=5
	g.pos=boss.p+Vector2(90,0)
	for m in g.mobs:
		var old=m.p
		g.build.pull_time=0.8
		g.build.gravity_cd=2
		g.build.center=old+Vector2(60,0)
		g.build.tick(g,0.01)
		assert(m.p==old and not m.has("stagger"))
	g.hit(boss,boss.max)
	g.boss_tick(boss,0.01,0)
	assert(boss.phase==2 and not g.build.keycard)
	boss.transition=0
	for i in 3: g.hit(boss,boss.max*2)
	assert(g.build.keycard and not g.boss_chests.is_empty())
	g.build.tick(g,0.5)
	assert(g.build.gate>0 and g.build.gate<1)
	g.build.tick(g,0.7)
	assert(g.build.gate==1)
	print("0.9.6 OK")
	quit()
