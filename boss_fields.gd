extends RefCounted

# Границы, предупреждение и проверка попадания используют одну геометрию.
const WINDUP={"press":1.15,"gate":1.15,"tide":1.35,"half":2.35,"split":1.35}
const CAPTION={"press":"ПРЕСС","gate":"ЗАСЛОН","tide":"ЭНЕРГОВОЛНА","half":"ПЕРЕГРЕВ","split":"РАЗЛОМ"}
var kind=""
var zones=[]
var clock=0.0
var windup=0.0
var active=false
var struck=false
var opening=Vector2.ZERO
var direction=1
var start_y=0.0
var tint=Color.WHITE

func clear():
	kind=""
	zones.clear()
	active=false
	struck=false
	clock=0

func prepare(g,attack):
	clear()
	kind=attack
	windup=WINDUP[kind]
	clock=windup
	var p=g.pos
	var w=g.WORLD_W
	var h=g.WORLD_H
	tint={"press":Color("ff9147"),"gate":Color("ffce56"),"tide":Color("c68aff"),"half":Color("ff526e"),"split":Color("ff4994")}[kind]
	direction=1 if p.y<h/2 else -1
	match kind:
		"press":
			# Две плиты сходятся по сторонам узкого прохода.
			var x=clampf(p.x+(92 if p.x<w/2 else -92),110,w-110)
			opening=Vector2(x,p.y)
			for offset in [-204,54]: zones.append(Rect2(x+offset,0,150,h))
		"gate":
			opening=Vector2(clampf(p.x,76,w-76),p.y+direction*128)
			var boss=g.current_boss()
			if boss!=null and boss.p.distance_to(opening)<122:
				var other=p.y-direction*128
				if other>=145 and other<=h-145:
					direction*=-1
					opening.y=other
			zones=[Rect2(opening.x-52,0,104,opening.y-68),Rect2(opening.x-52,opening.y+68,104,h-opening.y-68)]
		"tide":
			opening=Vector2(clampf(p.x+(100 if p.x<w/2 else -100),130,w-130),p.y)
			start_y=20 if direction>0 else h-20
			zones=[Rect2(0,0,opening.x-92,h),Rect2(opening.x+92,0,w-opening.x-92,h)]
		"half":
			opening=Vector2(p.x,h/2+direction*56)
			zones=[Rect2(0,0 if direction>0 else h/2,w,h/2)]
		"split":
			# Чередуем горячие и безопасные полосы вокруг позиции героя.
			for i in 4:
				var y=fposmod(p.y-56+210*i,h)
				if y<h: zones.append(Rect2(0,y,w,minf(112,h-y)))
				if y+112>h: zones.append(Rect2(0,0,w,y+112-h))
			opening=Vector2(p.x,p.y+direction*105)
	return clock

func contains(p):
	for z in zones:
		if z.has_point(p): return true
	return false

func release(g):
	active=true
	clock={"gate":2.15,"tide":2.0,"press":1.45}.get(kind,0.32)
	if kind!="tide" and contains(g.pos):
		g.hurt(g.boss_damage({"press":21,"gate":16,"half":22,"split":19}[kind]),g.current_boss(),kind)

func wave_y():
	return start_y+direction*(2.0-clock)*400.0

func update(g,dt,previous):
	if kind=="": return
	var old_y=wave_y()
	clock=maxf(0,clock-dt)
	if not active: return
	if kind=="press":
		for z in zones:
			if z.has_point(g.pos):
				g.pos.x=z.end.x if z.get_center().x<opening.x else z.position.x-0.1
	elif kind=="gate":
		for z in zones:
			var wall=z
			if not wall.has_point(g.pos): continue
			if previous.y<wall.position.y: g.pos.y=wall.position.y-0.1
			elif previous.y>=wall.end.y: g.pos.y=wall.end.y
			else:
				var left=previous.x<opening.x and wall.position.x>30
				if wall.end.x>g.WORLD_W-30: left=true
				g.pos.x=wall.position.x-0.1 if left else wall.end.x
	elif kind=="tide" and not struck and contains(g.pos):
		var before=previous.y-old_y
		var after=g.pos.y-wave_y()
		if absf(after)<=14 or before*after<=0:
			struck=true
			g.hurt(g.boss_damage(18),g.current_boss(),"tide")
	if clock<=0: clear()

func draw_gate(g,progress):
	var flash=clampf((clock-1.88)/0.27,0,1) if active else 0
	var edge=g.CYAN if active else tint
	for z in zones:
		var y=z.end.y if z.position.y==0 else z.position.y
		var d=signf(opening.y-y)
		g.draw_rect(z,Color("19364a") if active else Color(g.RED,0.18+0.23*progress))
		g.draw_rect(z.grow(-1.5),edge,false,3)
		if active:
			g.draw_rect(z,Color(g.WHITE,flash))
			for x in [-42,42]:
				var a=Vector2(opening.x+x,z.position.y)
				g.draw_line(a,a+Vector2(0,z.size.y),Color(g.CYAN,0.65),3)
		else:
			var width=50*progress
			for x in [opening.x-50,opening.x+50-width]:
				g.draw_rect(Rect2(x,z.position.y,width,z.size.y),Color(tint,0.32))
		for i in range(20,int(z.size.y)-10,44):
			var q=Vector2(opening.x,y-d*(i+12*(1-progress)))
			for side in [-1,1]:
				g.draw_line(q,q+Vector2(18*side,-d*10),edge,4)
		g.draw_line(Vector2(opening.x-52,y),Vector2(opening.x+52,y),g.WHITE,4)
	var gap=Rect2(opening-Vector2(52,68),Vector2(104,136))
	g.draw_rect(gap,Color(g.CYAN,0.13))
	for s in [-1,1]:
		var a=opening+Vector2(42*s,0)
		g.draw_line(a,a+Vector2(-10*s,7),g.CYAN,3)
		g.draw_line(a,a+Vector2(-10*s,-7),g.CYAN,3)

func gate_timer(g):
	if kind!="gate": return
	var progress=clampf(1-clock/windup,0,1)
	var edge=g.CYAN if active else tint
	var at=Vector2(478,63)
	g.draw_rect(Rect2(at-Vector2(80,13),Vector2(160,28)),Color(g.DARK,0.89))
	g.label(at.x,at.y+4,("БАРЬЕР   %.1f с" if active else "ЗАСЛОН   %.1f с")%clock,14,edge,0.5)
	g.draw_line(at+Vector2(-80,14),at+Vector2(-80+160*(clock/2.15 if active else progress),14),edge,3)

func draw(g):
	if kind=="": return
	var progress=1.0-clock/windup if not active else 1.0
	if kind=="gate":
		draw_gate(g,progress)
		return
	var alpha=0.13+0.12*progress
	for zone in zones:
		if kind=="tide" and active:
			var a=Vector2(zone.position.x,wave_y())
			var b=Vector2(zone.end.x,a.y)
			g.draw_line(a,b,Color(tint,0.42),28)
			g.draw_line(a,b,tint,10)
			g.draw_line(a,b,g.WHITE,3)
			continue
		if active and kind=="press":
			g.draw_rect(zone,Color("552b21",0.86))
			g.draw_rect(zone,tint,false,3)
			for y in range(20,int(zone.end.y),34):
				g.draw_line(Vector2(zone.position.x,y),Vector2(zone.end.x,y-18),Color(tint,0.45),5)
			continue
		if active:
			g.draw_rect(zone,Color(tint,clock*2.0))
			g.draw_rect(zone,Color(g.WHITE,clock*3),false,4)
			continue
		g.draw_rect(zone,Color(tint,0.8 if active else alpha))
		g.draw_rect(zone,tint,false,2)
		if kind=="press":
			for i in range(int(zone.position.y)+18,int(zone.end.y),34):
				var center=Vector2(zone.get_center().x,i)
				var d=signf(opening.x-center.x)
				for s in [-1,1]:
					g.draw_line(center+Vector2(d*6,0),center+Vector2(-d*6,s*7),tint if not active else g.DARK,3)
		else:
			var y=zone.get_center().y if kind=="split" else zone.get_center().y+direction*zone.size.y*(progress-0.5)
			g.draw_line(Vector2(zone.position.x,y),Vector2(zone.end.x,y),tint,3)
	if not active:
		var anchor=opening-Vector2(0,65)
		if anchor.y<g.cam.y+85 or absf(anchor.y-g.pos.y)<42:
			anchor=opening+Vector2(0,74)
		anchor=anchor.clamp(g.cam+Vector2(95,85),g.cam+Vector2(g.VIEW_W-95,g.VIEW_H-116))
		if absf(anchor.y-g.pos.y)<44 and absf(anchor.x-g.pos.x)<120:
			anchor.x=g.pos.x+(142 if g.pos.x<g.cam.x+g.VIEW_W/2 else -142)
		g.draw_rect(Rect2(anchor-Vector2(88,19),Vector2(176,37)),Color(g.DARK,0.92))
		g.label(anchor.x,anchor.y+1,CAPTION[kind]+"  %.1f"%clock,14,tint,0.5)
		g.draw_line(anchor+Vector2(-80,10),anchor+Vector2(-80+160*progress,10),tint,3)
		if g.wave==20: return
		g.draw_arc(opening,26,0,TAU,32,g.CYAN,2)
