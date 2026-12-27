extends RefCounted

const ART=[
	["....55555....","..55.....55..",".5..33333..5.",".5.35...53.5.","5.35.666.53.5","5.3.65756.3.5","5.3.67576.3.5","5.3.65756.3.5","5.35.666.53.5",".5.35...53.5.",".5..33333..5.","..55.....55..","....55555...."],
	[".....66......","....675......","...677566....","..6775675....",".677567566...","6775675675...","555677567566.","..6775675675.","..55567756756","....67756756.","....5556756..","......6756...","......556...."],
	[".....575.....","...5577755...",".55753335755.","67533.6.33576","653..676..356","653.67776.356",".53..676..35.",".653..6..356.","..653...356..","..675333576..","...6755576...","....65756....","......6......"],
	[".............","..65...65....","..675..675...","...675..675..","5...675..675.","55...675..675","555...675..67","55...675..675","5...675..675.","...675..675..","..675..675...","..65...65....","............."]]
var dash_cd=0.0
var dash_left=0.0
var after=0.0
var axis=Vector2.ZERO
var trail=[]
var gravity_cd=0.0
var center=Vector2.ZERO
var pull_time=0.0
var field_cd=0.0
var field_time=0.0
var keycard=false
var gate=0.0

func radius(g): return 115+3*g.gear[13]+g.bonus("gravity_size")
func interval(g): return 5.4/(1+0.025*g.gear[13]+0.01*g.bonus("gravity_rate"))
func power(g): return 6+1.6*g.gear[14]+g.bonus("power")
func chance(g): return 3+g.bonus("precision")
func reduction(g): return 29+g.gear[15]+g.bonus("damp")
func duration(g): return 1.65+0.1*g.bonus("uptime")
func recharge(g): return 10/(1+0.02*g.gear[15]+0.01*g.bonus("restart"))
func distance(g): return 91+2*g.gear[16]+g.bonus("jump")
func cooldown(g): return 5.1/(1+0.035*g.gear[16]+0.01*g.bonus("phase_rate"))
func speed(g): return 1.0+(0.15+g.bonus("tailwind")*0.01 if after>0 else 0.0)

func dash(g,d):
	if not g.gear[16] or dash_cd>0 or g.intro>0 or d.length_squared()<0.01: return
	axis=d.normalized()
	dash_cd=cooldown(g)
	dash_left=0.16
	g.safe=maxf(g.safe,0.16)
	g.sound(1)

func move(g,d,dt,walk):
	dash_cd=maxf(0,dash_cd-dt)
	after=maxf(0,after-dt)
	for i in range(trail.size()-1,-1,-1):
		trail[i].life-=dt
		if trail[i].life<=0: trail.remove_at(i)
	if dash_left<=0: return d*walk*speed(g)*dt
	var step=minf(dt,dash_left)
	dash_left-=step
	trail.append({"p":g.pos,"life":0.23})
	if dash_left<=0: after=1.6 if g.synergy_active("slip") else 0.8
	return axis*distance(g)*step/0.16+d*walk*(dt-step)

func protect(g,n):
	if g.gear[15]<=0: return n
	if field_cd<=0:
		field_time=duration(g)
		field_cd=recharge(g)
	if field_time>0: return n*(1-reduction(g)/100.0)
	return n

func boost(g,damage):
	if g.gear[14]==0: return damage
	var critical=randf()<chance(g)/100.0
	return damage*(1+(power(g)+(g.bonus("execution") if critical else 0))/100.0)*(1.55 if critical else 1)

func tick(g,dt):
	if keycard: gate=minf(1,gate+dt/1.1)
	field_cd=maxf(0,field_cd-dt)
	field_time=maxf(0,field_time-dt)
	if not g.gear[13]: return
	gravity_cd-=dt
	if gravity_cd<=0:
		var target=g.nearest(g.pos,330,[])
		if target!=null:
			center=target.p
			gravity_cd=interval(g)
			pull_time=0.85
	if pull_time<=0: return
	pull_time=maxf(0,pull_time-dt)
	for m in g.mobs:
		if m.p.distance_to(center)>radius(g) or m.has("role") or m.kind in [3,5]: continue
		if m.get("batk","")!="" or m.get("lunge",0)>0: continue
		var point=m.p.move_toward(center,(161+g.bonus("gravity_force"))*dt*(0.6 if m.kind==4 else 1.0))
		if point.distance_to(g.pos)>42: m.p=point
		if m.kind!=4: m.stagger=0.22 if pull_time==0 else 0.05

func stats(g,id,add):
	match id:
		13:
			add.call("Радиус стяжки",115,radius(g))
			add.call("Интервал, с",5.4,interval(g))
			add.call("Сила притяжения",161,161+g.bonus("gravity_force"))
		14:
			add.call("Общий урон",6,power(g),"%")
			add.call("Шанс усилить попадание",3,chance(g),"%")
			add.call("Множитель при усилении",1.55,1.55*(100+power(g)+g.bonus("execution"))/(100+power(g)))
		15:
			add.call("Поглощение",29,reduction(g),"%")
			add.call("Длительность, с",1.65,duration(g))
			add.call("Перезарядка, с",10,recharge(g))
		16:
			add.call("Дальность рывка",91,distance(g))
			add.call("Перезарядка, с",5.1,cooldown(g))
			add.call("Скорость после рывка",15,15+g.bonus("tailwind"),"%")

func draw(g):
	if pull_time>0:
		for i in 3:
			var r=radius(g)*fposmod(pull_time*1.6+i/3.0,1.0)
			g.draw_arc(center,r,0,TAU,48,Color("b897ff",0.58),2)
		g.draw_arc(center,radius(g),0,TAU,48,Color("af83ff",0.7),1)
		g.draw_circle(center,7,Color("6421a3"))
	if field_time>0:
		for i in 6:
			var a=i*TAU/6+g.anim_time
			g.draw_arc(g.pos,32,a,a+0.85,4,Color("87ffa9"),3)
	if g.gear[14] and g.attack_kick>0:
		g.radial_marks(g.pos,23,4,g.face.angle(),Color("ff8252"),4)
	for dot in trail:
		g.draw_line(dot.p-axis.orthogonal()*11,dot.p+axis.orthogonal()*11,Color(g.CYAN,dot.life*3),3)

func hud(g):
	var y=69
	for item in [[16,"Shift",dash_cd],[15,"Поле",field_cd],[13,"Стяжка",gravity_cd]]:
		if g.gear[item[0]]<=0: continue
		g.rect(12,y-15,110,20,Color(g.DARK,0.87))
		g.label(19,y,item[1],12,g.WHITE)
		g.label(115,y,"%.1f"%item[2] if item[2]>0 else "Готово",12,g.GREY if item[2]>0 else g.CYAN,1)
		y+=22
	if keycard:
		g.rect(294,77,29,20,Color("071428"))
		g.rect(296,79,25,16,g.CYAN)
		g.rect(296,82,25,4,Color("1a3650"))
		g.rect(299,88,7,5,g.GOLD)
		g.label(480,95,"КЛЮЧ-КАРТА   •   ВОРОТА ОТКРЫТЫ" if gate>=1 else "КЛЮЧ-КАРТА   •   ОТКРЫТИЕ ВОРОТ",15,g.GOLD,0.5)
