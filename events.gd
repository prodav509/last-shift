extends RefCounted

const TERMINAL=["....0550....","...057750...","....0550....","............","..03333330..",".0422222240.","032155551230","032157751230","032155551230",".0222222220.","..03055030..","..03055030..",".0333333330.","022555555220"]
var ground=[]
var totem=null
var trials=0
var remaining=0
var free=[]
var elapsed=0.0
var samples=[]
var total=0.0

func reset():
	ground.clear()
	free.clear()
	totem=null
	trials=0
	remaining=0
	elapsed=0.0
	total=0.0
	samples.clear()

func damage(amount):
	if samples.is_empty() or samples.back().x!=elapsed: samples.append({"x":elapsed,"y":0.0})
	samples[-1].y+=amount
	total+=amount

func tick(dt):
	elapsed+=dt
	while not samples.is_empty() and elapsed-samples.front().x>=3:
		total-=samples.pop_front().y

func wave_start(g):
	totem=null
	if g.wave>20 or g.wave in g.BOSS_WAVES or g.wave<2 or trials>=3 or randf()>=0.22: return
	var options=g.BOXES.duplicate()
	options.shuffle()
	for p in options:
		if p not in g.boxes and p.distance_to(g.pos)>120:
			totem=p
			return

func activate(g):
	if totem==null or remaining>0 or g.wave in g.BOSS_WAVES: return
	var center=totem
	totem=null
	trials+=1
	remaining=3
	g.rest=0
	for i in 3:
		g.spawn(i)
		var m=g.mobs.back()
		g.promote(m)
		m.trial=true
		m.max*=1.68+0.026*g.wave
		m.damage_mult=1.38+0.012*g.wave
		m.life=m.max
		for j in 18:
			var p=center+Vector2.RIGHT.rotated(i*TAU/3+0.35*j)*178
			if not Rect2(35,93,g.WORLD_W-70,g.WORLD_H-180).has_point(p): continue
			if g.nearest(p,46,[m])!=null: continue
			m.p=g.arena.clear_point(p,g.unit_radius(m))
			break
		g.bursts.append({"p":m.p,"r":46,"t":0.55,"max":0.55,"core_shield_pop":true})
	g.notify("ИСПЫТАНИЕ   •   Уничтожь трёх элитных врагов",g.RARITY_EPIC)

func defeated(g,m):
	if not m.get("trial",false): return
	remaining-=1
	if remaining==0:
		free.append(m.p.clamp(Vector2(44,100),Vector2(g.WORLD_W-44,g.WORLD_H-90)))
		g.notify("ИСПЫТАНИЕ ПРОЙДЕНО   •   Бесплатный ящик",g.CYAN)

func drop(g,id,p):
	var info=g.BOSS_REWARD_INFO[id]
	ground.append({"id":id,"p":p})
	g.enqueue_loot({"type":"unique","id":id,"name":info.name,"color":g.WHITE,"rarity":info.rarity,"badge":"На земле  •  E — подобрать","bonus":info.bonus})
	g.notify(info.name+"   •   Подбери клавишей E",g.WHITE)

func battery_waiting():
	for d in ground:
		if d.id=="battery": return true
	return false

func near(g):
	for d in ground:
		if g.pos.distance_to(d.p)<58: return d
	for p in free:
		if g.pos.distance_to(p)<52: return {"id":"free","p":p}
	if totem!=null and g.pos.distance_to(totem)<62: return {"id":"trial","p":totem}
	return null

func interact(g):
	var d=near(g)
	if d==null: return false
	match d.id:
		"trial": activate(g)
		"free": g.buy(d.p)
		_:
			ground.erase(d)
			var before=g.hp
			if d.id=="battery": g.shield=g.shield_max()
			g.hp=minf(g.cap,g.hp+(25 if d.id=="medbox" else g.cap*0.3))
			g.notify(g.BOSS_REWARD_INFO[d.id].name+"   •   +"+g.num(g.hp-before,1)+" ОЗ"+("   •   Щит заряжен" if d.id=="battery" else ""),g.CYAN)
			g.sound(4)
	return true

func draw(g):
	for p in free:
		g.equipment_pixels(p,2.7,g.EMERGENCY_ART,g.CYAN,1)
		g.label(p.x,p.y-30,"БЕСПЛАТНО",12,g.CYAN,0.5)
	for d in ground:
		var glow_color=g.CYAN if d.id=="battery" else Color("7de08a")
		g.glow(d.p,32,glow_color)
		g.kit.consumable_icon(g,d.id,d.p,2.8)
	if totem!=null:
		var c=g.RARITY_EPIC
		g.draw_arc(totem,34+sin(g.clock*4)*3,0,TAU,32,c,1.5)
		g.equipment_pixels(totem,3,TERMINAL,c,1)
		g.label(totem.x,totem.y-46,"ТОТЕМ ИСПЫТАНИЯ",12,c,0.5)

func hint(g):
	var d=near(g)
	if d==null: return false
	var text={"trial":"Начать испытание  •  3 элиты","free":"Открыть бесплатно","battery":"Подобрать аккумулятор","medbox":"Подобрать аптечный контейнер"}[d.id]
	var p=g.pos.clamp(Vector2(165,165),Vector2(g.WORLD_W-165,g.WORLD_H-80))-Vector2(0,59)
	if g.pos.y<142: p.y=g.pos.y+40
	g.rect(p.x-157,p.y-15,314,30,g.DARK)
	g.label(p.x,p.y+5,"E   "+text,15,g.CYAN,0.5)
	return true

func hud(g):
	for d in ground: g.marker(d.p,g.WHITE)
	for p in free: g.marker(p,g.CYAN)
	if totem!=null: g.marker(totem,g.RARITY_EPIC)
	if remaining: g.label(480,79,"ИСПЫТАНИЕ   •   %d / 3"%(3-remaining),15,g.RARITY_EPIC,0.5)
	g.label(835,69,"%d FPS"%Engine.get_frames_per_second(),15,g.GREY,1)
	g.label(936,69,"%d DPS"%roundi(total/minf(3,maxf(1,elapsed))),15,g.CYAN,1)
