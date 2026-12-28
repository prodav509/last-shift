extends RefCounted

const IDS=["polar","resonance","holo","chip"]
const ART=[
	[".000...000.","03440004430","03235553230","03257775230","03235553230",".032555230.","..0322230..","...00000..."],
	[".000...000.","04540004540","06560306560","04542224540","06562226560","04542224540","06560306560","03430003430",".000...000."],
	["....000....","...05550...","..0567650..","...05550...",".000333000.","03442224430",".022555220.","...00000..."],
	["..5.5.5..",".0000000.","504444405",".0455504.","504575405",".0455504.","504444405",".0000000.","..5.5.5.."]]
const LEFT=Rect2(100,155,365,242)
const RIGHT=Rect2(495,155,365,242)
var body=false
var back=false
var helper=false
var chip=false
var core=false
var revive=false
var spent=false
var rebuild=0.0
var charge=0
var over=0.0
var hits=0
var polar_cd=3.0
var echo_cd=2.0
var chip_cd=2.0
var pulse=0.0
var blast=0.0
var echo=0.0
var copy_pos=Vector2.ZERO
var pending=""
var old=""

func offer(g,id):
	var i=IDS.find(id)
	old=[g.VEST_ID,g.BACKPACK_ID,g.DRONE_ID,g.CORE_ID][i]
	if [g.vest_owned,g.back_item==g.BACKPACK_ID,g.drone_owned,core][i]:
		pending=id
	else: equip(g,id)

func equip(g,id):
	pending=""
	match id:
		"polar":
			body=true
			g.vest_owned=false
			g.vest_time=0
		"resonance":
			back=true
			g.back_item=""
		"holo":
			helper=true
			g.drone_owned=false
		"chip":
			chip=true
			core=false
			over=0
	var info=g.BOSS_REWARD_INFO[id]
	g.enqueue_loot({"type":"unique","id":id,"name":info.name,"color":info.color,"rarity":info.rarity,"badge":info.badge,"bonus":info.bonus})
	g.sound(4)

func input(g,e):
	if pending=="": return false
	var k=e.physical_keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var p=e.position if e is InputEventMouseButton and e.pressed and e.button_index==1 else Vector2.ZERO
	if LEFT.has_point(p) or k in [KEY_ESCAPE,KEY_1]: pending=""
	elif RIGHT.has_point(p) or k==KEY_2: equip(g,pending)
	return true

func dialog(g):
	g.rect(0,0,960,540,Color("020919ed"))
	g.label(480,108,"ЗАМЕНА ЭКИПИРОВКИ",31,g.GOLD,0.5)
	for i in 2:
		var id=[old,pending][i]
		var r=[LEFT,RIGHT][i]
		var info=g.BOSS_REWARD_INFO[id]
		var x=r.get_center().x
		g.draw_rect(r,Color("102639"))
		g.draw_rect(r,g.GOLD if r.has_point(g.get_local_mouse_position()) else g.RARITY_EPIC,false,2)
		g.ui.icon(g,id,Vector2(x,207),65)
		g.label(x,269,info.name,21,g.WHITE,0.5)
		var lines=g.wrap_text(info.bonus,326,15)
		for j in lines.size(): g.label(x,298+j*18,lines[j],15,g.GREY,0.5)
		g.label(x,375,["1   Оставить","2   Заменить"][i],18,g.CYAN,0.5)

func rescue(g):
	if not revive or spent: return false
	spent=true
	g.hp=g.cap*0.25
	g.safe=2.6
	rebuild=1.1
	g.death_cause=""
	g.notify("Осколок реактора • возрождение",g.CYAN)
	return true

func kill():
	if not core or over>0: return
	charge+=1
	if charge>=30:
		charge=0
		over=5.0

func target(g,m):
	if echo>0 and m.kind!=3 and m.p.distance_to(copy_pos)<360: return copy_pos
	return g.pos

func ally(g,m,dt):
	if m.get("allied",0)<=0: return false
	m.allied=maxf(0,m.allied-dt)
	m.fire_cd-=dt
	var prey=g.nearest(m.p,1600,[m])
	if prey!=null:
		if m.p.distance_to(prey.p)>60: m.p=g.arena.slide(m.p,g.arena.steer(m.p,prey.p,g.unit_radius(m))*140*dt,g.unit_radius(m))
		elif m.fire_cd<=0:
			m.fire_cd=0.55
			g.effects.append([m.p,prey.p,g.CYAN,0.15])
			g.hit(prey,95+g.level,"Командный чип")
	elif m.allied>0.6: m.allied=0.6
	if m.allied<=0: g.safe=maxf(g.safe,0.5)
	return true

func tick(g,dt):
	rebuild=maxf(0,rebuild-dt)
	over=maxf(0,over-dt)
	echo=maxf(0,echo-dt)
	pulse=maxf(0,pulse-dt)
	blast=maxf(0,blast-dt)
	if g.mobs.is_empty(): return
	if body:
		polar_cd-=dt
		if polar_cd<=0 and g.nearest(g.pos,130,[])!=null:
			pulse=0.48
			polar_cd=7.5
			for m in g.mobs:
				if m.p.distance_to(g.pos)>160 or m.kind==3 or m.has("role"): continue
				m.p=g.arena.slide(m.p,g.pos.direction_to(m.p)*104,g.unit_radius(m))
	if back and hits>=45 and blast<=0:
		hits=0
		blast=0.5
		for m in g.mobs.duplicate():
			if m.p.distance_to(g.pos)<285: g.hit(m,205+g.level*5,"Резонанс")
	if helper:
		echo_cd-=dt
		if echo_cd<=0:
			echo_cd=13
			echo=4
			copy_pos=g.arena.clear_point(g.pos-g.facing*92,16)
	if chip:
		chip_cd-=dt
		if chip_cd<=0 and g.mobs.size()>=2:
			var n=0
			for m in g.mobs:
				if m.kind==3 or m.has("role") or m.get("elite",false): continue
				m.allied=5.0
				m.fire_cd=0
				m.attack=""
				n+=1
				if n>=mini(3,g.mobs.size()-1): break
			if n>0: chip_cd=16

func icon(g,id,p,size,fade=1.0):
	var i=IDS.find(id)
	var s=size/12
	g.equipment_pixels(p,s,ART[i],[g.CYAN,g.RARITY_EPIC,g.CYAN,g.GOLD][i],fade)
	if i==0: g.draw_circle(p-Vector2(2.4*s,0),1.6*s,Color(g.RED,fade))

func world(g,p):
	if body: icon(g,"polar",p+g.actors.bob(g)+Vector2(0,3),13)
	if helper:
		var q=p+Vector2.RIGHT.rotated(g.anim_time*1.6)*46
		icon(g,"holo",q,21)
		if echo>0:
			g.draw_line(q,copy_pos,Color(g.CYAN,0.28),1)
			g.draw_texture_rect(g.actors.heroes[g.hero],Rect2(copy_pos-Vector2(16,21),Vector2(32,43)),false,Color(0.3,1,1,0.58))
	if chip: icon(g,"chip",p+Vector2.LEFT.rotated(g.anim_time)*39,18)
	if revive and not spent: g.kit.icon(g,"reactor",p+Vector2(-30,12+sin(g.clock*4)*3),1.0)
	if pulse>0: g.draw_arc(p,160*(1-pulse/0.48),0,TAU,48,Color(g.CYAN,pulse*2),3)
	if blast>0: g.draw_arc(p,285*(1-blast*2),0,TAU,64,Color(g.RARITY_EPIC,blast*2),5)
	if over>0: g.draw_arc(p,24+sin(g.clock*8)*2,0,TAU,36,Color(g.GOLD,minf(over,0.7)),2)
	if rebuild>0:
		for i in 36:
			var d=Vector2.RIGHT.rotated(i*2.4+rebuild)*sin(PI*rebuild/1.1)*(36+i)
			g.draw_circle(p+d,2,g.CYAN)
	for m in g.mobs:
		if m.get("allied",0)>0:
			g.draw_arc(m.p,26,0,TAU,16,g.CYAN,2)
			g.label(m.p.x,m.p.y-30,"СВОЙ",12,g.CYAN,0.5)

func hud(g):
	var y=149
	for text in [("Перегрузка  %.1f с"%over if over>0 else "Ядро  %d/30"%charge) if core else "", "Резонанс  %d/45"%mini(hits,45) if back else "", "Полюс  %.1f"%maxf(0,polar_cd) if body else "", "Проектор  %.1f"%echo_cd if helper else "", "Чип  %.1f"%maxf(0,chip_cd) if chip else ""]:
		if text!="":
			g.rect(12,y-15,133,20,g.DARK)
			g.label(18,y,text,12,g.CYAN)
			y+=22
