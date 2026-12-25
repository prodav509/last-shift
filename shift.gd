extends Node2D

const LOOT = ["Магнит","Кристалл","Катушка","Часы","Пила","Аптечка","Турбина","Лазер"]
const DESC = ["Дальше притягивает монеты и опыт","Замедляет врагов в синем круге","Цепная молния бьёт несколько целей","Чаще атаки и появление врагов","Режет врагов вблизи","Лечение при сборе трофеев","Повышает скорость движения","Усиливает каждый выстрел"]
const HERO = ["Охранник","Грузчик","Наёмник"]
const HERO_WEAPON = ["Пистолет","Дробовик","Автомат"]
const HERO_HP = [140,120,100]
const HERO_COAT = [Color("ffbe51"),Color("66e5e0"),Color("c79aff")]
const LOADER_KILLS = 150
const GOLD = Color("ffbe51")
const CYAN = Color("66e5e0")
const RED = Color("ff565d")
const WHITE = Color("edf4eb")
const DARK = Color("09121d")
const GREY = Color("9aafbd")
const ITEM_COLORS = [Color("ff6b6b"),Color("4fd8ff"),Color("ffad5c"),Color("ffe066"),Color("c6d8e6"),Color("6fe0a0"),Color("66e5e0"),Color("ff6fa5")]
const BOXES = [Vector2(146,158),Vector2(808,164),Vector2(472,410),Vector2(154,400),Vector2(786,396),Vector2(476,141)]
const PAUSE_CONTINUE = Rect2(236,326,236,46)
const PAUSE_EXIT = Rect2(488,326,236,46)
const LEVEL_CARDS = [Rect2(66,176,264,246),Rect2(348,176,264,246),Rect2(630,176,264,246)]
const BULLET_SPEED = 150.0
const BULLET_DAMAGE = 10
const BULLET_LIFE = 5.0
const SHOOT_FIRST = 2.8
const SHOOT_EVERY = 3.4
const SHOOT_WINDOW = 0.55
const ICE_TINT = Color("7dccff")
const RARITY_COMMON = Color("9fb3c5")
const RARITY_EPIC = Color("c77dff")
const EPIC_TEXT = Color("d89aff")
const HERO_ROWS = [Rect2(58,286,395,44),Rect2(58,335,395,44),Rect2(58,384,395,44)]
const MENU_START = Rect2(58,434,395,44)
const SLOT_ONE = Rect2(816,432,60,60)
const SLOT_TWO = Rect2(884,432,60,60)
const PISTOL_RANGE = 280.0
const PISTOL_CD = 0.36
const SHOTGUN_RANGE = 205.0
const SHOTGUN_ARC = 0.58
const SHOTGUN_TARGETS = 4
const SHOTGUN_CD = 0.72
const RIFLE_RANGE = 310.0
const RIFLE_CD = 0.12
const RAIL_RANGE = 440.0
const RAIL_WIDTH = 20.0
const RAIL_CD = 1.05
const RAIL_DROP_RATE = 0.03
const RAIL_POP_TIME = 0.75
var mode = "menu"
var hero = 0
var record = 0
var boss10 = false
var profile = ConfigFile.new()
var save_path = "user://shift.cfg"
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
var inventory_open = false
var level_choices = []
var choice_cursor = 0
var pending_choices = 0
var bullets = []
var rail_level = 0
var rail_cd = 0.0
var rail_pop = 0.0
var beams = []

func _ready():
	profile.load(save_path)
	record = profile.get_value("stats","kills",0)
	boss10 = bool(profile.get_value("stats","boss10",false))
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

func hero_unlocked(i):
	if i==0: return true
	if i==1: return record>=LOADER_KILLS
	if i==2: return boss10
	return false

func unlocked_heroes():
	var n=0
	for i in HERO.size():
		if hero_unlocked(i): n+=1
	return n

func start():
	if not hero_unlocked(hero): return
	mode = "run"
	inventory_open = false
	bullets.clear()
	beams.clear()
	level_choices.clear()
	choice_cursor = 0
	pending_choices = 0
	rail_level = 0
	rail_cd = 0.0
	rail_pop = 0.0
	pos = Vector2(480,270)
	face = Vector2.RIGHT
	mobs.clear()
	drops.clear()
	effects.clear()
	gear = [0,0,0,0,0,0,0,0]
	cap = HERO_HP[hero]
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
	inventory_open = false
	bullets.clear()
	beams.clear()
	rail_pop = 0.0
	level_choices.clear()
	pending_choices = 0
	if win: unlock_mercenary()
	bank_kills()
	sound(4 if win else 2)

func bank_kills():
	record += kills
	if not test_mode:
		profile.set_value("stats","kills",record)
		profile.save(save_path)

func unlock_mercenary():
	if boss10: return
	boss10 = true
	if not test_mode:
		profile.set_value("stats","boss10",true)
		profile.save(save_path)

func leave_to_menu():
	bank_kills()
	inventory_open = false
	mode = "menu"
	boxes.clear()
	mobs.clear()
	drops.clear()
	effects.clear()
	bullets.clear()
	beams.clear()
	level_choices.clear()
	choice_cursor = 0
	pending_choices = 0
	rail_pop = 0.0

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="run" and level_choices.is_empty(): mode="pause"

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
		elif mode in ["run","pause"] and not level_choices.is_empty():
			choice_key(k)
		elif k==KEY_T and mode in ["run","pause"]:
			inventory_open = not inventory_open
		elif k==KEY_Q and (mode=="pause" or inventory_open):
			leave_to_menu()
		elif inventory_open:
			if k in [KEY_ESCAPE,KEY_P]: inventory_open = false
		elif k in [KEY_ESCAPE,KEY_P]:
			mode="pause" if mode=="run" else "run"
		elif mode=="run" and k==KEY_E: buy()
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if mode=="menu":
			if MENU_START.has_point(e.position):
				start()
				return
			for i in HERO_ROWS.size():
				if HERO_ROWS[i].has_point(e.position):
					hero=i
					break
		elif mode in ["run","pause"] and not level_choices.is_empty():
			for i in LEVEL_CARDS.size():
				if LEVEL_CARDS[i].has_point(e.position):
					choose_item(i)
					break
		elif mode=="pause" and not inventory_open:
			if PAUSE_CONTINUE.has_point(e.position): mode="run"
			elif PAUSE_EXIT.has_point(e.position): leave_to_menu()

func price():
	return 7+3*int((wave-1)/2.0)

func nearby():
	for p in boxes:
		if pos.distance_to(p)<49: return p
	return null

func grant_railgun():
	rail_level+=1
	rail_pop=RAIL_POP_TIME
	if rail_level==1:
		notify("Эпический  •  Рельсотрон +1   /   Занял второй слот",EPIC_TEXT)
	else:
		notify("Эпический  •  Рельсотрон +%d   /   Улучшение"%rail_level,EPIC_TEXT)
	sound(4)

func buy():
	var p = nearby()
	if p==null: return
	if coins<price():
		notify("Не хватает монет",RED)
		return
	boxes.erase(p)
	coins-=price()
	if randf()<RAIL_DROP_RATE:
		grant_railgun()
		return
	var roll = randf()
	var rank = 3 if roll<0.08 else (2 if roll<0.36 else 1)
	var item = randi_range(0,7 if record>=50 else 6)
	gear[item]+=rank
	notify(["","Обычный","Редкий","Эпический"][rank]+"  •  "+LOOT[item]+" +%d   /   "%rank+DESC[item],[WHITE,WHITE,CYAN,Color("d89aff")][rank])
	sound(4)

func choice_key(k):
	if k in [KEY_LEFT,KEY_A]:
		choice_cursor=(choice_cursor+level_choices.size()-1)%level_choices.size()
	elif k in [KEY_RIGHT,KEY_D]:
		choice_cursor=(choice_cursor+1)%level_choices.size()
	elif k==KEY_1:
		choose_item(0)
	elif k==KEY_2:
		choose_item(1)
	elif k==KEY_3:
		choose_item(2)
	elif k in [KEY_ENTER,KEY_SPACE,KEY_E]:
		choose_item(choice_cursor)

func roll_choices():
	var pool_size = 8 if record>=50 else 7
	var pool = range(pool_size)
	pool.shuffle()
	return pool.slice(0,3)

func open_level_choice():
	if pending_choices<=0 or not level_choices.is_empty(): return
	pending_choices-=1
	level_choices=roll_choices()
	choice_cursor=0
	sound(3)

func choose_item(i):
	if level_choices.is_empty() or i<0 or i>=level_choices.size(): return
	var item=level_choices[i]
	gear[item]+=1
	level_choices.clear()
	choice_cursor=0
	sound(4)
	if pending_choices>0:
		open_level_choice()
	else:
		notify("Уровень %d   •   %s +1"%[level,LOOT[item]],CYAN)

func spawn(kind):
	var p = Vector2(randf_range(24,936),[75,470].pick_random())
	if randf()<0.5: p = Vector2([24,936].pick_random(),randf_range(75,470))
	if p.distance_to(pos)<240: p=Vector2(960,540)-p
	var life = [17,12,52,410][kind]*(1.0+0.22*(wave-1))
	var delay = SHOOT_FIRST if kind==2 else 2.5
	mobs.append({"p":p,"kind":kind,"life":life,"max":life,"flash":0.0,"cd":delay,"aim":p})

func hit(m,damage):
	m.life-=damage
	m.flash=0.09
	if m.life<=0:
		mobs.erase(m)
		kills+=1
		if m.kind==3 and wave==10: unlock_mercenary()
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

func fire_bullet(m):
	var from=m.p
	var dir=from.direction_to(pos)
	if dir==Vector2.ZERO: dir=Vector2.RIGHT
	bullets.append({"p":from,"v":dir*BULLET_SPEED,"life":BULLET_LIFE})
	effects.append([from,from+dir*16,Color("ff8fc7"),0.12])

func attack_pace():
	return 1.0+0.12*gear[3]+0.032*level

func fire_pistol(pace):
	var target = nearest(pos,PISTOL_RANGE,[])
	if target==null: return false
	face=pos.direction_to(target.p)
	effects.append([pos+face*13,target.p,GOLD,0.075])
	hit(target,13.0+level+gear[7]*6.0)
	gun=PISTOL_CD/pace
	return true

func fire_shotgun(pace):
	var primary = nearest(pos,SHOTGUN_RANGE,[])
	if primary==null: return false
	face=pos.direction_to(primary.p)
	if face==Vector2.ZERO: face=Vector2.RIGHT
	var hits=[]
	for m in mobs:
		var rel=m.p-pos
		var dist=rel.length()
		if dist>SHOTGUN_RANGE: continue
		if dist>1.0 and abs(face.angle_to(rel))>SHOTGUN_ARC: continue
		hits.append([dist,m])
	hits.sort_custom(func(a,b): return a[0]<b[0])
	var damage=13.0+1.2*level+gear[7]*6.0
	for i in range(min(SHOTGUN_TARGETS,hits.size())):
		hit(hits[i][1],damage)
	var muzzle=pos+face*14.0
	for off in [-0.52,-0.26,0.0,0.26,0.52]:
		var dir=Vector2.RIGHT.rotated(face.angle()+off)
		effects.append([muzzle,pos+dir*SHOTGUN_RANGE*0.92,Color("ffc06b"),0.12])
	gun=SHOTGUN_CD/pace
	return true

func fire_rifle(pace):
	var target = nearest(pos,RIFLE_RANGE,[])
	if target==null: return false
	face=pos.direction_to(target.p)
	effects.append([pos+face*15,target.p,Color("8de9ff"),0.055])
	hit(target,3.6+0.5*level+gear[7]*3.0)
	gun=RIFLE_CD/pace
	return true

func fire_railgun(pace):
	var target = nearest(pos,RAIL_RANGE,[])
	if target==null: return false
	var dir=pos.direction_to(target.p)
	if dir==Vector2.ZERO: dir=Vector2.RIGHT
	face=dir
	var hits=[]
	for m in mobs:
		var rel=m.p-pos
		var along=rel.dot(dir)
		if along<0.0 or along>RAIL_RANGE: continue
		if abs(rel.cross(dir))<=RAIL_WIDTH: hits.append([along,m])
	hits.sort_custom(func(a,b): return a[0]<b[0])
	var damage=18.0+10.0*rail_level+level+gear[7]*6.0
	for i in range(min(3+rail_level,hits.size())):
		hit(hits[i][1],damage)
	var start=pos+dir*16.0
	beams.append({"a":start,"b":pos+dir*RAIL_RANGE,"t":0.24,"max":0.24})
	rail_cd=RAIL_CD/pace
	return true

func combat(dt):
	gun-=dt
	rail_cd-=dt
	zap-=dt
	saw-=dt
	var speed = 1+0.12*gear[3]
	var pace=attack_pace()
	if gun<=0:
		var fired=false
		if hero==0: fired=fire_pistol(pace)
		elif hero==1: fired=fire_shotgun(pace)
		else: fired=fire_rifle(pace)
		if fired: sound(0)
	if rail_level>0 and rail_cd<=0:
		if fire_railgun(pace): sound(3)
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

func is_chilled(m):
	return gear[1]>0 and pos.distance_to(m.p)<ice_radius()

func monster_tint(m):
	var tint=[Color("b74158"),Color("95bb48"),Color("8260bd"),Color("eb423d")][m.kind]
	if m.flash>0: return WHITE
	if is_chilled(m): tint=tint.lerp(ICE_TINT,0.48)
	return tint

func tick(dt,direction):
	safe-=dt
	note_time-=dt
	rail_pop=max(0.0,rail_pop-dt)
	pos=(pos+direction*dt*(190.0+gear[6]*11.0)).clamp(Vector2(30,88),Vector2(930,462))
	for f in effects.duplicate():
		f[3]-=dt
		if f[3]<=0: effects.erase(f)
	for beam in beams.duplicate():
		beam.t-=dt
		if beam.t<=0: beams.erase(beam)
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
		if is_chilled(m): v*=0.68
		if m.kind==3:
			m.cd-=dt
			if m.cd>0.95: m.aim=pos
			elif m.cd<=0:
				if pos.distance_to(m.aim)<70: hurt(28)
				effects.append([m.aim,m.aim,RED,0.3])
				m.cd=3.0
		if mode!="run": return
		if m.kind==2:
			m.cd-=dt
			if m.cd<=0:
				fire_bullet(m)
				m.cd=SHOOT_EVERY
			if d>210:
				m.p=m.p.move_toward(pos,v*dt)
			elif d<150:
				m.p=(m.p-m.p.direction_to(pos)*v*0.75*dt).clamp(Vector2(24,75),Vector2(936,466))
		else:
			m.p=m.p.move_toward(pos,v*dt)
		if d<[19,17,25,34][m.kind]:
			hurt([12,9,20,26][m.kind])
			if mode!="run": return
	for b in bullets.duplicate():
		b.p+=b.v*dt
		b.life-=dt
		if b.life<=0 or b.p.x<0 or b.p.x>960 or b.p.y<0 or b.p.y>540:
			bullets.erase(b)
		elif pos.distance_to(b.p)<14:
			bullets.erase(b)
			effects.append([b.p,b.p+b.v.normalized()*10,Color("ff9bd0"),0.12])
			hurt(BULLET_DAMAGE)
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
				while xp>=level+6:
					xp-=level+6
					level+=1
					cap+=4
					hp=min(cap,hp+16)
					pending_choices+=1
				if pending_choices>0:
					open_level_choice()
					return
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
	if mode=="run" and not inventory_open and level_choices.is_empty():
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

func owned_items():
	var n = 0
	for g in gear:
		if g>0: n+=1
	return n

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
	var coat=HERO_COAT[hero]
	sprite(p,["...00000...","..0112110..",".011121110.",".022222220.","..0444330..","..0333300..",".001550100.","01101210110","03102220330",".000330000.","..0300030..",".000...000."],[DARK,coat,coat.lightened(0.45),Color("435466"),CYAN,Color("977261")],s)

func monster(m):
	var k=m.kind
	var p=m.p.round()
	var s=[3,2,4,6][k]
	draw_circle(p+Vector2(0,s*3),s*4,Color(0,0,0,0.3))
	var tint=monster_tint(m)
	if k==3 and m.cd<=0.95:
		draw_circle(m.aim,70,Color(1,0.1,0.1,0.23))
		draw_arc(m.aim,70,0,TAU,48,RED,2)
		draw_arc(m.aim,max(1,70*m.cd),0,TAU,48,RED,3)
	var rows=[".0.....0.",".10...01.",".0111110.","012111110","003303300","010000010","010222010","0.01110.0","..00.00.."]
	if k==1: rows=["0.......0","10..0..01","110111011","011222110",".0033300.","..01110..",".00...00."]
	if k>=2: rows=["01..0..10","021111120",".0111110.","110333011","210000012","110222011","000111000","10.000.01","..00.00.."]
	sprite(p+Vector2(0,round(sin(clock*8+p.x)*2)),rows,[DARK,tint,tint.lightened(0.36),GOLD],s)
	if k==2 and m.cd<=SHOOT_WINDOW:
		var charge=clamp(1.0-m.cd/SHOOT_WINDOW,0.0,1.0)
		draw_arc(p,25+charge*5,0,TAU,28,Color("ff6bb5",0.35+0.4*charge),2.0)
		draw_circle(p+Vector2(0,-4),2.0+2.5*charge,Color("ffe27a",0.55+0.35*charge))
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
	for beam in beams:
		var fade=clamp(beam.t/beam.max,0.0,1.0)
		var a=beam.a
		var b=beam.b
		draw_line(a,b,Color(RARITY_EPIC,0.16*fade),16.0)
		draw_line(a,b,Color("a970ff",0.32*fade),10.0)
		draw_line(a,b,Color("8be9ff",0.9*fade),4.0)
		draw_line(a,b,Color(WHITE,0.95*fade),1.6)
		draw_circle(a,5.0+4.0*fade,Color("e6c8ff",0.9*fade))
		draw_circle(b,3.0+3.0*fade,Color("8be9ff",0.8*fade))
	for b in bullets:
		var tail=b.p-b.v.normalized()*11
		draw_line(tail,b.p,Color("ff5aa8",0.35),5.0)
		glow(b.p,12,Color("ff5aa8"))
		draw_circle(b.p,6.0,DARK)
		draw_circle(b.p,4.8,Color("ff6bb5"))
		draw_circle(b.p,2.4,Color("fff1fa"))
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
	if rest>0: label(480,124,"Передышка   •   %d"%ceil(rest),18,GOLD,0.5)
	if note_time>0:
		rect(0,500,960,40,DARK)
		label(480,526,notice,16,note_color,0.5)
	if gear[1] and gear[2]: label(31,94,"ЛЕДЯНАЯ БУРЯ",14,CYAN)
	weapon_slots()

func draw_item_icon(i,p,dim):
	var a = 0.34 if dim else 1.0
	if i==0:
		var c = p+Vector2(0,2)
		var outline = Color(DARK,a)
		draw_arc(c,11,PI,TAU,24,outline,11.0)
		for side in [-1,1]:
			draw_line(c+Vector2(11*side,0),c+Vector2(11*side,15),outline,11.0)
		draw_arc(c,11,PI,TAU,24,Color("ff5964",a),7.0)
		for side in [-1,1]:
			draw_line(c+Vector2(11*side,0),c+Vector2(11*side,9),Color("f04e5c",a),7.0)
			draw_line(c+Vector2(11*side,6),c+Vector2(11*side,15),Color("d3dee8",a),7.0)
			draw_line(c+Vector2(11*side,12),c+Vector2(11*side,15),Color("8fa3b5",a),2.0)
		draw_arc(c,9,PI+0.35,PI+1.05,12,Color("ffc0c4",a),2.0)
	elif i==1:
		var tl = p+Vector2(-7,-15)
		var tr = p+Vector2(7,-15)
		var gl = p+Vector2(-15,-5)
		var gr = p+Vector2(15,-5)
		var ml = p+Vector2(-8,7)
		var mr = p+Vector2(8,7)
		var bt = p+Vector2(0,18)
		var c0 = p+Vector2(0,-5)
		draw_colored_polygon(PackedVector2Array([tl,tr,gr,mr,bt,ml,gl]),Color("1a9bdb",a))
		draw_colored_polygon(PackedVector2Array([gl,ml,bt,c0]),Color("42d1f5",a))
		draw_colored_polygon(PackedVector2Array([tl,tr,gr,gl]),Color("73e4ff",a))
		draw_colored_polygon(PackedVector2Array([tl,gl,c0]),Color("d0f8ff",a))
		var edge = Color("0b4e73",a)
		draw_polyline(PackedVector2Array([tl,tr,gr,mr,bt,ml,gl,tl]),edge,2.0)
		draw_line(gl,gr,edge,1.5)
		draw_line(c0,bt,Color("0e7dad",a),1.5)
	elif i==2:
		var dark = Color(DARK,a)
		draw_rect(Rect2(p.x-5,p.y-21,10,7),dark)
		draw_rect(Rect2(p.x-3,p.y-20,6,5),Color("b7c8d6",a))
		draw_rect(Rect2(p.x-16,p.y-15,32,31),dark)
		draw_rect(Rect2(p.x-14,p.y-13,28,6),Color("b7c8d6",a))
		draw_rect(Rect2(p.x-14,p.y+8,28,6),Color("b7c8d6",a))
		draw_rect(Rect2(p.x-12,p.y-13,24,1),Color("e8f1f7",a))
		draw_rect(Rect2(p.x-12,p.y+8,24,1),Color("e8f1f7",a))
		draw_rect(Rect2(p.x-14,p.y-7,28,15),Color("9a531c",a))
		for j in 4:
			draw_rect(Rect2(p.x-14,p.y-7+j*4,28,3),Color("ffc857",a))
		draw_rect(Rect2(p.x-11,p.y-7,2,15),Color("fff0b3",a))
	elif i==3:
		draw_rect(Rect2(p.x-4,p.y-22,8,6),Color(DARK,a))
		draw_rect(Rect2(p.x-2,p.y-21,4,5),Color(GOLD,a))
		draw_circle(p,18,Color(DARK,a))
		draw_circle(p,15.5,Color("f5b942",a))
		draw_circle(p,13.2,Color("fff1c4",a))
		draw_arc(p,14.3,0,TAU,36,Color("ffe08a",a),1.4)
		for ang in [0.0,PI/2.0,PI,PI*1.5]:
			var d = Vector2.RIGHT.rotated(ang)
			draw_line(p+d*10,p+d*12,Color("94733b",a),1.2)
		draw_line(p,p+Vector2(0,-8),Color("6b4a20",a),2.2)
		draw_line(p,p+Vector2(6,3),Color("6b4a20",a),2.2)
		draw_circle(p,1.8,Color("d94b5b",a))
	elif i==4:
		for t in 12:
			var ang = t*TAU/12.0
			var tip = p+Vector2(18,0).rotated(ang)
			var b1 = p+Vector2(14,0).rotated(ang-0.17)
			var b2 = p+Vector2(14,0).rotated(ang+0.17)
			draw_colored_polygon(PackedVector2Array([b1,tip,b2]),Color("e4eef6",a))
		draw_circle(p,15.5,Color("b6cadb",a))
		draw_circle(p,13.4,Color("9db4c7",a))
		draw_circle(p,11.2,Color("d7e4ee",a))
		draw_arc(p,8.0,0.35,1.85,10,Color("7f99ae",a),2.0)
		draw_arc(p,8.0,0.35+PI,1.85+PI,10,Color("7f99ae",a),2.0)
		draw_circle(p,4.6,Color("3b5064",a))
		draw_circle(p,2.0,Color(DARK,a))
	elif i==5:
		draw_arc(p+Vector2(0,-10),6,PI,TAU,14,Color(DARK,a),4.0)
		draw_rect(Rect2(p.x-16,p.y-11,32,25),Color(DARK,a))
		draw_rect(Rect2(p.x-14,p.y-9,28,21),Color("45c98a",a))
		draw_rect(Rect2(p.x-14,p.y-9,28,4),Color("7be3aa",a))
		draw_rect(Rect2(p.x-14,p.y+8,28,4),Color("2a9a6b",a))
		draw_rect(Rect2(p.x-3,p.y-6,6,15),Color(WHITE,a))
		draw_rect(Rect2(p.x-8,p.y-1,16,6),Color(WHITE,a))
	elif i==6:
		draw_circle(p,18,Color(DARK,a))
		draw_circle(p,16,Color("153d4d",a))
		draw_arc(p,16,0,TAU,36,Color(CYAN,a),1.8)
		for b in 4:
			var ang = b*PI/2.0+0.35
			var pts = [Vector2(2,-2),Vector2(9,-9),Vector2(15,-7),Vector2(14,1),Vector2(4,4)]
			var poly = PackedVector2Array()
			for v in pts: poly.append(p+v.rotated(ang))
			draw_colored_polygon(poly,Color("7aefea",a))
		draw_circle(p,4.8,Color(GOLD,a))
		draw_circle(p,2.0,Color(DARK,a))
	elif i==7:
		draw_line(p,p+Vector2(20,0),Color("ff6b9e",0.22*a),11.0)
		draw_line(p+Vector2(-1,0),p+Vector2(19,0),Color("ff5d8f",a),5.0)
		draw_line(p,p+Vector2(18,0),Color("fff1f6",a),1.8)
		draw_circle(p+Vector2(19,0),2.4,Color("ffd1e0",a))
		var e = p+Vector2(-9,0)
		draw_circle(e,12,Color(DARK,a))
		draw_circle(e,9.5,Color("6a45c9",a))
		draw_arc(e,7.6,0,TAU,24,Color("b79aff",a),1.5)
		draw_circle(e,4.8,Color(GOLD,a))
		draw_circle(e,2.4,Color("fff1c4",a))
		draw_circle(e+Vector2(-3.4,-3.4),1.3,Color("e4d6ff",a))

func draw_weapon_icon(id,p):
	var x=p.x
	var y=p.y
	if id==0:
		draw_colored_polygon(PackedVector2Array([Vector2(x-12,y-2),Vector2(x+2,y-2),Vector2(x-1,y+18),Vector2(x-16,y+18)]),DARK)
		draw_colored_polygon(PackedVector2Array([Vector2(x-10,y+1),Vector2(x-2,y+1),Vector2(x-4,y+15),Vector2(x-13,y+15)]),Color("d29a52"))
		draw_line(Vector2(x-11,y+6),Vector2(x-4,y+6),Color("8f5b27"),1.4)
		draw_line(Vector2(x-12,y+11),Vector2(x-4,y+11),Color("8f5b27"),1.4)
		draw_arc(Vector2(x-4,y+5),4.4,0,PI,10,DARK,1.8)
		draw_rect(Rect2(x-21,y-14,42,13),DARK)
		draw_rect(Rect2(x-20,y-13,39,10),Color("a9bfd2"))
		draw_rect(Rect2(x-18,y-12,28,2),Color("e6f0f7"))
		draw_rect(Rect2(x+15,y-13,4,10),Color("6f889f"))
		draw_rect(Rect2(x-15,y-2,29,6),DARK)
		draw_rect(Rect2(x-14,y-1,25,3),Color("61798f"))
		for i in 3:
			draw_line(Vector2(x-17+i*3,y-10),Vector2(x-17+i*3,y-5),Color("567189"),1.2)
	elif id==1:
		draw_colored_polygon(PackedVector2Array([Vector2(x-10,y-10),Vector2(x-17,y-10),Vector2(x-22,y-5),Vector2(x-26,y+8),Vector2(x-23,y+13),Vector2(x-15,y+13),Vector2(x-6,y+6),Vector2(x-4,y-4)]),DARK)
		draw_colored_polygon(PackedVector2Array([Vector2(x-11,y-7),Vector2(x-18,y-6),Vector2(x-22,y-2),Vector2(x-24,y+7),Vector2(x-21,y+10),Vector2(x-16,y+10),Vector2(x-8,y+4),Vector2(x-7,y-4)]),Color("b06a3c"))
		draw_line(Vector2(x-19,y-4),Vector2(x-22,y+6),Color("e0a467"),1.4)
		draw_rect(Rect2(x-12,y-10,18,18),DARK)
		draw_rect(Rect2(x-11,y-9,16,16),Color("5d7890"))
		draw_rect(Rect2(x-9,y-8,12,2),Color("9db6ca"))
		draw_rect(Rect2(x+3,y-10,23,8),DARK)
		draw_rect(Rect2(x+4,y-9,21,6),Color("a9bfd2"))
		draw_rect(Rect2(x+5,y-8,19,1),Color("e6f0f7"))
		draw_rect(Rect2(x+3,y-1,23,8),DARK)
		draw_rect(Rect2(x+4,y,21,6),Color("8da6bb"))
		draw_rect(Rect2(x+5,y+1,19,1),Color("d7e4ef"))
		draw_rect(Rect2(x+4,y+7,18,8),DARK)
		draw_rect(Rect2(x+5,y+8,16,6),Color("c68147"))
		draw_rect(Rect2(x+7,y+9,12,1),Color("f0bb80"))
		draw_rect(Rect2(x+22,y-8,3,5),Color("607a92"))
		draw_rect(Rect2(x+22,y+1,3,5),Color("607a92"))
	elif id==2:
		draw_colored_polygon(PackedVector2Array([Vector2(x-11,y-5),Vector2(x-24,y-2),Vector2(x-24,y+6),Vector2(x-11,y+6)]),DARK)
		draw_colored_polygon(PackedVector2Array([Vector2(x-12,y-3),Vector2(x-21,y-1),Vector2(x-21,y+4),Vector2(x-12,y+4)]),Color("56758c"))
		draw_line(Vector2(x-20,y),Vector2(x-13,y),Color("9fbccf"),1.2)
		draw_colored_polygon(PackedVector2Array([Vector2(x-3,y+2),Vector2(x+7,y+2),Vector2(x+12,y+8),Vector2(x+10,y+18),Vector2(x+3,y+18),Vector2(x+0,y+10),Vector2(x-4,y+8)]),DARK)
		draw_colored_polygon(PackedVector2Array([Vector2(x-1,y+4),Vector2(x+5,y+4),Vector2(x+9,y+9),Vector2(x+8,y+15),Vector2(x+5,y+15),Vector2(x+2,y+9),Vector2(x-1,y+8)]),Color("58cfd4"))
		draw_rect(Rect2(x-12,y+3,9,13),DARK)
		draw_rect(Rect2(x-10,y+4,5,10),Color("415c72"))
		draw_rect(Rect2(x-16,y-10,25,15),DARK)
		draw_rect(Rect2(x-15,y-9,23,13),Color("607e95"))
		draw_rect(Rect2(x-12,y-8,18,2),Color("a8c2d5"))
		draw_rect(Rect2(x+7,y-6,17,10),DARK)
		draw_rect(Rect2(x+8,y-5,15,8),Color("47677e"))
		draw_rect(Rect2(x+9,y-4,13,1),Color("7e9bb2"))
		draw_rect(Rect2(x+10,y-3,17,6),DARK)
		draw_rect(Rect2(x+11,y-2,16,4),Color("a9c1d4"))
		draw_rect(Rect2(x+23,y-5,4,10),DARK)
		draw_rect(Rect2(x+24,y-4,2,8),Color("7a95ab"))
		draw_rect(Rect2(x+1,y-14,8,4),DARK)
		draw_rect(Rect2(x+2,y-13,6,2),Color("7e9bb2"))
		draw_rect(Rect2(x+15,y-11,3,6),DARK)
		draw_arc(Vector2(x-5,y+8),4.2,0.15,PI-0.15,8,DARK,1.6)
	elif id==3:
		var violet=Color("c77dff")
		var core=Color("7de8ff")
		draw_colored_polygon(PackedVector2Array([Vector2(x-15,y-8),Vector2(x-24,y-4),Vector2(x-25,y+6),Vector2(x-12,y+9),Vector2(x-6,y+3),Vector2(x-7,y-6)]),DARK)
		draw_colored_polygon(PackedVector2Array([Vector2(x-15,y-5),Vector2(x-22,y-2),Vector2(x-22,y+4),Vector2(x-13,y+6),Vector2(x-8,y+2),Vector2(x-10,y-4)]),Color("6240b5"))
		draw_line(Vector2(x-21,y+3),Vector2(x-13,y+5),Color("9b78e8"),1.4)
		draw_rect(Rect2(x-9,y-11,34,8),DARK)
		draw_rect(Rect2(x-8,y-10,32,6),Color("a76bff"))
		draw_rect(Rect2(x-6,y-9,27,2),Color("ead6ff"))
		draw_rect(Rect2(x-9,y+3,34,8),DARK)
		draw_rect(Rect2(x-8,y+4,32,6),Color("8554e8"))
		draw_rect(Rect2(x-6,y+8,27,1),Color("ddc2ff"))
		draw_line(Vector2(x-7,y),Vector2(x+23,y),Color(core,0.22),9.0)
		draw_line(Vector2(x-7,y),Vector2(x+23,y),Color(core,0.95),3.0)
		draw_line(Vector2(x-6,y),Vector2(x+22,y),Color(WHITE,0.95),1.2)
		for off in [-1,8,17]:
			draw_rect(Rect2(x+off-1,y-5,3,10),DARK)
			draw_rect(Rect2(x+off,y-4,1,8),Color("e2cbff"))
		draw_circle(Vector2(x-14,y),7.0,DARK)
		draw_circle(Vector2(x-14,y),5.4,violet)
		draw_circle(Vector2(x-15.5,y-1),2.0,Color(WHITE))
		draw_circle(Vector2(x+24,y),2.4,Color(core))

func weapon_badge(r,level,c):
	var bx=r.position.x+r.size.x-34
	var by=r.position.y+r.size.y-19
	rect(bx,by,30,16,Color("09141f"))
	draw_rect(Rect2(bx,by,30,16),Color(c,0.8),false,1)
	label(bx+15,by+12,"+%d"%level,12,c,0.5)

func weapon_slots():
	var first=SLOT_ONE
	var fx=first.position.x
	var fy=first.position.y
	rect(fx+2,fy+3,60,60,Color(0,0,0,0.3))
	rect(fx,fy,60,60,Color("0d1c2a"))
	draw_rect(first,Color(RARITY_COMMON,0.9),false,2)
	rect(fx+2,fy+2,56,2,Color(RARITY_COMMON,0.45))
	draw_weapon_icon(hero,Vector2(fx+28,fy+24))
	weapon_badge(first,1,RARITY_COMMON)
	var second=SLOT_TWO
	var sx=second.position.x
	var sy=second.position.y
	if rail_level<=0:
		rect(sx,sy,60,60,Color(0.035,0.07,0.11,0.9))
		draw_rect(second,Color("294356"),false,2)
		var c=Vector2(sx+30,sy+30)
		draw_line(c+Vector2(-7,0),c+Vector2(7,0),Color("37566d"),2.0)
		draw_line(c+Vector2(0,-7),c+Vector2(0,7),Color("37566d"),2.0)
		return
	var raw=clamp(rail_pop/RAIL_POP_TIME,0.0,1.0)
	var t=1.0-raw
	var center=Vector2(sx+28,sy+24)
	if raw>0:
		glow(Vector2(sx+30,sy+30),52,RARITY_EPIC)
	rect(sx+2,sy+3,60,60,Color(0,0,0,0.3))
	rect(sx,sy,60,60,Color("17152e"))
	draw_rect(second,Color(RARITY_EPIC,0.78+0.22*raw),false,2)
	rect(sx+2,sy+2,56,2,Color("e2cbff",0.55+0.45*raw))
	if raw>0:
		var grow=min(1.0,t*3.2)
		var scale=0.35+0.65*grow+0.12*sin(PI*clamp((t-0.2)/0.8,0.0,1.0))
		draw_arc(Vector2(sx+30,sy+30),29.0+t*25.0,0,TAU,36,Color(RARITY_EPIC,raw*0.85),2.0)
		draw_set_transform(center,-0.38*(1.0-grow),Vector2(scale,scale))
		draw_weapon_icon(3,Vector2.ZERO)
		draw_set_transform(Vector2.ZERO)
	else:
		draw_weapon_icon(3,center)
	weapon_badge(second,rail_level,RARITY_EPIC)

func item_card(i,x,y,w,h,have):
	var tint = ITEM_COLORS[i]
	if have:
		rect(x+2,y+3,w,h,Color(0,0,0,0.22))
		rect(x,y,w,h,Color("132a3b"))
		draw_rect(Rect2(x,y,w,h),Color("2d566c"),false,1)
		rect(x,y,4,h,tint)
	else:
		rect(x,y,w,h,Color("0f1e2c"))
		draw_rect(Rect2(x,y,w,h),Color("1b3345"),false,1)
		rect(x,y,3,h,Color("213c4f"))
	var ix = x+14
	var iy = y+int((h-52)/2)
	rect(ix,iy,52,52,Color("0a1723") if have else Color("0c1a26"))
	draw_rect(Rect2(ix,iy,52,52),Color(tint,0.6) if have else Color("21394b"),false,1)
	draw_item_icon(i,Vector2(ix+26,iy+26),not have)
	var tx = x+78
	if have:
		label(tx,y+29,LOOT[i],19,WHITE,0)
		rect(x+w-62,y+13,48,24,Color("0c2230"))
		draw_rect(Rect2(x+w-62,y+13,48,24),Color(CYAN,0.6),false,1)
		label(x+w-38,y+31,"+%d"%gear[i],17,CYAN,0.5)
		label(tx,y+54,DESC[i],14,GREY,0)
	else:
		label(tx,y+29,LOOT[i],19,Color("587287"),0)
		label(x+w-16,y+28,"НЕ НАЙДЕН",12,Color("496478"),1)
		label(tx,y+54,DESC[i],14,Color("425b6f"),0)

func inventory():
	var px = 70.0
	var py = 36.0
	var pw = 820.0
	var ph = 468.0
	rect(0,0,960,540,Color(0.02,0.04,0.07,0.88))
	rect(px-6,py-6,pw+12,ph+12,Color(CYAN,0.035))
	rect(px-3,py-3,pw+6,ph+6,Color(CYAN,0.055))
	rect(px,py,pw,ph,Color("0b1825"))
	rect(px+2,py+2,pw-4,ph-4,Color("0e1d2b"))
	draw_rect(Rect2(px,py,pw,ph),Color("2b4d61"),false,2)
	rect(px,py,96,2,CYAN)
	rect(px+pw-96,py,96,2,CYAN)
	label(px+30,py+34,"СКЛАД  07   /   СНАРЯЖЕНИЕ",13,Color("7f9bb0"),0)
	label(px+28,py+77,"ИНВЕНТАРЬ",32,GOLD,0)
	label(px+pw-30,py+34,"T   /   ESC   —   ЗАКРЫТЬ",13,GREY,1)
	var found = owned_items()
	label(px+pw-30,py+75,"ПРЕДМЕТЫ   %d / 8"%found,16,CYAN,1)
	var pip_w = 11.0
	var pip_gap = 4.0
	var pips_x = px+pw-30-(8*pip_w+7*pip_gap)
	for i in 8:
		var lit = i<gear.size() and gear[i]>0
		rect(pips_x+i*(pip_w+pip_gap),py+83,pip_w,4,ITEM_COLORS[i] if lit else Color("203646"))
	rect(px+28,py+96,pw-56,1,Color("214052"))
	var cw = 375.0
	var ch = 77.0
	var start_x = px+28
	var start_y = py+108
	for i in LOOT.size():
		var x = start_x+(i%2)*(cw+14)
		var y = start_y+int(i/2.0)*(ch+6)
		item_card(i,x,y,cw,ch,i<gear.size() and gear[i]>0)
	rect(px+28,py+ph-32,pw-56,1,Color("214052"))
	label(px+30,py+ph-13,"Предметы выпадают из ящиков за монеты",13,GREY,0)
	label(px+pw-174,py+ph-13,"Q — ВЫЙТИ В МЕНЮ",13,CYAN,1)
	label(px+pw-30,py+ph-13,"СМЕНА НА ПАУЗЕ",13,GOLD,1)

func pause_button(r,text,c):
	var x = r.position.x
	var y = r.position.y
	var w = r.size.x
	var h = r.size.y
	rect(x+2,y+3,w,h,Color(0,0,0,0.28))
	rect(x,y,w,h,Color("112638"))
	draw_rect(r,Color(c,0.6),false,2)
	rect(x,y,4,h,c)
	label(x+w/2.0+2,y+h/2.0+7,text,19,c,0.5)

func wrap_text(s,max_width,size):
	var font=ThemeDB.fallback_font
	var lines=[]
	var line=""
	for word in s.split(" "):
		var candidate=word if line=="" else line+" "+word
		if line=="" or font.get_string_size(candidate,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x<=max_width:
			line=candidate
		else:
			lines.append(line)
			line=word
	if line!="": lines.append(line)
	return lines

func level_card(slot,item,chosen):
	var r=LEVEL_CARDS[slot]
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	var tint=ITEM_COLORS[item]
	var edge=0.9 if chosen else 0.4
	if chosen:
		rect(x-3,y-3,w+6,h+6,Color(tint,0.10))
		rect(x+3,y+5,w,h,Color(0,0,0,0.3))
		rect(x,y,w,h,Color("163044"))
		draw_rect(r,Color(tint,0.95),false,2)
		rect(x,y,w,4,tint)
	else:
		rect(x+2,y+3,w,h,Color(0,0,0,0.22))
		rect(x,y,w,h,Color("102333"))
		draw_rect(r,Color("285068"),false,1)
		rect(x,y,w,3,Color(tint,0.45))
	var bx=x+12
	var by=y+12
	rect(bx,by,30,26,Color("0a1825"))
	draw_rect(Rect2(bx,by,30,26),Color(tint,edge),false,1)
	label(bx+15,by+19,str(slot+1),16,tint if chosen else GREY,0.5)
	var cx=x+w/2.0
	var cy=y+58
	glow(Vector2(cx,cy),44 if chosen else 30,tint)
	rect(cx-34,cy-34,68,68,Color("091724"))
	draw_rect(Rect2(cx-34,cy-34,68,68),Color(tint,edge),false,1)
	draw_item_icon(item,Vector2(cx,cy),false)
	label(cx,y+128,LOOT[item],25,WHITE if chosen else Color("dbe7ef"),0.5)
	var old=gear[item]
	var preview="Новый предмет  →  +1" if old==0 else "Сейчас +%d  →  станет +%d"%[old,old+1]
	label(cx,y+153,preview,15,tint,0.5)
	var lines=wrap_text(DESC[item],w-24,12)
	for j in range(min(lines.size(),2)):
		label(cx,y+183+j*17,lines[j],12,Color("b7cbd9") if chosen else GREY,0.5)
	if chosen:
		rect(x+12,y+h-37,w-24,26,Color(tint,0.16))
		draw_rect(Rect2(x+12,y+h-37,w-24,26),Color(tint,0.75),false,1)
		label(cx,y+h-19,"ENTER  —  ВЗЯТЬ",14,tint,0.5)
	else:
		label(cx,y+h-19,"ВЗЯТЬ   [ %d ]"%(slot+1),13,Color("6f8ba1"),0.5)

func level_offer():
	rect(0,0,960,540,Color(0.02,0.04,0.07,0.9))
	glow(Vector2(480,92),215,GOLD)
	label(480,52,"СКЛАД  07   /   ПОВЫШЕНИЕ УРОВНЯ",13,Color("93afc2"),0.5)
	label(480,112,"НОВЫЙ УРОВЕНЬ  %d"%level,42,GOLD,0.5)
	label(480,147,"Выбери один предмет — он отправится в инвентарь",17,Color("c3d3de"),0.5)
	for slot in range(level_choices.size()):
		level_card(slot,level_choices[slot],slot==choice_cursor)
	label(480,463,"1 – 3   выбрать      •      ← →   двигать выбор      •      ENTER   взять",14,GREY,0.5)
	label(480,489,"или кликни мышкой по карточке      •      СМЕНА НА ПАУЗЕ",13,Color("7f9bb0"),0.5)

func hero_row(i):
	var r=HERO_ROWS[i]
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	var unlocked=hero_unlocked(i)
	var selected=i==hero
	var accent=HERO_COAT[i]
	if selected:
		rect(x+2,y+3,w,h,Color(0,0,0,0.28))
		rect(x,y,w,h,Color("183043"))
		draw_rect(r,Color(GOLD,0.8),false,1)
	else:
		rect(x,y,w,h,Color("112232"))
		draw_rect(r,Color("203b4f"),false,1)
	if unlocked:
		rect(x,y,4,h,Color(accent,0.95))
	else:
		rect(x,y,3,h,Color("355064"))
	if unlocked:
		label(x+16,y+19,HERO[i],19,accent.lightened(0.25),0)
		label(x+16,y+36,"Оружие: "+HERO_WEAPON[i],13,Color("b9cbd9"),0)
		label(x+w-14,y+19,"ОТКРЫТ",13,Color("7be3aa"),1)
		if i==1:
			label(x+w-14,y+36,"Убито: %d / %d"%[min(record,LOADER_KILLS),LOADER_KILLS],13,GREY,1)
		elif i==2:
			label(x+w-14,y+36,"Босс 10-й волны: 1 / 1",13,GREY,1)
		else:
			label(x+w-14,y+36,"Доступен сразу",13,GREY,1)
	else:
		label(x+16,y+19,HERO[i],19,Color("8299ab"),0)
		label(x+16,y+36,"Оружие: "+HERO_WEAPON[i],13,Color("587287"),0)
		if i==1:
			label(x+w-14,y+19,"Убить 150 мобов суммарно",13,Color("c3d3de"),1)
			label(x+w-14,y+36,"Убито: %d / %d"%[min(record,LOADER_KILLS),LOADER_KILLS],13,CYAN,1)
		else:
			label(x+w-14,y+19,"Победить босса 10-й волны",13,Color("c3d3de"),1)
			label(x+w-14,y+36,"Босс 10-й волны: 0 / 1",13,CYAN,1)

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
	for i in HERO.size():
		hero_row(i)
	var ready=hero_unlocked(hero)
	rect(58,434,395,44,GOLD if ready else GREY)
	label(255,464,"НАЧАТЬ СМЕНУ     [ ENTER ]" if ready else "ПЕРСОНАЖ ЗАКРЫТ",20,DARK,0.5)
	label(59,501,"WASD Ходьба   E Ящик   T Инвентарь   M Звук "+("−" if mute else "+"),15,GREY)
	label(59,524,"Убийств   %d     /     "%record+("Лазер открыт" if record>=50 else "Лазер за 50 убийств"),15,CYAN)

func _draw():
	if mode=="menu":
		menu()
		return
	warehouse()
	arena()
	if not level_choices.is_empty():
		level_offer()
		return
	if inventory_open:
		inventory()
		return
	if mode!="run":
		rect(0,0,960,540,Color(0.02,0.04,0.07,0.86))
		label(480,207,{"pause":"ПАУЗА","dead":"СМЕНА ПРОВАЛЕНА","won":"РАССВЕТ"}[mode],46,GOLD,0.5)
		label(480,256,"Волна %d     /     Убийств %d     /     Уровень %d"%[wave,kills,level],20,WHITE,0.5)
		if mode=="pause":
			label(480,302,"WASD   Движение     •     E   Купить лут     •     T   Инвентарь     •     M   Звук",16,GREY,0.5)
			pause_button(PAUSE_CONTINUE,"ESC   Продолжить",CYAN)
			pause_button(PAUSE_EXIT,"Q   В главное меню",GOLD)
		else:
			label(480,300,"Всего убийств   %d     /     Персонажей открыто   %d из 3"%[record,unlocked_heroes()],17,GREY,0.5)
			label(480,352,"R   Ещё раз        ENTER   Выбор героя",20,CYAN,0.5)
