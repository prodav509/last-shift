extends RefCounted

const BUTTON=Rect2(541,469,343,46)
const BACK=Rect2(789,24,135,38)
const CHANCE=0.05
const COLORS=[Color("66e5e0"),Color("94e398"),Color("ffba50"),Color("ff7782"),Color("87beff")]
const LIGHT=["Лёгкая рукоять","Лёгкое цевьё","Лёгкий приклад"]
const AMMO=[
	["Усиленные пули","Бронебойные пули","Скоростные пули"],
	["Крупная дробь","Стальная картечь","Лёгкая дробь"],
	["Усиленные патроны","Бронебойные патроны","Скоростные патроны"]
]
const EFFECT=["+8% к темпу стрельбы","+5% к скорости ходьбы","+10% урона","+25% урона боссам","+14% к темпу стрельбы"]
const TASK=[
	["160 убийств","Открыть 7 ящиков","Босс 5 • 4 ящика","Босс 10 • 60% ОЗ","Босс 15 • 12 ящиков"],
	["Убить 6 Громил","200 убийств","Босс 5 • вблизи (≤120)","Босс 10 • 8 ящиков","Босс 15 • 50% ОЗ"],
	["Убить 20 стрелков","Достичь 18 уровня","Босс 5 • 70% ОЗ","Босс 10 • 20 стрелков","Победить Ядро"]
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

func read_profile(cfg):
	preview_part=-1
	preview_gun=-1
	for i in 3:
		owned[i]=int(cfg.get_value("workshop","owned%d"%i,0)) & 31
		active[i]=int(cfg.get_value("workshop","active%d"%i,0)) & owned[i]
		if (active[i] & AMMO_MASK) not in [0,4,8,16]: active[i]&=3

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
	return AMMO[id][part-2]

func installed(id,part):
	return id>=0 and id<3 and bool(active[id] & (1<<part))

func visual_mask(id):
	if id<0 or id>=3: return 0
	var mask=active[id]
	if preview_gun==id and preview_part>=0:
		if preview_part>=2: mask&=~AMMO_MASK
		mask|=1<<preview_part
	return mask

func visual_installed(id,part):
	return id>=0 and id<3 and bool(visual_mask(id) & (1<<part))

func set_preview(id):
	if id<0 or id>=5:
		preview_part=-1
	else:
		preview_gun=gun
		preview_part=id

func unlock(g,part,source):
	var id=g.hero
	if not g.hero_unlocked(id): return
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
	if m.kind!=3: return
	var life=float(g.hp)/g.cap
	match g.wave:
		5:
			if [g.opened>=4,g.pos.distance_to(m.p)<=120,life>=0.7][g.hero]: unlock(g,2,"ДОСТИЖЕНИЕ")
		10:
			if [life>=0.6,g.opened>=8,shooters>=20][g.hero]: unlock(g,3,"ДОСТИЖЕНИЕ")
		15:
			if [g.opened>=12,life>=0.5,false][g.hero]: unlock(g,4,"ДОСТИЖЕНИЕ")
		20:
			if g.hero==2: unlock(g,4,"ДОСТИЖЕНИЕ")

func box_reward(g):
	if not g.hero_unlocked(g.hero): return
	if g.hero==0 and g.opened==7: unlock(g,1,"ДОСТИЖЕНИЕ")
	if g.wave<5 or rng.randf()>=CHANCE: return
	var missing=[]
	for part in 5:
		if not (owned[g.hero] & (1<<part)): missing.append(part)
	if not missing.is_empty():
		unlock(g,missing[rng.randi_range(0,missing.size()-1)],"ЯЩИК")

func show_rewards(g):
	if rewards.is_empty() or not g.loot_current.is_empty() or g.pending_weapon>=0: return
	var entry=rewards.pop_front()
	var id=entry[0]
	var part=entry[1]
	g.enqueue_loot({"type":"weapon","id":id,"name":part_name(id,part),"color":COLORS[part],
		"rarity":entry[2],"badge":"НАВСЕГДА","bonus":g.HERO_WEAPON[id]+"   •   "+EFFECT[part]+"   •   Установка в мастерской"})

func rate(id):
	return 1.0+(0.08 if installed(id,0) else 0.0)+(0.14 if installed(id,4) else 0.0)

func damage(id,boss=false):
	if installed(id,2): return 1.10
	if boss and installed(id,3): return 1.25
	return 1.0

func toggle(g):
	if not g.hero_unlocked(gun): return
	var bit=1<<cursor
	if not (owned[gun] & bit): return
	if active[gun] & bit: active[gun]^=bit
	else:
		if cursor>=2: active[gun]&=3
		active[gun]|=bit
	save(g)
	g.sound(1)

func tab(i):
	return Rect2(36+i*299,84,290,44)

func row(i):
	return Rect2(391,147+i*64,533,58)

func input(g,e):
	if e is InputEventKey and e.pressed and not e.echo:
		match e.physical_keycode:
			KEY_ESCAPE,KEY_U:
				preview_part=-1
				g.mode="menu"
			KEY_LEFT,KEY_A:
				gun=(gun+2)%3
				preview_part=-1
			KEY_RIGHT,KEY_D:
				gun=(gun+1)%3
				preview_part=-1
			KEY_UP,KEY_W: cursor=(cursor+4)%5
			KEY_DOWN,KEY_S: cursor=(cursor+1)%5
			KEY_ENTER,KEY_SPACE: toggle(g)
			KEY_F:
				preview_gun=gun
				preview_part=-1 if preview_part==cursor else cursor
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if BACK.has_point(e.position):
			preview_part=-1
			g.mode="menu"
		for i in 3:
			if tab(i).has_point(e.position):
				gun=i
				preview_part=-1
		for i in 5:
			if row(i).has_point(e.position):
				cursor=i
				toggle(g)
	if e is InputEventMouseButton and e.pressed and e.button_index==2:
		for i in 5:
			if row(i).has_point(e.position):
				cursor=i
				preview_gun=gun
				preview_part=-1 if preview_part==i else i

func count_parts(id):
	var total=0
	for i in 5:
		if owned[id] & (1<<i): total+=1
	return total

func badge(g,x,y,part,c):
	var shade=Color("2e475b")
	g.rect(x,y,40,40,g.DARK)
	if part==0:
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
		g.label(r.end.x-14,112,"%d/5"%count_parts(i) if g.hero_unlocked(i) else "Закрыто",15,g.CYAN if sel else g.GREY,1)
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
	for i in 5:
		if installed(gun,i): selected+=1
	g.label(355,337,"Установлено %d/3"%selected,14,g.GREY,1)
	g.label(54,368,"Темп стрельбы",15,g.GREY)
	g.label(355,368,"+%d%%"%roundi((rate(gun)-1)*100),16,g.CYAN,1)
	g.label(54,393,"Скорость ходьбы",15,g.GREY)
	g.label(355,393,"+5%" if installed(gun,1) else "+0%",16,g.CYAN,1)
	g.label(54,418,"Урон / по боссам",15,g.GREY)
	g.label(355,418,"+%d%%  /  +%d%%"%[roundi((damage(gun)-1)*100),roundi((damage(gun,true)-1)*100)],16,g.CYAN,1)
	g.label(54,447,"Две детали и один тип патронов",14,g.WHITE)
	for i in 5:
		var r=row(i)
		var y=r.position.y
		var known=owned[gun] & (1<<i)
		var on=installed(gun,i)
		var testing=preview_gun==gun and preview_part==i
		var c=COLORS[i]
		g.draw_rect(r,Color("3a2f1b") if testing else (Color("153446") if on else panel))
		g.draw_rect(r,g.GOLD if cursor==i or testing else (g.CYAN if r.has_point(mouse) else line),false,2 if testing else 1)
		badge(g,402,y+9,i,c)
		g.label(454,y+24,part_name(gun,i),17,g.WHITE)
		g.label(454,y+45,EFFECT[i],14,c)
		g.label(910,y+24,("СНЯТЬ" if on else "УСТАНОВИТЬ") if known else "ЗАКРЫТО",13,(g.CYAN if on else g.GOLD) if known else g.GREY,1)
		if testing: g.label(910,y+45,"ПРИМЕРКА   •   F",13,g.GOLD,1)
		else: g.label(910,y+45,("Установлено" if on else "В наличии") if known else TASK[gun][i],13,g.WHITE if known else g.GREY,1)
	g.label(36,490,"Примерка показывает модель и не открывает деталь. Цели на смену за героя. С 5-й волны шанс детали в ящике — %d%%."%roundi(CHANCE*100),14,g.GREY)
	g.label(36,519,"A / D  Оружие    W / S  Деталь    ENTER  Установить/снять    F или ПКМ  Примерить",14,g.CYAN)
	g.label(923,519,"Автосохранение",14,g.GREY,1)
