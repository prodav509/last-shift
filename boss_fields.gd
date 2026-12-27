extends RefCounted

# Границы, предупреждение и проверка попадания используют одну геометрию.
const WINDUP={"press":1.15,"gate":1.15,"tide":1.35,"half":2.35,"split":1.35}
const CAPTION={"press":"ПРЕСС","gate":"ЗАСЛОН","tide":"ЭНЕРГОВОЛНА","half":"ПЕРЕГРЕВ","split":"РАЗЛОМ"}
var kind=""
var zones=[]
var clock=0.0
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
	clock=WINDUP[kind]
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
			opening=Vector2(p.x+(96 if p.x<w/2 else -96),clampf(p.y+70*direction,185,h-185))
			zones=[Rect2(opening.x-14,0,28,opening.y-78),Rect2(opening.x-14,opening.y+78,28,h-opening.y-78)]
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
	clock=2.15 if kind=="gate" else (2.0 if kind=="tide" else 0.32)
	if kind!="tide" and contains(g.pos):
		g.hurt(g.boss_damage({"press":21,"gate":16,"half":22,"split":19}[kind]),g.current_boss(),kind)

func wave_y():
	return start_y+direction*(2.0-clock)*400.0

func update(g,dt,previous):
	if kind=="": return
	var old_y=wave_y()
	clock=maxf(0,clock-dt)
	if not active: return
	if kind=="gate":
		for z in zones:
			var wall=z.grow(10)
			if not wall.has_point(g.pos): continue
			if previous.y<wall.position.y: g.pos.y=wall.position.y-0.1
			elif previous.y>=wall.end.y: g.pos.y=wall.end.y
			else: g.pos.x=wall.position.x-0.1 if previous.x<opening.x else wall.end.x
	elif kind=="tide" and not struck and contains(g.pos):
		var before=previous.y-old_y
		var after=g.pos.y-wave_y()
		if absf(after)<=14 or before*after<=0:
			struck=true
			g.hurt(g.boss_damage(18),g.current_boss(),"tide")
	if clock<=0: clear()

func draw(g):
	if kind=="": return
	var progress=1.0-clock/WINDUP[kind] if not active else 1.0
	var alpha=0.13+0.12*progress
	for zone in zones:
		if kind=="tide" and active:
			var a=Vector2(zone.position.x,wave_y())
			var b=Vector2(zone.end.x,a.y)
			g.draw_line(a,b,Color(tint,0.42),28)
			g.draw_line(a,b,tint,10)
			g.draw_line(a,b,g.WHITE,3)
			continue
		if active and kind!="gate":
			g.draw_rect(zone,Color(tint,clock*2.0))
			g.draw_rect(zone,Color(g.WHITE,clock*3),false,4)
			continue
		g.draw_rect(zone,Color(tint,0.8 if active else alpha))
		g.draw_rect(zone,tint,false,2)
		if kind=="gate" or kind=="press":
			for i in range(int(zone.position.y)+18,int(zone.end.y),34):
				var center=Vector2(zone.get_center().x,i)
				var d=signf(opening.x-center.x) if kind=="press" else 1.0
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
		g.draw_arc(opening,26,0,TAU,32,g.CYAN,2)
		if opening.distance_to(g.pos)>40:
			g.label(opening.x,opening.y+4,"СЮДА",11,g.CYAN,0.5)
