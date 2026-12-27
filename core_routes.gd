extends RefCounted

# Контрольная точка выбирается один раз при фиксации прицела.
const SPEED=190.0
const REACTION=0.36
const RADIUS=23.0

func clear_path(a,b,center):
	var closest=Geometry2D.get_closest_point_to_segment(center,a,b) if a!=b else a
	return closest.distance_to(center)>=minf(56,a.distance_to(center))-0.01

func valid(g,m,p):
	if p.distance_to(m.p)<74: return false
	match m.attack:
		"half","split","tide":
			for zone in g.fields.zones:
				if zone.grow(RADIUS).has_point(p): return false
		"dash":
			if m.p!=m.aim and Geometry2D.get_closest_point_to_segment(p,m.p,m.aim).distance_to(p)<74: return false
		"cross":
			for zone in g.attack_zones(m):
				if zone.grow(RADIUS).has_point(p): return false
		"slam":
			if p.distance_to(m.aim)<96: return false
	return true

func plan(g,m):
	var start=g.pos
	var bounds=g.CORE_SAFE_RECT.grow(-18) if m.phase==2 else Rect2(36,94,g.WORLD_W-72,g.WORLD_H-178)
	var base=start.clamp(bounds.position,bounds.end)
	var best=INF
	var goal=base
	var bend=start
	var distance=0.0
	var half=m.attack=="half"
	var candidates=[]
	if half:
		for dx in [0,-65,65,-120,120]:
			candidates.append(g.fields.opening+Vector2(dx,0))
	else:
		for radius in [102,126,174,230]:
			for i in 24:
				candidates.append(base+Vector2.RIGHT.rotated(TAU*i/24)*radius)
	for q in candidates:
		var p=q.clamp(bounds.position,bounds.end)
		if not valid(g,m,p): continue
		var via=start
		var cost=p.distance_to(start)
		if not clear_path(start,p,m.p):
			if not half: continue
			# Обход Ядра, если оно стоит на пути в холодную половину.
			var turn=Vector2(p.x,start.y)
			if not clear_path(start,turn,m.p) or not clear_path(turn,p,m.p): continue
			via=turn
			cost=turn.distance_to(start)+turn.distance_to(p)
		var score=cost+maxf(0,95-cost)*3
		if m.attack=="surge":
			# Проход смещён от игрока, чтобы стояние на месте оставалось опасным.
			var angle=absf((p-m.p).angle_to(start-m.p))
			if angle<gap_angle(start.distance_to(m.p))+0.04: score+=55
		if score>=best: continue
		best=score
		distance=cost
		goal=p
		bend=via
	if is_inf(best): return false
	m.route=[start,bend,goal]
	m.cd=maxf(m.cd,distance/SPEED+REACTION)
	if m.attack in g.fields.WINDUP:
		g.fields.opening=goal
		g.fields.clock=m.cd
		g.fields.windup=m.cd
	m.windup=m.cd
	return true

func gap_angle(radius):
	return 0.075+asin(clampf(30.0/maxf(1,radius),0,1))

# Только снаряды самого Ядра разряжаются в размеченном проходе.
func intercept(b):
	var boss=b.get("owner")
	if boss==null or not boss.has("route"): return false
	var path=boss.route
	if b.p.distance_to(path[2])<RADIUS+14: return true
	if boss.attack=="": return false
	for i in 2:
		if path[i]==path[i+1]: continue
		var near=Geometry2D.get_closest_point_to_segment(b.p,path[i],path[i+1])
		if near.distance_to(b.p)<RADIUS+14: return true
	return false

func draw(g,m):
	if not m.has("route"): return
	var path=m.route
	if m.attack!="":
		for i in 2:
			if path[i]!=path[i+1]:
				g.draw_dashed_line(path[i],path[i+1],Color(g.CYAN,0.82),2,7)
	var p=path[2]
	g.draw_circle(p,RADIUS,Color(g.CYAN,0.16))
	g.draw_arc(p,RADIUS,0,TAU,32,g.CYAN,2)
	if m.attack!="":
		g.draw_arc(p,RADIUS+4,-PI/2,-PI/2+TAU*(1-clampf(m.cd/m.windup,0,1)),36,g.WHITE,2)
