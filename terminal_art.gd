extends RefCounted

const MACHINES=preload("res://art/terminal/LastShift_Terminal_Mobs_Polished_100.png")
const FERRUM=preload("res://art/terminal/LastShift_Polus_Scaled_100.png")
const BOSSES=preload("res://art/terminal/LastShift_Terminal_Bosses_Three_Pixel_100.png")
const GLOW={25:"ffbc49",30:"4ffaff",35:"fd45ce",40:"ff462c"}
var machines={}
var leaders={}
var halves={}

func setup(a):
	var sheet=MACHINES.get_image()
	for k in [0,1,2,4]:
		var cuts={0:Rect2i(99,234,345,359),1:Rect2i(1102,249,404,290),2:Rect2i(498,110,526,490),4:Rect2i(1565,110,523,492)}
		machines[k]=a.tile(sheet,cuts[k],140)
	var chart=BOSSES.get_image()
	leaders[25]=a.tile(FERRUM.get_image(),Rect2i(0,0,900,724),244)
	leaders[30]=a.tile(chart,Rect2i(44,30,742,680),220)
	leaders[35]=a.tile(chart,Rect2i(786,70,705,609),264)
	leaders[40]=a.tile(chart,Rect2i(1500,0,652,705),276)
	halves[-1]=a.tile(chart,Rect2i(786,70,341,609),132)
	halves[1]=a.tile(chart,Rect2i(1127,70,364,609),132)

func portrait(g,alpha):
	var tex=leaders[g.wave]
	var dim=tex.get_size()*minf(92.0/tex.get_height(),114.0/tex.get_width())
	g.draw_texture_rect(tex,Rect2(-dim/2,dim),false,Color(1,1,1,alpha))

func texture(g,m):
	if m.kind!=3: return machines[m.kind]
	return halves[m.half] if m.get("half",0)!=0 else leaders[g.wave]

func appearance(g,m):
	var hit=smoothstep(0,0.09,m.get("flash",0.0))
	var c=Color(1+hit,1+hit,1+hit)
	if g.is_chilled(m): c=c.lerp(g.ICE_TINT,0.28)
	return c

func draw(g,m):
	var tex=texture(g,m)
	var tint=appearance(g,m)
	var t=g.anim_time+m.get("ai_phase",0.0)
	var charging=m.get("attack","")!=""
	var age=smoothstep(0,0.3,m.get("spawn_age",0.3))
	var wind=clampf(1-m.get("cd",0)/maxf(0.1,m.get("windup",0.8)),0,1) if charging else 0
	var cast=smoothstep(0,1,wind)
	var recoil=clampf(m.get("recoil",0)/0.22,0,1)
	var look=m.get("look",Vector2.DOWN)
	var stride=m.get("stride",0.0)
	var step=sin(stride)*clampf(m.get("frame_vel",Vector2.DOWN*60).length()/55,0,1)
	var p=m.p
	if m.kind==3:
		boss(g,m,tex,p,t,tint,cast,recoil,step,look)
		return
	var elite=m.get("elite",false)
	var width={0:35,1:29,2:59,4:46}[m.kind]*(1.1 if elite else 1.0)
	var size=tex.get_size()*width/tex.get_width()*(0.78+0.22*age)
	var lift=m.get("lift",0)
	tint.a=0.5+age*0.5
	g.actors.light(g,p+Vector2(0,size.y*0.42),size.x*0.57,Color(0,0,0,0.47-0.25*lift))
	p.y-=10*(1-age)
	if age<1: g.draw_arc(m.p,width*(0.75-age*0.36),0,TAU,12,Color(g.GOLD,1-age),1)
	if m.kind==1:
		p.y+=sin(t*3.2)*2.5-3
		var sway=sin(t*4.4)*1.5+cast*2
		for i in 2:
			g.actors.slice(g,tex,p-size/2,size,0.76*i,0,0.24,1,Vector2(0,sway),tint)
		g.actors.slice(g,tex,p-size/2,size,0.24,0,0.52,1,Vector2.ZERO,tint)
		g.actors.light(g,p,7+cast*9,Color("caff51",0.48))
	else:
		var spring=1 if m.kind==2 else 1.5
		p.y+=cast*2-recoil*2-spring*step*step-lift*42
		p+=look*(recoil*2-cast*1.5)
		var knee=0.82 if m.kind==2 else 0.69
		for i in 2:
			var side=i*2-1
			var stride_y=minf(0,side*step)*spring*2
			var shift=Vector2(0,stride_y)
			g.actors.slice(g,tex,p-size/2,size,i*0.5,knee,0.5,1-knee,shift,tint)
		g.actors.slice(g,tex,p-size/2,size,0,0,1,knee+0.01,Vector2.ZERO,tint)
		if m.kind==4 and (charging or lift>0):
			for side in [-1,1]:
				var jet=p+size*Vector2(side*0.33,-0.23)
				var tail=jet+Vector2(0,(6+29*lift+3*sin(t*34)))
				g.draw_line(jet,tail,Color("00eaff",0.62),4)
				g.draw_line(jet,tail,g.WHITE,1.5)
		if m.kind==0 and charging:
			g.actors.light(g,p+Vector2(0,-2),11,Color("ff7824",0.15+cast*0.8))
	if elite: g.actors.crown(g,p,size)

func boss(g,m,tex,p,t,tint,cast,kick,step,look):
	var wave=g.wave
	var half=m.get("half",0)
	var phase=m.get("phase",1)
	var transition=smoothstep(0,1.15,m.get("transition",0))
	var floating=wave in [30,40] or half>0
	var color=Color(GLOW[wave])
	var pulse=sin(t*(3+phase))
	var size=tex.get_size()/2
	if half!=0: p.x+=half*size.x*0.5*transition
	var fall=step*step*1.9 if not floating else 0.0
	g.actors.light(g,p+Vector2(0,size.y*0.39),size.x*0.6,Color(0,0,0,0.46))
	p.y+=pulse*2.7-4 if floating else -fall
	p-=look*(kick*3+tint.r-1)
	if transition>0:
		var u=1-transition
		g.draw_arc(p,20+u*85,0,TAU,40,Color(color,transition),2)
		g.radial_marks(p,28+u*74,12,0,Color(color,transition),16)
	var pole=m.get("pole",-1)
	var opened=maxf(0,phase-1-transition)
	var at=PackedVector2Array()
	const N=8
	for y in N+1:
		for x in N+1:
			var q=Vector2(x,y)*(2.0/N)-Vector2.ONE
			var side=signf(q.x)
			var outer=smoothstep(0.17,0.93,absf(q.x))
			var leg=smoothstep(0.46,0.98,q.y)
			var offset=Vector2.ZERO
			match wave:
				25:
					var active=1.0 if side==pole else 0.22
					var hand=outer*smoothstep(-0.2,0.8,q.y)
					offset+=hand*active*(Vector2(side*cast*5,-cast*10+kick*7)+look*(kick*8-cast*4))
					offset.y+=leg*(1-outer)*(fall+minf(0,step*side)*6)
					offset.y+=hand*step*side*1.6
				30:
					var plate=smoothstep(0,0.85,-q.y)
					offset.y=-plate*(cast*12+sin(6*t+q.y*2)*3-kick*7)
					offset.x=plate*2.3*sin(t*2.1+q.y*4)
					offset+=look*outer*cast*2
				35:
					var active=1.0 if half!=0 or side==(-1 if m.get("pattern",0)%2==0 else 1) else 0.25
					offset.y=leg*(active*(kick*9-cast*10)+step*side*3)
					offset.x=q.x*cast*3
					offset+=look*(kick*5-cast*3)*active
				40:
					offset.x=q.x*outer*(opened*6+cast*6-kick*5)
					offset.y=outer*(sin(t*3+q.x)*2.7-4*cast-opened*3)
					offset+=look*(1-outer)*cast*4
			at.append(p+size*q*0.5+offset)
	g.actors.mesh(g,at,tint,tex)
	if wave==25:
		for side in [-1,1]:
			var active=side==pole
			var glow=Color("ff5f23" if side<0 else "1be9ff")
			var magnet=at[7*9+(1 if side<0 else 7)]
			g.actors.light(g,magnet,16+cast*13,Color(glow,0.23+cast*(0.6 if active else 0.2)))
			if active and cast>0.1: g.draw_arc(magnet,12+cast*8,t*4,t*4+PI,12,Color(glow,cast),2)
	elif wave==30:
		for j in 3:
			var origin=at[(1+j)*9+4]
			g.actors.light(g,origin,11+cast*8,Color(color,0.24+0.25*(1+sin(t*8-j))))
	elif wave==35:
		var core=p if half==0 else p-Vector2(half*size.x*0.44,0)
		if half!=0:
			for j in 3:
				var slot=core+Vector2(0,(j-1)*11)
				g.rect(slot.x-3,slot.y-4,6,8,g.DARK)
				g.rect(slot.x-1,slot.y-3,2,6,color if half<0 else g.CYAN)
		g.actors.light(g,core,18+cast*9,Color(color,0.25+cast*0.4))
	else:
		g.actors.light(g,p-Vector2(0,size.y*0.16),34,Color(color,0.2+cast*0.26+opened*0.1))
		for side in [-1,1]:
			var screen=at[4*9+(1 if side<0 else 7)]
			g.actors.light(g,screen,26,Color(g.CYAN,0.18+0.18*pulse))
