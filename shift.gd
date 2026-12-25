extends Node2D

const LOOT = ["Магнит","Кристалл","Катушка","Часы","Пила","Аптечка","Турбина","Лазер"]
const DESC = ["Дальше притягивает монеты и опыт","Замедляет врагов в синем круге","Цепная молния бьёт несколько целей","Чаще атаки и появление врагов","Режет врагов вблизи","Лечение при сборе трофеев","Повышает скорость движения","Усиливает каждый выстрел"]
const HERO = ["Сторож","Механик","Курьер"]
const PERK = ["Запас здоровья +40","Старт с катушкой","Скорость +25%"]
const COST = [0,30,90]
const GOLD = Color("ffbe51")
const CYAN = Color("66e5e0")
const RED = Color("ff565d")
const WHITE = Color("edf4eb")
const DARK = Color("09121d")
const GREY = Color("9aafbd")
const BOXES = [Vector2(146,158),Vector2(808,164),Vector2(472,410),Vector2(154,400),Vector2(786,396),Vector2(476,141)]
var mode = "menu"
var hero = 0
var record = 0
var profile = ConfigFile.new()
var clock = 0.0
var pos = Vector2(480,270)
var face = Vector2.RIGHT
var mobs = []
var drops = []
var effects = []
var boxes = []
var gear = []
var hp = 140.0
var cap = 140
var wave = 1
var coins = 0
var kills = 0
var level = 1
var xp = 0
var left = 0
var spawn_cd = 0.0
var gun = 0.0
var zap = 0.0
var saw = 0.0
var safe = 0.0
var rest = 0.0
var notice = ""
var note_time = 0.0
var note_color = WHITE
var sounds = []
var mute = false
var test_mode = false

func _ready():
	profile.load("user://shift.cfg")
	record = profile.get_value("stats","kills",0)
	for freq in [175,680,80,440,1100]:
		var stream = AudioStreamWAV.new()
		stream.mix_rate = 22050
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		var data = PackedByteArray()
		data.resize(4400)
		for i in 2200:
			var t = i / 2200.0
			data.encode_s16(i*2,int(6500*sin(freq*0.628*t*(1.0-0.35*t))*pow(1-t,3)))
		stream.data = data
		var player = AudioStreamPlayer.new()
		player.stream = stream
		add_child(player)
		sounds.append(player)

func sound(i):
	if not mute and not test_mode:
		sounds[i].play()

func start():
	if record < COST[hero]: return
	mode = "run"
	pos = Vector2(480,270)
	face = Vector2.RIGHT
	mobs.clear()
	drops.clear()
	effects.clear()
	gear = [0,0,int(hero==1),0,0,0,0,0]
	cap = 140 if hero==0 else 100
	hp = cap
	kills = 0
	coins = 7
	level = 1
	xp = 0
	wave = 1
	gun = 0
	zap = 0
	saw = 0
	safe = 0
	rest = 0
	begin_wave()

func begin_wave():
	left = 8 + wave*3
	spawn_cd = 0
	boxes = BOXES.duplicate()
	boxes.shuffle()
	boxes.resize(4)
	if wave%5==0: spawn(3)
	notify("ВОЛНА %02d   /   10"%wave + ("    •    НАДЗИРАТЕЛЬ" if wave%5==0 else ""),GOLD)

func notify(s,c):
	notice = s
	note_color = c
	note_time = 2.2

func finish(win):
	mode = "won" if win else "dead"
	record += kills
	if not test_mode:
		profile.set_value("stats","kills",record)
		profile.save("user://shift.cfg")
	sound(4 if win else 2)

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="run": mode="pause"

func _input(e):
	if e is InputEventKey and e.pressed and not e.echo:
		var k = e.physical_keycode
		if k==KEY_M: mute = not mute
		if mode=="menu":
			if k in [KEY_LEFT,KEY_A]: hero=(hero+2)%3
			if k in [KEY_RIGHT,KEY_D]: hero=(hero+1)%3
			if k in [KEY_ENTER,KEY_SPACE]: start()
		elif mode in ["won","dead"]:
			if k==KEY_R: start()
			if k in [KEY_ESCAPE,KEY_ENTER]: mode="menu"
		elif k in [KEY_ESCAPE,KEY_P]:
			mode="pause" if mode=="run" else "run"
		elif mode=="run" and k==KEY_E: buy()
	if e is InputEventMouseButton and e.pressed and e.button_index==1 and mode=="menu":
		if e.position.x<58 or e.position.x>453: return
		if e.position.y>390 and e.position.y<455: start()
		elif e.position.y>305 and e.position.y<390: hero=(hero+(2 if e.position.x<263 else 1))%3

func price():
	return 7+3*int((wave-1)/2.0)

func nearby():
	for p in boxes:
		if pos.distance_to(p)<49: return p
	return null

func buy():
	var p = nearby()
	if p==null: return
	if coins<price():
		notify("Не хватает монет",RED)
		return
	boxes.erase(p)
	coins-=price()
	var roll = randf()
	var rank = 3 if roll<0.08 else (2 if roll<0.36 else 1)
	var item = randi_range(0,7 if record>=50 else 6)
	gear[item]+=rank
	notify(["","Обычный","Редкий","Эпический"][rank]+"  •  "+LOOT[item]+" +%d   /   "%rank+DESC[item],[WHITE,WHITE,CYAN,Color("d89aff")][rank])
	sound(4)

func spawn(kind):
	var p = Vector2(randf_range(24,936),[75,470].pick_random())
	if randf()<0.5: p = Vector2([24,936].pick_random(),randf_range(75,470))
	if p.distance_to(pos)<240: p=Vector2(960,540)-p
	var life = [17,12,52,410][kind]*(1.0+0.22*(wave-1))
	mobs.append({"p":p,"kind":kind,"life":life,"max":life,"flash":0.0,"cd":2.5,"aim":p})

func hit(m,damage):
	m.life-=damage
	m.flash=0.09
	if m.life<=0:
		mobs.erase(m)
		kills+=1
		drops.append([m.p,8 if m.kind==3 else (2 if m.kind==2 else 1)])
		for i in 5:
			effects.append([m.p,m.p+Vector2.RIGHT.rotated(randf()*TAU)*randf_range(8,24),RED,0.16])

func hurt(n):
	if safe>0: return
	hp-=n
	safe=0.64
	sound(2)
	if hp<=0: finish(false)

func nearest(p,limit,skip):
	var best = null
	for m in mobs:
		if skip.has(m): continue
		var d = p.distance_to(m.p)
		if d<limit:
			limit=d
			best=m
	return best

func combat(dt):
	gun-=dt
	zap-=dt
	saw-=dt
	var speed = 1+0.12*gear[3]
	if gun<=0:
		var target = nearest(pos,280,[])
		if target:
			face=pos.direction_to(target.p)
			effects.append([pos+face*13,target.p,GOLD,0.075])
			hit(target,13+level+gear[7]*6)
			gun=0.36/(speed+0.032*level)
			sound(0)
	if gear[2]>0 and zap<=0:
		var source = pos
		var chain = []
		for i in range(2+gear[2]):
			var m = nearest(source,255 if i==0 else 150,chain)
			if not m: break
			chain.append(m)
			effects.append([source,m.p,CYAN,0.18])
			source=m.p
			hit(m,10+5*gear[2])
		if gear[1]>0:
			for m in mobs.duplicate():
				if pos.distance_to(m.p)<ice_radius(): hit(m,9+4*gear[1])
			effects.append([pos,pos,CYAN,0.25])
		zap=1.65/speed
	if gear[4]>0 and saw<=0:
		for m in mobs.duplicate():
			if pos.distance_to(m.p)<65: hit(m,9+gear[4]*6)
		saw=0.42/speed

func ice_radius():
	return min(185,95+gear[1]*14)

func tick(dt,direction):
	safe-=dt
	note_time-=dt
	pos=(pos+direction*dt*(190+gear[6]*11)*(1.25 if hero==2 else 1.0)).clamp(Vector2(30,88),Vector2(930,462))
	for f in effects.duplicate():
		f[3]-=dt
		if f[3]<=0: effects.erase(f)
	if left>0:
		spawn_cd-=dt
		if spawn_cd<=0:
			var roll=randf()
			spawn(2 if wave>=3 and roll<0.2 else (1 if wave>=2 and roll<0.47 else 0))
			left-=1
			spawn_cd=(0.9-wave*0.059)/(1+0.16*gear[3])
	combat(dt)
	for m in mobs:
		m.flash-=dt
		var d=pos.distance_to(m.p)
		var v=[75,123,52,70][m.kind]+wave*4
		if gear[1]>0 and d<ice_radius(): v*=0.68
		if m.kind==3:
			m.cd-=dt
			if m.cd>0.95: m.aim=pos
			elif m.cd<=0:
				if pos.distance_to(m.aim)<70: hurt(28)
				effects.append([m.aim,m.aim,RED,0.3])
				m.cd=3.0
		if mode!="run": return
		m.p=m.p.move_toward(pos,v*dt)
		if d<[19,17,25,34][m.kind]:
			hurt([12,9,20,26][m.kind])
			if mode!="run": return
	for drop in drops.duplicate():
		if pos.distance_to(drop[0])<78+gear[0]*64 or (left==0 and mobs.is_empty()):
			drop[0]=drop[0].move_toward(pos,dt*570)
			if pos.distance_to(drop[0])<16:
				coins+=drop[1]
				xp+=drop[1]
				hp=min(cap,hp+0.32*gear[5])
				drops.erase(drop)
				sound(1)
				if xp>=level+6:
					xp-=level+6
					level+=1
					cap+=4
					hp=min(cap,hp+16)
					notify("Уровень %d   /   Урон +1   •   Здоровье +4"%level,CYAN)
	if left==0 and mobs.is_empty() and drops.is_empty():
		if wave==10: finish(true)
		elif rest<=0: rest=5
		else:
			rest-=dt
			if rest<=0:
				wave+=1
				begin_wave()

func held(a,b):
	return int(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b))

func _process(delta):
	clock+=delta
	if mode=="run":
		var dir=Vector2(held(KEY_D,KEY_RIGHT)-held(KEY_A,KEY_LEFT),held(KEY_S,KEY_DOWN)-held(KEY_W,KEY_UP))
		tick(min(delta,0.05),dir.normalized())
	queue_redraw()

func rect(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func label(x,y,s,size=16,c=WHITE,align=0):
	var font=ThemeDB.fallback_font
	var w=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x
	draw_string(font,Vector2(round(x-w*align),y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func glow(p,r,c):
	for i in range(1,10):
		draw_circle(p,r*i/9.0,Color(c,0.038))

func stripes(x,y,n):
	for i in n:
		for j in 4:
			rect(x+i*16-j*2,y+2*j,8,2,Color("c48f3e"))

func warehouse():
	rect(0,0,960,540,Color("111e2a"))
	for i in 15:
		for j in 8:
			var x=i*64
			var y=j*64
			rect(x,y,63,63,Color("223341").lightened(0.009*((i*17+j*11)%4)))
			rect(x+2,y+2,59,1,Color("314352"))
			rect(x+4,y+4,3,3,Color("172532"))
			rect(x+56,y+56,3,3,Color("172532"))
	for i in 190:
		rect((i*173)%960,(i*139)%490,2+i%9,2,Color("182735"))
	for x in [82,874]:
		for i in 14: rect(x,82+i*29,4,18,Color("786643"))
	for y in [101,451]:
		for i in 23: rect(96+34*i,y,22,3,Color("6b6245"))
	label(480,309,"07",105,Color("304553"),0.5)
	for x in [0,938]:
		rect(x,0,22,480,DARK)
		for j in 8:
			rect(x+3,j*64,16,56,Color("384555"))
			rect(x+6,j*64,4,56,Color("586171"))
	for y in [47,475]:
		rect(0,y,960,25,DARK)
		for i in 20:
			rect(i*48,y+2,45,19,Color("344555"))
			rect(i*48,y+3,45,3,Color("536175"))
		for x in [110,412,716]:
			rect(x,y,134,25,Color("101b25"))
			for j in 4: rect(x+3,y+3+j*5,128,3,Color("435366"))
			stripes(x+7,y+16,8)
			rect(x+44,y+2,46,4,CYAN)
			glow(Vector2(x+67,y+5),91+5*sin(clock*4+x),CYAN)
	for i in 40:
		rect(fmod(i*293+clock*7,960),90+fmod(i*83+clock*3,380),2,2,Color(1,1,1,0.24))

func sprite(p,rows,palette,scale_px):
	var y=p.y-int(rows.size()*scale_px/2.0)
	for row in rows:
		var x=p.x-int(row.length()*scale_px/2.0)
		for ch in row:
			if ch!=".": rect(round(x),round(y),scale_px,scale_px,palette[int(ch)])
			x+=scale_px
		y+=scale_px

func worker(p,s):
	var coat=[GOLD,CYAN,Color("c79aff")][hero]
	sprite(p,["...00000...","..0112110..",".011121110.",".022222220.","..0444330..","..0333300..",".001550100.","01101210110","03102220330",".000330000.","..0300030..",".000...000."],[DARK,coat,coat.lightened(0.45),Color("435466"),CYAN,Color("977261")],s)

func monster(m):
	var k=m.kind
	var p=m.p.round()
	var s=[3,2,4,6][k]
	draw_circle(p+Vector2(0,s*3),s*4,Color(0,0,0,0.3))
	var tint=[Color("b74158"),Color("95bb48"),Color("8260bd"),Color("eb423d")][k]
	if m.flash>0: tint=WHITE
	if k==3 and m.cd<=0.95:
		draw_circle(m.aim,70,Color(1,0.1,0.1,0.23))
		draw_arc(m.aim,70,0,TAU,48,RED,2)
		draw_arc(m.aim,max(1,70*m.cd),0,TAU,48,RED,3)
	var rows=[".0.....0.",".10...01.",".0111110.","012111110","003303300","010000010","010222010","0.01110.0","..00.00.."]
	if k==1: rows=["0.......0","10..0..01","110111011","011222110",".0033300.","..01110..",".00...00."]
	if k>=2: rows=["01..0..10","021111120",".0111110.","110333011","210000012","110222011","000111000","10.000.01","..00.00.."]
	sprite(p+Vector2(0,round(sin(clock*8+p.x)*2)),rows,[DARK,tint,tint.lightened(0.36),GOLD],s)
	if k==3:
		rect(330,76,300,9,DARK)
		rect(330,76,300*m.life/m.max,9,RED)
		label(480,104,"НАДЗИРАТЕЛЬ",13,WHITE,0.5)

func arena():
	for b in boxes:
		glow(b,38,GOLD)
		sprite(b,["00000000000","01222222210","02111111120","02133333120","00004440000","02114441120","02133333120","01222222210","00000000000"],[DARK,Color("845833"),GOLD,Color("4b3931"),WHITE],4)
		rect(b.x-21,b.y+18,42,18,DARK)
		label(b.x,b.y+32,"%d М"%price(),13,GOLD,0.5)
	for d in drops:
		draw_circle(d[0],6,DARK)
		draw_circle(d[0],4,GOLD)
		rect(d[0].x-1,d[0].y-3,2,5,WHITE)
	if gear[1]:
		draw_circle(pos,ice_radius(),Color(0.2,0.8,1,0.08))
		draw_arc(pos,ice_radius(),0,TAU,64,CYAN,1)
	if gear[4]:
		draw_arc(pos,60,0,TAU,48,GREY,1)
		for i in 4:
			var blade=pos+Vector2.RIGHT.rotated(clock*5+i*PI/2)*60
			draw_circle(blade,8,WHITE)
			draw_circle(blade,4,DARK)
	for m in mobs: monster(m)
	for f in effects:
		if f[0]==f[1]:
			draw_arc(f[0],70 if f[2]==RED else ice_radius(),0,TAU,64,f[2],5)
		elif f[2]==CYAN:
			var mid=f[0].lerp(f[1],0.5)+Vector2(8,-9)
			draw_polyline(PackedVector2Array([f[0],mid,mid+Vector2(-16,18),f[1]]),CYAN,3)
		else: draw_line(f[0],f[1],f[2],2)
	glow(pos,70,GOLD)
	draw_circle(pos+Vector2(0,12),16,Color(0,0,0,0.35))
	if safe<=0 or int(clock*19)%2==0:
		worker(pos,3)
		draw_line(pos+face*6,pos+face*24,DARK,9)
		draw_line(pos+face*8,pos+face*23,GREY,4)
	if nearby()!=null:
		var x=clamp(pos.x,97,863)
		rect(x-88,pos.y-57,176,27,DARK)
		label(x,pos.y-38,"E   Открыть за %d М"%price(),15,GOLD,0.5)
	rect(0,0,960,47,DARK)
	label(18,21,"ОЗ   %d / %d"%[max(0,ceil(hp)),cap],14)
	rect(18,29,170,7,Color("342739"))
	rect(18,29,170*max(0,hp)/cap,7,RED)
	label(212,21,"УРОВЕНЬ   %d"%level,14,CYAN)
	rect(212,29,112,7,Color("223845"))
	rect(212,29,112.0*xp/(level+6),7,CYAN)
	label(480,29,"ВОЛНА  %02d / 10"%wave,21,WHITE,0.5)
	label(635,28,"ВРАГИ   %02d"%(left+mobs.size()),15,GREY)
	label(777,28,"%d М"%coins,18,GOLD)
	label(942,28,"ESC   II",15,GREY,1)
	rect(0,500,960,40,DARK)
	for i in 8:
		label(60+i*120,525,LOOT[i]+(" +%d"%gear[i] if gear[i] else ""),14,CYAN if gear[i] else Color("65788a"),0.5)
	if rest>0: label(480,124,"Передышка   •   %d"%ceil(rest),18,GOLD,0.5)
	if note_time>0:
		rect(0,500,960,40,DARK)
		label(480,526,notice,16,note_color,0.5)
	if gear[1] and gear[2]: label(31,94,"ЛЕДЯНАЯ БУРЯ",14,CYAN)

func menu():
	rect(0,0,960,540,Color("0a1421"))
	for i in 15:
		rect(460+i*36,0,33,400,Color("1b2c3b"))
		rect(460+i*36,0,5,400,Color("23394a"))
	rect(531,67,363,325,DARK)
	for j in 12:
		rect(548,77+j*15,328,13,Color("364859"))
		rect(548,78+j*15,328,2,Color("526071"))
	for x in [528,878]:
		rect(x,60,20,338,Color("4b5c68"))
		rect(x+5,60,10,338,Color("273746"))
		for j in 9: rect(x+6,258+j*16,8,8,GOLD)
	stripes(554,250,20)
	label(712,194,"07",84,Color("98a5ac"),0.5)
	rect(0,392,960,148,Color("162636"))
	for i in 15: draw_line(Vector2(710+(i-7)*48,392),Vector2(710+(i-7)*110,540),DARK,2)
	for y in [408,436,484,536]: rect(0,y,960,2,DARK)
	for x in [578,769,821]:
		var y=300+x%31
		glow(Vector2(x,y),36,RED)
		rect(x-11,y,8,4,RED)
		rect(x+4,y,8,4,RED)
	rect(635,48,152,15,DARK)
	rect(642,57,138,6,CYAN)
	glow(Vector2(710,63),168,CYAN)
	draw_colored_polygon(PackedVector2Array([Vector2(642,63),Vector2(780,63),Vector2(932,432),Vector2(494,432)]),Color(0.4,0.93,1,0.065))
	glow(Vector2(687,385),115,GOLD)
	draw_set_transform(Vector2(688,422),0,Vector2(1,0.22))
	draw_circle(Vector2.ZERO,57,DARK)
	draw_set_transform(Vector2.ZERO)
	worker(Vector2(688,365),11)
	for i in 70: rect(490+fmod(121*i+7*i*i+clock*6,446),fmod(97*i+17*i*i+clock*9,534),3,3,Color(1,0.9,0.7,0.38))
	rect(0,0,485,540,Color("0a1421"))
	for i in 20: rect(485+i*5,0,5,540,Color(0.04,0.08,0.13,1-i/20.0))
	stripes(60,48,5)
	label(155,57,"СКЛАД   07     /     23:50",15,GREY)
	label(53,144,"ПОСЛЕДНЯЯ",60)
	label(50,232,"СМЕНА",92,GOLD)
	label(59,274,"Переживи 10 волн до рассвета.",19)
	rect(58,309,395,71,Color("192a39"))
	label(78,353,"‹",32,CYAN)
	label(418,353,"›",32,CYAN)
	label(255,337,HERO[hero],20,WHITE,0.5)
	label(255,362,PERK[hero] if record>=COST[hero] else "Убийств для открытия   %d / %d"%[record,COST[hero]],15,GREY,0.5)
	rect(58,397,395,52,GOLD if record>=COST[hero] else GREY)
	label(255,431,"НАЧАТЬ СМЕНУ     [ ENTER ]" if record>=COST[hero] else "ПЕРСОНАЖ ЗАКРЫТ",20,DARK,0.5)
	label(59,482,"WASD   Ходьба      E   Ящик      M   Звук "+("−" if mute else "+"),15,GREY)
	label(59,511,"Убийств   %d     /     "%record+("Лазер открыт" if record>=50 else "Лазер за 50 убийств"),15,CYAN)

func _draw():
	if mode=="menu":
		menu()
		return
	warehouse()
	arena()
	if mode!="run":
		rect(0,0,960,540,Color(0.02,0.04,0.07,0.86))
		label(480,207,{"pause":"ПАУЗА","dead":"СМЕНА ПРОВАЛЕНА","won":"РАССВЕТ"}[mode],46,GOLD,0.5)
		label(480,256,"Волна %d     /     Убийств %d     /     Уровень %d"%[wave,kills,level],20,WHITE,0.5)
		if mode=="pause":
			label(480,306,"WASD   Движение     •     E   Купить лут     •     M   Звук",17,GREY,0.5)
			label(480,352,"ESC   Продолжить",20,CYAN,0.5)
		else:
			label(480,300,"Всего убийств   %d     /     Персонажей открыто   %d из 3"%[record,1+int(record>=30)+int(record>=90)],17,GREY,0.5)
			label(480,352,"R   Ещё раз        ENTER   Выбор героя",20,CYAN,0.5)


