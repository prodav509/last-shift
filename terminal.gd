extends RefCounted

# Волны 21–40. kind по-прежнему нужен общей боевой системе для наград и коллизий.
const IDs=["intercept","repair","push","chief","jet"]
const NAMES=["Перехватчик","Ремонтный дрон","Щитоносец","","Десантник"]
const CHIEFS={25:"ФЕРРУМ",30:"РЕЗОНАТОР",35:"ДВОЙНИК",40:"ДИСПЕТЧЕР"}
const MASS={25:1.25,30:1.45,35:1.70,40:2.10}
const ARMOR={25:0.19,30:0.12,35:0.09,40:0.24}
const SIZE={25:52,30:46,35:56,40:58}
const RED=Color("ff5749")
const BLUE=Color("4fe7ff")
const PINK=Color("ff60d9")
const MINT=Color("81ed65")
const AMBER=Color("ffb735")
const PURPLE=Color("bf82ff")
const DANGER=Color("ff374f")
const GRAB="Магнитный захват"
const THROW="Полярный бросок"
const SHIFT="Сдвиг"
const MAGNET="Импульс полярности"
const PULSE="Резонансный импульс"
const CROSS="Перекрёстные частоты"
const STANDING="Стоячая волна"
const RESYNC="Смена частоты"
const OVERLOAD="Перегрузка резонанса"
const LEFT="Левый захват"
const RIGHT="Правая батарея"
const PAIR="Синхронный удар"
const COMMAND="Командный разряд"
const LOCK="Блокировка сектора"
const CYCLE="Аварийный цикл"
const GRID="Перегрузка оборудования"
const FINAL="Критическая команда"

var hazards=[]
var scrap=[]
var sparks=[]
var twin_delay=0.0
var twin_turn=-1
var shutdown=0.0

func reset():
	hazards.clear()
	scrap.clear()
	sparks.clear()
	twin_delay=0.0
	twin_turn=-1
	shutdown=0.0

func source(g,m,action):
	var who=CHIEFS.get(g.wave,"Босс") if m.kind==3 else NAMES[m.kind]
	if m.get("elite",false): who="Элита · "+who
	if m.get("half",0)!=0: who+=" Л" if m.half<0 else " П"
	return who+" · "+g.ATTACK_NAMES.get(action,action if action!="" else "удар")

func radius(m):
	if m.kind!=3: return [16,12,25,0,20][m.kind]
	return 31 if m.get("half",0)!=0 else SIZE.get(m.get("stage",25),52)

func pick(g):
	var roll=randf()
	if g.wave==21: return 0
	var count=[0,0,0,0,0]
	for u in g.mobs:
		if u.kind<5: count[u.kind]+=1
	if g.wave>=24 and roll<0.20 and count[4]<4: return 4
	if g.wave>=23 and roll>=0.2 and roll<(0.36 if g.wave>25 else 0.32) and count[2]<4: return 2
	if roll>=0.38 and roll<0.54 and count[1]<3 and not g.mobs.is_empty(): return 1
	return 0

func spawn_point(g,m):
	var r=radius(m)
	if m.kind==3: return g.arena.clear_point(Vector2(960,560),r)
	var area=g.arena.bounds.grow(-r-3)
	var best=area.get_center()
	var weight=-INF
	for i in 24:
		var p=m.p if i==0 else area.position+area.size*Vector2(randf(),randf())
		if i>0:
			match i%4:
				0: p.y=area.position.y
				1: p.y=area.end.y
				2: p.x=area.position.x
				3: p.x=area.end.x
		p=g.arena.clear_point(p,r+2)
		if not g.arena.bounds.grow(-r).has_point(p) or g.arena.obstacle(p,r).has_area(): continue
		var clearance=INF
		for u in g.mobs: clearance=minf(clearance,p.distance_to(u.p)-r-radius(u))
		var gap=g.pos.distance_to(p)
		if gap>=270 and clearance>=8: return p
		var score=minf(gap,270)+minf(clearance,8)
		if score>weight:
			weight=score
			best=p
	return best

func setup(g,m):
	m.unit=IDs[m.kind]
	m.stage=g.wave
	m.armor=0.0
	m.armored=false
	m.shell=0.0
	m.half=0
	m.transition=0.0
	m.exposed=0.0
	m.recoil=0.0
	m.pole=-1
	m.wait=0.0
	m.windup=1.0
	m.look=m.p.direction_to(g.pos)
	m.treated=0.0
	m.repaired=0.0
	m.origin=m.p
	m.move_left=0.0
	m.stored=Vector2.ZERO
	m.fast=false
	m.last_action=""
	m.age=0.0
	m.cd=randf_range(1.3,3.8)
	m.p=spawn_point(g,m)
	m.aim=m.p
	m.look=m.p.direction_to(g.pos)
	if m.kind==3:
		var core=410*g.wave_health_scale(20)*1.14*1.55*g.BOSS_HEALTH_BUFF[20]
		m.max=core*MASS[g.wave]
		m.shell=m.max*ARMOR[g.wave]
		m.cd=0.95
		m.strength={25:36,30:38,35:40,40:46}[g.wave]
	else:
		var progress=clampf((g.wave-21)/19.0,0,1)
		var extra=g.extra if g.overtime else 0
		var base=20*g.wave_health_scale(19)*1.214
		m.max=base*1.60*[0.85,0.65,2.2,0,1.60][m.kind]*(1+0.87*progress+0.28*progress*progress)*(1+0.14*extra+0.005*extra*extra)
		m.speed=(151+21*progress)*[1.3,0.95,0.65,0,0.85][m.kind]
		m.strength=round(29*1.35*(1+0.36*progress)*(1+0.083*extra))
	m.shell_max=m.shell
	m.life=m.max

func damage(g,m,n):
	if m.kind==2 and m.look.dot(m.p.direction_to(g.pos))>0.42 and m.wait<=0:
		return n*0.4
	if m.kind!=3: return n
	if m.transition>0: return 0
	if m.shell>0:
		var block=minf(m.shell,n*0.38)
		n-=block
		m.shell-=block
		if m.shell<=0: g.music.cue("break")
	if m.exposed>0: n*=1.28
	# Рубежи фаз сохраняются даже при критическом попадании.
	if m.stage==35 and m.phase==1: return minf(n,maxf(0,m.life-m.max*0.5))
	if m.stage==40 and m.phase<3:
		return minf(n,maxf(0,m.life-m.max*(0.65 if m.phase==1 else 0.30)))
	return n

# true означает гибель одной половины без финального сундука.
func defeated(g,m):
	flare(m.p,DANGER if m.stage==40 else PINK,1.65 if m.stage==40 else 0.8,130)
	hazards=hazards.filter(func(h): return not is_same(h.owner,m))
	if m.half!=0:
		for u in g.mobs:
			if not is_same(m,u) and u.kind==3 and u.life>0:
				twin_turn=u.half
				twin_delay=0.8
				g.music.cue("break")
				return true
	if m.stage==40: shutdown=1.65
	scrap.clear()
	g.arena.cargo.clear()
	return false

func flare(p,c,duration,r):
	sparks.append({"p":p,"c":c,"t":duration,"duration":duration,"r":r})

func tick(g,m,dt):
	var old=m.p
	m.age+=dt
	m.recoil=maxf(0,m.recoil-dt)
	m.exposed=maxf(0,m.exposed-dt)
	m.treated=maxf(0,m.treated-dt)
	var factor=1.0
	if g.is_slowed(m): factor=clampf(0.73-0.01*g.bonus("slow"),0.45,0.85)
	if m.kind==3: boss(g,m,dt,maxf(factor,0.79))
	else: patrol(g,m,dt,factor)
	m.frame_vel=(m.p-old)/maxf(0.001,dt)
	var stride=m.stride
	m.stride+=m.p.distance_to(old)*(0.066 if m.kind==3 else 0.112)
	if m.stage==25 and m.kind==3 and int(stride/PI)!=int(m.stride/PI): g.music.cue("step")
	if m.transition>0 or m.move_left>0 or m.wait>0 or m.life<=0 or m.age<0.44: return
	if m.kind!=3 and m.attack!="": return
	if m.p.distance_to(g.pos)<radius(m)+6:
		var strength=m.strength*(1.2 if m.kind in [2,4] else 1.0)
		g.hurt(strength*g.danger_mult(m)*(0.9 if g.hero==1 else 1.0),m,"contact")

func walk(g,m,target,speed,dt):
	var r=radius(m)
	# Обход пересчитываем при достижении поворота или смене цели.
	m.route_time=m.get("route_time",0.0)-dt
	if m.route_time<=0 or m.p.distance_to(m.get("waypoint",m.p))<6 or target.distance_to(m.get("route_goal",target))>65:
		m.route_time=0.16
		m.route_goal=target
		m.waypoint=m.p+g.arena.steer(m.p,target,r)*minf(32,m.p.distance_to(target))
	var d=m.p.direction_to(m.waypoint)
	var separation=g.mob_separation(m)
	if separation.length_squared()>0.01: d=(d+separation.limit_length(1)*0.54).normalized()
	m.p=g.arena.slide(m.p,d*minf(speed*dt,m.p.distance_to(target)),r)

func patient(g,m,injured):
	var best=null
	var limit=245 if injured else 300
	for u in g.mobs:
		if u.kind==3 or u.kind==1 or is_same(u,m) or u.life<=0 or u.get("allied",0)>0: continue
		if injured and (u.life>=u.max or u.treated>0 or u.repaired>=0.24): continue
		var dist=m.p.distance_to(u.p)
		if dist>=limit: continue
		limit=dist
		best=u
	return best

func patrol(g,m,dt,factor):
	var target=g.rewards.target(g,m)
	var elite=m.get("elite",false)
	var gap=m.p.distance_to(target)
	var speed=m.speed*factor
	m.wait=maxf(0,m.wait-dt)
	if m.wait>0: return
	if m.move_left>0:
		var old=m.p
		var elapsed=minf(dt,m.move_left)
		m.move_left=maxf(0,m.move_left-dt)
		var t=1-m.move_left/m.duration
		if m.kind==4:
			m.p=m.origin.lerp(m.aim,smoothstep(0,1,t))
			m.lift=sin(t*PI)
		else:
			m.p=g.arena.slide(m.p,(m.aim-m.origin)*elapsed/m.duration,radius(m))
			if Geometry2D.get_closest_point_to_segment(g.pos,old,m.p).distance_to(g.pos)<radius(m)+7:
				g.hurt(m.strength*(1.2 if m.kind==2 else 1)*g.danger_mult(m),m,m.attack)
				if m.kind==2 and not m.get("shoved",false):
					m.shoved=true
					g.pos=g.arena.slide(g.pos,m.look*42,14)
		if m.move_left<=0:
			if m.kind==4:
				m.lift=0
				flare(m.aim,AMBER,0.38,75)
				if g.pos.distance_to(m.aim)<=75: g.hurt(m.strength*1.7*g.danger_mult(m),m,m.attack)
			m.wait=0.74 if m.kind!=4 else 0.98
			m.attack=""
			m.cd=randf_range(4.05,5.25) if m.kind==0 else randf_range(5.1,7.35)
		return
	m.cd-=dt
	if m.attack!="":
		if m.cd>0: return
		m.origin=m.p
		m.duration=[0.24,0,0.23,0,0.52][m.kind]
		m.move_left=m.duration
		m.shoved=false
		m.recoil=0.22
		return
	var approach=m.p.direction_to(target)
	var lead=g.player_vel.limit_length(250) if target==g.pos else Vector2.ZERO
	m.look=Vector2.from_angle(rotate_toward(m.look.angle(),approach.angle(),dt*(1.42 if m.kind==2 else 6)))
	if m.kind==1:
		var friend=patient(g,m,true)
		if friend!=null and m.cd<=0:
			var heal=minf(0.08,0.24-friend.repaired)
			friend.life=minf(friend.max,friend.life+friend.max*heal)
			friend.treated=5.8
			friend.repaired+=heal
			m.cd=6.0
			m.recoil=0.22
			g.music.cue("repair")
			sparks.append({"p":m.p,"to":friend.p,"c":MINT,"t":0.44,"duration":0.44,"r":22})
		if friend==null: friend=patient(g,m,false)
		if g.left>0 and friend!=null and gap>120: target=friend.p.lerp(target,0.33)+approach.orthogonal()*m.side*42
		walk(g,m,target,speed,dt)
		return
	if m.cd<=0 and gap<[238,0,124,0,318][m.kind] and (m.kind!=2 or m.look.dot(approach)>0.87):
		m.attack=["Перехват","","Толчок щитом","","Реактивное приземление"][m.kind]
		m.windup=[0.56,0,0.70,0,1.0][m.kind]
		m.cd=m.windup
		var direction=m.p.direction_to(target+lead*(0.16 if elite else 0.065))
		if m.kind==4: m.aim=g.arena.clear_point(target+lead*0.23,radius(m))
		else: m.aim=g.arena.slide(m.p,direction*minf(gap+45,122 if m.kind==2 else 240),radius(m))
		m.look=m.p.direction_to(m.aim)
		g.music.cue(m.unit)
		return
	if m.kind==0 and gap>96 and (g.left>0 or gap<240):
		target+=lead*(0.53 if elite else 0.3)+approach.orthogonal()*m.side*minf(92,gap*0.22)
	elif g.left>0 and m.kind==2 and gap>130:
		for u in g.mobs:
			if u.kind==1 and u.get("allied",0)<=0 and m.p.distance_to(u.p)<220 and u.p.distance_to(target)>140:
				target=u.p+u.p.direction_to(target)*84
				break
	walk(g,m,target,speed,dt)


func phase(g,m,level):
	hazards.clear()
	m.transition=1.15
	m.phase=level
	m.attack=""
	m.pattern=0
	m.cd=0.66
	m.exposed=0
	m.origin=m.p
	m.aim=m.p
	flare(m.p,PINK if m.stage==35 else RED,1.15,148)
	if m.stage==35:
		m.half=-1
		m.max*=0.25
		m.life*=0.5
		m.shell=0
		m.shell_max=0
		m.aim=g.arena.clear_point(m.origin+Vector2(-94,20),radius(m))
		var second=m.duplicate()
		second.half=1
		second.aim=g.arena.clear_point(m.origin+Vector2(94,-20),radius(m))
		if second.aim.distance_to(m.aim)<92:
			second.aim=g.arena.clear_point(m.origin+Vector2(0,128),radius(m))
		g.mobs.append(second)
	else:
		m.shell=0
		m.shell_max=0
	g.sync_music()

func boss(g,m,dt,factor):
	if m.stage==35 and m.phase==1 and m.life<=m.max*0.50001: phase(g,m,2)
	if m.stage==40:
		if m.phase==1 and m.life<=m.max*0.65001: phase(g,m,2)
		elif m.phase==2 and m.life<=m.max*0.30001: phase(g,m,3)
	if m.transition>0:
		m.transition=maxf(m.transition-dt,0)
		m.p=g.arena.slide(m.p,m.origin.lerp(m.aim,smoothstep(0,1,1-m.transition/1.15))-m.p,radius(m))
		return
	m.cd-=dt
	if m.attack!="":
		if m.cd>0: return
		m.attack=""
		m.recoil=0.22
		m.cd=m.cooldown
		m.exposed=m.vent
		return
	var diff=g.pos-m.p
	var gap=diff.length()
	var axis=diff.normalized()
	m.look=m.look.lerp(axis,minf(1,dt*6)).normalized()
	if m.cd<=0 and (m.half==0 or (twin_delay<=0 and twin_turn==m.half)):
		choose(g,m,gap)
		return
	if m.exposed>0: return
	var target=g.pos
	var speed=102
	match m.stage:
		25:
			speed=89
			if gap<150: target=m.p+axis.orthogonal()*92
			if m.stored!=Vector2.ZERO: return
		30:
			speed=121
			if gap<240: target=g.pos-axis*213+axis.orthogonal()*sin(m.age*0.8)*130
		35:
			speed=138 if m.half==-1 else 112
			if m.half==1 and gap<312: target=g.pos-axis*268-axis.orthogonal()*123
			if m.half==-1: target+=g.player_vel.limit_length(160)*0.34
		40:
			speed=92+21*m.phase
			if gap<225: target=g.pos-axis*178+axis.orthogonal()*cos(m.age)*155
			elif m.phase>1: target+=g.player_vel.limit_length(185)*0.45
	walk(g,m,target,speed*factor,dt)

func choose(g,m,gap):
	var action=""
	var n=m.pattern
	var p=g.pos
	var axis=m.p.direction_to(p)
	if axis==Vector2.ZERO: axis=Vector2.RIGHT
	var perp=axis.orthogonal()
	var predicted=g.arena.clear_point(p+g.player_vel.limit_length(226)*0.22,15)
	match m.stage:
		25:
			if m.stored!=Vector2.ZERO: action=THROW
			elif gap<138 and m.last_action!=MAGNET: action=MAGNET
			elif n%5==2: action=SHIFT
			else: action=GRAB
		30:
			action=[PULSE,CROSS,STANDING,RESYNC,PULSE,STANDING,OVERLOAD,CROSS][n%8]
		35:
			if m.half==0: action=[LEFT,RIGHT,PAIR,RIGHT,LEFT,PAIR][n%6]
			else:
				action=LEFT if m.half<0 else RIGHT
				twin_turn=-m.half
				twin_delay=1.78
				if not g.mobs.any(func(u): return u.kind==3 and u.get("half",0)==twin_turn):
					twin_turn=m.half
					twin_delay=0.65
		40:
			var first=COMMAND if absf(g.player_vel.x)>absf(g.player_vel.y) else LOCK
			var other=LOCK if first==COMMAND else COMMAND
			if m.phase==1: action=[first,CYCLE,other,GRID][n%4]
			elif m.phase==2: action=[GRID,first,CYCLE,LOCK,COMMAND][n%5]
			else: action=[FINAL,CYCLE,GRID,first][n%4]
	m.pattern+=1
	m.attack=action
	m.last_action=action
	m.aim=predicted
	m.vent=0.0
	m.cooldown=1.55
	m.windup=1.05
	var force=m.strength
	match action:
		GRAB:
			m.pole=-1
			var hand=m.p+axis*92
			var origin=g.arena.clear_point(p+axis*132,26)
			var stop=track_end(g,origin,hand)
			m.stored=stop
			lane(m,origin,stop,31,1.13,0.82,RED,force,"cargo")
			m.windup=1.13
			m.cooldown=1.08
		THROW:
			m.pole=1
			var dest=track_end(g,m.stored,m.stored+m.stored.direction_to(predicted)*630)
			lane(m,m.stored,dest,31,0.96,0.7,BLUE,force*1.22,"cargo")
			m.stored=Vector2.ZERO
			m.windup=0.96
			m.cooldown=2.25
			m.vent=1.3
		SHIFT:
			m.pole=1
			for i in [-1,0,1]:
				var goal=g.arena.clear_point(p+perp*165*i,27)
				var origin=g.arena.clear_point(goal-axis*205,27)
				lane(m,origin,track_end(g,origin,goal),30,1.22,0.68,AMBER,force,"cargo")
			m.windup=1.22
			m.cooldown=2.3
		MAGNET:
			m.pole=-m.pole
			disc(m,m.p+Vector2(m.pole*47,22),151,1.12,RED if m.pole<0 else BLUE,force)
			m.windup=1.12
			m.cooldown=1.35
		PULSE,OVERLOAD:
			var count=3 if action==OVERLOAD else 1
			m.windup=1.36 if count==3 else 1.0
			for i in count:
				ring(m,m.p,axis.angle()+0.16*sin(n+i),m.windup,PURPLE if i%2==0 else BLUE,force,i*(1.15 if m.fast else 1.36))
			m.cooldown=5.1 if count==3 else 1.96
			m.vent=m.cooldown if count==3 else 0
		CROSS:
			m.windup=0.98 if m.fast else 1.18
			for d in [axis,perp]:
				lane(m,p-d*340,p+d*340,26,m.windup,1.05,BLUE if d==axis else PURPLE,force,"wave")
			m.cooldown=1.67
		STANDING:
			for i in [-1,0,1]:
				disc(m,p+perp*i*202,69,1.05,PURPLE,force,0,1.55)
			m.cooldown=2.03
		RESYNC:
			m.fast=not m.fast
			m.cooldown=0.45
			flare(m.p,BLUE,0.98,115)
		LEFT:
			m.windup=0.95
			lane(m,m.p+Vector2(-22,16),predicted+axis*110,43,m.windup,0.24,RED,force)
			m.cooldown=1.53
		RIGHT:
			m.windup=1.05
			for i in [-1,0,1]:
				disc(m,predicted+axis*i*142,53,m.windup,PINK,force,0.12*abs(i))
			m.cooldown=1.77
		PAIR:
			m.windup=1.28
			for sign_dir in [-1,1]:
				var d=axis.rotated(sign_dir*0.67)
				lane(m,p-d*240,p+d*240,34,m.windup,0.27,RED if sign_dir<0 else PINK,force*1.16)
			m.cooldown=2.0
			m.vent=1.18
		COMMAND:
			m.windup=1.18-m.phase*0.08
			var d=Vector2.DOWN if absf(g.player_vel.x)>absf(g.player_vel.y) else Vector2.RIGHT
			for i in [-1,0,1]:
				var pos=p+d.orthogonal()*i*159
				lane(m,pos-d*344,pos+d*344,29,m.windup,0.95,DANGER,force,"wave",0.15*abs(i))
			m.cooldown=2.1-0.18*m.phase
		LOCK:
			m.windup=1.32
			for i in [-1,0,1]:
				var pos=p+Vector2(i*104,0)
				lane(m,pos-Vector2(0,67),pos+Vector2(0,67),52,m.windup,1.07,RED,force)
			m.cooldown=1.84
		CYCLE:
			m.windup=1.1
			var d=Vector2.RIGHT.rotated(floor(n/2.0)*PI/2)
			for i in range(-1,m.phase+1):
				var center=p+d*130*i
				lane(m,center-d.orthogonal()*175,center+d.orthogonal()*175,37,m.windup,0.32,AMBER,force,"beam",0.43*(i+1))
			m.cooldown=2.3
		GRID:
			m.windup=1.16
			disc(m,p,84,m.windup,AMBER,force)
			for i in 4:
				var pos=p+Vector2.RIGHT.rotated(PI*0.5*i)*200
				disc(m,pos,68,m.windup,RED,force,0.47)
			if m.phase>1: lane(m,p-axis*385,p+axis*385,36,m.windup,0.24,DANGER,force,"beam",1.24)
			m.cooldown=2.75
			m.vent=1.85
		FINAL:
			m.windup=1.32
			for j in 3:
				var d=axis.rotated(j*1.047)
				lane(m,p-d*405,p+d*405,38,m.windup,0.32,DANGER,force*1.14,"beam",j*0.61)
			disc(m,p,124,m.windup,AMBER,force*1.22,1.9)
			m.cooldown=3.0
			m.vent=2.27
	m.cd=m.windup
	g.music.cue("warn")

# Никакая траектория груза не пересекает стену, контейнер или покупаемый ящик.
func track_end(g,a,b):
	var d=b-a
	var steps=maxi(1,ceili(d.length()/6))
	for i in range(1,steps+1):
		var p=a.lerp(b,float(i)/steps)
		if not g.arena.bounds.grow(-25).has_point(p) or g.arena.obstacle(p,25).has_area():
			return a.lerp(b,float(i-1)/steps)
	return b

func lane(m,a,b,r,delay,duration,c,power,type="beam",offset=0.0):
	hazards.append({"owner":m,"name":m.attack,"a":a,"b":b,"r":r,"delay":offset,"time":-delay,
		"windup":delay,"duration":duration,"c":c,"damage":power,"type":type,"hit":false,"angle":0.0})

func disc(m,p,r,delay,c,power,offset=0.0,duration=0.29):
	lane(m,p,p,r,delay,duration,c,power,"disc",offset)

func ring(m,p,angle,delay,c,power,offset=0.0):
	lane(m,p,p,485,delay,1.52,c,power,"ring",offset)
	hazards.back().angle=angle

func wave_segment(h,t):
	var center=h.a.lerp(h.b,t)
	var side=h.a.direction_to(h.b).orthogonal()*h.r
	return [center-side,center+side]

func near_line(p,a,b):
	return p.distance_to(a if a==b else Geometry2D.get_closest_point_to_segment(p,a,b))

func contact(h,p,prev,now):
	match h.type:
		"ring":
			var d=p.distance_to(h.a)
			return d>=maxf(12,h.r*prev-12) and d<=h.r*now+12 and absf(angle_difference(h.angle,h.a.angle_to_point(p)))>0.45
		"disc": return p.distance_to(h.a)<=h.r
		"beam": return near_line(p,h.a,h.b)<=h.r
		"cargo": return near_line(p,h.a.lerp(h.b,prev),h.a.lerp(h.b,now))<=h.r
		"wave":
			var segment=wave_segment(h,now)
			return near_line(p,segment[0],segment[1])<=12
	return false

func park(g,p):
	# Сдвинутые грузы твердеют только в свободной центральной части, сохраняя обход.
	if not Rect2(540,335,840,456).has_point(p) or g.pos.distance_to(p)<82: return
	if g.arena.obstacle(p,91).has_area(): return
	for m in g.mobs:
		if m.p.distance_to(p)<radius(m)+48: return
	var area=Rect2(p-Vector2(23,23),Vector2(46,46))
	scrap.append({"area":area,"life":2.55})
	g.arena.cargo.append(area)

func update(g,dt):
	twin_delay=maxf(0,twin_delay-dt)
	shutdown=maxf(0,shutdown-dt)
	for i in range(sparks.size()-1,-1,-1):
		sparks[i].t-=dt
		if sparks[i].t<=0: sparks.remove_at(i)
	for i in range(scrap.size()-1,-1,-1):
		scrap[i].life-=dt
		if scrap[i].life<=0:
			g.arena.cargo.erase(scrap[i].area)
			scrap.remove_at(i)
	var fired=false
	for h in hazards.duplicate():
		if h.owner.life<=0: continue
		if h.delay>0:
			h.delay-=dt
			continue
		var prev=clampf(h.time/h.duration,0,1)
		if h.time<0 and h.time+dt>=0: fired=true
		h.time+=dt
		if h.time<0: continue
		var now=clampf(h.time/h.duration,0,1)
		if not h.hit and contact(h,g.pos,prev,now):
			h.hit=true
			g.hurt(h.damage,h.owner,h.name)
		if h.time>=h.duration:
			if h.type=="cargo" and h.name!=GRAB and h.owner.life>0: park(g,h.b)
			hazards.erase(h)
	if fired: g.music.cue("fire")


func metal(g,p,c,fade=1.0):
	p=p.round()
	for l in [[-24,-24,48,48,"09101b"],[-21,-21,42,42,"8597b0"],[-21,-17,42,38,"424965"],[-16,-16,32,32,"171a2a"]]:
		g.rect(p.x+l[0],p.y+l[1],l[2],l[3],Color(l[4],fade))
	for i in [-1,1]:
		g.rect(p.x-18,p.y+i*18-1,36,3,Color(c,fade))
		for j in [-1,1]: g.rect(p.x+i*19-1,p.y+j*18-1,3,3,Color(g.WHITE,fade))
	for x in [-9,0,9]:
		g.draw_line(p+Vector2(x-3,7),p+Vector2(x+3,-7),Color(c,fade),5)

func stripe(g,a,b,width,c):
	g.draw_line(a,b,c,2*width)
	g.draw_circle(a,width,c)
	g.draw_circle(b,width,c)

func warning(g,h):
	var charging=h.time<0
	var t=clampf(h.time/h.duration,0,1)
	var progress=clampf(1+h.time/h.windup,0,1)
	var c=h.c
	var bright=c.lightened(0.35)
	var alpha=0.12+0.20*progress if charging else 0.57
	if h.type=="disc":
		g.draw_circle(h.a,h.r,Color(c,alpha))
		g.draw_arc(h.a,h.r,0,TAU,52,c,2)
		if charging:
			g.draw_arc(h.a,h.r,-PI/2,-PI/2+TAU*progress,52,g.WHITE,3)
			g.draw_arc(h.a,maxf(3,h.r*(1-progress)),0,TAU,32,Color(c,0.9),2)
		else:
			g.draw_arc(h.a,lerpf(8,h.r,t),0,TAU,36,g.WHITE,3)
			g.radial_marks(h.a,h.r,14,0,bright,9)
	elif h.type=="ring":
		var a=h.angle+0.45
		var b=h.angle+TAU-0.45
		if charging:
			for radius_step in range(1,8):
				g.draw_arc(h.a,radius_step*65,a,b,56,Color(c,0.21),2.0)
			g.draw_arc(h.a,75+progress*34,a,b,56,bright,5)
		else:
			g.draw_arc(h.a,maxf(2,h.r*t),a,b,80,Color(c,0.64),24)
			g.draw_arc(h.a,maxf(2,h.r*t),a,b,80,g.WHITE,3)
	else:
		var side=h.a.direction_to(h.b).orthogonal()*h.r
		if charging:
			stripe(g,h.a,h.b,h.r,Color(c,alpha))
			for sign_dir in [-1,1]:
				g.draw_line(h.a+side*sign_dir,h.b+side*sign_dir,c,2)
			g.draw_line(h.a,h.a.lerp(h.b,progress),bright,3)
			g.draw_arc(h.b,h.r,0,TAU,24,c,2)
		if h.type=="cargo":
			metal(g,h.a.lerp(h.b,t),c)
		elif not charging:
			if h.type=="wave":
				var segment=wave_segment(h,t)
				stripe(g,segment[0],segment[1],12,Color(c,0.78))
				g.draw_line(segment[0],segment[1],g.WHITE,4)
			else:
				stripe(g,h.a,h.b,h.r,Color(c,alpha))
				g.draw_line(h.a,h.b,g.WHITE,3+6*(1-t))

func draw(g):
	for item in scrap: metal(g,item.area.get_center(),AMBER,clampf(item.life*3,0.36,1))
	for h in hazards:
		if h.delay<=0: warning(g,h)
	for m in g.mobs:
		if m.get("allied",0)>0: continue
		if m.kind==3:
			if m.stage==25 and m.stored!=Vector2.ZERO and not hazards.any(func(h): return h.name==GRAB):
				metal(g,m.stored,BLUE)
			if m.stage==40 and m.phase==3:
				for i in 4:
					var light=m.p+Vector2.RIGHT.rotated(i*TAU/4)*149
					g.glow(light,74+sin(g.clock*4)*10,DANGER)
			if m.exposed>0:
				g.draw_arc(m.p,radius(m)+16,0,TAU,44,Color(AMBER,0.7),2)
			if m.stage==30:
				var count=5 if m.fast else 3
				for i in count:
					g.rect(m.p.x+(i-(count-1)*0.5)*12-4,m.p.y+63,8,4,BLUE if i<=int(m.age*count)%count else PURPLE)
			continue
		if m.kind==2 and m.wait<=0:
			var a=m.look.angle()
			g.draw_arc(m.p,34,a-1.137,a+1.137,16,Color(BLUE,0.62),4)
		if m.attack=="": continue
		if m.kind==4:
			g.draw_circle(m.aim,75,Color(AMBER,0.24))
			g.draw_arc(m.aim,75,0,TAU,40,AMBER,2)
			g.draw_arc(m.aim,75,-PI/2,-PI/2+TAU*clampf(1-m.cd/m.windup,0,1),40,g.WHITE,2)
		else:
			var side=m.p.direction_to(m.aim).orthogonal()*(radius(m)+7)
			stripe(g,m.p,m.aim,radius(m)+7,Color(RED,0.18))
			for j in [-1,1]: g.draw_line(m.p+j*side,m.aim+j*side,Color(RED,0.96),1.5)
			g.draw_line(m.p,m.aim,Color(AMBER,0.85),2)
	for e in sparks:
		var u=e.t/e.duration
		if e.has("to"):
			g.draw_line(e.p,e.to,Color(e.c,u*0.66),7)
			g.draw_line(e.p,e.to,Color(g.WHITE,u),2)
			var q=e.p.lerp(e.to,1-u)
			g.rect(q.x-6,q.y-2,12,4,MINT)
			g.rect(q.x-2,q.y-6,4,12,MINT)
		else:
			var pos=e.p
			g.draw_arc(pos,3+e.r*(1-u),0,TAU,48,Color(e.c,u),3)
			g.radial_marks(pos,4+e.r*(1-u),16,0.5,Color(e.c,u),u*14)
			if shutdown>0 and e.duration==1.65:
				for i in 24:
					var point=pos+Vector2.RIGHT.rotated(i*2.4)*(22+i%5*7)*(1-u)*2+Vector2(0,78*(1-u)*(1-u))
					g.rect(point.x-5,point.y-5,10,10,Color("26344d",u))
					g.rect(point.x-3,point.y-4,6,2,Color(RED if i%2 else BLUE,u))
				g.draw_line(pos-Vector2(78*u,0),pos+Vector2(78*u,0),Color(g.WHITE,u),2+u*5)

func hud(g):
	var m=g.current_boss()
	if m==null: return
	var title="%d  /  %s"%[g.wave,CHIEFS[g.wave]]
	if m.half!=0:
		g.label(480,17,title+"   •   II",13,g.WHITE,0.5)
		for side in [-1,1]:
			var x=344 if side<0 else 483
			var fraction=0
			for u in g.mobs:
				if u.kind!=3 or u.half!=side: continue
				fraction=u.life/u.max
			g.rect(x,23,130,16,g.DARK)
			g.rect(x,23,130*fraction,16,RED.darkened(0.46) if side<0 else PINK.darkened(0.46))
			g.label(x+65,36,("Л  " if side<0 else "П  ")+"%d%%"%ceili(fraction*100),12,g.WHITE,0.5)
	else:
		if g.wave==40: title+="  •  "+["I","II","III"][m.phase-1]
		g.label(344,18,title,13,g.WHITE)
		g.label(614,18,"%d%%"%ceili(m.life/m.max*100),13,g.WHITE,1)
		g.rect(344,24,270,7,Color("422938"))
		g.rect(344,24,270*m.life/m.max,7,RED)
		if m.shell_max>0:
			g.label(557,18,"БР %d%%"%ceili(100*m.shell/m.shell_max),10,AMBER,1)
			g.rect(344,34,270,5,Color("22304a"))
			g.rect(344,34,270*m.shell/m.shell_max,5,AMBER)
	for u in g.mobs:
		if u.kind==3 and u.attack!="":
			g.rect(360,51,240,23,Color("061422dd"))
			g.label(480,68,u.attack,14,AMBER,0.5)
			break
