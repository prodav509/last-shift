extends SceneTree
func _initialize(): call_deferred("check")
func fresh(g):
	g.start(); g.left=0; g.mobs.clear(); g.boxes.clear(); g.drops.clear(); g.hearts.clear(); g.rest=100; g.weapons=[-1,-1]; g.accident_planned_wave=-1; g.gun=999.0

func check():
	var g=load("res://warehouse.tscn").instantiate()
	g.save_path="user://unused_093.cfg"; g.test_mode=true; g.mute=true
	root.add_child(g); g.set_process(false)
	# 1. Все 13 предметов: короткое базовое описание, чистые подписанные бонусы.
	assert(g.LOOT.size()==13 and g.DESC.size()==13 and g.BONUS_POOLS.size()==13)
	for i in 13:
		assert(g.DESC[i].length()>10 and g.DESC[i].length()<90)
		assert(not g.DESC[i].contains(" px") and not g.DESC[i].contains("пикс") and not g.DESC[i].contains("п.п.") and not g.DESC[i].contains("урон льда"))
	assert(g.DESC[1]=="Замедляет врагов на 32%.")
	assert(g.BONUS_LABELS["frost"]=="Радиус +11,1%" and g.BONUS_LABELS["ice_damage"]=="Урон +8")
	assert(g.BONUS_LABELS["ice_crit"]=="Шанс крита +5%" and g.BONUS_LABELS["slow"]=="Замедление +4%")
	assert(g.BONUS_LABELS["winter"]=="+2 урона за уровень")
	assert(g.BONUS_LABELS["acid"]=="Урон +3" and g.BONUS_LABELS["linger"]=="Время действия +0,5 с")
	assert(g.BONUS_LABELS["cloud"]=="Радиус +11,5%" and g.BONUS_LABELS["haste"]=="Частота атак +8%")
	assert(g.BONUS_LABELS["amplify"]=="Частота атак +2% за уровень")
	for key in g.BONUS_LABELS:
		var text=g.BONUS_LABELS[key]
		assert(not text.contains(" px") and not text.contains("px/") and not text.contains(" п.п.") and not text.contains("пикс"))
	# Проценты точно соответствуют базовым значениям игры.
	assert(is_equal_approx(12.0/108.0*100.0,11.111111) and g.BONUS_LABELS["frost"]=="Радиус +11,1%")
	assert(g.BONUS_LABELS["pulse"]=="Урон +8" and g.BONUS_LABELS["wave_radius"]=="Радиус +6,9%" and g.BONUS_LABELS["orbit"]=="Радиус вращения +8,3%")
	assert(g.BONUS_LABELS["stride"]=="Скорость передвижения +4,7%" and g.BONUS_LABELS["reach"]=="Дальность +9,8%")
	# Итоговый уровень — в заголовке; строки бонусов не повторяют название предмета.
	fresh(g); g.gear=[5,5,5,5,5,5,5,7,8,5,5,5,5]; g.rarities[1]=2
	assert(g.item_heading(1)=="Кристалл • Уровень 5")
	for i in 13:
		var lines=g.item_bonus_lines(i); assert(lines.size()>0)
		var all=""
		for line in lines:
			assert(not line.text.contains(" px") and not line.text.contains("px/") and not line.text.contains("п.п.") and not line.text.contains("пикс"))
			assert(not line.text.contains(g.LOOT[i]))
			all+=line.text+" | "
		assert(all.length()>4)
	# Кристалл: все примеры видны как подписанные бонусы; особый помечен отдельно.
	fresh(g); g.gear[1]=5; g.perks={"frost":1,"ice_damage":1,"ice_crit":1,"slow":1,"winter":1}
	var crystal=""; var special=false
	for line in g.item_bonus_lines(1):
		crystal+=line.text+" | "
		if line.get("special",false): special=true
	assert(crystal.contains("Урон +21") and crystal.contains("Шанс крита +5%") and crystal.contains("Замедление +4%") and crystal.contains("+2 урона за уровень") and crystal.contains("Радиус") and special)
	# Токсин: подписанные урон/время/радиус в процентах.
	fresh(g); g.gear[11]=3; g.perks={"acid":1,"linger":1,"cloud":1}
	var toxin=""; for line in g.item_bonus_lines(11): toxin+=line.text+" | "
	assert(toxin.contains("Урон +3") and toxin.contains("Время действия +0,5 с") and toxin.contains("Радиус"))
	assert(not toxin.contains("px"))
	# Часы: преимущество и недостаток — разные строки, недостаток помечен negative.
	fresh(g); g.gear[3]=4; g.perks={"amplify":1,"haste":1}
	var clock_positive=""; var clock_negative=""
	for line in g.item_bonus_lines(3):
		if line.get("negative",false): clock_negative+=line.text
		else: clock_positive+=line.text+" | "
	assert(clock_positive.contains("Частота атак") and clock_positive.contains("+2% за уровень") and clock_positive.contains("+8%"))
	assert(clock_negative.contains("Враги появляются чаще") and clock_negative.contains("64%"))
	# У Щита нет отдельного улучшения ёмкости; остаются запас и восстановление.
	assert(not "plating" in g.BONUS_POOLS[g.SHIELD] and "recharge" in g.BONUS_POOLS[g.SHIELD])
	fresh(g); g.perks={"recharge":2}; g.gear[g.SHIELD]=3
	var shield=""; for line in g.item_bonus_lines(g.SHIELD): shield+=line.text+" | "
	assert(shield.contains("Запас +24") and shield.contains("Заряд +4 за 20 убийств") and not shield.contains("Ёмкость"))
	# Лимит Катушки: 10 целей, лишняя цель не предлагается.
	fresh(g); g.gear[2]=9; g.perks={"links":0}; assert(g.coil_targets()==10)
	for i in 250: assert(not "links" in g.roll_bonus(2,true))
	# 2. Золотистое выделение только для настоящих особых бонусов из ящика.
	for key in ["accel","winter","arc","burst","momentum","conduct","ward","bounce","reserve"]:
		assert(g.is_special_bonus(key))
	for key in ["ice_damage","teeth","haste","recharge","links"]:
		assert(not g.is_special_bonus(key))
	fresh(g); g.give_item(1,3,true,["ice_damage"]); assert(g.loot_current.get("special",false)==false)
	assert(g.loot_current.rarity=="ЭПИЧЕСКИЙ" and g.loot_current.color==g.item_color(1))
	fresh(g); g.give_item(1,3,true,["ice_damage","winter"])
	assert(g.loot_current.get("special",false)==true and g.loot_current.rarity=="ЭПИЧЕСКИЙ" and g.loot_current.color==g.item_color(1))
	assert(g.loot_current.keys.has("winter") and g.loot_current.keys.has("ice_damage"))
	g.give_item(1,1,true,["winter"]); assert(g.bonus("winter")==2 and g.loot_current.get("special",false)==true)
	seed(9301); var special_rolls=0; var plain_rolls=0
	for i in 500:
		var keys=g.roll_bonus(1,true); var any=false; for k in keys: if g.is_special_bonus(k): any=true
		if any: special_rolls+=1
		else: plain_rolls+=1
	assert(special_rolls>0 and plain_rolls>0)
	# 3. Кнопки без клавиатурных подсказок; управление осталось.
	for file in ["shift.gd","interface.gd","workshop.gd"]:
		var source=FileAccess.get_file_as_string("res://"+file)
		assert(not source.contains("/   ENTER") and not source.contains("ENTER  —") and not source.contains("[ %d ]   %s") and not source.contains("Закрыть  [H]") and not source.contains("pause_button(BACK,\"ESC"))
	g.offer_crate(1,2); g.offers[0]=["ice_damage"]; g.queue_redraw(); await process_frame
	g.choice_key(KEY_ENTER); assert(not g.level_choices.is_empty() or g.gear[1]>0)
	fresh(g); g.weapons=[0,4]; g.offer_weapon(3); assert(g.pending_weapon==3); g.resolve_weapon(2); assert(g.pending_weapon==-1)
	# 4. Независимые редкие/эпические броски боссовых сундуков.
	for w in [5,10,15,20]:
		var t=g.BOSS_REWARD_TABLES[w]
		var both=g.roll_boss_rewards(w,0.0,0.0); assert(both==[t[1],t[2]])
		assert(g.roll_boss_rewards(w,0.30,0.10).is_empty())
		assert(g.roll_boss_rewards(w,0.29,0.10)==[t[1]])
		assert(g.roll_boss_rewards(w,0.30,0.09)==[t[2]])
		# Обычная категория отложена: её слот не выдаётся даже при нулевых бросках.
		assert(not t[0] in both)
	# Совпадение даёт две отдельные награды и каждую — отдельным уведомлением.
	fresh(g); g.boss_trophies.clear(); g.back_item=""; g.vest_owned=false; g.drone_owned=false; g.core_unlocked=false; g.loot_feed.clear(); g.loot_current={}
	g.grant_boss_reward("plate"); g.grant_boss_reward(g.VEST_ID)
	assert(g.loot_feed.size()==1 and g.loot_current.id=="plate")
	g.update_loot(999.0); assert(g.loot_feed.is_empty() and g.loot_current.id==g.VEST_ID)
	# 5. Энергетический след ботинок: плавная история позиций, статы не тронуты.
	fresh(g); g.pos=Vector2(500,400); if not "boots" in g.boss_trophies: g.boss_trophies.append("boots")
	g.kit.reset(); g.boot_trail.clear(); g.kit.boots=1.0
	g.kit.damaged(g,10.0,null); assert(g.kit.boots==3.0 and is_equal_approx(g.kit.boots_cd,20.0))
	for i in 8: g.move_hero(0.05,Vector2.RIGHT)
	assert(g.boot_trail.size()>=2 and g.boot_trail[0].p==g.pos and g.boot_trail[0].life>0.0)
	var old_count=g.boot_trail.size(); g.kit.boots=0.0
	for i in 7: g.move_hero(0.05,Vector2.ZERO)
	assert(g.boot_trail.size()<old_count)
	var source=FileAccess.get_file_as_string("res://shift.gd")
	assert(source.contains("func draw_boot_trail") and not source.contains("equipment_pixels(jet"))
	print("0.9.3 OK")
	quit(0)
