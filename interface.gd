extends RefCounted

const TABS=["Боевые","Пассивные","Награды боссов","Модули"]
const SYNC=Rect2(44,455,194,44)
const EXIT=Rect2(514,455,202,44)
const CLOSE=Rect2(728,455,188,44)
const PANEL=Color("102638")
const EDGE=Color("28465a")
var tab=0
var index=0

func reset():
	tab=0
	index=0

func entries(g):
	var list=[]
	if tab==2:
		list=g.boss_trophies.duplicate()
		if g.back_item==g.BACKPACK_ID: list.append(g.BACKPACK_ID)
		if g.vest_owned: list.append(g.VEST_ID)
		if g.drone_owned: list.append(g.DRONE_ID)
		if g.core_unlocked: list.append(g.CORE_ID)
		if g.reactor and not "reactor" in list: list.append("reactor")
	else:
		for id in [g.COMBAT_ITEMS,[0,3,5,6],[],[7,8]][tab]:
			if g.gear[id]>0: list.append(id)
		if tab==3:
			for part in g.workshop.part_count(g.hero):
				if g.workshop.installed(g.hero,part): list.append([g.hero,part])
	return list

func row(i): return Rect2(44,134+i*43,310,40)
func category(i): return Rect2(44+i*220,81,212,38)

func step(g,d):
	var list=entries(g)
	if list.is_empty(): return
	index=posmod(index+d,list.size())
	if list[index] is int: g.inventory_cursor=list[index]

func click(g,p):
	if CLOSE.has_point(p): g.inventory_open=false
	elif EXIT.has_point(p): g.leave_to_menu()
	elif SYNC.has_point(p): g.inventory_synergy_open=not g.inventory_synergy_open
	for i in 4:
		if category(i).has_point(p):
			tab=i
			index=0
			g.inventory_synergy_open=false
			step(g,0)
	if g.inventory_synergy_open: return
	for i in entries(g).size():
		if row(i).has_point(p):
			index=i
			step(g,0)

func title(g,id):
	if id is int: return g.LOOT[id]
	if id is Array: return g.workshop.part_name(id[0],id[1])
	return g.BOSS_REWARD_INFO[id].name

func color(g,id):
	if id is int: return g.ITEM_COLORS[id]
	if id is Array: return g.workshop.COLORS[id[1]]
	return g.BOSS_REWARD_INFO[id].color

func icon(g,id,p,size,fade=1.0):
	if id is int: g.draw_item_icon(id,p,false,fade,size)
	elif id is Array: g.workshop.badge(g,p.x-20,p.y-20,id[0],id[1],true,fade)
	elif id==g.VEST_ID: g.draw_vest_model(p,size/19,fade)
	elif id==g.DRONE_ID: g.draw_drone_model(p,size/23,Vector2.RIGHT,fade)
	elif id==g.BACKPACK_ID: g.draw_backpack_model(p,size/22,Vector2.RIGHT,fade)
	elif id==g.CORE_ID: g.draw_core_model(p,size/18,fade)
	else: g.kit.icon(g,id,p,size/14,fade)

func fit(g,p,s,width,size,c):
	var w=ThemeDB.fallback_font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	g.label(p.x,p.y,s,mini(size,floori(size*width/maxf(w,1))),c)

func draw(g):
	g.rect(0,0,960,540,Color("030d19ed"))
	g.rect(22,16,916,508,Color("0b1a28"))
	g.draw_rect(Rect2(22,16,916,508),EDGE,false,2)
	g.label(44,59,"СИНЕРГИИ" if g.inventory_synergy_open else "ИНВЕНТАРЬ",29,g.GOLD)
	g.label(916,56,"Боевые слоты   %d / 4"%g.combat_count(),17,g.CYAN,1)
	for i in 4:
		var r=category(i)
		var sel=tab==i and not g.inventory_synergy_open
		g.draw_rect(r,EDGE if sel else PANEL)
		if sel: g.rect(r.position.x,116,212,3,g.CYAN)
		g.label(r.position.x+106,106,TABS[i],16,g.WHITE if sel else g.GREY,0.5)
	g.pause_button(SYNC,"К предметам" if g.inventory_synergy_open else "Синергии",g.CYAN)
	g.pause_button(EXIT,"Выйти в меню",g.GREY)
	g.pause_button(CLOSE,"Закрыть",g.GOLD)
	if g.inventory_synergy_open:
		for i in 4:
			var e=g.SYNERGIES[i]
			var y=134+i*76
			g.rect(44,y,872,70,PANEL)
			icon(g,e.a,Vector2(76,y+35),40)
			icon(g,e.b,Vector2(127,y+35),40)
			g.label(172,y+27,e.name,18,g.CYAN)
			g.label(172,y+51,e.desc,14,g.WHITE)
			g.label(894,y+27,"Активна" if g.synergy_active(e.id) else "Оба предмета до ур. 5",14,g.GOLD,1)
			g.label(894,y+51,"%s %d   +   %s %d"%[g.LOOT[e.a],g.gear[e.a],g.LOOT[e.b],g.gear[e.b]],13,g.GREY,1)
		return
	var list=entries(g)
	if list.is_empty():
		g.label(480,269,"Здесь появятся полученные предметы",21,g.WHITE,0.5)
		g.label(480,305,["Выбери аксессуар при повышении уровня или открой ящик","Пассивные предметы не занимают боевые слоты","Открывай трофейные сундуки после победы над боссами","Установи модуль в мастерской или найди улучшение рельсотрона"][tab],15,g.GREY,0.5)
		return
	index=mini(index,list.size()-1)
	for i in list.size():
		var id=list[i]
		var r=row(i)
		var y=r.position.y
		g.draw_rect(r,EDGE if index==i else PANEL)
		var c=color(g,id)
		g.draw_rect(r,c if index==i or c==g.BLUE else EDGE,false,1)
		if index==i: g.rect(44,y,4,40,c)
		icon(g,id,Vector2(71,y+20),33)
		fit(g,Vector2(98,y+25),title(g,id),193 if id is int else 240,15,g.WHITE)
		if id is int: g.label(342,y+25,"%d/20"%g.gear[id],13,c,1)
	var selected=list[index]
	var col=color(g,selected)
	g.rect(370,134,546,298,PANEL)
	g.draw_rect(Rect2(370,134,546,298),col,false,1)
	icon(g,selected,Vector2(424,190),64)
	fit(g,Vector2(472,184),title(g,selected),424,23,g.WHITE)
	if selected is String:
		var info=g.BOSS_REWARD_INFO[selected]
		g.label(472,211,"Редкая награда босса" if info.color==g.BLUE else "Эпическая награда босса",16,col)
		fit(g,Vector2(396,271),info.bonus,498,17,g.WHITE)
		if selected in ["sphere","boots"]:
			var cd=g.kit.sphere_cd if selected=="sphere" else g.kit.boots_cd
			g.label(396,314,"Готово" if cd<=0 else "Перезарядка   %.1f с"%cd,16,col)
	elif selected is Array:
		g.label(472,211,g.WEAPONS[selected[0]],16,col)
		g.label(396,271,g.workshop.EFFECT[selected[1]],20,g.WHITE)
	else:
		g.label(472,211,"Уровень %d / 20"%g.gear[selected],16,col)
		if selected==g.SHIELD: g.label(892,211,"Заряд %d / %d"%[ceil(g.shield),g.shield_max()],15,col,1)
		if selected in [7,8] and g.rail_level==0: g.label(892,211,"Нет рельсотрона",14,g.GREY,1)
		fit(g,Vector2(392,250),g.DESC[selected],500,15,g.WHITE)
		g.label(392,284,"ХАРАКТЕРИСТИКА",12,g.GREY)
		g.label(753,284,"СЕЙЧАС",12,g.CYAN,1)
		g.label(892,284,"ПРИРОСТ",12,g.GREY,1)
		var y=310
		for stat in g.item_stat_rows(selected):
			g.label(392,y,stat.label,14,g.WHITE)
			g.label(753,y,g.stat_text(stat.current,stat.unit),15,g.CYAN,1)
			g.label(892,y,g.stat_gain_text(stat),14,g.GREY,1)
			y+=24

func blocked(g,r):
	var area=r.grow(24)
	if area.has_point((g.pos-g.cam)*g.ZOOM): return true
	for m in g.mobs:
		if m.kind==3 and area.has_point((m.p-g.cam)*g.ZOOM): return true
	return false

func toast(g,r,d,fade):
	if fade<=0 or blocked(g,r): return
	var p=r.position
	var c=d.color
	g.draw_rect(r,Color("081825",0.9*fade))
	g.rect(p.x,p.y,3,r.size.y,Color(c,fade))
	if d.type=="weapon": g.draw_weapon_icon(d.id,p+Vector2(34,21),fade)
	elif d.type=="sync":
		icon(g,d.a,p+Vector2(20,21),26,fade)
		icon(g,d.b,p+Vector2(47,21),26,fade)
	else: icon(g,d.id,p+Vector2(33,21),34,fade)
	fit(g,p+Vector2(66,17),d.name,r.size.x-73,14,Color(g.WHITE,fade))
	fit(g,p+Vector2(66,34),d.badge,r.size.x-73,12,Color(c,fade))

func intro(g):
	if g.mobs.is_empty(): return
	var m=g.mobs[0].duplicate()
	m.p=Vector2.ZERO
	var t=g.INTRO_SECONDS-g.intro
	var k=smoothstep(0,0.55,t)
	var a=smoothstep(0,0.22,t)*smoothstep(0,0.32,g.intro)
	var c={5:g.RED,10:g.GOLD,15:g.RARITY_EPIC,20:g.CYAN}[g.wave]
	g.rect(0,0,960,540,Color("030c19",0.85*a))
	g.rect(0,149,960,242,Color("0c2032",a))
	g.rect(0,149,960*k,3,Color(c,a))
	g.rect(960*(1-k),388,960*k,3,Color(c,a))
	var p=Vector2(282,268)
	var zoom=2.25
	var angle=0.0
	match g.wave:
		5:
			p.y-=320*(1-k)
			for i in 6: g.rect(160+i*42,358-12*sin(i),23,6,Color(c,a*k))
		10:
			p.x-=420*(1-k)
			for i in 5: g.rect(0,219+i*24,180+30*sin(i+t*6),3,Color(c,a*0.42))
		15:
			zoom*=maxf(0.01,k)
			p.y+=8*sin(4*t)
			for i in 8: g.draw_circle(p+Vector2.RIGHT.rotated(t+i*TAU/8)*106,5,Color(c,a))
		20:
			angle=(1-k)*PI
			zoom*=k+0.07*sin(8*t)
			for i in 3: g.draw_arc(p,80+i*15,t*i,t*i+4.4,64,Color(c,0.58*a),3)
	g.draw_set_transform(p,angle,Vector2.ONE*zoom*minf(1,g.intro*4))
	g.boss_sprite(m,true)
	g.draw_set_transform(Vector2.ZERO)
	g.label(448,235,"ВОЛНА   %02d   /   20"%g.wave,21,Color(c,a))
	g.label(448+60*(1-k),296,g.BOSS_NAMES[g.wave],44,Color(g.WHITE,a))
	g.rect(448,323,380*t/g.INTRO_SECONDS,3,Color(c,a))
