extends RefCounted

const ART={
	"medbox":["..033330..",".03222230.","0333333330","0555775550","0557777550","0555775550","0233333320",".00000000."],
	"battery":["...0330...","..034430..",".03222230.",".02557520.",".02575520.",".02777520.",".02575520.",".07555520.",".03333330."],
	"booster":[".33..33...","03530353..",".05530553.","..05730573",".05530553.","03530353..",".33..33..."],
	"module":["..03..30..",".03433430.","0325555230","0425775240","0325775230","0425555240",".03222230.","..03..30.."],
	10:["....3333....","..33155133..",".3156666513.",".1567555651.","356755556653","356555575653","356555575653","316655556613",".2166666612.",".0215555120.","..02233220..","....0000...."],
	11:["...044440...","...022220...","....1551....","...035530...","..03711530..",".0375555530.","037556665530","035657556530","035657556530","025566665520",".0125555210.","..00000000.."],
	12:[".....44.....","...445544...","..43566534..",".4356116534.","035615516530","056157751650","056157751650","025615516520",".0256116520.","..02566520..","...025520...",".....00....."],
	"plate":["..03....30..",".0343333430.","034522225430","033222222330","022344443220","022255552220",".0223333220.",".0322112230.","..01255210..","....0110...."],
	"boots":["..044..044..","..032..032..","..052..052..","..022..022..",".0311.03110.","035510355510","044410444410",".055..0555..","..5....55..."],
	"sphere":["....55....","..551155..",".51344315.",".53577535.","5135555315","5135555315",".52355325.",".51222215.","..551155..","....55...."],
	"reactor":[".....4....","....475...","...4575...","..435556..",".4335566..","..3555566.","...25566..","...2566...","....56....","....6....."]
}
var pulse_cd=0.0
var cloud_cd=0.0
var reflect_cd=0.0
var boots_cd=0.0
var boots=0.0
var sphere_cd=0.0
var waves=[]
var clouds=[]

func reset():
	pulse_cd=0
	cloud_cd=0
	reflect_cd=0
	boots_cd=0
	boots=0
	sphere_cd=0
	waves.clear()
	clouds.clear()

func icon(g,id,p,s=1.0,fade=1.0):
	var color=g.ITEM_COLORS[id] if id is int else (Color("fe8863") if id=="reactor" else Color("50cbff"))
	g.equipment_pixels(p,s,ART[id],color,fade)

func consumable_icon(g,id,p,s=1.0):
	if id=="medbox":
		var w=12.0*s
		var h=8.5*s
		var tl=p-Vector2(w,h)*0.5
		g.draw_rect(Rect2(tl+Vector2(0.4*s,0.7*s),Vector2(w,h)),Color("#050b12"),true)
		g.draw_rect(Rect2(tl,Vector2(w,h)),Color("#0b1622"),true)
		g.draw_rect(Rect2(tl+Vector2(0.5*s,0.5*s),Vector2(w-s,h-s)),Color("#f4f8fb"),true)
		g.draw_rect(Rect2(p+Vector2(-1.6*s,tl.y-1.1*s),Vector2(3.2*s,1.5*s)),Color("#cdd8e0"),true)
		g.draw_rect(Rect2(p+Vector2(-0.62*s,-2.3*s),Vector2(1.24*s,4.6*s)),Color("#e23c3c"),true)
		g.draw_rect(Rect2(p+Vector2(-2.3*s,-0.62*s),Vector2(4.6*s,1.24*s)),Color("#e23c3c"),true)
		g.draw_rect(Rect2(p+Vector2(-0.34*s,-2.1*s),Vector2(0.68*s,4.2*s)),Color("#a82626"),true)
		g.draw_rect(Rect2(p+Vector2(-2.1*s,-0.34*s),Vector2(4.2*s,0.68*s)),Color("#a82626"),true)
	elif id=="battery":
		var w=10.0*s
		var h=7.0*s
		var tl=p-Vector2(w,h)*0.5
		g.draw_rect(Rect2(tl+Vector2(0.4*s,0.7*s),Vector2(w,h)),Color("#050b12"),true)
		g.draw_rect(Rect2(tl,Vector2(w,h)),Color("#0b1622"),true)
		g.draw_rect(Rect2(tl+Vector2(0.5*s,0.5*s),Vector2(w-s,h-s)),Color("#243a4d"),true)
		g.draw_rect(Rect2(p+Vector2(-0.5*s,tl.y-1.1*s),Vector2(1.0*s,1.6*s)),Color("#cdd8e0"),true)
		g.draw_rect(Rect2(p+Vector2(-1.1*s,tl.y+h-0.6*s),Vector2(2.2*s,0.7*s)),Color("#cdd8e0"),true)
		var bars=4
		for i in bars:
			var bw=(w-2.4*s)/bars
			var bx=tl.x+1.0*s+i*(bw+0.4*s)
			var bh=1.6*s+1.2*s*i/(maxf(1,bars-1))
			g.draw_rect(Rect2(bx,p.y-bh*0.5,bw-0.4*s,bh),Color("#57d47c"),true)
			g.draw_rect(Rect2(bx,p.y-bh*0.5,bw-0.4*s,0.35*s),Color("#a6f0bd"),true)
		g.draw_rect(Rect2(p+Vector2(-1.2*s,-1.5*s),Vector2(2.4*s,3.0*s)),Color("#57d47c",0.35),false,0.6*s)

func pulse_damage(g): return 12+7*g.gear[10]+8*g.bonus("pulse")
func pulse_radius(g): return 175+12*g.bonus("wave_radius")
func pulse_period(g): return 2.1/(1+0.1*g.bonus("pulse_rate"))
func acid(g): return 4+3.2*g.gear[11]+3*g.bonus("acid")
func radius(g): return 78+9*g.bonus("cloud")
func duration(g): return (2.5+0.5*g.bonus("linger"))*g.duration_bonus()
func ratio(g): return minf(0.95,0.28+0.03*g.gear[12]+0.08*g.bonus("mirror"))
func cooldown(g): return 3.6/(1+0.12*g.bonus("reset"))

func stats(g,id,add):
	match id:
		10:
			add.call("Урон импульса",19,pulse_damage(g))
			add.call("Радиус",175,pulse_radius(g),"radius")
			add.call("Импульсов в секунду",1/2.1,1/pulse_period(g))
		11:
			add.call("Урон за 0,5 с",7.2,acid(g))
			add.call("Радиус",78,radius(g),"radius")
			add.call("Длительность, с",2.5,duration(g))
			add.call("Интервал, с",4,4)
		12:
			add.call("Возврат урона",31,ratio(g)*100,"%")
			add.call("Срабатываний в минуту",60/3.6,60/cooldown(g))
			add.call("Добавочный урон",0,4*g.bonus("bounce"))

func damaged(g,amount,attacker):
	if amount<=0: return
	if "boots" in g.boss_trophies and boots_cd<=0:
		boots=3
		boots_cd=20
	if g.gear[12] and reflect_cd<=0 and attacker!=null and g.mobs.has(attacker):
		reflect_cd=cooldown(g)
		g.effects.append([g.pos,attacker.p,g.ITEM_COLORS[12],0.2])
		g.hit(attacker,amount*ratio(g)+4*g.bonus("bounce"),"Отражатель")
		if g.synergy_active("return"): pulse_cd=maxf(0,pulse_cd-0.8)

func block(g):
	if not "sphere" in g.boss_trophies or sphere_cd>0: return false
	sphere_cd=20
	waves.append({"p":g.pos,"r":45,"t":0.32,"color":g.CYAN})
	return true

func tick(g,dt):
	boots_cd=maxf(0,boots_cd-dt)
	boots=maxf(0,boots-dt)
	sphere_cd=maxf(0,sphere_cd-dt)
	reflect_cd=maxf(0,reflect_cd-dt)
	for fx in waves.duplicate():
		fx.t-=dt
		if fx.t<=0: waves.erase(fx)
	pulse_cd-=dt
	if g.gear[10] and pulse_cd<=0 and g.nearest(g.pos,pulse_radius(g),[])!=null:
		pulse_cd=pulse_period(g)
		waves.append({"p":g.pos,"r":pulse_radius(g),"t":0.32,"color":g.ITEM_COLORS[10]})
		for m in g.mobs.duplicate():
			if m.p.distance_to(g.pos)<=pulse_radius(g): g.hit(m,pulse_damage(g),g.LOOT[10])
		if g.synergy_active("overload") and randf()<0.30: g.chain_attack()
	cloud_cd-=dt
	if g.gear[11] and cloud_cd<=0:
		var target=g.nearest(g.pos,300,[])
		if target!=null:
			cloud_cd=4
			clouds.append({"p":target.p,"t":duration(g),"next":0.0})
	for c in clouds.duplicate():
		c.t-=dt
		c.next-=dt
		if c.next<0.0 and c.t>=-0.001:
			c.next+=0.5
			for m in g.mobs.duplicate():
				if m.p.distance_to(c.p)<=radius(g): g.hit(m,acid(g)*(1.4 if g.synergy_active("brittle") and g.is_slowed(m) else 1),g.LOOT[11])
		if c.t<=0: clouds.erase(c)

func draw(g):
	for c in clouds:
		var r=radius(g)
		g.draw_circle(c.p,r,Color("98ee44",0.13))
		g.draw_arc(c.p,r,0,TAU,48,Color("bcff77",0.58),1.5)
		for j in 12:
			var a=fmod(c.t*1.6+j*0.37,1)
			var p=c.p+Vector2.RIGHT.rotated(j*2.39)*r*(0.2+0.055*j)-Vector2(0,12*(1-a))
			g.draw_circle(p,2+3*a,Color("bbff69",a*0.62))
	for fx in waves:
		var alpha=fx.t/0.32
		g.draw_arc(fx.p,fx.r*(1-alpha*alpha),0,TAU,56,Color(fx.color,alpha),4)

func draw_sphere(g,core,barrel):
	# Сфера держится у бедра, внутри орбит спутников.
	var dir=Vector2(-1,0.84+0.12*sin(g.anim_time*3)).normalized()
	var p=g.pos+dir*31
	if g.core_unlocked: p-=dir*7*(1-smoothstep(12,23,p.distance_to(core)))
	if g.drone_owned: p-=dir*3*(1-smoothstep(15,23,p.distance_to(g.flying_drone())))
	var clearance=1-smoothstep(6,18,p.distance_to(barrel))
	p+=Vector2(-5,9)*clearance
	var ready=sphere_cd<=0
	if ready: g.actors.light(g,p,17,Color(g.CYAN,0.52))
	g.equipment_pixels(p,1,["....0000....","..03555530..",".0356116530.",".0513773150.","051375573150","051375573150",".0513773150.",".0356116530.","..03555530..","....0000...."],g.BLUE if ready else g.GREY,1 if ready else 0.62)
	g.draw_arc(p,7,g.anim_time*3,g.anim_time*3+2,9,g.CYAN if ready else g.GREY,1)
	if not ready: g.draw_arc(p,6,-PI/2,-PI/2+TAU*(1-sphere_cd/20.0),24,g.BLUE,1)
