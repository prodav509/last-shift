extends SceneTree

var g

func _initialize():
	call_deferred("check")

func click(r):
	var e=InputEventMouseButton.new()
	e.position=r.get_center()
	e.button_index=MOUSE_BUTTON_LEFT
	e.pressed=true
	g._input(e)

func check():
	g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_092.cfg"
	g.test_mode=true
	root.add_child(g)
	g.set_process(false)
	seed(9200)
	var passive=false
	var combat=false
	for i in 100:
		g.start()
		g.boxes=[g.pos]
		g.coins=g.price()
		g.buy()
		if g.pending_weapon>=0: continue
		if g.crate_rank==0:
			assert(g.combat_count()==0 and g.owned_items()>0)
			passive=true
		else:
			var id=g.level_choices[0]
			assert(g.is_combat_item(id) and g.combat_count()==0)
			assert(g.boxes.is_empty() and g.coins==0 and g.opened==1)
			var rank=g.crate_rank
			click(g.choice_action_rect(0))
			assert(g.excluding and g.bans==3 and g.excluded.is_empty())
			g.choice_key(KEY_ESCAPE)
			assert(not g.excluding and g.bans==3)
			click(g.choice_action_rect(1))
			var next=g.level_choices[0]
			assert(next!=id and g.crate_rank==rank and g.rerolls==2)
			var keys=g.offers[0].duplicate()
			click(g.CRATE_CARD)
			assert(g.combat_count()==1 and g.gear[next]==1 and keys.size()==rank and g.upgrades==0)
			assert(g.loot_current["keys"]==keys and g.level_choices.is_empty())
			for key in keys: assert(is_equal_approx(g.bonus(key.key)*g.ROLLS[key.key][2],float(key.value)))
			combat=true
		if passive and combat and g.combat_count()==1: break
	assert(passive and combat)
	g.offer_crate(g.crate_alternatives().front(),2)
	var banned=g.level_choices[0]
	g.choice_key(KEY_X)
	click(g.CRATE_CARD)
	assert(g.bans==2 and banned not in g.item_pool() and g.combat_count()==1)
	g.pending_choices=1
	g.open_level_choice()
	g.choice_key(KEY_R)
	assert(g.rerolls==1)
	g.choice_cursor=0
	var target=g.level_choices[2]
	click(g.choice_action_rect(0))
	click(g.choice_rect(2))
	assert(target in g.excluded and g.bans==1 and not g.excluding)
	g.choice_key(KEY_SPACE)
	g.offer_crate(g.crate_alternatives().front(),1)
	g.choice_key(KEY_SPACE)
	assert(g.combat_count()==1 and g.crate_rank==0 and g.bans==1)
	g.start()
	assert(g.rerolls==3 and g.bans==3 and not g.excluding)
	for id in [1,2,4]: g.add_item_rank(id,1)
	g.excluded=[10,11,12,13,14,15,16]
	g.offer_crate(g.SHIELD,3)
	g.choice_key(KEY_R)
	assert(g.rerolls==3 and g.level_choices==[g.SHIELD])
	g.choice_key(KEY_ENTER)
	assert(g.shield==8 and g.combat_count()==4)
	for w in g.BOSS_WAVES:
		g.start()
		g.wave=w
		g.begin_wave()
		var boss=g.mobs[0]
		var hp=boss.life
		var origin=g.pos
		var event=InputEventKey.new()
		event.physical_keycode=KEY_D
		event.pressed=true
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		for i in 60:
			g._process(0.05)
			assert(g.intro>0 and boss.life==hp and g.hp==100 and g.shots.is_empty() and g.bullets.is_empty())
		event=event.duplicate()
		event.pressed=false
		Input.parse_input_event(event)
		Input.flush_buffered_events()
		assert(g.pos.x>origin.x+400 and boss.p==origin)
		g._process(0.36)
		assert(g.intro==0)
	g.start()
	g.wave=9
	g.accident_planned_wave=9
	g.begin_wave()
	g.update_accident(4.0)
	for i in 5: g.hit(g.mobs[0],100000)
	g.update_accident(0.1)
	g.open_accident_chest(g.accident_chest)
	assert(is_equal_approx(g.spirit_light,0.02))
	g.tick(0.1,Vector2.ZERO)
	assert(is_equal_approx(g.spirit_light,0.04))
	print("0.9.2 OK")
	quit()
