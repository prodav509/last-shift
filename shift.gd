extends Node2D

var workshop=preload("res://workshop.gd").new()

const LOOT = ["Магнит","Кристалл","Катушка","Часы","Пила","Аптечка","Турбина","Лазер","Импульсный модуль","Щит"]
const DESC = ["Дальше притягивает монеты и опыт","Замедляет врагов в синем круге","Цепная молния бьёт несколько целей","Чаще атаки и появление врагов","Режет врагов вблизи","Золото лечит. От 85% ОЗ эффект вдвое слабее","Повышает скорость движения","Модуль рельсотрона: +5,58 урона за уровень","Модуль рельсотрона: короче перезарядка","+8 щита. Заряд в начале волны"]
const HERO = ["Охранник","Грузчик","Наёмник"]
const HERO_WEAPON = ["Пистолет","Дробовик","Автомат"]
const HERO_HP = [140,135,100]
const HERO_COAT = [Color("ffbe51"),Color("66e5e0"),Color("c79aff")]
const LOADER_KILLS = 150
const GOLD = Color("ffbe51")
const CYAN = Color("66e5e0")
const RED = Color("ff565d")
const WHITE = Color("edf4eb")
const DARK = Color("09121d")
const GREY = Color("9aafbd")
const ITEM_COLORS = [Color("ff6b6b"),Color("4fd8ff"),Color("ffad5c"),Color("ffe066"),Color("c6d8e6"),Color("6fe0a0"),Color("66e5e0"),Color("ff6fa5"),Color("a78bfa"),Color("58caff")]
const WEAPON_ROWS = [
	[
		"..000000000000000..",
		"..011111111111110..",
		"..011112222254410..",
		"..022222222222220..",
		"..000000000000000..",
		"....04544022220....",
		"....04546033320....",
		"....0454600000.....",
		"...045460.0..0.....",
		"...045460..00......",
		"..045460...........",
	],
	[
		"........00000000000",
		".....00000111111120",
		".....02220000000000",
		".000003440000000000",
		"0455403330222222230",
		"0454403330000000000",
		"044540000555555550.",
		".04546..0444444440.",
		".04456..0646464640.",
		"..0000..0000000000.",
		"...................",
	],
	[
		"...................",
		"......02220..000...",
		"....000000000020...",
		"00000221122220...00",
		"0222032222233011220",
		"0344033333333022230",
		"02330333333330...00",
		"03330000000005440..",
		"00000330454400000..",
		"....3300054460.....",
		"....330.005460.....",
	],
	[
		"...................",
		".....00000000000000",
		"0000002111112222223",
		"0633600000000000000",
		"245664414441444141.",
		"214.65515551555151.",
		"0666600000000000000",
		"0622603222223333332",
		"0000000000000000000",
		"...................",
		"...................",
	],
	["....0000000000.....","...02222222222000..","..0311111111333310.","0031444444445555100","0224545454545555510","0031444444445555100","..0333333333333310.","...02020022000000..","...0200.00.........","...00.............."],
]
# Отдельные модели для рук. Точка крепления находится на рукояти.
const HAND_ART=[
	["..00000000.","..01111410.","..02222220.","..0300000..","..0400.....",".060.......",".00........"],
	["....00000000000","...021111111120","000033333333330","05543004444400.","0460000666660..","00.030000000...","...00.........."],
	[".....0000......","....02120.000..","000001110002000","023322222311130","030033333000000","00.0300440.....","...00..060.....","........00....."],
	["....0000000000000","00002111112222220","03663000000000000","03334455545554550","00333000000000000","..030122222222220","..00.000000000000"],
	["...00000000...","..02111222200.","00334444443300","02345555554410","00334444443300","..0302222220..","..00.000000..."]
]
const HAND_GRIP=[Vector2(3.5,4.5),Vector2(4,4.5),Vector2(4,5),Vector2(3.5,4.5),Vector2(3.5,4.5)]
const WEAPON_PALETTES = [
	[Color("09121d"),Color("d7e3ee"),Color("93aec4"),Color("4f6b82"),Color("ffbe51"),Color("ffe3a1"),Color("a86b2d")],
	[Color("09121d"),Color("d7e3ee"),Color("90a7b8"),Color("536b7e"),Color("c47a3d"),Color("f0b06d"),Color("7d4827")],
	[Color("09121d"),Color("d7e3ee"),Color("8aa6bc"),Color("405a70"),Color("66e5e0"),Color("c6fbf7"),Color("2b8d9a")],
	[Color("09121d"),Color("ead6ff"),Color("a76bff"),Color("5c3ca6"),Color("c77dff"),Color("7de8ff"),Color("2d1f58")],
	[DARK,Color("c4eaff"),Color("6087ba"),Color("253870"),Color("2575ff"),Color("49faff")],
]
const WORLD_W = 1440.0
const WORLD_H = 840.0
const ZOOM=0.875
const VIEW_W = 960.0/ZOOM
const VIEW_H = 540.0/ZOOM
const HERO_IDLE = [
	"...00000...",
	"..0112110..",
	".011121110.",
	".022222220.",
	"..0444330..",
	"..0333300..",
	".001550100.",
	"01101210110",
	"03102220330",
	".000330000.",
	"..0300030..",
	".000...000.",
]
const HURT_PALETTE = [DARK,Color("fff1f1"),Color("ffd6d6"),Color("d9535b"),Color("ffb0b0"),Color("ffe4d6")]
const BOXES = [
	Vector2(180,175),Vector2(530,210),Vector2(895,180),Vector2(1240,160),
	Vector2(235,390),Vector2(545,420),Vector2(910,425),Vector2(1190,460),
	Vector2(160,660),Vector2(475,625),Vector2(830,660),Vector2(1250,690),
]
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
const PLASMA_RANGE = 335.0
const PISTOL_RANGE = 280.0
const PISTOL_CD = 0.36
const SHOTGUN_RANGE = 205.0
const SHOTGUN_ARC = 0.58
const SHOTGUN_TARGETS = 4
const SHOTGUN_CD = 0.72
const RIFLE_RANGE = 310.0
const RIFLE_CD = 0.15
const RIFLE_SHOT_SPEED = 560.0
const RIFLE_SHOT_LIFE = 0.8
const RIFLE_BASE_DAMAGE = 4.4
const RIFLE_LEVEL_DAMAGE = 0.55
const SHOT_HIT_RADIUS = [14.0,12.0,17.0,26.0,28.0]
const RAIL_RANGE = 440.0
const RAIL_WIDTH = 20.0
const RAIL_CD = 1.05
const RAIL_DROP_RATE = 0.03
const RAIL_POP_TIME = 0.75
const RAIL_LASER_BONUS = 6.0
const IMPULSE_BOOST = 0.09
const SHIELD=9
const SHIELD_UNIT=8
const STANDARD_POOL=[0,1,2,3,4,5,6,SHIELD]
var shield=0.0
const MAX_WAVES = 20
const BOSS_WAVES = [5,10,15,20]
const LATE_COUNT_PER_WAVE = 2
const LATE_HEALTH_COEF = 0.15
const LATE_SPEED_PER_WAVE = 14.0
const SPAWN_BASE_FLOOR = 0.12
const SPAWN_FLOOR = 0.10
const BRUTE_FIRST = 3.2
const BRUTE_WINDUP = 1.25
const BRUTE_RADIUS = 92.0
const BRUTE_DAMAGE = 24
const BRUTE_COOLDOWN = 5.0
const PICKUP_HEAL = 0.095
const PICKUP_HEAL_BONUS = 0.12
const LEVEL_HEAL = 8
var mode = "menu"
var hero = 0
var record = 0
var boss10 = false
var profile = ConfigFile.new()
var save_path = "user://shift.cfg"
var clock = 0.0
var cam = Vector2.ZERO
var pos = Vector2(WORLD_W/2.0,WORLD_H/2.0)
var face = Vector2.RIGHT
var facing = Vector2.DOWN
var aim_time=0.0
var upper_facing=Vector2.DOWN
var gun_dir=Vector2.RIGHT.rotated(0.2)
var relaxed=1.0
var shoulder=1.0
var hand_offset=Vector2(-5,7)
var mobs = []
var drops = []
const MAGNET_STEP=16
const MAGNET_PULL=10
const XP_BLUE=Color("359bff")
var effects = []
var boxes = []
var gear = []
var hp = 140.0
var cap = 140
var wave = 1
var coins = 0
var kills = 0
var level = 1
var xp = 0.0
var left = 0
var spawn_cd = 0.0
var gun:
	get: return cooldown[weapons[0]]
	set(value): cooldown[weapons[0]]=value
var zap = 0.0
var saw = 0.0
var safe = 0.0
var rest = 0.0
var notice = ""
var note_time = 0.0
var note_color = WHITE
var loot_feed = []
var loot_current = {}
var loot_elapsed = 0.0
var sounds = []
var mute = false
var test_mode = false
var inventory_open = false
var level_choices = []
var choice_cursor = 0
var pending_choices = 0
var bullets = []
var rail_level = 0
var rail_cd:
	get: return cooldown[3]
	set(value): cooldown[3]=value
var rail_pop = 0.0
var rail_show = 0.0
var beams = []
var shots = []
var bursts = []
var attack_kick = 0.0
var hurt_anim = 0.0
var moving = false
var walk_phase = 0.0

const WEAPONS=["Пистолет","Дробовик","Автомат","Рельсотрон","Плазменная пушка"]
const BLUE=Color("50acff")
const PLASMA_DROP_RATE=0.08
const BOSS_NAMES={5:"НАДЗИРАТЕЛЬ",10:"ТАРАН",15:"ПРИЗЫВАТЕЛЬ",20:"ЯДРО СКЛАДА"}
const BOSS_HEALTH_BUFF={5:1.38,10:1.33,15:1.43,20:1.38}
const BOSS_DAMAGE_BUFF={5:1.15,10:1.16,15:1.18,20:1.20}
const BOSS_ENERGY_DAMAGE=10.0
const LOOT_CARD_X=150.0
const LOOT_CARD_Y=128.0
const LOOT_CARD_W=660.0
const LOOT_CARD_H=58.0
const LOOT_SHOW_TIME=3.0
const LOOT_FADE_IN=0.24
const LOOT_FADE_OUT=0.42
const XP_WAVE_STEP=0.02
const XP_BASE=[0.75,0.80,1.60,8.00,3.00]
const CHOICE_WEAPON=10
const BONUS_POOLS=[
	["pull","extra"],["frost","ice_damage","ice_crit","slow"],
	["volt","reach","links"],["haste","amplify"],
	["teeth","saw_crit","spin","blade"],["heal","capacity","recovery"],
	["stride","sprint"],["laser","rail_speed","rail_crit"],["cycle","pierce"],["plating","recharge"]
]
const BONUS_LABELS={
	"pull":"+10 к радиусу подбора","extra":"+10% монет и опыта",
	"frost":"+12 к радиусу льда","ice_damage":"+8 урона льдом","ice_crit":"+5 п. п. крита льда","slow":"+4 п. п. замедления",
	"volt":"+8 урона молнии","reach":"+25 к дальности цепи","links":"+1 цель молнии",
	"haste":"+8% к темпу атак","amplify":"+2% темпа за каждые часы",
	"teeth":"+8 урона пил","saw_crit":"+5 п. п. крита пил","spin":"+15% к вращению","blade":"+1 пила",
	"heal":"+0,12 ОЗ за золото","capacity":"+12 к запасу ОЗ","recovery":"+6 ОЗ при повышении",
	"stride":"+9 к скорости","sprint":"+15% скорости после удара",
	"laser":"+9,3 урона лучом","rail_speed":"+12% к темпу луча","rail_crit":"+5 п. п. крита луча",
	"plating":"+3 к прочности щита","recharge":"+2 щита за 20 убийств",
	"cycle":"+15% к темпу рельсотрона","pierce":"+1 пробитая цель"
}
var upgrades=0
var perks={}
var offers=[]
var opened=0
var resources=0
var weapons=[0,-1]
var ranks=[]
var cooldown=[0.0,0.0,0.0,0.0,0.0]
var pending_weapon=-1
var held_id=0
var saw_angle=0.0
var ice_cd=0.0
var gait=0.0
var anim_time=0.0
var kick_length=0.1

func bonus(key):
	return perks.get(key,0)

func roll_bonus(item):
	var pool=BONUS_POOLS[item].duplicate()
	if bonus("blade")>=3: pool.erase("blade")
	if bonus("slow")>=10: pool.erase("slow")
	for key in ["saw_crit","ice_crit","rail_crit"]:
		if bonus(key)>=20: pool.erase(key)
	pool.shuffle()
	return pool.slice(0,2 if randf()<0.20 else 1)

func crit(key):
	return 2 if bonus(key)>0 and randf()<0.05*bonus(key) else 1

const ITEM_ART = ["magnet","crystal","coil","clock","saw","medkit","turbine","laser","impulse","shield"]
var icons=[]
var cargo_art: Texture2D

func art_texture(key):
	var path="res://art/"+key+".svg"
	if not FileAccess.file_exists(path):
		return load(path)
	# В исходниках SVG доступен и без кэша импорта. В сборке используется текстура Godot.
	var img=Image.new()
	var result=img.load_svg_from_string(FileAccess.get_file_as_string(path))
	assert(result==OK, "Ошибка загрузки SVG")
	return ImageTexture.create_from_image(img)

func _ready():
	for key in ITEM_ART: icons.append(art_texture(key))
	cargo_art=art_texture("cargo")
	profile.load(save_path)
	workshop.read_profile(profile)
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
	workshop.begin_run()
	inventory_open = false
	bullets.clear()
	beams.clear()
	shots.clear()
	bursts.clear()
	attack_kick = 0.0
	hurt_anim = 0.0
	moving = false
	walk_phase = 0.0
	level_choices.clear()
	choice_cursor = 0
	pending_choices = 0
	loot_feed.clear()
	loot_current = {}
	loot_elapsed = 0.0
	rail_level = 0
	rail_cd = 0.0
	rail_pop = 0.0
	rail_show = 0.0
	pos = Vector2(WORLD_W/2.0,WORLD_H/2.0)
	face = Vector2.RIGHT
	facing=Vector2.DOWN
	upper_facing=facing
	gun_dir=Vector2.RIGHT.rotated(0.2)
	relaxed=1.0
	shoulder=1.0
	hand_offset=Vector2(-5,7)
	aim_time=0.0
	update_camera()
	mobs.clear()
	drops.clear()
	effects.clear()
	gear = [0,0,0,0,0,0,0,0,0,0]
	shield=0.0
	cap = HERO_HP[hero]
	hp = cap
	kills = 0
	coins = 7.0
	opened=0
	resources=0
	weapons=[hero,-1]
	ranks=[0,0,0,0,0]
	ranks[hero]=1
	cooldown=[0.0,0.0,0.0,0.0,0.0]
	pending_weapon=-1
	held_id=hero
	perks.clear()
	upgrades=0
	offers.clear()
	ice_cd=0.0
	saw_angle=0.0
	gait=0.0
	anim_time=0.0
	level = 1
	xp = 0
	wave = 1
	gun = 0
	zap = 0
	saw = 0
	safe = 0
	rest = 0
	begin_wave()

func wave_enemy_count():
	return 8+wave*3+max(0,wave-10)*LATE_COUNT_PER_WAVE

func wave_health_scale(w):
	var late=max(0,w-10)
	return (1.0+0.22*(w-1)+LATE_HEALTH_COEF*late*late)*(1+0.005*(w-1))

func wave_speed_bonus(w):
	return w*4.0+max(0,w-10)*LATE_SPEED_PER_WAVE

func wave_spawn_delay():
	var base=max(SPAWN_BASE_FLOOR,0.9-wave*0.059)
	return max(SPAWN_FLOOR,base/(1.0+0.16*gear[3]))

func brute_chance():
	if wave<11: return 0.0
	return min(0.24,0.06+0.02*(wave-11))

func xp_wave_scale(w):
	return 1.0+XP_WAVE_STEP*(w-1)

func enemy_xp(kind,w=0):
	if w<=0: w=wave
	return XP_BASE[kind]*xp_wave_scale(w)

func xp_need():
	return level+6

func update_camera():
	cam=Vector2(clamp(pos.x-VIEW_W/2.0,0.0,WORLD_W-VIEW_W),clamp(pos.y-VIEW_H/2.0,0.0,WORLD_H-VIEW_H))

func shield_max():
	return gear[SHIELD]*SHIELD_UNIT+bonus("plating")*3

func begin_wave():
	shield=shield_max()
	left = wave_enemy_count()
	spawn_cd = 0
	boxes = BOXES.duplicate()
	boxes.shuffle()
	boxes.resize(4)
	if wave in BOSS_WAVES: spawn(3)
	notify("ВОЛНА %02d   /   %d"%[wave,MAX_WAVES] + ("    •    "+BOSS_NAMES[wave] if wave in BOSS_WAVES else ""),GOLD)

func notify(s,c):
	notice = s
	note_color = c
	note_time = 2.2

func num(value,decimals=2):
	var s=String.num(value,decimals).replace(".",",")
	if s.contains(","):
		while s.ends_with("0"): s=s.left(s.length()-1)
		if s.ends_with(","): s=s.left(s.length()-1)
	return s

func loot_item_bonus(item,rank):
	match item:
		0: return "+%d к радиусу подбора   •   Всего %d"%[pickup_radius()-pickup_radius(rank),pickup_radius()]
		1: return "+%d к радиусу замедления   •   +%s к урону льда"%[13*rank,num(3.75*rank)]
		2: return "+%s к урону молнии   •   +%d к числу целей"%[num(4.7*rank),rank]
		3: return "+%s%% к темпу атак   •   +%d%% к темпу появления врагов"%[num((0.11+0.02*bonus("amplify"))*rank*100.0,1),16*rank]
		4: return "+%s к урону пилы"%num(5.6*rank)
		5: return "+%s ОЗ за золото • от 85%% ОЗ вдвое меньше"%num(PICKUP_HEAL*rank*(1.0-0.065*threat()),3)
		6: return "+%d к скорости передвижения"%[10*rank]
		SHIELD: return "+%d щита   •   Полная зарядка в начале волны"%(SHIELD_UNIT*rank)
		7: return "+%s к урону рельсотрона"%num(RAIL_LASER_BONUS*rank*0.93)
		_:
			var before=max(0,gear[8]-rank)
			var gain=((1.0+IMPULSE_BOOST*gear[8])/(1.0+IMPULSE_BOOST*before)-1.0)*100.0
			return "+%s%% к темпу рельсотрона"%num(gain,1)

func weapon_loot_bonus(id,old_rank,new_rank,is_new):
	if is_new:
		var interval=weapon_interval(id,attack_pace())
		return "Урон %s   •   Интервал %s с   •   Дальность %d"%[num(weapon_damage(id,new_rank),1),num(interval,2),[280,205,310,440,335][id]]
	var gain=weapon_damage(id,new_rank)-weapon_damage(id,old_rank)
	var text="Урон +%s за выстрел   •   Уровень оружия %d → %d"%[num(gain,2),old_rank,new_rank]
	if id==3: text+="   •   +1 цель луча"
	return text

func enqueue_loot(entry):
	loot_feed.append(entry)
	if loot_current.is_empty(): next_loot()

func next_loot():
	if loot_current.is_empty() and not loot_feed.is_empty():
		loot_current=loot_feed.pop_front()
		loot_elapsed=0.0

func update_loot(dt):
	if loot_current.is_empty():
		next_loot()
		return
	if loot_card_rect()==null: return
	loot_elapsed+=dt
	if loot_elapsed>=LOOT_SHOW_TIME:
		loot_current={}
		loot_elapsed=0.0
		next_loot()

func loot_alpha():
	if loot_current.is_empty(): return 0.0
	if loot_elapsed<LOOT_FADE_IN: return clampf(loot_elapsed/LOOT_FADE_IN,0.0,1.0)
	if loot_elapsed>LOOT_SHOW_TIME-LOOT_FADE_OUT: return clampf((LOOT_SHOW_TIME-loot_elapsed)/LOOT_FADE_OUT,0.0,1.0)
	return 1.0

func finish(win):
	pending_weapon=-1
	mode = "won" if win else "dead"
	inventory_open = false
	bullets.clear()
	beams.clear()
	shots.clear()
	bursts.clear()
	attack_kick = 0.0
	hurt_anim = 0.0
	moving = false
	rail_pop = 0.0
	rail_show = 0.0
	level_choices.clear()
	pending_choices = 0
	loot_feed.clear()
	loot_current = {}
	loot_elapsed = 0.0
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
	shots.clear()
	bursts.clear()
	attack_kick = 0.0
	hurt_anim = 0.0
	moving = false
	level_choices.clear()
	choice_cursor = 0
	pending_choices = 0
	loot_feed.clear()
	loot_current = {}
	loot_elapsed = 0.0
	rail_pop = 0.0
	rail_show = 0.0

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="run" and level_choices.is_empty(): mode="pause"

func open_workshop():
	workshop.gun=hero
	workshop.cursor=0
	mode="workshop"

func _input(e):
	if mode=="workshop":
		workshop.input(self,e)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		var k = e.physical_keycode
		if k==KEY_M: mute = not mute
		if pending_weapon>=0:
			if k in [KEY_1,KEY_KP_1]: resolve_weapon(0)
			elif k in [KEY_2,KEY_KP_2]: resolve_weapon(1)
			elif k in [KEY_ESCAPE,KEY_3,KEY_KP_3]: resolve_weapon(2)
			return
		if mode=="menu":
			if k==KEY_U: open_workshop()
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
		if pending_weapon>=0:
			for i in 3:
				if LEVEL_CARDS[i].has_point(e.position): resolve_weapon(i)
			return
		if mode=="menu":
			if workshop.BUTTON.has_point(e.position):
				open_workshop()
				return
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
	return 7+8*opened

func money(value):
	return ("%d" % int(value)) if is_equal_approx(value,round(value)) else ("%.2f"%value).replace(".",",")

func nearby():
	for p in boxes:
		if pos.distance_to(p)<49: return p
	return null

func weapon_color(id):
	return RARITY_EPIC if id==3 else (BLUE if id==4 else RARITY_COMMON)

func box_weapon(roll):
	if roll<RAIL_DROP_RATE: return 3
	if roll<RAIL_DROP_RATE+PLASMA_DROP_RATE: return 4
	if roll<0.20: return hero
	return -1

func weapon_allowed(id):
	return id==hero or id in [3,4]

func offer_weapon(id):
	if not weapon_allowed(id): return
	pending_weapon=id
	if not weapons.has(id) and weapons.has(-1): resolve_weapon(weapons.find(-1))

func resolve_weapon(slot):
	var id=pending_weapon
	if not weapon_allowed(id):
		pending_weapon=-1
		return
	var duplicate=weapons.has(id)
	if slot==2:
		pending_weapon=-1
		notify("Оружие отклонено",GREY)
		if pending_choices>0: open_level_choice()
		return
	if duplicate and slot!=weapons.find(id): return
	pending_weapon=-1
	var old_rank=ranks[id]
	weapons[slot]=id
	ranks[id]=max(1,ranks[id]+int(duplicate))
	cooldown[id]=0.0
	rail_level=ranks[3] if weapons.has(3) else 0
	if id==3:
		rail_cd=0
		rail_pop=RAIL_POP_TIME
	held_id=id
	attack_kick=0.0
	var new_rank=ranks[id]
	enqueue_loot({
		"type":"weapon","id":id,"name":WEAPONS[id],"color":weapon_color(id),
		"rarity":["ОБЫЧНЫЙ","ОБЫЧНЫЙ","ОБЫЧНЫЙ","ЭПИЧЕСКИЙ","РЕДКАЯ"][id],
		"badge":("Ур. %d"%new_rank) if not duplicate else ("Ур. %d → %d"%[old_rank,new_rank]),
		"bonus":weapon_loot_bonus(id,old_rank,new_rank,not duplicate),
	})
	sound(4)
	if pending_choices>0: open_level_choice()

func buy():
	if pending_weapon>=0 or not level_choices.is_empty(): return
	var p = nearby()
	if p==null: return
	var cost=price()
	if coins<cost:
		notify("Не хватает монет",RED)
		return
	boxes.erase(p)
	coins-=cost
	opened+=1
	workshop.box_reward(self)
	var id=box_weapon(randf())
	if id>=0:
		offer_weapon(id)

		return
	var roll = randf()
	var rank = 3 if roll<0.08 else (2 if roll<0.36 else 1)
	var item = item_pool().pick_random()
	gear[item]+=rank
	if item==SHIELD: shield+=SHIELD_UNIT*rank
	enqueue_loot({
		"type":"item","id":item,"name":LOOT[item],"color":[WHITE,WHITE,CYAN,Color("d89aff")][rank],
		"rarity":["","ОБЫЧНЫЙ","РЕДКИЙ","ЭПИЧЕСКИЙ"][rank],"badge":"+%d"%rank,
		"bonus":loot_item_bonus(item,rank),
	})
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

func item_pool():
	return range(LOOT.size()) if rail_level>0 else STANDARD_POOL.duplicate()

func roll_choices(force_roll=-1.0):
	var roll=force_roll if force_roll>=0.0 else randf()
	var weapon=-1
	if roll<0.01: weapon=3
	elif roll<0.04: weapon=4
	var pool = item_pool()
	pool.shuffle()
	var choices=pool.slice(0,3)
	if weapon>=0:
		choices[randi()%3]=CHOICE_WEAPON+weapon
	return choices

func open_level_choice():
	if pending_choices<=0 or not level_choices.is_empty(): return
	pending_choices-=1
	level_choices=roll_choices()
	offers.clear()
	for item in level_choices: offers.append([] if item>=CHOICE_WEAPON else roll_bonus(item))
	choice_cursor=0
	sound(3)

func choose_item(i):
	if level_choices.is_empty() or i<0 or i>=level_choices.size(): return
	var choice=level_choices[i]
	if choice>=CHOICE_WEAPON:
		level_choices.clear()
		choice_cursor=0
		upgrades+=1
		var id=choice-CHOICE_WEAPON
		offer_weapon(id)
		if pending_weapon==id and weapons.has(id): resolve_weapon(weapons.find(id))
		return
	var item=choice
	gear[item]+=1
	if item==SHIELD: shield+=SHIELD_UNIT
	upgrades+=1
	for key in offers[i]:
		perks[key]=bonus(key)+1
		if key=="plating": shield+=3
		if key=="capacity":
			cap+=12
			hp+=12
	level_choices.clear()
	choice_cursor=0
	sound(4)
	if pending_choices>0:
		open_level_choice()
	else:
		notify("Уровень %d   •   %s +1"%[level,LOOT[item]],CYAN)

func spawn(kind):
	var p = Vector2(randf_range(24,WORLD_W-24),[75,WORLD_H-70].pick_random())
	if randf()<0.5: p = Vector2([24,WORLD_W-24].pick_random(),randf_range(75,WORLD_H-70))
	if p.distance_to(pos)<240: p=Vector2(WORLD_W,WORLD_H)-p
	var life = [17,12,52,410,150][kind]*wave_health_scale(wave)
	if kind==3: life*={5:1.55,10:1.65,15:1.60,20:1.55}.get(wave,1.5)*BOSS_HEALTH_BUFF.get(wave,1.0)
	var delay = SHOOT_FIRST if kind==2 else (BRUTE_FIRST if kind==4 else (2.25 if kind==3 else 2.5))
	mobs.append({"p":p,"kind":kind,"life":life,"max":life,"flash":0.0,"cd":delay,"aim":p,"stride":0.0,"lift":0.0,"phase":1,"pattern":0,"attack":"","dash":false})

func boss_damage(base):
	return round(base*float(BOSS_DAMAGE_BUFF.get(wave,1.0))*10.0)/10.0

func energy_wave(m):
	var count=18 if m.phase==2 else 12
	for i in count:
		var dir=Vector2.RIGHT.rotated(TAU*i/count+m.pattern*0.27)
		bullets.append({"p":m.p,"v":dir*(220 if m.phase==2 else 160),"life":6.0,"energy":true,"damage":boss_damage(BOSS_ENERGY_DAMAGE)})

func fan_dirs(m):
	var dirs=[]
	for i in range(-3,4):
		dirs.append(Vector2.RIGHT.rotated(m.p.angle_to_point(m.aim)+i*0.21))
	return dirs

func attack_zones(m):
	var p=m.aim
	if m.attack=="lanes":
		var tracks=[]
		for k in [-1,0,1]:
			var center=p+Vector2(k*110,0)
			tracks.append(Rect2(center-Vector2(22,300),Vector2(44,600)))
		return tracks
	if m.attack=="cross":
		return [Rect2(p-Vector2(185,23),Vector2(370,46)),Rect2(p-Vector2(23,185),Vector2(46,370))]
	var zones=[]
	for offset in [Vector2.ZERO,Vector2(115,0),Vector2(-115,0),Vector2(0,115),Vector2(0,-115)]:
		zones.append(Rect2(p+offset-Vector2(48,48),Vector2(96,96)))
	return zones

const SWEEP_RADIUS=112
const SWEEP_DELAY=0.65
func boss_tick(m,dt,v):
	if wave==20 and m.phase==1 and m.life<=m.max*0.5:
		m.phase=2
		m.pattern=0
		m.cd=1.1
		m.attack=""
		m.dash=false
		notify("ФАЗА II   •   Перегрузка ядра",RED)
	if m.dash:
		var origin=m.p
		m.p=m.p.move_toward(m.aim,dt*(860 if m.phase==2 else 680))
		if Geometry2D.get_closest_point_to_segment(pos,origin,m.p).distance_to(pos)<34: hurt(boss_damage(32))
		if m.p==m.aim: m.dash=false
		return
	if wave==5 and m.attack=="" and m.cd>0.95 and not m.get("swept",false) and pos.distance_to(m.p)<100:
		m.attack="sweep"
		m.aim=m.p
		m.cd=SWEEP_DELAY
	m.cd-=dt
	if m.cd>0.95:
		m.p=m.p.move_toward(pos,dt*min(v,245))
		return
	if m.attack=="":
		var sequence={5:["slam","cross"],10:["dash","fan","lanes"],15:["summon","pulse","mines","ring"],20:["slam","fan","cross","spiral","pulse"]}.get(wave,["slam"])
		if m.phase==2: sequence=["dash","summon","mines","spiral","fan","cross","pulse"]
		m.attack=sequence[m.pattern%sequence.size()]
		if m.attack=="summon" and m.pattern>=6: m.attack="pulse"
		m.aim=pos
		if m.attack=="ring": m.aim=pos+pos.direction_to(m.p)*110
		if m.attack=="dash":
			var dir=m.p.direction_to(pos)
			if dir==Vector2.ZERO: dir=Vector2.RIGHT
			m.aim=(m.p+dir*min(720,m.p.distance_to(pos)+50)).clamp(Vector2(30,80),Vector2(WORLD_W-30,WORLD_H-75))
	if m.cd>0:
		if m.attack not in ["dash","fan","sweep","spiral","lanes"]: m.p=m.p.move_toward(pos,dt*v*0.65)
		return
	match m.attack:
		"ring":
			var d=pos.distance_to(m.aim)
			if d>=64 and d<=165: hurt(boss_damage(26))
			bursts.append({"p":m.aim,"ring":true,"t":0.32,"max":0.32})
		"spiral":
			for dir in spiral_dirs(m):
				bullets.append({"p":m.p,"v":dir*190,"turn":0.85,"life":3.0,"energy":true,"damage":boss_damage(14)})
		"sweep":
			if pos.distance_to(m.p)<SWEEP_RADIUS: hurt(boss_damage(25))
			bursts.append({"p":m.p,"r":SWEEP_RADIUS,"t":0.32,"max":0.32})
		"slam":
			if pos.distance_to(m.aim)<70: hurt(boss_damage(28))
			effects.append([m.aim,m.aim,RED,0.3])
		"cross","mines","lanes":
			for zone in attack_zones(m):
				bursts.append({"p":zone.get_center(),"r":zone.size.x/2,"t":0.26,"max":0.26,"zone":zone,"cross":m.attack in ["cross","lanes"]})
				var inside=zone.has_point(pos) if m.attack in ["cross","lanes"] else zone.get_center().distance_to(pos)<zone.size.x/2
				if inside: hurt(boss_damage(29))
		"fan":
			for dir in fan_dirs(m):
				bullets.append({"p":m.p,"v":dir*260,"life":4.0,"energy":true,"damage":boss_damage(BOSS_ENERGY_DAMAGE)})
		"dash": m.dash=true
		"summon":
			for i in 3: spawn(1 if i<2 else 2)
			energy_wave(m)
		"pulse": energy_wave(m)
	if m.phase==2 and m.attack=="dash": energy_wave(m)
	m.swept=m.attack=="sweep"
	if not m.swept: m.pattern+=1
	m.attack=""
	m.cd=1.65 if m.phase==2 else 2.28

func hit(m,damage):
	m.life-=damage
	m.flash=0.09
	if m.kind==3 and wave==20 and m.phase==1 and m.life<=m.max*0.5:
		m.life=m.max*0.5
	if m.life<=0:
		mobs.erase(m)
		kills+=1
		if kills%20==0 and bonus("recharge"): shield=min(shield_max(),shield+2*bonus("recharge"))
		workshop.killed(self,m)
		if m.kind==3 and wave==10: unlock_mercenary()
		var center=m.p.clamp(Vector2(36,85),Vector2(WORLD_W-36,WORLD_H-86))
		drops.append([center+Vector2(-10,0),[1,1,2,8,4][m.kind],0.0])
		drops.append([center+Vector2(10,0),0,enemy_xp(m.kind,wave)])
		for i in 5:
			effects.append([m.p,m.p+Vector2.RIGHT.rotated(randf()*TAU)*randf_range(8,24),RED,0.16])

## После десятой волны каждый шаг угрозы требует четырёх выбранных карточек.
func threat():
	return mini(clampi(wave-10,0,10),int(upgrades/4.0))

func hurt(n):
	if safe>0: return
	var absorbed=min(shield,n)
	shield-=absorbed
	hp-=n-absorbed
	safe=0.64-0.016*threat()
	hurt_anim=0.28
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
	return 1.0+(0.11+0.02*bonus("amplify"))*gear[3]+0.08*bonus("haste")+0.032*level

func weapon_damage(id,rank,boss=false):
	return base_damage(id,rank)*0.93*workshop.damage(id,boss)

func weapon_interval(id,pace):
	return [PISTOL_CD,SHOTGUN_CD,RIFLE_CD,RAIL_CD/rail_speed(),0.88][id]/(pace*workshop.rate(id))

func base_damage(id,rank):
	match id:
		0: return 13.0+level+6*(rank-1)
		1: return 13.0+1.2*level+7*(rank-1)
		2: return RIFLE_BASE_DAMAGE+RIFLE_LEVEL_DAMAGE*level+3*(rank-1)
		3: return 18.0+10*rank+level+gear[7]*RAIL_LASER_BONUS+10*bonus("laser")
	return 20+1.3*level+12*(rank-1)

func rail_speed():
	return 1.0+IMPULSE_BOOST*gear[8]+0.12*bonus("rail_speed")+0.15*bonus("cycle")

func fire_plasma(pace):
	var target=nearest(pos,PLASMA_RANGE,[])
	if not target: return false
	face=pos.direction_to(target.p)
	if face==Vector2.ZERO: face=Vector2.RIGHT
	shots.append({"p":pos,"v":face*355,"life":1.4,"damage":weapon_damage(4,ranks[4]),"plasma":true})
	cooldown[4]=0.88/pace
	return true

func fire_pistol(pace):
	var target = nearest(pos,PISTOL_RANGE,[])
	if target==null: return false
	face=pos.direction_to(target.p)
	effects.append([pos+face*13,target.p,GOLD,0.075])
	hit(target,weapon_damage(0,ranks[0],target.kind==3))
	cooldown[0]=weapon_interval(0,pace)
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
	for i in range(min(SHOTGUN_TARGETS+int(level>=20),hits.size())):
		var victim=hits[i][1]
		hit(victim,weapon_damage(1,ranks[1],victim.kind==3))
	var muzzle=pos+face*14.0
	for off in [-0.52,-0.26,0.0,0.26,0.52]:
		var dir=Vector2.RIGHT.rotated(face.angle()+off)
		effects.append([muzzle,pos+dir*SHOTGUN_RANGE*0.92,Color("ffc06b"),0.12])
	cooldown[1]=weapon_interval(1,pace)
	return true

func fire_rifle(pace):
	var target = nearest(pos,RIFLE_RANGE,[])
	if target==null: return false
	face=pos.direction_to(target.p)
	var muzzle=pos+face*15.0
	shots.append({"p":muzzle,"v":face*RIFLE_SHOT_SPEED,"life":RIFLE_SHOT_LIFE,"damage":weapon_damage(2,ranks[2]),"boss_damage":weapon_damage(2,ranks[2],true)})
	effects.append([muzzle,muzzle+face*11,Color("8de9ff"),0.055])
	cooldown[2]=weapon_interval(2,pace)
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
	var damage=weapon_damage(3,rail_level)*crit("rail_crit")
	for i in range(min(3+rail_level+bonus("pierce"),hits.size())):
		hit(hits[i][1],damage)
	var start=pos+dir*16.0
	beams.append({"a":start,"b":pos+dir*RAIL_RANGE,"t":0.24,"max":0.24})
	rail_cd=RAIL_CD/(pace*rail_speed())
	rail_show=0.28
	return true

func shot_victim(shot):
	for m in mobs:
		if shot.p.distance_to(m.p)<SHOT_HIT_RADIUS[m.kind]:
			return m
	return null

func combat(dt):
	var fired_any=false
	zap-=dt
	saw-=dt
	var pace=attack_pace()
	var speed=pace-0.032*level
	for slot in 2:
		var id=weapons[slot]
		if id<0: continue
		cooldown[id]-=dt
		if cooldown[id]>0: continue
		var fired=false
		match id:
			0: fired=fire_pistol(pace)
			1: fired=fire_shotgun(pace)
			2: fired=fire_rifle(pace)
			3: fired=fire_railgun(pace)
			4: fired=fire_plasma(pace)
		if fired:
			fired_any=true
			sound(3 if id>=3 else 0)
			held_id=id
			aim_time=0.24
			kick_length=[0.13,0.2,0.10,0.24,0.2][id]
			attack_kick=kick_length
	ice_cd-=dt
	if gear[1] and not gear[2] and ice_cd<=0 and bonus("ice_damage"):
		ice_pulse()
		ice_cd=1.65/speed

	if gear[2]>0 and zap<=0:
		var source = pos
		var chain = []
		for i in range(2+gear[2]+bonus("links")):
			var m = nearest(source,(255 if i==0 else 150)+25*bonus("reach"),chain)
			if not m: break
			chain.append(m)
			effects.append([source,m.p,CYAN,0.18])
			source=m.p
			hit(m,9+4.7*gear[2]+8*bonus("volt"))
		if gear[1]>0:
			ice_pulse()

		zap=1.65/speed
	var rotation=speed*(1+0.15*bonus("spin"))
	saw_angle+=dt*5*rotation
	if gear[4]>0 and saw<=0:
		for m in mobs.duplicate():
			if pos.distance_to(m.p)<65:
				hit(m,(8+gear[4]*5.6+8*bonus("teeth"))*crit("saw_crit"))
		saw=0.42/(rotation*(1+bonus("blade")))
	return fired_any

func ice_pulse():
	for m in mobs.duplicate():
		if is_chilled(m): hit(m,(8+3.75*gear[1]+8*bonus("ice_damage"))*crit("ice_crit"))
	effects.append([pos,pos,CYAN,0.25])

func ice_radius():
	return min(185,95+gear[1]*13)+12*bonus("frost")

func is_chilled(m):
	return gear[1]>0 and pos.distance_to(m.p)<ice_radius()

func monster_tint(m):
	var tint=[Color("b74158"),Color("95bb48"),Color("8260bd"),Color("eb423d"),Color("d9773a")][m.kind]
	if m.flash>0: return WHITE
	if is_chilled(m): tint=tint.lerp(ICE_TINT,0.48)
	return tint

func pickup_radius(skip_ranks=0):
	var rank=gear[0]-skip_ranks
	return 78+min(rank,1)*MAGNET_STEP+max(0,rank-1)*30+MAGNET_PULL*bonus("pull")

# Разворот начинается до входа в дальность стрельбы. На сам выстрел влияет только combat.
const AIM_RANGES=[PISTOL_RANGE,SHOTGUN_RANGE,RIFLE_RANGE,RAIL_RANGE,PLASMA_RANGE]
func update_stance(dt,firing=false):
	var reach=0.0
	for id in weapons:
		if id>=0: reach=max(reach,AIM_RANGES[id])
	var target=nearest(pos,reach+64,[])
	var goal=facing
	if firing or (aim_time>0 and (target==null or attack_kick>0)):
		goal=face
	elif target!=null:
		goal=pos.direction_to(target.p)
	if goal==Vector2.ZERO: goal=upper_facing
	var rest=target==null and aim_time<=0 and facing==Vector2.DOWN
	relaxed=0.0 if firing else move_toward(relaxed,float(rest),dt*10)
	if rest: goal=Vector2.RIGHT.rotated(0.2)
	var turn=gun_dir.angle_to(goal)
	gun_dir=goal if firing else gun_dir.rotated(clamp(turn,-dt*22,dt*22))
	# Сохраняем плечо около вертикали, чтобы ствол не прыгал при малом смещении цели.
	if abs(gun_dir.x)>0.34: shoulder=sign(gun_dir.x)
	var reach_x=lerpf(11,14 if gun_dir.y<0 else 7,abs(gun_dir.y))
	var offset=Vector2(shoulder*reach_x,5+min(gun_dir.y,0.0)*7)
	hand_offset=hand_offset.move_toward(offset.lerp(Vector2(-5,7),relaxed),dt*360)
	if rest:
		upper_facing=Vector2.DOWN
	elif upper_facing.dot(gun_dir)<0.60:
		if abs(gun_dir.x)>abs(gun_dir.y): upper_facing=Vector2(sign(gun_dir.x),0)
		else: upper_facing=Vector2(0,sign(gun_dir.y))

func tick(dt,direction):
	safe-=dt
	note_time-=dt
	update_loot(dt)
	workshop.show_rewards(self)
	rail_pop=max(0.0,rail_pop-dt)
	rail_show=max(0.0,rail_show-dt)
	attack_kick=max(0.0,attack_kick-dt)
	hurt_anim=max(0.0,hurt_anim-dt)
	aim_time=max(0.0,aim_time-dt)
	moving=direction.length_squared()>0.001
	if moving:
		if abs(direction.x)>abs(direction.y): facing=Vector2(sign(direction.x),0)
		else: facing=Vector2(0,sign(direction.y))
	anim_time+=dt
	gait=move_toward(gait,float(moving),dt*7)
	walk_phase+=dt*10*gait
	var light=1.05 if weapons.has(hero) and workshop.installed(hero,1) else 1.0
	pos=(pos+direction*dt*light*(1+0.15*bonus("sprint") if safe>0 else 1.0)*(190.0+gear[6]*10.0+9*bonus("stride"))).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
	update_camera()
	for f in effects.duplicate():
		f[3]-=dt
		if f[3]<=0: effects.erase(f)
	for beam in beams.duplicate():
		beam.t-=dt
		if beam.t<=0: beams.erase(beam)
	for burst in bursts.duplicate():
		burst.t-=dt
		if burst.t<=0: bursts.erase(burst)
	if left>0:
		spawn_cd-=dt
		if spawn_cd<=0:
			var roll=randf()
			var brute=brute_chance()
			if roll<brute:
				spawn(4)
			else:
				var pick=(roll-brute)/(1.0-brute) if brute>0.0 else roll
				spawn(2 if wave>=3 and pick<0.2 else (1 if wave>=2 and pick<0.47 else 0))
			left-=1
			spawn_cd=wave_spawn_delay()
			if mobs.size()>21: spawn_cd+=min(0.50,(mobs.size()-21)*0.045)
	var fired=combat(dt)
	update_stance(dt,fired)
	for m in mobs.duplicate():
		m.flash-=dt
		var d=pos.distance_to(m.p)
		var v=[75,123,52,70,40][m.kind]+wave_speed_bonus(wave)
		if m.kind==4: v=40.0+wave*2.6+max(0,wave-10)*11.0
		if is_chilled(m): v*=(0.68-0.04*bonus("slow"))*(1+0.035*threat())
		if m.kind==3:
			boss_tick(m,dt,v)
			if mode!="run": return
		elif m.kind==4:
			m.lift=move_toward(m.lift,float(m.cd<=BRUTE_WINDUP),dt*4)

			m.cd-=dt
			if m.cd>BRUTE_WINDUP:
				m.aim=pos
			elif m.cd<=0:
				if pos.distance_to(m.aim)<BRUTE_RADIUS: hurt(BRUTE_DAMAGE)
				bursts.append({"p":m.aim,"r":BRUTE_RADIUS,"t":0.38,"max":0.38})
				m.cd=BRUTE_COOLDOWN
			if mode!="run": return
			if m.cd>BRUTE_WINDUP:
				var before=m.p
				m.p=m.p.move_toward(pos,v*dt*(1.0-m.lift)*smoothstep(0.0,0.24,m.cd-BRUTE_WINDUP))
				m.stride+=before.distance_to(m.p)*0.065
		elif m.kind==2:
			m.cd-=dt
			if m.cd<=0:
				fire_bullet(m)
				m.cd=SHOOT_EVERY
			if d>210:
				m.p=m.p.move_toward(pos,v*dt)
			elif d<150:
				m.p=(m.p-m.p.direction_to(pos)*v*0.75*dt).clamp(Vector2(24,75),Vector2(WORLD_W-24,WORLD_H-74))
		else:
			m.p=m.p.move_toward(pos,v*dt)
		if pos.distance_to(m.p)<[19,17,25,34,32][m.kind]:
			var contact=[12,9,20,26,18][m.kind]
			if m.kind==3: contact=boss_damage(contact)
			hurt(contact+threat())
			if mode!="run": return
	for shot in shots.duplicate():
		shot.p+=shot.v*dt
		shot.life-=dt
		if shot.life<=0 or shot.p.x<-12 or shot.p.x>WORLD_W+12 or shot.p.y<-12 or shot.p.y>WORLD_H+12:
			shots.erase(shot)
			continue
		var victim=shot_victim(shot)
		if victim!=null:
			var damage=shot.damage
			shots.erase(shot)
			if shot.has("plasma"):
				bursts.append({"p":shot.p,"r":74,"t":0.32,"max":0.32,"plasma":true})
				for m in mobs.duplicate():
					if shot.p.distance_to(m.p)<=74: hit(m,damage)
			else: hit(victim,shot.get("boss_damage",damage) if victim.kind==3 else damage)
	for b in bullets.duplicate():
		if b.has("turn"): b.v=b.v.rotated(b.turn*dt)
		b.p+=b.v*dt
		b.life-=dt
		if b.life<=0 or b.p.x<0 or b.p.x>WORLD_W or b.p.y<0 or b.p.y>WORLD_H:
			bullets.erase(b)
		elif pos.distance_to(b.p)<14:
			bullets.erase(b)
			effects.append([b.p,b.p+b.v.normalized()*10,Color("ff9bd0"),0.12])
			hurt(b.get("damage",BULLET_DAMAGE) if b.has("energy") else BULLET_DAMAGE)
			if mode!="run": return
	var radius=pickup_radius()
	for drop in drops.duplicate():
		if pos.distance_to(drop[0])<radius or (left==0 and mobs.is_empty()):
			drop[0]=drop[0].move_toward(pos,dt*570)
			if pos.distance_to(drop[0])<16:
				drops.erase(drop)
				sound(1)
				if drop[1]>0:
					resources+=drop[1]*bonus("extra")
					coins+=drop[1]+int(resources/10.0)
					resources%=10
					var heal=(PICKUP_HEAL*gear[5]+PICKUP_HEAL_BONUS*bonus("heal"))*(1-0.065*threat())
					if hp>=cap*0.85: heal*=0.5
					hp=min(cap,hp+heal)
					continue
				xp+=drop[2]*(1.0+0.10*bonus("extra"))
				while xp>=xp_need():
					xp-=xp_need()
					level+=1
					if hero==2 and level==18: workshop.unlock(self,1,"ДОСТИЖЕНИЕ")
					cap+=4
					hp=min(cap,hp+LEVEL_HEAL+6*bonus("recovery"))
					pending_choices+=1
				if pending_choices>0:
					open_level_choice()
					return
	if left==0 and mobs.is_empty() and drops.is_empty():
		if wave==MAX_WAVES: finish(true)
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
	if mode=="run" and not inventory_open and level_choices.is_empty() and pending_weapon<0:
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
	rect(0,0,WORLD_W,WORLD_H,Color("111e2a"))
	for i in int(ceil(WORLD_W/64.0)):
		for j in int(ceil(WORLD_H/64.0)):
			var x=i*64
			var y=j*64
			rect(x,y,63,63,Color("223341").lightened(0.009*((i*17+j*11)%4)))
			rect(x+2,y+2,59,1,Color("314352"))
			rect(x+4,y+4,3,3,Color("172532"))
			rect(x+56,y+56,3,3,Color("172532"))
	for i in 285:
		rect(fmod(i*173,WORLD_W),fmod(i*139,WORLD_H-50),2+i%9,2,Color("182735"))
	for x in [82.0,WORLD_W-86.0]:
		for i in range(int((WORLD_H-162)/29.0)+1): rect(x,82+i*29,4,18,Color("786643"))
	for y in [101.0,WORLD_H-89.0]:
		for i in range(int((WORLD_W-200)/34.0)+1): rect(96+34*i,y,22,3,Color("6b6245"))
	label(WORLD_W/2.0,WORLD_H/2.0+39,"07",105,Color("304553"),0.5)
	for x in [0.0,WORLD_W-22.0]:
		rect(x,0,22,WORLD_H-60,DARK)
		for j in int(ceil((WORLD_H-60)/64.0)):
			rect(x+3,j*64,16,56,Color("384555"))
			rect(x+6,j*64,4,56,Color("586171"))
	for y in [47.0,WORLD_H-65.0]:
		rect(0,y,WORLD_W,25,DARK)
		for i in int(ceil(WORLD_W/48.0)):
			rect(i*48,y+2,45,19,Color("344555"))
			rect(i*48,y+3,45,3,Color("536175"))
		for x in [110.0,WORLD_W/2.0-67.0,WORLD_W-244.0]:
			rect(x,y,134,25,Color("101b25"))
			for j in 4: rect(x+3,y+3+j*5,128,3,Color("435366"))
			stripes(x+7,y+16,8)
			rect(x+44,y+2,46,4,CYAN)
			glow(Vector2(x+67,y+5),91+5*sin(clock*4+x),CYAN)
	for i in 60:
		rect(fmod(i*293+clock*7,WORLD_W),90+fmod(i*83+clock*3,WORLD_H-160),2,2,Color(1,1,1,0.24))

func sprite(p,rows,palette,scale_px):
	var y=p.y-int(rows.size()*scale_px/2.0)
	for row in rows:
		var x=p.x-int(row.length()*scale_px/2.0)
		for ch in row:
			if ch!=".": rect(round(x),round(y),scale_px,scale_px,palette[int(ch)])
			x+=scale_px
		y+=scale_px

func hero_palette(index):
	var coat=HERO_COAT[index]
	return [DARK,coat,coat.lightened(0.45),Color("435466"),CYAN,Color("977261")]

const BACK_ROWS=[
	"...00000...","..0112110..",".011121110.",".022222220.",
	"..0333330..","..0000000..",".001111100.","01103330110",
	"03103230130",".000330000."]
const RIGHT_ROWS=[
	"...00000...","..0112110..","..11112110.","..022222220",
	"..03330440.","..0330550..","..0011100..","..03111200.",
	"..03031030.","..0003300.."]
func worker(p,s):
	var t=clock if mode=="menu" else anim_time
	var blend=0.0 if mode=="menu" else gait
	var step=sin(walk_phase)*blend
	var breath=sin(t*2.6+hero*0.9)*(1-blend)*0.32
	var pain=0.0 if mode=="menu" else sin(PI*hurt_anim/0.28)
	var pal=hero_palette(hero)
	for i in pal.size(): pal[i]=pal[i].lerp(HURT_PALETTE[i],pain*0.8)
	var torso=p+Vector2(step*0.35,breath-abs(step)*0.55+pain*0.8)*s
	var look=Vector2.DOWN if mode=="menu" else upper_facing
	var rows=HERO_IDLE.slice(0,10)
	if look==Vector2.UP: rows=BACK_ROWS
	if look.x!=0:
		rows=RIGHT_ROWS if look.x>0 else RIGHT_ROWS.map(func(row): return row.reverse())
	# Бёдра остаются под поясом даже в крайних положениях шага.
	for side in [-1,1]:
		var hip=(torso+Vector2(side*1.9,2.7)*s).round()
		var swing=side*step
		var boot=(hip+Vector2(facing.x*swing*1.4,2.55+swing*0.62)*s).round()
		if mode=="menu": boot.y=round(p.y+5.25*s)
		var knee=hip.lerp(boot,0.5).round()
		for joint in [hip,knee,boot]:
			rect(joint.x-s*1.5,joint.y-s,3*s,2*s,pal[0])
		rect(knee.x-s*0.5,knee.y-s,s,1.5*s,pal[3])
		# Общая модель ботинок в меню и на арене.
		var x=round(boot.x-s*1.5)
		var y=round(boot.y-s)
		var u=s/11.0
		rect(x+6*u,y-8*u,20*u,13*u,Color("3e536c"))
		rect(x+6*u,y-4*u,20*u,max(1.3,4*u),pal[1])
		rect(x+3*u,y+3*u,27*u,13*u,Color("34465e"))
		rect(x+3*u,y+3*u,27*u,max(1.3,4*u),Color("768fa6"))
		rect(x+4*u,y+7*u,6*u,5*u,Color("4e6781"))
		rect(x+2*u,y+16*u,29*u,max(1.2,3*u),Color("94afbb"))
	sprite(torso-Vector2(0,s),rows,pal,s)
	if hero==0:
		rect(torso.x+(2*look.x-0.5)*s,torso.y-5*s,s,s,WHITE)
	elif hero==1:
		for side in [-1,1]:
			if look.x==0 or side==look.x: rect(torso.x+side*2*s-s/2,torso.y+s,s,2*s,GOLD)
	else:
		rect(torso.x-4*s,torso.y-4*s,8*s,s,pal[3])
		if look.y>=0: rect(torso.x+(1+2*look.x)*s,torso.y-3*s,2*s,s,RED)

func brute_sprite(m,tint):
	var pal=[DARK,tint,tint.lightened(0.35),Color("495568"),GOLD,WHITE]
	var step=sin(m.stride)*(1-m.lift)
	var center=m.p+Vector2(0,-2*abs(step)-4*m.lift)
	for side in [-1,1]:
		sprite(m.p+Vector2(13*side,22+4*step*side),["03330","03130","00000"],pal,4)
		var fist=center+Vector2(32*side,7-18*m.lift+4*step*side)
		sprite(fist,[".0000.","022210","011110","033330","004400","011110","011110",".0000."],pal,4)
	sprite(center,[
		".....00000.....",
		".0000333330000.",
		"022100444001220",
		"011103000301110",
		"033100333001330",
		".0111000001110.",
		"..03112221130..",
		"..03311411330..",
		"...031111130...",
		"...000444000...",
		"...033000330..."],pal,4)

func spiral_dirs(m):
	var dirs=[]
	var count=12 if m.phase==2 else 8
	for i in count:
		dirs.append(Vector2.RIGHT.rotated(m.p.angle_to_point(m.aim)+i*TAU/count))
	return dirs

func boss_warning(m):
	if m.attack=="ring":
		draw_arc(m.aim,114.5,0,TAU,80,Color(RARITY_EPIC,0.28),101)
		for radius in [64,165]: draw_arc(m.aim,radius,0,TAU,80,RARITY_EPIC,3)
		draw_arc(m.aim,64+101*m.cd/0.95,0,TAU,80,WHITE,1)
		return
	if m.attack=="spiral":
		for dir in spiral_dirs(m):
			var points=PackedVector2Array([m.p])
			for i in 16:
				dir=dir.rotated(0.085)
				points.append(points[-1]+dir*19)
			draw_polyline(points,Color(RARITY_EPIC,0.72),2)
		return
	if m.attack=="dash" or m.dash:
		draw_line(m.p,m.aim,Color(RED,0.22),68)
		var normal=m.p.direction_to(m.aim).orthogonal()*34
		for side in [-1,1]: draw_line(m.p+normal*side,m.aim+normal*side,RED,2)
		draw_line(m.p,m.aim,GOLD,3)
	elif m.attack=="fan":
		for dir in fan_dirs(m):
			draw_line(m.p,m.p+dir*550,Color(GOLD,0.65),2)
	elif m.attack in ["cross","mines","lanes"]:
		for zone in attack_zones(m):
			if m.attack in ["cross","lanes"]:
				draw_rect(zone,Color(RED,0.19))
				draw_rect(zone,RED,false,2)
				draw_rect(zone.grow(-20*(1-m.cd)),GOLD,false,1)
			else:
				draw_circle(zone.get_center(),48,Color(RARITY_EPIC,0.2))
				draw_arc(zone.get_center(),48,0,TAU,32,RARITY_EPIC,2)
				draw_arc(zone.get_center(),max(1,48*m.cd),0,TAU,32,WHITE,2)
	elif m.attack=="sweep":
		draw_circle(m.p,SWEEP_RADIUS,Color(RED,0.22))
		draw_arc(m.p,SWEEP_RADIUS,0,TAU,64,RED,3)
		draw_arc(m.p,SWEEP_RADIUS*(1-m.cd/SWEEP_DELAY),0,TAU,64,GOLD,3)
		label(m.p.x,m.p.y-50,"РАЗМАХ",15,GOLD,0.5)
	elif m.attack=="slam":
		draw_circle(m.aim,70,Color(RED,0.23))
		draw_arc(m.aim,70,0,TAU,48,RED,2)
		draw_arc(m.aim,max(1,70*m.cd),0,TAU,48,RED,3)
	elif m.attack!="":
		draw_arc(m.p,40+40*m.cd,0,TAU,48,RARITY_EPIC,4)
		label(m.p.x,m.p.y-39,"ПРИЗЫВ" if m.attack=="summon" else "ИМПУЛЬС",14,WHITE,0.5)

# Корпуса, оружие и подвижные детали боссов рисуются отдельными слоями.
const WARDEN=[
	".....00000.....",
	"....0222220....",
	"....0111110....",
	"...003333300...",
	"....0544450....",
	".0000303030000.",
	"022110333011220",
	"011121000121110",
	"033011545110330",
	"031031141130130",
	"010033111330010",
	"000000444000000",
	"...031000130...",
	"...0330.0330...",
	"..03330.03330..",
	"..00000.00000.."]
const RAM=[
	".......00000.......",
	"0....002222200....0",
	"05..03111111130..50",
	"0540033211123300450",
	".05403033333030450.",
	".05440100000104450.",
	"..054305444503450..",
	"..003313000313300..",
	".02211113331111220.",
	"0311022130312201130",
	"0330301111111030330",
	"010.00403030400.010",
	"000..055000550..000",
	"......00...00......"]
const SUMMONER=[
	"......0......",
	".....020.....",
	"....02120....",
	"...0211120...",
	"..021333120..",
	"..010000010..",
	".01005450010.",
	".01300000310.",
	"0111300031110",
	"0032154512300",
	"..031141130..",
	"..013141310..",
	".01331413310.",
	".01301110310.",
	"010.01310.010",
	"00..01310..00",
	"....01.10....",
	"....0...0...."]
const CORE=[
	"....00000....",
	"..003222300..",
	".03110001130.",
	".03102220130.",
	"0310211120130",
	"0202155512020",
	"0202154512020",
	"0202155512020",
	"0310211120130",
	".03102220130.",
	".03110001130.",
	"..003222300..",
	"....00000...."]

func boss_sprite(m):
	var p=m.p.round()
	var t=anim_time
	var tint={5:RED,10:GOLD,15:RARITY_EPIC,20:RED if m.phase==2 else CYAN}[wave]
	if is_chilled(m): tint=tint.lerp(ICE_TINT,0.42)
	if m.flash>0: tint=WHITE
	var pal=[DARK,tint,tint.lightened(0.44),Color("48536b"),Color("ff9735"),WHITE]
	var charge=clamp(1.0-m.cd/0.95,0.0,1.0) if m.attack!="" else 0.0
	match wave:
		5:
			# Бронированный надзиратель заносит кувалду перед ударом.
			var body=p+Vector2(0,2*sin(t*5))
			var hammer=body+Vector2(31,-5-22*smoothstep(0.0,0.8,charge))
			sprite(hammer+Vector2(0,14),["030","030","030","030","030","030","030","030","030"],pal,3)
			sprite(body,WARDEN,pal,4)
			sprite(hammer,["000000000","032222230","031131130","034343430","033333330","000000000"],pal,4)
		10:
			# Таран пригибается перед рывком. Из сопел вырывается пламя.
			var body=p+Vector2(0,5*charge+sin(t*12))
			var axis=p.direction_to(m.aim) if m.dash or m.attack=="dash" else p.direction_to(pos)
			for side in [-1,1]:
				var jet=body+axis.orthogonal()*17*side
				var end=jet-axis*((65 if m.dash else 25)+12*charge+3*sin(t*22))
				draw_line(jet,end,RED,10)
				draw_line(jet,end+axis*5,GOLD,5)
			sprite(body,RAM,pal,4)
		15:
			# Парящий капюшон и два независимых кристалла.
			var body=p+Vector2(0,4*sin(t*3))
			draw_arc(body+Vector2(0,-12),23,0,TAU,32,tint,2)
			sprite(body,SUMMONER,pal,4)
			for side in [-1,1]:
				var orb=body+Vector2(side*(31+charge*6),sin(t*4+side)*6-12*charge)
				glow(orb,20+charge*10,tint)
				sprite(orb,["..2..",".212.","21512","21112",".212.","..1.."],pal,3)
		20:
			# На второй фазе раскрывается броня реактора.
			var overload=m.phase==2
			var radius=37 if overload else 31
			glow(p,54,tint)
			for i in 4:
				var a=t*(1.55 if overload else 0.62)+i*PI/2
				draw_arc(p,radius,a-0.56,a+0.56,14,DARK,10)
				draw_arc(p,radius,a-0.54,a+0.54,14,tint,4)
				var node=p+Vector2.RIGHT.rotated(a)*radius
				sprite(node,[".000.","03130","01510","03130",".000."],pal,3)
			sprite(p,CORE,pal,4)
			draw_circle(p,4+2*sin(t*7),WHITE)

func monster(m):
	var k=m.kind
	var p=m.p.round()
	var s=[3,2,4,6,4][k]
	draw_circle(p+Vector2(0,s*3),s*4,Color(0,0,0,0.3))
	var tint=monster_tint(m)
	if k==3:
		boss_warning(m)
		boss_sprite(m)
		return

	if k==4 and m.cd<=BRUTE_WINDUP:
		var charge=clamp(1.0-m.cd/BRUTE_WINDUP,0.0,1.0)
		draw_circle(m.aim,BRUTE_RADIUS,Color(1.0,0.55,0.12,0.11+0.13*charge))
		draw_arc(m.aim,BRUTE_RADIUS,0,TAU,64,Color("ff9b3d"),3.0)
		draw_arc(m.aim,max(2.0,BRUTE_RADIUS*m.cd/BRUTE_WINDUP),0,TAU,64,Color("ffd166"),4.0)
	var rows=[".0.....0.",".10...01.",".0111110.","012111110","003303300","010000010","010222010","0.01110.0","..00.00.."]
	if k==1: rows=["0.......0","10..0..01","110111011","011222110",".0033300.","..01110..",".00...00."]
	if k==2: rows=["01..0..10","021111120",".0111110.","110333011","210000012","110222011","000111000","10.000.01","..00.00.."]
	if k==4:
		brute_sprite(m,tint)
		return
	sprite(p+Vector2(0,sin(anim_time*8)*2),rows,[DARK,tint,tint.lightened(0.36),GOLD],s)

	if k==2 and m.cd<=SHOOT_WINDOW:
		var charge=clamp(1.0-m.cd/SHOOT_WINDOW,0.0,1.0)
		draw_arc(p,25+charge*5,0,TAU,28,Color("ff6bb5",0.35+0.4*charge),2.0)
		draw_circle(p+Vector2(0,-4),2.0+2.5*charge,Color("ffe27a",0.55+0.35*charge))

func draw_saw(center,angle):
	var rim=PackedVector2Array()
	for i in 10:
		var axis=Vector2.RIGHT.rotated(angle+i*TAU/10)
		rim.append(center+axis*9)
		rim.append(center+axis.rotated(0.39)*14)
		rim.append(center+axis.rotated(0.48)*13.8)
	rim.append(rim[0])
	draw_polyline(rim,DARK,2.6)
	draw_colored_polygon(rim,Color("d9efff"))
	draw_circle(center,8,Color("536b82"))
	draw_circle(center,6.8,Color("9fb9cd"))
	for i in 4:
		var spoke=Vector2.RIGHT.rotated(angle+i*TAU/4)
		draw_line(center+spoke*5,center+spoke*7,DARK,1.8)
	draw_circle(center,4.6,DARK)
	draw_circle(center,3.4,GOLD)
	draw_circle(center,1.7,DARK)

func arena_world():
	for b in boxes:
		var close=pos.distance_to(b)<49
		var pulse=(sin(anim_time*3+b.x)+1)*0.5
		glow(b,41+4*pulse,CYAN if close else GOLD)
		draw_rect(Rect2(b+Vector2(-25,15),Vector2(50,9)),Color(0,0,0,0.42))
		draw_texture_rect(cargo_art,Rect2(b-Vector2(28,32),Vector2(56,56)),false)
		draw_circle(b-Vector2(0,4),7+3*pulse,Color(CYAN,0.16*pulse))
		var ink=CYAN if close else GOLD
		rect(b.x-29,b.y+20,58,20,DARK)
		rect(b.x-25,b.y+20,50,1,Color(ink,0.75))
		label(b.x,b.y+35,"%s М"%money(price()),14,ink,0.5)
	for d in drops:
		var point=d[0].round()
		var blue=d[2]>0
		draw_circle(point,8,DARK)
		draw_circle(point,6.6,XP_BLUE if blue else GOLD)
		draw_circle(point,5,Color("1555bd") if blue else Color("c47517"))
		if blue:
			draw_colored_polygon(PackedVector2Array([point+Vector2.UP*4,point+Vector2.RIGHT*3,point+Vector2.DOWN*4,point+Vector2.LEFT*3]),Color("bfffff"))
		else:
			rect(point.x-1.5,point.y-3,3,6,Color("fff69b"))
	if gear[1]:
		draw_circle(pos,ice_radius(),Color(0.2,0.8,1,0.08))
		draw_arc(pos,ice_radius(),0,TAU,64,CYAN,1)
	if gear[4]:
		draw_arc(pos,60,0,TAU,48,GREY,1)
		for i in 1+bonus("blade"):
			var blade=pos+Vector2.RIGHT.rotated(saw_angle+i*TAU/(1+bonus("blade")))*60
			draw_saw(blade,saw_angle*2.4)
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
	for shot in shots:
		var dir=shot.v.normalized()
		if shot.has("plasma"):
			glow(shot.p,32,BLUE)
			draw_line(shot.p-dir*24,shot.p,Color(BLUE,0.55),10)
			draw_circle(shot.p,10,BLUE)
			draw_circle(shot.p,7,CYAN)
			draw_circle(shot.p,4,WHITE)
			continue
		var tip=shot.p
		glow(tip,18,Color("5fe7ff"))
		draw_line(tip-dir*15.0,tip,Color("2fb9ef",0.36),8.0)
		draw_line(tip-dir*15.0,tip,Color("5fe7ff"),4.6)
		draw_line(tip-dir*10.0,tip,Color(WHITE),2.0)
		draw_circle(tip,3.4,Color("effdff"))
	for b in bullets:
		if b.has("energy"):
			draw_circle(b.p,9,Color(RARITY_EPIC,0.5))
			draw_circle(b.p,6,RARITY_EPIC)
			draw_circle(b.p,3,WHITE)
			continue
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
	for burst in bursts:
		var fade=clamp(burst.t/burst.max,0.0,1.0)
		var growth=1.0-fade
		if burst.has("ring"):
			draw_arc(burst.p,114.5,0,TAU,80,Color(RARITY_EPIC,0.65*fade),101)
			continue
		if burst.has("zone"):
			if burst.cross: draw_rect(burst.zone,Color(GOLD,fade*0.6))
			else: draw_circle(burst.p,burst.r,Color(RARITY_EPIC,fade*0.6))
			continue
		if burst.has("plasma"):
			draw_circle(burst.p,74,Color(BLUE,0.22*fade))
			draw_arc(burst.p,12+62*growth,0,TAU,48,Color(CYAN,fade),5)
			continue
		draw_circle(burst.p,burst.r,Color("ff9b3d",0.16*fade))
		draw_arc(burst.p,burst.r*(0.45+0.62*growth),0,TAU,64,Color("ffc46b",fade),5.0*max(0.35,fade))
		draw_arc(burst.p,burst.r*(0.25+0.8*growth),0,TAU,64,Color("ff7a3d",0.7*fade),3.0)
	var recoil=sin(PI*attack_kick/kick_length)
	var body=pos-face*(2.2*recoil)
	glow(pos,70,GOLD)
	draw_set_transform((pos+Vector2(0,19)-cam)*ZOOM,0,Vector2(1,0.19)*ZOOM)
	for radius in [17,14,12]:
		draw_circle(Vector2.ZERO,radius,Color(0.01,0.03,0.06,0.22))
	draw_set_transform(-cam*ZOOM,0,Vector2.ONE*ZOOM)
	var aim=gun_dir
	var grip=body+hand_offset-aim*2.0*recoil
	var ang=aim.angle()-aim.x*0.09*recoil
	var behind=aim.y< -0.40
	if behind: draw_held_weapon(grip,ang,held_id)
	worker(body,3)
	if not behind: draw_held_weapon(grip,ang,held_id)

	if nearby()!=null:
		var x=clamp(pos.x,110,WORLD_W-110)
		var y=pos.y-57 if pos.y-cam.y>125 else pos.y+32
		rect(x-106,y,212,27,DARK)
		label(x,y+19,"E   Открыть за %s М"%money(price()),15,GOLD,0.5)

func marker(target,color):
	var screen=(target-cam)*ZOOM
	if Rect2(6,49,948,442).has_point(screen): return
	var dir=screen-Vector2(480,270)
	var tip=Vector2(480,270)+dir/max(abs(dir.x)/462,abs(dir.y)/202)
	var unit=dir.normalized()
	var base=tip-unit*13
	var wing=unit.orthogonal()*6
	draw_circle(base+unit*4,10,Color(DARK,0.8))
	draw_colored_polygon(PackedVector2Array([tip,base+wing,base-wing]),color)

func loot_card_rect():
	var lower=LOOT_CARD_Y
	var upper=50.0
	var candidates=[
		Rect2(LOOT_CARD_X,upper,LOOT_CARD_W,LOOT_CARD_H),
		Rect2(16.0,upper,LOOT_CARD_W,LOOT_CARD_H),Rect2(284.0,upper,LOOT_CARD_W,LOOT_CARD_H),
		Rect2(LOOT_CARD_X,lower,LOOT_CARD_W,LOOT_CARD_H),
		Rect2(16.0,lower,LOOT_CARD_W,LOOT_CARD_H),Rect2(284.0,lower,LOOT_CARD_W,LOOT_CARD_H),
	]
	var occupied=[]
	var hero_screen=(pos-cam)*ZOOM
	occupied.append(Rect2(hero_screen-Vector2(24,24),Vector2(48,48)))
	for m in mobs:
		if m.kind==3:
			var boss_screen=(m.p-cam)*ZOOM
			occupied.append(Rect2(boss_screen-Vector2(40,40),Vector2(80,80)))
	for candidate in candidates:
		var free=true
		for area in occupied:
			if candidate.intersects(area):
				free=false
				break
		if free: return candidate
	return null

func draw_loot_notice():
	if loot_current.is_empty(): return
	var raw=loot_alpha()
	var fade=raw*raw*(3.0-2.0*raw)
	if fade<=0.0: return
	var card=loot_card_rect()
	if card==null: return
	var x=card.position.x
	var y=card.position.y+(1.0-fade)*8.0
	var w=card.size.x
	var h=card.size.y
	var color=loot_current["color"]
	rect(x+3,y+4,w,h,Color(0,0,0,0.30*fade))
	rect(x,y,w,h,Color("0b1a29",0.96*fade))
	draw_rect(Rect2(x,y,w,h),Color(color,0.8*fade),false,2.0)
	rect(x,y,4,h,Color(color,fade))
	var ix=x+12
	var iy=y+6
	rect(ix,iy,60,46,Color("091622",fade))
	draw_rect(Rect2(ix,iy,60,46),Color(color,0.55*fade),false,1.0)
	if loot_current["type"]=="weapon":
		draw_weapon_icon(loot_current["id"],Vector2(ix+30,iy+23),fade)
	else:
		draw_item_icon(loot_current["id"],Vector2(ix+30,iy+23),false,fade)
	label(x+82,y+24,loot_current["name"],20,Color(color,fade),0)
	label(x+w-16,y+23,"%s   %s"%[loot_current["rarity"],loot_current["badge"]],13,Color(color,fade),1)
	label(x+82,y+46,loot_current["bonus"],14,Color(WHITE,0.9*fade),0)

func arena_hud():
	for box in boxes: marker(box,GOLD)
	for m in mobs:
		if m.kind==3: marker(m.p,RED)
	rect(0,0,960,47,DARK)
	var hw=96 if gear[SHIELD] else 170
	label(14,21,"ОЗ %d/%d"%[max(0,ceil(hp)),cap],14)
	rect(14,29,hw,7,Color("342739"))
	rect(14,29,hw*max(0,hp)/cap,7,RED)
	if gear[SHIELD]:
		label(119,21,"ЩИТ %d/%d"%[ceil(shield),shield_max()],12,ITEM_COLORS[SHIELD])
		rect(119,29,83,7,Color("213855"))
		rect(119,29,83*shield/shield_max(),7,ITEM_COLORS[SHIELD])
	label(212,21,"УРОВЕНЬ   %d"%level,14,CYAN)
	rect(212,29,112,7,Color("223845"))
	rect(212,29,112.0*xp/xp_need(),7,XP_BLUE)
	var boss=null
	for enemy in mobs:
		if enemy.kind==3:
			boss=enemy
			break
	if boss:
		var title=BOSS_NAMES.get(wave,"БОСС")+("  •  %d"%boss.phase if wave==20 else "")
		label(478,20,"%02d   /   %s   •   %d%%"%[wave,title,ceil(100*(boss.life/boss.max))],14,WHITE,0.5)
		rect(344,29,268,8,Color("422938"))
		rect(344,29,268*boss.life/boss.max,8,RED)
	else:
		label(480,29,"ВОЛНА  %02d / %d"%[wave,MAX_WAVES],21,WHITE,0.5)
	label(635,28,"ВРАГИ   %02d"%(left+mobs.size()),15,GREY)
	label(777,28,"%s М"%money(coins),18,GOLD)
	label(942,28,"ESC   II",15,GREY,1)
	if threat()>0: label(933,94,"УГРОЗА   %d / 10"%threat(),14,GOLD,1)
	if rest>0: label(480,124,"Передышка   •   %d"%ceil(rest),18,GOLD,0.5)
	if note_time>0:
		rect(0,500,960,40,DARK)
		label(480,526,notice,16,note_color,0.5)
	if gear[1] and gear[2]: label(31,94,"ЛЕДЯНАЯ БУРЯ",14,CYAN)
	weapon_slots()
	draw_loot_notice()

func draw_item_icon(i,p,dim,fade=1.0,size_px=44.0):
	var size=Vector2.ONE*size_px
	var opacity=fade*(0.56 if dim else 1.0)
	var tint=Color("acc8dc") if dim else Color.WHITE
	var origin=(p-size*0.5).round()
	draw_texture_rect(icons[i],Rect2(origin+Vector2(0,2),size),false,Color(0,0,0,opacity*0.4))
	draw_texture_rect(icons[i],Rect2(origin,size),false,Color(tint,opacity))

func draw_weapon_icon(id,p,fade=1.0,px=3):
	var rows=WEAPON_ROWS[id]
	var pal=WEAPON_PALETTES[id]
	var x0=round(p.x-rows[0].length()*px/2.0)
	var y0=round(p.y-rows.size()*px/2.0)
	for yy in rows.size():
		var row=rows[yy]
		for xx in row.length():
			if row[xx]!=".":
				var c=pal[int(row[xx])]
				rect(x0+xx*px,y0+yy*px,px,px,Color(c,fade))

	if id<3:
		if workshop.installed(id,0):
			var mx=x0+[2,10,9][id]*px
			var my=y0+[9,8,8][id]*px
			rect(mx,my,4*px,2*px,Color(DARK,fade))
			rect(mx+px*0.5,my,3*px,px,Color(CYAN,fade))
			rect(mx+px,my+px,2*px,px*0.5,Color("369199",fade))
		if workshop.installed(id,1):
			for j in 3:
				rect(x0+([5,10,1][id]+j)*px,y0+[6,6,5][id]*px,px*0.75,px,Color(workshop.COLORS[1],fade))
		for part in range(2,5):
			if workshop.installed(id,part):
				rect(x0+[14,16,16][id]*px,y0+[1,1,4][id]*px,px,2*px,Color(workshop.COLORS[part],fade))

func draw_held_weapon(p,ang,id):
	var rows=HAND_ART[id]
	var pal=WEAPON_PALETTES[id]
	var pivot=HAND_GRIP[id]
	var flip=shoulder
	draw_set_transform((p-cam)*ZOOM,ang,Vector2(1,flip)*1.8*ZOOM)
	for yy in rows.size():
		var row=rows[yy]
		for xx in row.length():
			if row[xx]!=".":
				draw_rect(Rect2(xx-pivot.x,yy-pivot.y,1.0,1.0),pal[int(row[xx])])
	if id<3:
		if workshop.installed(id,0):
			rect([-2,2,2][id],1,3,1.5,CYAN)
		if workshop.installed(id,1):
			rect([-1,4,-3][id],-1,2.5,1,workshop.COLORS[1])
		for part in range(2,5):
			if workshop.installed(id,part):
				rect(rows[0].length()-pivot.x-2.5,-3,1.5,2,workshop.COLORS[part])
	draw_rect(Rect2(-1,0,2,1.6),Color("71849a"))
	draw_set_transform(-cam*ZOOM,0.0,Vector2.ONE*ZOOM)

func weapon_badge(r,level,c):
	var bx=r.position.x+r.size.x-34
	var by=r.position.y+r.size.y-19
	rect(bx,by,30,16,Color("09141f"))
	draw_rect(Rect2(bx,by,30,16),Color(c,0.8),false,1)
	label(bx+15,by+12,"+%d"%level,12,c,0.5)

func weapon_slots():
	for slot in 2:
		var id=weapons[slot]
		var box=[SLOT_ONE,SLOT_TWO][slot]
		var color=weapon_color(id) if id>=0 else Color("355065")
		draw_rect(box,Color("101c30"))
		draw_rect(box,color,false,2)
		if id<0:
			label(box.get_center().x,box.get_center().y+7,"+",22,color,0.5)
			continue
		if id==3 and rail_pop>0: glow(box.get_center(),50,color)
		draw_weapon_icon(id,box.get_center()-Vector2(0,6))
		weapon_badge(box,ranks[id],color)

func gun_stats(id,rank):
	var interval=weapon_interval(id,attack_pace())
	return "%.1f урона   /   %.2f с   /   %d пикс."%[weapon_damage(id,rank),interval,[280,205,310,440,335][id]]

func weapon_offer():
	var id=pending_weapon
	var owned=weapons.has(id)
	var rank=max(1,ranks[id]+int(owned))
	var color=weapon_color(id)
	rect(0,0,960,540,Color("06101af5"))
	label(480,40,"ПОВТОР   /   УЛУЧШЕНИЕ" if owned else "ОРУЖИЕ ИЗ ЯЩИКА",15,GREY,0.5)
	draw_weapon_icon(id,Vector2(480,72))
	label(480,117,"%s   •   Ур. %d"%[WEAPONS[id],rank],25,color,0.5)
	label(480,145,gun_stats(id,rank),16,WHITE,0.5)
	for slot in 3:
		var box=LEVEL_CARDS[slot]
		var x=box.get_center().x
		var current=weapons[slot] if slot<2 else -1
		var active=slot==2 or not owned or current==id
		var edge=weapon_color(current) if slot<2 else GREY
		draw_rect(box,Color("122435"))
		draw_rect(box,edge,false,2)
		label(x,213,"СЛОТ %d"%(slot+1) if slot<2 else "ОТКАЗ",16,edge,0.5)
		if current>=0:
			draw_weapon_icon(current,Vector2(x,255))
			label(x,302,WEAPONS[current]+"  +%d"%ranks[current],18,WHITE,0.5)
			label(x,334,gun_stats(current,ranks[current]),13,GREY,0.5)
		elif slot==2:
			label(x,284,"Оставить как есть",19,WHITE,0.5)
			label(x,323,"Цена ящика уже списана",14,GREY,0.5)
		else: label(x,283,"Свободно",18,GREY,0.5)
		if active:
			var action="Отказаться" if slot==2 else ("Улучшить" if owned else "Заменить")
			label(x,394,"[ %d ]   %s"%[slot+1,action],17,GOLD,0.5)
		else: draw_rect(box,Color("06101abf"))
	label(480,470,"1 / 2   Выбрать слот      •      3 / Esc   Отказаться      •      Игра на паузе",16,GREY,0.5)

func item_card(i,x,y,w,h,have):
	var tint=ITEM_COLORS[i]
	var module=i in [7,8]
	if have:
		rect(x+2,y+3,w,h,Color(0,0,0,0.22))
		rect(x,y,w,h,Color("1a1734") if module else Color("132a3b"))
		draw_rect(Rect2(x,y,w,h),Color("9a6bff") if module else Color("2d566c"),false,1)
		rect(x,y,4,h,tint)
	else:
		rect(x,y,w,h,Color("13182b") if module else Color("0f1e2c"))
		draw_rect(Rect2(x,y,w,h),Color("4a3f78") if module else Color("1b3345"),false,1)
		rect(x,y,3,h,Color("6a58a8") if module else Color("213c4f"))
	var ix=x+12
	var iy=y+6
	rect(ix,iy,48,48,Color("0a1723") if have else Color("0c1a26"))
	draw_rect(Rect2(ix,iy,48,48),Color(tint,0.65) if have else (Color("51458a") if module else Color("21394b")),false,1)
	draw_item_icon(i,Vector2(ix+24,iy+24),not have)
	var tx=x+70
	var name_size=16 if i==8 else 18
	if have:
		label(tx,y+23,LOOT[i],name_size,WHITE,0)
		rect(x+w-48,y+h-24,38,17,Color("141233") if module else Color("0c2230"))
		draw_rect(Rect2(x+w-48,y+h-24,38,17),Color(CYAN,0.6),false,1)
		label(x+w-29,y+h-11,"+%d"%gear[i],13,CYAN,0.5)
		var lines=wrap_text(DESC[i],w-163,12)
		for j in range(min(lines.size(),2)):
			label(tx,y+40+j*14,lines[j],12,Color("c9bfe3") if module else GREY,0)
		if module: label(x+w-85,y+20,"МОДУЛЬ" if rail_level else "НЕАКТИВЕН",11,Color("c8a8ff"),0)
	else:
		label(tx,y+23,LOOT[i],name_size,Color("a194ce") if module else Color("829bad"),0)
		label(x+w-12,y+h-11,"НЕ НАЙДЕН",11,Color("6b5e96") if module else Color("496478"),1)
		var lines=wrap_text(DESC[i],w-163,12)
		for j in range(min(lines.size(),2)):
			label(tx,y+40+j*14,lines[j],12,Color("8175a4") if module else Color("698497"),0)
		if module: label(x+w-85,y+20,"МОДУЛЬ",11,Color("6b5e96"),0)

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
	label(px+pw-30,py+75,"ПРЕДМЕТЫ   %d / %d"%[found,LOOT.size()],16,CYAN,1)
	var pip_w = 10.0
	var pip_gap = 3.0
	var pips_x = px+pw-30-(LOOT.size()*pip_w+(LOOT.size()-1)*pip_gap)
	for i in LOOT.size():
		var lit = i<gear.size() and gear[i]>0
		rect(pips_x+i*(pip_w+pip_gap),py+83,pip_w,4,ITEM_COLORS[i] if lit else Color("203646"))
	rect(px+28,py+96,pw-56,1,Color("214052"))
	var cw = 376.0
	var ch = 60.0
	var start_x = px+28
	var start_y = py+108
	for i in LOOT.size():
		var x = start_x+(i%2)*(cw+12)
		var y = start_y+int(i/2.0)*(ch+5)
		item_card(i,x,y,cw,ch,i<gear.size() and gear[i]>0)
	rect(px+28,py+ph-32,pw-56,1,Color("214052"))
	label(px+30,py+ph-13,"Общие улучшения и модули рельсотрона",13,GREY,0)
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

func level_card(slot,choice,chosen):
	var r=LEVEL_CARDS[slot]
	var x=r.position.x
	var y=r.position.y
	var w=r.size.x
	var h=r.size.y
	var is_weapon=choice>=CHOICE_WEAPON
	var id=choice-CHOICE_WEAPON if is_weapon else choice
	var tint=weapon_color(id) if is_weapon else ITEM_COLORS[choice]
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
	if is_weapon:
		draw_weapon_icon(id,Vector2(cx,cy))
		label(cx,y+128,WEAPONS[id],23 if id==4 else 25,tint.lightened(0.25) if chosen else Color("dfe9f2"),0.5)
		var owned=weapons.has(id)
		var old=ranks[id]
		var target=max(1,old+int(owned))
		var preview=("Новое оружие  →  Ур. %d"%target) if not owned else ("Сейчас +%d  →  станет +%d"%[old,target])
		label(cx,y+153,preview,15,tint,0.5)
		label(cx,y+174,gun_stats(id,target),13,WHITE if chosen else Color("c3d3de"),0.5)
		label(cx,y+194,"Улучшится сразу" if owned else "Оружие из повышения уровня",12,Color(tint,0.9),0.5)
	else:
		draw_item_icon(choice,Vector2(cx,cy),false,1.0,60.0)
		label(cx,y+128,LOOT[choice],21 if choice==8 else 25,WHITE if chosen else Color("dbe7ef"),0.5)
		var old=gear[choice]
		var preview="Новый предмет  →  +1" if old==0 else "Сейчас +%d  →  станет +%d"%[old,old+1]
		if choice==SHIELD: preview="+8 щита • заряд в начале волны"
		label(cx,y+153,preview,15,tint,0.5)
		for j in offers[slot].size():
			label(cx,y+174+j*19,BONUS_LABELS[offers[slot][j]],14,WHITE,0.5)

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
	label(480,147,"Выбери одну награду — предмет или оружие",17,Color("c3d3de"),0.5)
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
		label(x+16,y+36,"Оружие: "+HERO_WEAPON[i],13,Color("829bad"),0)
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
	draw_set_transform(Vector2(688,438),0,Vector2(1,0.16))
	for radius in [64,57,51]:
		draw_circle(Vector2.ZERO,radius,Color(0.01,0.03,0.06,0.22))
	draw_set_transform(Vector2.ZERO)
	worker(Vector2(688,365),11)
	for i in 70: rect(490+fmod(121*i+7*i*i+clock*6,446),fmod(97*i+17*i*i+clock*9,534),3,3,Color(1,0.9,0.7,0.38))
	rect(0,0,485,540,Color("0a1421"))
	for i in 20: rect(485+i*5,0,5,540,Color(0.04,0.08,0.13,1-i/20.0))
	stripes(60,48,5)
	label(155,57,"СКЛАД   07     /     23:50     •     v0.7.1",15,GREY)
	label(53,144,"ПОСЛЕДНЯЯ",60)
	label(50,232,"СМЕНА",92,GOLD)
	label(59,274,"Переживи %d волн до рассвета."%MAX_WAVES,19)
	for i in HERO.size():
		hero_row(i)
	var ready=hero_unlocked(hero)
	rect(58,434,395,44,GOLD if ready else GREY)
	label(255,464,"НАЧАТЬ СМЕНУ     [ ENTER ]" if ready else "ПЕРСОНАЖ ЗАКРЫТ",20,DARK,0.5)
	pause_button(workshop.BUTTON,"[ U ]   МАСТЕРСКАЯ   •   %d/15"%(workshop.count_parts(0)+workshop.count_parts(1)+workshop.count_parts(2)),CYAN)
	label(59,501,"WASD Ходьба   E Ящик   T Инвентарь   M Звук "+("−" if mute else "+"),15,GREY)
	label(59,524,"Убийств   %d     /     Плазма 8%%   •   Рельсотрон 3%%"%record,15,CYAN)

func _draw():
	if mode=="workshop":
		workshop.draw(self)
		return
	if mode=="menu":
		menu()
		return
	draw_set_transform(-cam*ZOOM,0.0,Vector2.ONE*ZOOM)
	warehouse()
	arena_world()
	draw_set_transform(Vector2.ZERO)
	arena_hud()
	if pending_weapon>=0:
		weapon_offer()
		return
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
