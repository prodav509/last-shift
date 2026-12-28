extends RefCounted

const GROUPS={5:["jailer","scout"],10:["bulwark","drone"],15:["binder","ghost"],20:["healer","protector","amplifier"]}
const NAMES={"jailer":"Щитоносец","scout":"Перехватчик","drone":"Дрон","ghost":"Фантом","bulwark":"Бастион","binder":"Хранитель","healer":"Целитель","protector":"Защитник","amplifier":"Усилитель","portal":"Портал","wisp":"Искра"}
const TINT={"jailer":"ffb341","scout":"ff9a37","drone":"62efff","ghost":"e3a9ff","bulwark":"ffca58","binder":"bc86ff","healer":"54efb8","protector":"5acbff","amplifier":"ff9032","portal":"b754ff","wisp":"df9dff"}
func radius(m):
	return {"portal":23,"wisp":12,"bulwark":29,"protector":30,"scout":20}.get(m.role,24)

# Чередуем весь набор приёмов, но порядок зависит от позиции и поддержки.
func select_attack(g,m,sequence):
	if not m.has("used_casts"): m.used_casts=[]
	if m.used_casts.size()>=sequence.size(): m.used_casts.clear()
	var gap=g.pos.distance_to(m.p)
	var running=g.player_vel.length()>112
	var priority=[]
	var support=false
	for unit in g.mobs:
		if unit.has("role") and unit.get("support",99)<1.9: support=true
	match g.wave:
		5: priority=["press","cross"] if running else (["cross"] if gap>300 else ["slam"])
		10: priority=["gate","lanes"] if running else (["fan"] if gap<145 else ["dash"])
		15: priority=["mines","tide"] if running else (["ring"] if gap<125 else ["summon"])
		20:
			if m.phase==1: priority=["half","cross"] if running else (["pulse"] if gap<132 else ["fan"])
			else: priority=["split","surge"] if running else (["spiral"] if gap<135 else ["dash"])
	if support: priority.push_front({5:"press",10:"lanes",15:"summon",20:"surge" if m.phase==2 else "spiral"}[g.wave])
	var pick=sequence[m.pattern%sequence.size()]
	if m.pattern>0 and m.has("last_cast"):
		for action in priority+sequence:
			if sequence.has(action) and not m.used_casts.has(action) and action!=m.last_cast:
				pick=action
				break
	m.used_casts.append(pick)
	return pick

func angles(m):
	match m.role:
		"drone": return [-0.15,0.15]
		"amplifier": return [-0.32,-0.16,0,0.16,0.32] if m.cycle%2==1 else [0]
		"protector": return [-0.25,0,0.25]
		"scout": return [-0.11,0,0.11] if m.cycle%2==1 else [0]
		"bulwark","binder": return [-0.22,0,0.22]
	return [0]

func deploy(g,boss):
	if g.wave in [5,10]:
		boss.energy_shield_max=boss.max*(0.26 if g.wave==5 else 0.22)
		boss.energy_shield=boss.energy_shield_max
	for i in GROUPS[g.wave].size():
		create(g,boss,GROUPS[g.wave][i],i)

func create(g,boss,role,i,source=null):
	var center=boss.p if source==null else source.p
	var target=null
	for j in 48:
		var theta=i*TAU/GROUPS[g.wave].size()-0.45+j*2.39996
		var point=center+Vector2.RIGHT.rotated(theta)*((52 if source!=null else 154)+floori(j/12.0)*52)
		if not Rect2(54,113,g.WORLD_W-108,g.WORLD_H-218).has_point(point): continue
		if point.distance_to(g.pos)<106: continue
		if source==null and role!="portal" and j<12 and point.y-g.cam.y<115: continue
		var occupied=false
		for other in g.mobs:
			if other!=source and point.distance_to(other.p)<95: occupied=true
		for box in g.boxes:
			if point.distance_to(box)<55: occupied=true
		if occupied or g.arena.obstacle(point,30).has_area(): continue
		target=point
		break
	if target==null: return
	g.spawn(0)
	var unit=g.mobs.back()
	unit.p=target
	unit.role=role
	unit.birth=0.82
	unit.age=0.0
	unit.cd=2.2+i*0.85
	unit.cycle=0
	unit.block=0.0
	unit.support=6.0 if role=="healer" else 3.2+i*1.25
	unit.charges=4 if role=="healer" else 2
	unit.channel=0.0
	unit.armor=0.18 if role in ["bulwark","jailer","protector"] else 0
	unit.armored=false
	unit.max=boss.max*{"portal":0.065,"wisp":0.038,"bulwark":0.31,"jailer":0.29,"protector":0.245,"healer":0.22,"amplifier":0.23}.get(role,0.245)
	if role not in ["portal","wisp"]: unit.max*=1.24
	unit.life=unit.max

func portal(g,boss):
	# Когда призывы исчерпаны, остаётся энергетическая атака.
	if boss.get("portals",0)>=3: return
	var sparks=0
	for m in g.mobs:
		if m.get("role")=="portal": return
		if m.get("role")=="wisp": sparks+=1
	if sparks>=2: return
	var before=g.mobs.size()
	create(g,boss,"portal",1)
	if g.mobs.size()>before:
		g.mobs.back().charges=2-sparks
		boss.portals=boss.get("portals",0)+1

func in_corridor(g,p,owner):
	if owner==null or not owner.has("role"): return false
	var boss=g.core_boss()
	if boss==null: return false
	if boss.get("transition",0)>0: return true
	return g.routes.intercept({"owner":boss,"p":p})

func support(g,m,boss):
	match m.role:
		"healer":
			if m.charges<=0 or boss.life>=boss.max: return
			m.charges-=1
			boss.life=minf(boss.max,boss.life+boss.max*0.01)
		"jailer","bulwark","protector": boss.guard_time=2.45
		"scout","drone","ghost": boss.boost_time=2.55
		"amplifier": boss.boost_time=3.4
		"binder":
			for other in g.mobs:
				if other.get("role")=="portal":
					other.block=1.95
					m.channel=0.85
					return
			boss.boost_time=1.8
		_: return
	m.channel=0.85
	g.boss_art.cue(g,"link")

func tick(g,m,dt):
	if m.birth>0:
		m.birth=maxf(0,m.birth-dt)
		return
	var boss=g.current_boss()
	m.age+=dt
	m.block=maxf(0,m.block-dt)
	m.channel=maxf(0,m.channel-dt)
	m.cd-=dt
	if m.role=="portal":
		if m.cd<=0 and m.charges>0 and boss!=null:
			create(g,boss,"wisp",m.charges,m)
			m.charges-=1
			m.cd=3.8
		if m.charges<=0 or boss==null: g.mobs.erase(m)
		return
	m.support-=dt
	if boss!=null and m.support<=0:
		support(g,m,boss)
		m.support=5.6 if m.role=="healer" else 6.6
	if m.cd>0.85:
		var dir=m.p.direction_to(g.pos)
		var d=m.p.distance_to(g.pos)
		var travel=dir*clampf((d-215)/90.0,-0.75,1)+dir.orthogonal()*m.side*0.52
		if boss!=null and m.p.distance_to(boss.p)<110: travel+=boss.p.direction_to(m.p)*2
		for other in g.mobs:
			if other!=m and m.p.distance_to(other.p)<63: travel+=other.p.direction_to(m.p)
		if boss!=null and m.role in ["jailer","bulwark"]:
			var intercept=boss.p+boss.p.direction_to(g.pos)*112
			travel=m.p.direction_to(intercept)*minf(1,m.p.distance_to(intercept)/36)+travel*0.26
		if m.role in ["ghost","scout","drone"]:
			travel+=g.player_vel.normalized()*0.72
		if boss!=null and m.role in ["healer","amplifier","protector","binder"]:
			var anchor=boss.p+boss.p.direction_to(g.pos).rotated({"healer":2.7,"amplifier":-1.42,"protector":0.45,"binder":1.66}[m.role])*152
			if m.role=="binder":
				for other in g.mobs:
					if other.get("role")=="portal": anchor=other.p+other.p.direction_to(g.pos)*82
			travel=travel*0.52+m.p.direction_to(anchor)*minf(1,anchor.distance_to(m.p)/100)
		var speed={"bulwark":56,"jailer":65,"scout":135,"ghost":130,"drone":118}.get(m.role,86)
		m.p=(m.p+travel.limit_length(1)*speed*dt*(0.6 if g.is_slowed(m) else 1.0)).clamp(Vector2(50,102),Vector2(g.WORLD_W-50,g.WORLD_H-90))
		return
	if m.attack=="":
		if boss!=null and boss.attack in ["press","gate","half","split","tide","lanes"]:
			m.cd=1.0
			return
		m.attack="lock"
		m.aim=g.pos
		if m.role in ["scout","ghost","drone"]: m.aim+=g.player_vel.limit_length(210)*0.55
	if m.cd>0: return
	if m.role in ["jailer","ghost"]:
		if g.pos.distance_to(m.aim)<54: g.hurt(19 if m.role=="ghost" else 16,m)
		g.bursts.append({"p":m.aim,"r":54,"t":0.26,"max":0.26})
	else:
		var dir=m.p.direction_to(m.aim)
		for angle in angles(m):
			g.bullets.append({"p":m.p,"owner":m,"energy":true,"v":dir.rotated(angle)*205,"life":3.4,"damage":13+g.wave*0.26})
	m.attack=""
	m.cycle+=1
	m.recoil=0.22
	g.boss_art.cue(g,"link")
	m.block=1.25 if m.role=="bulwark" else 0.8
	m.cd={"jailer":4.2,"scout":2.7,"drone":2.9,"ghost":3.35}.get(m.role,3.65)
	m.side*=-1

func aura(g,boss):
	if g.wave==10 and boss.get("energy_shield",0)>0:
		g.draw_arc(boss.p,64,0,TAU,8,g.BLUE,4)
		g.draw_arc(boss.p,61,0,TAU,8,g.WHITE,1)
	if boss.get("guard_time",0)>0: g.draw_arc(boss.p,61,0,TAU,12,g.BLUE,3)
	if boss.get("boost_time",0)>0: g.radial_marks(boss.p,65,12,g.anim_time,g.RED,8)

func draw(g,m):
	var c=Color(TINT[m.role])
	var p=m.p
	var t=g.anim_time
	if m.birth>0:
		var u=m.birth/0.82
		g.draw_arc(p,21+31*u,0,TAU,8,c,2)
		for i in 6:
			var q=p+Vector2.RIGHT.rotated(i*TAU/6+t*3)*u*34
			g.draw_line(q,q-Vector2(0,66*u),Color(c,1-u),3)
		if u>0.6: return
	if m.role=="portal":
		g.draw_circle(p,24,g.DARK)
		for i in 3:
			var a=t*3+i*TAU/3
			g.draw_arc(p,22,a,a+1.6,18,c,5)
		g.label(p.x,p.y+5,"%.1f"%maxf(0,m.cd),13,g.WHITE,0.5)
	else:
		if m.attack!="":
			if m.role in ["jailer","ghost"]:
				g.draw_circle(m.aim,54,Color(c,0.18))
				g.draw_arc(m.aim,54,0,TAU,32,c,2)
				g.draw_arc(m.aim,maxf(1,54*m.cd/0.85),0,TAU,32,g.WHITE,2)
			else:
				var dir=p.direction_to(m.aim)
				for a in angles(m):
					g.draw_dashed_line(p,p+dir.rotated(a)*minf(420,p.distance_to(m.aim)+60),Color(c,0.72),1.5,6)
		if m.channel>0:
			var boss=g.current_boss()
			if m.role=="binder":
				for other in g.mobs:
					if other.get("role")=="portal": boss=other
			if boss!=null:
				var u=1-m.channel/0.85
				g.draw_line(p,boss.p,Color(c,m.channel),2)
				var pulse=p.lerp(boss.p,u)
				if m.role=="healer":
					g.draw_line(pulse-Vector2(7,0),pulse+Vector2(7,0),c,4)
					g.draw_line(pulse-Vector2(0,7),pulse+Vector2(0,7),c,4)
				elif m.role in ["protector","jailer","bulwark"]:
					g.draw_arc(pulse,8,0,TAU,6,c,3)
				elif m.role=="binder":
					g.draw_arc(pulse,8,t*6,t*6+5,16,c,3)
				else:
					for k in 3: g.draw_circle(p.lerp(boss.p,maxf(0,u-k*0.09)),5-k,c)
		g.glow(p,23,c)
		if m.role=="wisp":
			g.draw_circle(p,10,c)
			g.draw_arc(p,14,t*5,t*5+4,16,g.WHITE,2)
		else: g.boss_art.draw(g,m)
	var r=radius(m)+8
	if m.block>0 or (m.age<7.5 and m.role not in ["portal","wisp"]): g.draw_arc(p,r,0,TAU,8,g.BLUE,1.5)
	g.rect(p.x-21,p.y+r,42,4,g.DARK)
	g.rect(p.x-20,p.y+r+1,40*m.life/m.max,2,c)
	g.label(p.x,p.y+r+19 if p.y-g.cam.y<80+r else p.y-r-6,NAMES[m.role],11,c,0.5)
