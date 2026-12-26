extends RefCounted

const BUTTON=Rect2(541,469,343,46)
const BACK=Rect2(789,24,135,38)
const CHANCE=0.05
const COLORS=[Color("66e5e0"),Color("94e398"),Color("ffba50"),Color("ff7782"),Color("87beff"),Color("7eefff"),Color("ff687b")]
const LIGHT=["Лёгкая рукоять","Лёгкое цевьё","Лёгкий приклад"]
const AMMO=[
	["Усиленные пули","Бронебойные пули","Скоростные пули"],
	["Крупная дробь","Стальная картечь","Лёгкая дробь"],
	["Усиленные патроны","Бронебойные патроны","Скоростные патроны"]
]
const EFFECT=["+8% к темпу стрельбы","+5% к скорости ходьбы","+10% урона","+25% урона боссам","+14% к темпу стрельбы","+15% к дальности","+5 п. п. к шансу крита"]
const TASK=[
	["160 убийств","Открыть 7 ящиков","Босс 5 • 4 ящика","Босс 10 • 60% ОЗ","Босс 15 • 12 ящиков"],
	["Убить 6 Громил","200 убийств","Босс 5 • вблизи (≤120)","Босс 10 • 8 ящиков","Босс 15 • 50% ОЗ"],
	["Убить 20 стрелков","Достичь 18 уровня","Босс 5 • 70% ОЗ","Босс 10 • 20 стрелков","Победить Ядро","Убить 30 стрелков","Босс 15 • 10 ящиков"]
]
var brutes=0
var shooters=0
const AMMO_MASK=28
var owned=[0,0,0]
var active=[0,0,0]
var gun=0
var cursor=0
var rng=RandomNumberGenerator.new()
var rewards=[]
var preview_part=-1
var preview_gun=-1

func part_count(id):
	return 7 if id==2 else 5

func read_profile(cfg):
	preview_part=-1
	preview_gun=-1
	for i in 3:
		owned[i]=int(cfg.get_value("workshop","owned%d"%i,0)) & ((1<<part_count(i))-1)
		active[i]=int(cfg.get_value("workshop","active%d"%i,0)) & owned[i]
		if (active[i] & AMMO_MASK) not in [0,4,8,16]: active[i]&=~AMMO_MASK

func save(g):
	if g.test_mode: return
	for i in 3:
		g.profile.set_value("workshop","owned%d"%i,owned[i])
		g.profile.set_value("workshop","active%d"%i,active[i])
	if g.profile.save(g.save_path)!=OK:
		push_error("Не удалось сохранить мастерскую")

func part_name(id,part):
	if part==0: return "Улучшенный магазин"
	if part==1: return LIGHT[id]
	if part==5: return "Улучшенный прицел"
	if part==6: return "Лазерный прицел"
	return AMMO[id][part-2]

func installed(id,part):
	return id>=0 and id<3 and bool(active[id] & (1<<part))

func visual_mask(id):
	if id<0 or id>=3: return 0
	var mask=active[id]
	if preview_gun==id and preview_part>=0:
		if preview_part in [2,3,4]: mask&=~AMMO_MASK
		mask|=1<<preview_part
	return mask

func visual_installed(id,part):
	return id>=0 and id<3 and bool(visual_mask(id) & (1<<part))

func set_preview(id):
	if id<0 or id>=part_count(gun):
		preview_gun=-1
		preview_part=-1
	else:
		preview_gun=gun
		preview_part=id

func unlock(g,part,source):
	var id=g.hero
	if not g.hero_unlocked(id) or part<0 or part>=part_count(id): return
	if owned[id] & (1<<part): return
	owned[id]|=1<<part
	save(g)
	rewards.append([id,part,source])
	g.sound(4)

func begin_run():
	rewards.clear()
	brutes=0
	shooters=0
	preview_part=-1
	preview_gun=-1

func killed(g,m):
	if m.kind==4: brutes+=1
	if m.kind==2: shooters+=1
	if (g.hero==0 and g.kills==160) or (g.hero==1 and brutes>=6) or (g.hero==2 and shooters>=20):
		unlock(g,0,"ДОСТИЖЕНИЕ")
	if g.hero==1 and g.kills==200: unlock(g,1,"ДОСТИЖЕНИЕ")
	if g.hero==2 and shooters==30: unlock(g,5,"ДОСТИЖЕНИЕ")
	if m.kind!=3: return
	var life=float(g.hp)/g.cap
	match g.wave:
		5:
			if [g.opened>=4,g.pos.distance_to(m.p)<=120,life>=0.7][g.hero]: unlock(g,2,"ДОСТИЖЕНИЕ")
		10:
			if [life>=0.6,g.opened>=8,shooters>=20][g.hero]: unlock(g,3,"ДОСТИЖЕНИЕ")
		15:
			if g.hero==2 and g.opened>=10: unlock(g,6,"ДОСТИЖЕНИЕ")
			if [g.opened>=12,life>=0.5,false][g.hero]: unlock(g,4,"ДОСТИЖЕНИЕ")
		20:
			if g.hero==2: unlock(g,4,"ДОСТИЖЕНИЕ")

func box_reward(g):
	if not g.hero_unlocked(g.hero): return
	if g.hero==0 and g.opened==7: unlock(g,1,"ДОСТИЖЕНИЕ")
	if g.wave<5 or rng.randf()>=CHANCE: return
	var missing=[]
	for part in part_count(g.hero):
		if not (owned[g.hero] & (1<<part)): missing.append(part)
	if not missing.is_empty():
		unlock(g,missing[rng.randi_range(0,missing.size()-1)],"ЯЩИК")

func show_rewards(g):
	if rewards.is_empty(): return
	var entry=rewards.pop_front()
	var id=entry[0]
	var part=entry[1]
	g.enqueue_module_notice(id,part,entry[2])

func rate(id):
	return 1.0+(0.08 if installed(id,0) else 0.0)+(0.14 if installed(id,4) else 0.0)

func damage(id,boss=false):
	if installed(id,2): return 1.10
	if boss and installed(id,3): return 1.25
	return 1.0

func toggle(g):
	if not g.hero_unlocked(gun): return
	var bit=1<<cursor
	if not (owned[gun] & bit):
		set_preview(-1 if preview_part==cursor else cursor)
		return
	set_preview(-1)
	if active[gun] & bit: active[gun]^=bit
	else:
		if cursor in [2,3,4]: active[gun]&=~AMMO_MASK
		active[gun]|=bit
	save(g)
	g.sound(1)

func tab(i):
	return Rect2(36+i*299,84,290,44)

func row(i):
	return Rect2(391,147+i*46,533,43) if gun==2 else Rect2(391,147+i*64,533,58)

func select_gun(id):
	gun=id
	cursor=0
	set_preview(-1)

func input(g,e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE,KEY_U:
				set_preview(-1)
				g.mode="menu"
			KEY_LEFT,KEY_A: select_gun((gun+2)%3)
			KEY_RIGHT,KEY_D: select_gun((gun+1)%3)
			KEY_UP,KEY_W: cursor=posmod(cursor-1,part_count(gun))
			KEY_DOWN,KEY_S: cursor=(cursor+1)%part_count(gun)
			KEY_ENTER,KEY_SPACE: toggle(g)
			KEY_F:
				if g.hero_unlocked(gun): set_preview(-1 if preview_part==cursor else cursor)
	if e is InputEventMouseButton and e.pressed:
		if e.button_index==MOUSE_BUTTON_LEFT:
			if BACK.has_point(e.position):
				set_preview(-1)
				g.mode="menu"
				return
			for i in 3:
				if tab(i).has_point(e.position):
					select_gun(i)
					return
		if not g.hero_unlocked(gun): return
		for i in part_count(gun):
			if row(i).has_point(e.position):
				cursor=i
				if e.button_index==MOUSE_BUTTON_LEFT: toggle(g)
				elif e.button_index==MOUSE_BUTTON_RIGHT: set_preview(-1 if preview_part==i else i)

func count_parts(id):
	var total=0
	for i in part_count(id):
		if owned[id] & (1<<i): total+=1
	return total

func badge(g,x,y,part,c):
	var shade=Color("2e475b")
	g.rect(x,y,40,40,g.DARK)
	if part==5:
		g.draw_arc(Vector2(x+20,y+20),11,0,TAU,24,c,3)
		for d in [Vector2.RIGHT,Vector2.DOWN,Vector2.LEFT,Vector2.UP]:
			g.draw_line(Vector2(x+20,y+20)+d*6,Vector2(x+20,y+20)+d*16,c,2)
		g.rect(x+19,y+19,3,3,c)
	elif part==6:
		g.rect(x+5,y+15,16,11,shade)
		g.rect(x+8,y+13,11,3,g.GREY)
		g.rect(x+18,y+17,5,7,c)
		g.rect(x+23,y+19,13,2,c)
	elif part==0:
		for i in 4:
			g.rect(x+11-i,y+6+i*7,19,7,shade)
			g.rect(x+14-i,y+7+i*7,13,4,c)
		g.rect(x+6,y+32,22,3,c)
	elif part==1:
		for i in 3:
			g.rect(x+6+i*8,y+18-i*4,7,14-i*3,c)
			g.rect(x+8+i*8,y+20-i*4,3,6-i*2,shade)
		g.rect(x+5,y+10,29,4,c)
	else:
		for i in part-1:
			var bx=x+17+9*i-(part-2)*4
			g.rect(bx+2,y+7,3,3,c)
			g.rect(bx,y+10,7,7,c)
			g.rect(bx,y+18,7,12,shade)
			g.rect(bx,y+18,2,12,c)
			g.rect(bx,y+31,7,2,c)

func draw(g):
	var panel=Color("112637")
	var line=Color("2d495e")
	var mouse=g.get_local_mouse_position()
	g.rect(0,0,960,540,Color("0a1421"))
	g.label(36,33,"СКЛАД 07    /    ОРУЖЕЙНАЯ",13,g.CYAN)
	g.label(34,68,"МАСТЕРСКАЯ",32,g.GOLD)
	g.label(304,63,"Постоянные улучшения",16,g.GREY)
	g.pause_button(BACK,"ESC   Назад",g.CYAN)
	for i in 3:
		var r=tab(i)
		var sel=i==gun
		g.draw_rect(r,panel if sel or r.has_point(mouse) else g.DARK)
		g.draw_rect(r,g.CYAN if sel else line,false,1)
		g.draw_weapon_icon(i,r.position+Vector2(42,22))
		g.label(r.position.x+85,112,g.HERO_WEAPON[i],18,g.WHITE if sel else g.GREY)
		g.label(r.end.x-14,112,"Открыто %d/%d"%[count_parts(i),part_count(i)] if g.hero_unlocked(i) else "Закрыто",13,g.CYAN if sel else g.GREY,1)
	g.rect(36,147,337,314,panel)
	g.rect(48,159,313,151,Color("284457"))
	for i in 15: g.rect(58+i*21,160,1,149,Color("385970"))
	for i in 7: g.rect(49,171+i*21,311,1,Color("385970"))
	if not g.hero_unlocked(gun):
		g.draw_weapon_icon(gun,Vector2(204,234),0.38,12)
		g.label(204,359,g.HERO[gun].to_upper(),19,g.GOLD,0.5)
		g.label(204,402,"Убей 150 врагов суммарно" if gun==1 else "Победи босса 10-й волны",17,g.WHITE,0.5)
		g.label(657,272,"ОРУЖИЕ ЗАКРЫТО",28,g.GREY,0.5)
		g.label(657,315,"Сначала открой героя, чтобы получать детали.",16,g.WHITE,0.5)
		g.label(36,519,"A / D   Оружие       ESC   Назад",15,g.CYAN)
		return
	g.draw_weapon_icon(gun,Vector2(204,234),1.0,12)
	g.label(54,338,g.HERO[gun].to_upper(),18,g.GOLD)
	var selected=0
	for i in part_count(gun):
		if installed(gun,i): selected+=1
	g.label(355,337,"Установлено %d/%d"%[selected,part_count(gun)-2],14,g.GREY,1)
	g.label(54,368,"Темп стрельбы",15,g.GREY)
	g.label(355,368,"+%d%%"%roundi((rate(gun)-1)*100),16,g.CYAN,1)
	g.label(54,393,"Скорость ходьбы",15,g.GREY)
	g.label(355,393,"+5%" if installed(gun,1) else "+0%",16,g.CYAN,1)
	g.label(54,418,"Урон / по боссам",15,g.GREY)
	g.label(355,418,"+%d%%  /  +%d%%"%[roundi((damage(gun)-1)*100),roundi((damage(gun,true)-1)*100)],16,g.CYAN,1)
	g.label(54,447,("Дальность %s   •   Крит %d%%"%[g.num(g.attack_range(2),1),5 if installed(2,6) else 0]) if gun==2 else "Две детали и один тип патронов",14,g.WHITE)
	for i in part_count(gun):
		var r=row(i)
		var y=r.position.y
		var known=owned[gun] & (1<<i)
		var on=installed(gun,i)
		var testing=preview_gun==gun and preview_part==i
		var c=COLORS[i]
		g.draw_rect(r,Color("3a2f1b") if testing else (Color("153446") if on else panel))
		g.draw_rect(r,g.GOLD if cursor==i or testing else (g.CYAN if r.has_point(mouse) else line),false,2 if testing else 1)
		badge(g,402,y+(1 if gun==2 else 9),i,c)
		if gun==2: y-=7
		g.label(454,y+24,part_name(gun,i),16,g.WHITE)
		g.label(454,y+45,EFFECT[i],14,c)
		var action=("СНЯТЬ" if on else "УСТАНОВИТЬ") if known else "ПРИМЕРИТЬ"
		g.label(910,y+24,"ПРИМЕРКА" if testing else action,13,g.GOLD if testing else ((g.CYAN if on else g.GOLD) if known else g.GREY),1)
		g.label(910,y+45,("Установлено" if on else "В наличии") if known else TASK[gun][i],13,g.WHITE if known else g.GREY,1)
	g.label(36,490,"ЛКМ по закрытой детали — примерка без бонусов. Задания на одну смену. С 5-й волны шанс в ящике — %d%%."%roundi(CHANCE*100),14,g.GREY)
	g.label(36,519,"A / D  Оружие    W / S  Деталь    ENTER  Установить/снять    F или ПКМ  Примерить",14,g.CYAN)
	g.label(923,519,"Автосохранение",14,g.GREY,1)
