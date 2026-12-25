extends SceneTree
func _initialize():
	call_deferred("check")
func press(g,key):
	var e=InputEventKey.new()
	e.physical_keycode=key
	e.pressed=true
	g._input(e)
func click(g,at):
	var e=InputEventMouseButton.new()
	e.button_index=1
	e.pressed=true
	e.position=at
	g._input(e)
func check():
	var g=load("res://warehouse.tscn").instantiate()
	root.add_child(g)
	g.test_mode=true
	g.record=0
	g.set_process(false)
	g.start()
	assert(not g.inventory_open and g.owned_items()==0)
	press(g,KEY_T)
	assert(g.inventory_open)
	var frozen_pos=g.pos
	var frozen_safe=g.safe
	g._process(0.5)
	assert(g.pos==frozen_pos and g.safe==frozen_safe and g.mobs.is_empty())
	g.queue_redraw()
	await process_frame
	press(g,KEY_ESCAPE)
	assert(not g.inventory_open and g.mode=="run")
	press(g,KEY_ESCAPE)
	assert(g.mode=="pause")
	press(g,KEY_T)
	assert(g.inventory_open and g.mode=="pause")
	press(g,KEY_T)
	assert(not g.inventory_open and g.mode=="pause")
	press(g,KEY_ESCAPE)
	assert(g.mode=="run")
	press(g,KEY_Q)
	assert(g.mode=="run")
	press(g,KEY_ESCAPE)
	assert(g.mode=="pause")
	g.queue_redraw()
	await process_frame
	click(g,Vector2(354,349))
	assert(g.mode=="run")
	press(g,KEY_ESCAPE)
	g.kills=4
	g.wave=7
	press(g,KEY_Q)
	assert(g.mode=="menu" and not g.inventory_open and g.record==4)
	assert(g.boxes.is_empty() and g.mobs.is_empty() and g.drops.is_empty() and g.effects.is_empty())
	g.record=0
	g.start()
	assert(g.mode=="run" and g.wave==1 and g.kills==0 and not g.inventory_open)
	press(g,KEY_T)
	assert(g.inventory_open)
	g.kills=3
	press(g,KEY_Q)
	assert(g.mode=="menu" and not g.inventory_open and g.record==3)
	g.record=0
	g.start()
	press(g,KEY_ESCAPE)
	g.kills=2
	click(g,Vector2(606,349))
	assert(g.mode=="menu" and g.record==2)
	g.record=0
	g.start()
	assert(g.mode=="run" and g.kills==0 and g.wave==1)
	g.pos=g.boxes[0]
	g.buy()
	assert(g.coins==0 and g.boxes.size()==3 and g.owned_items()==1)
	g.inventory_open=true
	g.queue_redraw()
	await process_frame
	g.inventory_open=false
	g.hurt(999)
	assert(g.mode=="dead" and not g.inventory_open)
	g.start()
	assert(not g.inventory_open and g.owned_items()==0)
	# Уровень: игра встаёт на паузу и предлагает три разных предмета.
	g.left=0
	g.drops=[[g.pos,8]]
	var cap_before=g.cap
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==2 and g.cap==cap_before+4 and g.hp==g.cap)
	assert(g.level_choices.size()==3)
	assert(g.level_choices[0]!=g.level_choices[1] and g.level_choices[0]!=g.level_choices[2] and g.level_choices[1]!=g.level_choices[2])
	for item in g.level_choices: assert(item>=0 and item<=6)
	var offered=g.level_choices.duplicate()
	var before_upgrade=g.gear.duplicate()
	g.queue_redraw()
	await process_frame
	var hold_pos=g.pos
	var hold_xp=g.xp
	g._process(0.5)
	assert(g.pos==hold_pos and g.xp==hold_xp and g.level_choices.size()==3)
	press(g,KEY_RIGHT)
	assert(g.choice_cursor==1)
	press(g,KEY_2)
	assert(g.level_choices.is_empty())
	for i in 8:
		assert(g.gear[i]==before_upgrade[i]+(1 if i==offered[1] else 0))
	# Второй выбор: стрелка влево зацикливается, выбор можно сделать мышкой.
	g.xp=g.level+6-1
	g.drops=[[g.pos,2]]
	g.tick(0.033,Vector2.ZERO)
	assert(g.level==3 and g.level_choices.size()==3)
	var offered_mouse=g.level_choices.duplicate()
	var before_mouse=g.gear.duplicate()
	g.queue_redraw()
	await process_frame
	press(g,KEY_LEFT)
	assert(g.choice_cursor==2)
	click(g,Vector2(762,299))
	assert(g.level_choices.is_empty())
	for i in 8:
		assert(g.gear[i]==before_mouse[i]+(1 if i==offered_mouse[2] else 0))
	# Фиолетовый стрелок не стреляет сразу, пуля летит медленнее героя.
	g.start()
	g.gun=999.0
	g.left=0
	g.mobs.clear()
	g.bullets.clear()
	g.spawn(2)
	var shooter=g.mobs[0]
	assert(shooter.kind==2 and is_equal_approx(shooter.cd,2.8))
	shooter.p=g.pos+Vector2(180,0)
	var start_hp=g.hp
	for i in 50: g.tick(0.05,Vector2.ZERO)
	assert(g.bullets.is_empty() and g.hp==start_hp)
	assert(abs(shooter.p.x-(g.pos.x+180))<0.01)
	for i in 10: g.tick(0.05,Vector2.ZERO)
	assert(g.bullets.size()==1)
	var shot=g.bullets[0]
	assert(is_equal_approx(shot.v.length(),150.0) and shot.v.x<0 and abs(shot.v.y)<0.01)
	assert(shooter.cd>3.0 and shooter.cd<=3.4)
	for i in 60:
		g.tick(0.05,Vector2.ZERO)
		if g.hp<start_hp: break
	assert(g.hp==start_hp-10 and g.bullets.is_empty() and g.safe>0)
	g.start()
	g.gear[1]=1
	g.gear[2]=1
	g.spawn(0)
	g.mobs[0].p=g.pos+Vector2(30,0)
	g.combat(0.1)
	assert(g.kills==1)
	# Кристалл: попавшие в зону мобы получают холодный синеватый оттенок.
	g.start()
	var base=[Color("b74158"),Color("95bb48"),Color("8260bd"),Color("eb423d")]
	var ice=Color("7dccff")
	assert(g.gear[1]==0)
	for kind in 4:
		var warm={"kind":kind,"p":g.pos+Vector2(60,0),"flash":0.0}
		assert(not g.is_chilled(warm) and g.monster_tint(warm)==base[kind])
	g.gear[1]=1
	for kind in 4:
		var cold_mob={"kind":kind,"p":g.pos+Vector2(60,0),"flash":0.0}
		var cold=g.monster_tint(cold_mob)
		assert(g.is_chilled(cold_mob) and cold==base[kind].lerp(ice,0.48))
		assert(cold.b>base[kind].b and cold.r<base[kind].r)
		cold_mob.flash=0.05
		assert(g.monster_tint(cold_mob)==Color("edf4eb"))
	var outside={"kind":2,"p":g.pos+Vector2(g.ice_radius()+1,0),"flash":0.0}
	assert(not g.is_chilled(outside) and g.monster_tint(outside)==base[2])
	outside.p=g.pos+Vector2(g.ice_radius()-1,0)
	assert(g.is_chilled(outside))
	g.gear[1]=2
	outside.p=g.pos+Vector2(110,0)
	assert(g.is_chilled(outside))
	g.mobs=[{"kind":2,"p":g.pos+Vector2(60,0),"life":50.0,"max":50.0,"flash":0.0,"cd":1.2,"aim":g.pos}]
	g.queue_redraw()
	await process_frame
	seed(42)
	g.start()
	var bosses=0
	var last=0
	var picks=0
	for i in 30000:
		if g.wave!=last:
			last=g.wave
			print("wave ",last," hp ",g.hp," gear ",g.gear)
			if last%5==0:
				assert(g.mobs[0].kind==3)
				bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(480+320*cos(i*0.024),270+140*sin(i*0.024))
		if g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
		if g.nearby()!=null and g.coins>=g.price(): g.buy()
		g.tick(0.033,g.pos.direction_to(goal))
		while not g.level_choices.is_empty():
			var offer=g.level_choices.duplicate()
			assert(offer.size()==3 and offer[0]!=offer[1] and offer[0]!=offer[2] and offer[1]!=offer[2])
			var item=offer[0]
			var old=g.gear[item]
			press(g,KEY_ENTER)
			assert(g.gear[item]==old+1)
			picks+=1
		if g.mode!="run": break
	assert(g.level==1+picks)
	print("level choices ",picks)
	print(g.mode," kills ",g.kills," bosses ",bosses)
	quit(0 if g.mode=="won" and bosses==2 and g.kills==247 and picks==18 else 1)
