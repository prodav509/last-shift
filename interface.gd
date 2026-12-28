extends RefCounted

const TABS=["Боевые","Пассивные","Экипировка","Оружие и модули"]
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
		list=[]
		if g.back_item==g.BACKPACK_ID: list.append(g.BACKPACK_ID)
		if g.vest_owned: list.append(g.VEST_ID)
		if g.drone_owned: list.append(g.DRONE_ID)
		if g.rewards.core: list.append(g.CORE_ID)
		for i in 4:
			if [g.rewards.body,g.rewards.back,g.rewards.helper,g.rewards.chip][i]: list.append(g.rewards.IDS[i])
		if g.rewards.revive and not "reactor" in list: list.append("reactor")
	else:
		for id in [g.COMBAT_ITEMS,g.loadout.PASSIVE,[],[]][tab]:
			if g.gear[id]>0: list.append(id)
		if tab==1:
			for id in ["plate","boots","sphere","booster","module"]:
				if id in g.boss_trophies: list.append(id)
		if tab==3:
			for gun in g.weapons:
				if gun<0: continue
				list.append([gun,-1])
				for part in g.workshop.part_count(gun):
					if g.workshop.installed(gun,part): list.append([gun,part])
	return list

func row(i):
	var spacing=24 if tab==1 else (26 if tab==3 else 28)
	return Rect2(44,134+i*spacing,310,spacing-2)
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
	if id is Array and id[1]<0: return "%s   %d/20"%[g.WEAPONS[id[0]],g.ranks[id[0]]]
	if id is Array: return g.workshop.part_name(id[0],id[1])
	return g.BOSS_REWARD_INFO[id].name

func color(g,id):
	if id is int: return g.item_color(id)
	if id is Array and id[1]<0: return g.CYAN
	if id is Array: return g.workshop.COLORS[id[1]]
	return g.BOSS_REWARD_INFO[id].color

func icon(g,id,p,size,fade=1.0):
	if id is int: g.draw_item_icon(id,p,false,fade,size)
	elif id is Array and id[1]<0:
		var dim=Vector2(1,0.5)*minf(size*1.35,76)
		g.draw_texture_rect(g.weapon_art.texture(id[0],g.art_mask(id[0])),Rect2(p-dim/2,dim),false)
	elif id is Array: g.workshop.badge(g,p.x-minf(40,size)/2,p.y-minf(40,size)/2,id[0],id[1],true,fade,minf(40,size))
	elif id in g.rewards.IDS: g.rewards.icon(g,id,p,size,fade)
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
		for i in g.SYNERGIES.size():
			var e=g.SYNERGIES[i]
			var y=134+i*39
			var active=g.synergy_active(e.id)
			g.rect(44,y,872,37,PANEL)
			g.rect(44,y,3,37,g.CYAN if active else EDGE)
			icon(g,e.a,Vector2(70,y+20),31)
			icon(g,e.b,Vector2(107,y+20),31)
			g.label(137,y+17,e.name,15,g.CYAN if active else g.WHITE)
			fit(g,Vector2(137,y+34),e.desc,457,13,g.GREY)
			g.label(902,y+17,"Активна" if active else "Нужен ур. 5 обоих предметов",13,g.CYAN if active else g.GOLD,1)
			g.label(902,y+34,"%s %d   +   %s %d"%[g.LOOT[e.a],g.gear[e.a],g.LOOT[e.b],g.gear[e.b]],12,g.GREY,1)
		return
	var list=entries(g)
	if list.is_empty():
		g.label(480,269,"Здесь появятся полученные предметы",21,g.WHITE,0.5)
		g.label(480,305,["Выбери аксессуар при повышении уровня или открой ящик","Пассивные предметы не занимают боевые слоты","Открывай трофейные сундуки после победы над боссами","Установи модули для своего оружия в мастерской"][tab],15,g.GREY,0.5)
		return
	index=mini(index,list.size()-1)
	for i in list.size():
		var id=list[i]
		var r=row(i)
		var y=r.position.y
		g.draw_rect(r,EDGE if index==i else PANEL)
		var c=color(g,id)
		g.draw_rect(r,c if index==i or c in [g.BLUE,g.RARITY_EPIC] else EDGE,false,1)
		if index==i: g.rect(44,y,4,r.size.y,c)
		icon(g,id,Vector2(71,y+r.size.y/2),r.size.y-1)
		fit(g,Vector2(98,y+18),title(g,id),193 if id is int else 240,15,g.WHITE)
		if id is int: g.label(342,y+18,"%d/20"%g.gear[id],13,c,1)
	var selected=list[index]
	var col=color(g,selected)
	g.rect(370,134,546,298,PANEL)
	g.draw_rect(Rect2(370,134,546,298),col,false,1)
	icon(g,selected,Vector2(424,190),64)
	var heading=title(g,selected)
	if selected is int: heading=g.item_heading(selected)
	fit(g,Vector2(472,184),heading,424,23,g.WHITE)
	if selected is String:
		var info=g.BOSS_REWARD_INFO[selected]
		g.label(472,211,info.rarity.capitalize()+" награда босса",16,col)
		g.label(396,394,"Израсходован" if selected=="reactor" and g.rewards.spent else ("Активно до конца смены" if tab==1 else "Экипировано"),15,g.CYAN)
		fit(g,Vector2(396,271),info.bonus,498,17,g.WHITE)
		if selected in ["sphere","boots"]:
			var cd=g.kit.sphere_cd if selected=="sphere" else g.kit.boots_cd
			g.label(396,314,"Готово" if cd<=0 else "Перезарядка   %.1f с"%cd,16,col)
	elif selected is Array:
		var gun=selected[0]
		g.label(472,211,"Установлено модулей   %d"%range(g.workshop.part_count(gun)).filter(func(i): return g.workshop.installed(gun,i)).size() if selected[1]<0 else g.WEAPONS[gun],16,col)
		fit(g,Vector2(396,271),g.gun_stats(gun,g.ranks[gun]),492,18,g.WHITE)
		if selected[1]>=0: g.label(396,321,g.workshop.effect(gun,selected[1]),18,g.CYAN)
		else:
			var line=0
			for part in g.workshop.part_count(gun):
				if not g.workshop.installed(gun,part): continue
				fit(g,Vector2(396,306+line*24),g.workshop.part_name(gun,part)+"   "+g.workshop.effect(gun,part),492,15,g.CYAN)
				line+=1
	else:
		g.label(472,211,["","Обычный","Редкий","Эпический"][g.rarities[selected]],15,col)
		if selected==g.SHIELD: g.label(892,211,"Заряд %d / %d"%[ceil(g.shield),g.shield_max()],15,col,1)
		if selected in [7,8] and g.rail_level==0: g.label(892,211,"Нет рельсотрона",14,g.GREY,1)
		fit(g,Vector2(392,250),g.DESC[selected],500,15,g.WHITE)
		g.label(392,284,"БОНУСЫ",12,g.GREY)
		var y=310
		for line in g.item_bonus_lines(selected):
			var special=bool(line.get("special",false)); var negative=bool(line.get("negative",false))
			var ink=Color("ffd166") if special else (Color("ff9b9b") if negative else g.WHITE)
			g.label(398,y,"★ "+line.text if special else ("• "+line.text),15,ink)
			y+=19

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
	var special=bool(d.get("special",false))
	g.draw_rect(r,Color("081825",0.9*fade))
	g.rect(p.x,p.y,3,r.size.y,Color(c,fade))
	g.draw_rect(r,Color(g.GOLD,fade*(0.74+0.24*sin(g.clock*4))) if special else Color(c,0.5*fade),false,1.5 if special else 1)
	if d.type=="weapon": g.draw_weapon_icon(d.id,p+Vector2(34,21),fade)
	elif d.type=="sync":
		icon(g,d.a,p+Vector2(20,21),26,fade)
		icon(g,d.b,p+Vector2(47,21),26,fade)
	else: icon(g,d.id,p+Vector2(33,21),34,fade)
	fit(g,p+Vector2(66,17),d.name,r.size.x-73,14,Color(g.WHITE,fade))
	fit(g,p+Vector2(66,34),d.badge,r.size.x-73,12,Color(c,fade))

	if d.type in ["unique","backpack"]:
		var lines=g.wrap_text(d.bonus,r.size.x-22,13)
		for j in lines.size(): fit(g,p+Vector2(12,51+j*17),lines[j],r.size.x-22,13,Color(g.WHITE,fade))
	for i in d.get("keys",[]).size():
		var key=d["keys"][i]; var gold=g.is_special_bonus(key)
		fit(g,p+Vector2(12,51+17*i),("★ "+g.bonus_text(key)) if gold else g.bonus_text(key),r.size.x-22,13,Color(g.GOLD,fade) if gold else Color(g.WHITE,fade))

# Портреты для плашек. Палитра привязана к волне.
func crate_card(g,id):
	var r=g.CRATE_CARD
	var x=r.position.x
	var rank=g.crate_rank
	var c=[g.WHITE,g.WHITE,g.BLUE,g.RARITY_EPIC][rank]
	var accent=g.RED if g.excluding else c
	var special=false
	for key in g.offers[0]:
		if g.is_special_bonus(key): special=true
	g.label(480,42,"СКЛАД  07   /   НАХОДКА В ЯЩИКЕ",14,g.GREY,0.5)
	g.label(480,84,"ИСКЛЮЧИТЬ ДО КОНЦА СМЕНЫ?" if g.excluding else "БОЕВОЙ АКСЕССУАР",30,accent,0.5)
	g.draw_rect(r,Color("102638"))
	g.draw_rect(r,accent,false,2)
	if special and not g.excluding:
		g.draw_rect(r.grow(3),Color(g.GOLD,0.74+0.24*sin(g.clock*4)),false,1.5)
	g.rect(x,112,r.size.x,4,accent)
	g.rect(x+22,135,86,86,Color("081521"))
	g.glow(Vector2(x+65,178),40,c)
	icon(g,id,Vector2(x+65,178),68)
	g.label(x+128,151,["","ОБЫЧНЫЙ","РЕДКИЙ","ЭПИЧЕСКИЙ"][rank]+"   •   НОВЫЙ ПРЕДМЕТ",14,c)
	g.label(r.end.x-22,151,"СЛОТЫ   %d/%d"%[g.combat_count(),g.SLOT_LIMIT],14,g.GREY,1)
	fit(g,Vector2(x+128,183),"%s • Уровень %d"%[g.LOOT[id],g.gear[id]+1],390,25,g.WHITE)
	var lines=g.wrap_text(g.DESC[id],390,14)
	for i in lines.size(): g.label(x+128,205+18*i,lines[i],14,g.WHITE)
	g.rect(x+22,247,500,1,Color("355066"))
	g.label(x+22,269,"★ ОСОБОЕ УЛУЧШЕНИЕ ИЗ ЯЩИКА" if special else "БОНУСЫ ИЗ ЯЩИКА",13,g.GOLD if special else g.GREY)
	for i in g.offers[0].size():
		var key=g.offers[0][i]; var gold=g.is_special_bonus(key)
		g.rect(x+23,284+23*i,6,6,g.GOLD if gold else c)
		fit(g,Vector2(x+42,292+23*i),("★ "+g.bonus_text(key)) if gold else g.bonus_text(key),470,16,g.GOLD if gold else g.WHITE)
	g.rect(x+22,358,500,40,Color(accent,0.16))
	g.label(480,384,"Исключить" if g.excluding else "Взять",17,accent,0.5)

func arrival(g,m):
	var u=clampf(1-g.intro/g.ARRIVAL,0,1)
	var p=m.p
	var c={5:g.RED,10:g.GOLD,15:g.RARITY_EPIC,20:g.CYAN,25:g.GOLD,30:g.CYAN,35:g.RARITY_EPIC,40:g.RED}[g.wave]
	var age=g.impact_age()
	var k=smoothstep(0,g.ARRIVAL-g.intro-age,g.ARRIVAL-g.intro)
	var flash=1-smoothstep(0,0.36,absf(age))
	if age>=0 and age<0.6:
		var t=age/0.6
		g.draw_arc(p,38+160*t,0,TAU,80,Color(c,(1-t)*0.75),1+5*(1-t))
		for j in 28:
			var dir=Vector2.RIGHT.rotated(j*2.399)
			var r=32+sqrt(t)*(62+18*(j%5))
			g.draw_line(p+dir*r,p+dir*(r+15*(1-t)),Color(c,1-t),2)
	g.glow(p,75+65*flash,Color(c,flash))
	var center=(p-g.cam)*g.ZOOM
	var zoom=1.0
	var offset=Vector2.ZERO
	g.draw_arc(p,55,0,TAU,64,Color(c,0.32),2)
	g.draw_arc(p,55,-PI/2,-PI/2+TAU*u,64,c,3)
	match g.wave:
		5:
			offset=Vector2(-48,15)*(1-k)
			for j in 16:
				var v=Vector2.RIGHT.rotated(j*2.399)
				var q=p+v*(46+24*sin(6*u+j))
				g.draw_line(q,q+v*(48+26*cos(j)),Color(g.DARK,1-u),11)
				g.draw_line(q,q+v*34,Color(c,(1-u)*0.85),2)
			g.draw_circle(p,52,Color(g.DARK,0.85*(1-u)))
		10:
			var landing=1-(g.intro+age)/g.ARRIVAL
			offset.y=-320*(1-minf(1,pow(u/landing,2)))
			if age<0:
				for side in [-1,1]:
					for i in 4:
						var q=p+offset+Vector2(side*(24+i*6),0)
						g.draw_line(q,q-Vector2(0,80+i*20),Color(c,u),3)
			else:
				var a=(u-landing)/(1-landing)
				g.draw_arc(p,32+128*a,0,TAU,64,Color(c,1-a),6*(1-a)+1)
				for j in 14:
					var v=Vector2.RIGHT.rotated(TAU*j/14)
					g.draw_line(p+v*(40+a*55),p+v*(45+a*77),Color(c,1-a),3)
		15:
			zoom=0.1+0.9*k
			for i in 3:
				var q=p+Vector2.RIGHT.rotated(i*TAU/3+u*4)*(132-90*k)
				g.draw_arc(q,14,0,TAU,6,Color(c,1-u),3)
				g.draw_line(q,q-Vector2(0,180),Color(c,0.55*(1-u)),4)
				g.draw_line(q,p,Color(c,1-u),2)
			for i in 22:
				var q=p+Vector2.RIGHT.rotated(i*2.39+u*5)*(18+(1-k)*(75+i*2))
				g.draw_circle(q,2+i%3,Color(c,1-u))
		20:
			zoom=0.24+0.76*k
			for i in 8:
				var dir=Vector2.RIGHT.rotated(i*TAU/8)
				var q=p+dir*(170-122*k)
				g.draw_line(q,q+dir*94,Color(c,0.8*(1-u)),4)
				g.draw_line(q,q+dir*22,Color(g.WHITE,1-u),2)
			for i in 6:
				var a=i*TAU/6+u*3
				g.draw_arc(p,85-39*k,a,a+0.78,12,Color(c,1-u),4)
	if g.wave>20:
		zoom=0.5+0.5*k
		offset.y=-65*(1-k)
		for i in 6: g.draw_arc(p,48+(1-k)*120,i*PI/3+u,i*PI/3+u+0.65,14,Color(c,1-u),3)
	var copy=m.duplicate()
	copy.p=Vector2.ZERO
	copy.breath=u*TAU
	if g.wave==5:
		copy.walk=sin(PI*k)
		copy.stride=k*TAU*1.5
		copy.travel=Vector2.RIGHT
	elif g.wave==10 and age>0:
		var compression=sin(PI*clampf(age/0.32,0,1))*0.13
		offset.y+=compression*36
		g.draw_set_transform(center+offset*g.ZOOM,0,Vector2(1+compression*0.4,1-compression)*g.ZOOM)
		g.boss_sprite(copy,true)
		g.draw_set_transform(-g.cam*g.ZOOM,0,Vector2.ONE*g.ZOOM)
		if flash>0: g.draw_circle(p,44,Color(g.WHITE,0.23*flash))
		return
	elif g.wave>=15: copy.pose=sin(k*PI)
	g.draw_set_transform(center+offset*g.ZOOM,0,Vector2.ONE*g.ZOOM*zoom)
	g.boss_sprite(copy,true)
	g.draw_set_transform(-g.cam*g.ZOOM,0,Vector2.ONE*g.ZOOM)
	if g.wave==5:
		g.draw_circle(p+offset,56,Color(g.DARK,1-k))
		g.draw_line(p+offset-Vector2(15,9),p+offset+Vector2(15,-9),Color(c,1-u),3)
	if flash>0: g.draw_circle(p,44,Color(g.WHITE,0.23*flash))
	if g.wave==20: g.draw_circle(p,20,Color(c,k*(1-u)))

func intro(g):
	if g.mobs.is_empty(): return
	var t=g.INTRO_SECONDS-g.intro
	var k=smoothstep(0,0.34,t)
	var a=smoothstep(0,0.14,t)*smoothstep(0,0.2,g.intro-g.ARRIVAL)
	var c={5:g.RED,10:g.GOLD,15:g.RARITY_EPIC,20:g.CYAN,25:g.GOLD,30:g.CYAN,35:g.RARITY_EPIC,40:g.RED}[g.wave]
	g.rect(0,0,960,540,Color("030c19",0.35*a))
	var scale=0.56
	var origin=Vector2(480,399 if (g.pos.y-g.cam.y)*g.ZOOM<258 else 144)-Vector2(480,270)*scale
	g.draw_set_transform(origin,0,Vector2.ONE*scale)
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
			angle=0.0
			zoom*=k+0.07*sin(8*t)
			for i in 3: g.draw_arc(p,80+i*15,t*i,t*i+4.4,64,Color(c,0.58*a),3)
	g.draw_set_transform(origin+p*scale,angle,Vector2.ONE*zoom*scale)
	g.boss_art.portrait(g,a)
	g.draw_set_transform(origin,0,Vector2.ONE*scale)
	g.label(448,235,"ВОЛНА   %02d   /   40"%g.wave,21,Color(c,a))
	g.label(448+60*(1-k),296,g.BOSS_NAMES[g.wave],44,Color(g.WHITE,a))
	g.rect(448,323,380*t/(g.INTRO_SECONDS-g.ARRIVAL),3,Color(c,a))
	g.draw_set_transform(Vector2.ZERO)
