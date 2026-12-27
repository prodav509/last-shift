extends Node2D

var workshop=preload("res://workshop.gd").new()

const LOOT = ["Магнит","Кристалл","Катушка","Часы","Пила","Аптечка","Турбина","Лазер","Импульсный модуль","Щит","Плазменный орб","Токсичная капсула","Отражатель"]
const DESC = [
	"Притягивает монеты и опыт.",
	"Замедляет врагов на 32%.",
	"Молния перескакивает между врагами. До 10 целей.",
	"Ускоряют атаки, но враги появляются чаще.",
	"Бьёт всех врагов вокруг героя.",
	"Лечит при сборе золота. При высоком здоровье лечение слабее.",
	"Ускоряет передвижение героя.",
	"Усиливает урон рельсотрона.",
	"Ускоряет стрельбу рельсотрона.",
	"Поглощает урон и восстанавливается после паузы.",
	"Периодически поражает врагов вокруг героя.",
	"Создаёт облако яда под выбранным врагом.",
	"Возвращает часть урона атакующему."
]
const HERO = ["Охранник","Грузчик","Наёмник"]
const HERO_WEAPON = ["Пистолет","Дробовик","Автомат"]
const HERO_HP = [100,100,100]
const HERO_COAT = [Color("ffbe51"),Color("66e5e0"),Color("c79aff")]
const LOADER_KILLS = 150
const GOLD = Color("ffbe51")
const CYAN = Color("66e5e0")
const RED = Color("ff565d")
const WHITE = Color("edf4eb")
const DARK = Color("09121d")
const GREY = Color("9aafbd")
const ITEM_COLORS = [Color("ff6b6b"),Color("4fd8ff"),Color("ffad5c"),Color("ffe066"),Color("c6d8e6"),Color("6fe0a0"),Color("66e5e0"),Color("ff6fa5"),Color("a78bfa"),Color("58caff"),Color("c68aff"),Color("a7ef57"),Color("4fe7cd")]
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
const RARITY_COMMON = WHITE
const RARITY_EPIC = Color("c77dff")
const EPIC_TEXT = Color("d89aff")
const HERO_ROWS = [Rect2(58,286,395,44),Rect2(58,335,395,44),Rect2(58,384,395,44)]
const MENU_START = Rect2(58,434,395,44)
const PANEL_SIZE=Vector2(394,60)
const PANEL_MARGIN=10.0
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
const RIFLE_BASE_DAMAGE = 4.95
const RIFLE_SOFT_PACE=4.8
const RIFLE_EXTRA_PACE_GAIN=0.35
const RIFLE_MIN_INTERVAL=0.065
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
const MAX_LEVEL=20
const ORB=10
const TOXIN=11
const REFLECT=12
const SLOT_LIMIT=4
const COMBAT_ITEMS=[1,2,4,SHIELD,ORB,TOXIN,REFLECT]
var kit=preload("res://gear.gd").new()
var ui=preload("res://interface.gd").new()
var last_kills=0
var reactor=false
var final_prize=""
var intro=0.0
const INTRO_SECONDS=3.35
const ARRIVAL=2.15
const MAX_SAWS=4
var rarities=[]
var excluded=[]
var bans=3
var rerolls=3
var excluding=false
var crate_rank=0
const CRATE_CARD=Rect2(208,112,544,304)
var death_cause=""
var death_amount=0.0
var wave_total=0
var wave_remaining=0
var wave_kills=0
var spirits_down=0
var spirit_light=0.0
var spirit_range=0.0
var synergy_queue=[]
const SHIELD_RECHARGE_DELAY=5.0
const SHIELD_REFILL_TIME=25.0
const STANDARD_POOL=[0,1,2,3,4,5,6,SHIELD,ORB,TOXIN,REFLECT]
var shield=0.0
var shield_delay=0.0
const MAX_WAVES = 20
const BOSS_WAVES = [5,10,15,20]
const LATE_COUNT_PER_WAVE = 2
const LATE_HEALTH_COEF = 0.15
const LATE_SPEED_PER_WAVE = 16.0
const SPAWN_BASE_FLOOR = 0.12
const SPAWN_FLOOR = 0.10
const BRUTE_FIRST = 3.2
const BRUTE_WINDUP = 1.25
const BRUTE_RADIUS = 92.0
const BRUTE_DAMAGE = 24
const BRUTE_COOLDOWN = 5.0
const BRUTE_BASE_HP=126.0
const BRUTE_LIMIT=3
const BRUTE_NEAR_RANGE=105.0
const BRUTE_SWEEP_WINDUP=0.72
const BRUTE_SWEEP_RADIUS=116.0
const BRUTE_SWEEP_HALF=1.10
const BRUTE_SWEEP_DAMAGE=22.0
const BRUTE_LEAD_TIME=0.9
const BRUTE_SPEED_MULT=0.99
const BOSS_ATTACK_INTERVAL_P1=2.052
const CORE_RHYTHM=[1.012,1.0736,0.9064,1.0208,1.2144,0.9416]
const CORE_PHASE1_INTERVAL=1.90836
const CORE_SHIELD_RATIO=0.06
const CORE_SAFE_RECT=Rect2(250,170,940,500)
const CORE_HAZARD_TICK=0.5
const CORE_HAZARD_HP_PER_TICK=0.03
const CORE_HAZARD_MIN_DAMAGE=4.0
const BACKPACK_DAMAGE=0.68
const BACKPACK_LEVEL_DAMAGE=0.034
const BACKPACK_INTERVAL=0.085
const BACKPACK_RANGE=270.0
const BACKPACK_SHOT_SPEED=520.0
const VEST_ID="impulse_vest"
const DRONE_ID="assistant_drone"
const CORE_ID="warehouse_core"
const VEST_DURATION=2.0
const VEST_COOLDOWN=25.0
const VEST_TRIGGER_RADIUS=155.0
const VEST_PUSH_RADIUS=144.0
const VEST_PUSH_DISTANCE=64.0
const VEST_DAMAGE_REDUCTION=0.20
const DRONE_INTERVAL=2.2
const DRONE_RANGE=300.0
const DRONE_DAMAGE=10.0
const DRONE_LEVEL_DAMAGE=0.35
const DRONE_TARGETS=3
const HEART_NORMAL_CHANCE=0.02
const HEART_BRUTE_CHANCE=0.03
const HEART_NORMAL_HEAL=0.05
const HEART_BRUTE_HEAL=0.10
const HEART_PICKUP_RADIUS=40.0

const RESULT_AGAIN=Rect2(214,362,252,54)
const RESULT_HEROES=Rect2(494,362,252,54)
const RESULT_DAMAGE=Rect2(370,431,220,31)
const DAMAGE_CLOSE_BUTTON=Rect2(678,76,146,30)
const MODULE_NOTICE=Rect2(10,52,268,42)
const MODULE_NOTICE_TIME=3.8
const CARGO_DRAW_SIZE=44.0
const BOSS_CHEST_SCALE=2.4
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
const PICKUP_RADIUS_MULT=1.10
const XP_BLUE=Color("359bff")
var effects = []
var boxes = []
var gear = []
var hp = 100.0
var cap = 100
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
var music=preload("res://music.gd").new()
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
var boot_trail=[]

const WEAPONS=["Пистолет","Дробовик","Автомат","Рельсотрон","Плазменная пушка"]
const BLUE=Color("50acff")
const PLASMA_DROP_RATE=0.08
const BOSS_NAMES={5:"НАДЗИРАТЕЛЬ",10:"ТАРАН",15:"ПРИЗЫВАТЕЛЬ",20:"ЯДРО СКЛАДА"}
const BOSS_HEALTH_BUFF={5:1.38,10:1.33,15:1.43,20:1.38}
const BOSS_DAMAGE_BUFF={5:1.22,10:1.25,15:1.30,20:1.38}
const BOSS_ENERGY_DAMAGE=10.0
const BOSS_REWARD_WEIGHTS=[0.60,0.30,0.10]
const BOSS_REWARD_ROLLS={"rare":0.30,"epic":0.10}
const BACKPACK_ID="backpack_minigun"
const BOSS_REWARD_TABLES={
	5:["reserved_warden_1","plate",VEST_ID],
	10:["reserved_ram_1","boots",BACKPACK_ID],
	15:["reserved_summoner_1","sphere",DRONE_ID],
	20:["reserved_core_1","reactor",CORE_ID],
}
const BOSS_REWARD_INFO={
	BACKPACK_ID:{"name":"Рюкзак с мини-пулемётом","rarity":"ЭПИЧЕСКИЙ","badge":"СПИНА","color":RARITY_EPIC,"bonus":"Мини-пулемёт стреляет каждые 0,085 с в радиусе 270 px"},
	VEST_ID:{"name":"Импульсный жилет","rarity":"ЭПИЧЕСКИЙ","badge":"КОРПУС","color":RARITY_EPIC,"bonus":"Раз в 25 с отталкивает врагов и снижает урон на 20% на 2 с"},
	DRONE_ID:{"name":"Дрон-помощник","rarity":"ЭПИЧЕСКИЙ","badge":"ПОМОЩНИК","color":RARITY_EPIC,"bonus":"Бьёт до 3 целей каждые 2,2 с и сбрасывает бомбы"},
	CORE_ID:{"name":"Осколок Ядра","rarity":"ЭПИЧЕСКИЙ","badge":"НАВСЕГДА","color":RARITY_EPIC,"bonus":"Спутник навсегда. Не влияет на бой"},
	"plate":{"name":"Бронепластина","rarity":"РЕДКАЯ","badge":"Пассивная","color":BLUE,"bonus":"Сразу даёт 20 ОЗ и повышает максимум на 20"},
	"boots":{"name":"Реактивные ботинки","rarity":"РЕДКАЯ","badge":"Пассивная","color":BLUE,"bonus":"После удара +15% скорости на 3 с. Перезарядка 20 с"},
	"sphere":{"name":"Энергетическая сфера","rarity":"РЕДКАЯ","badge":"Пассивная","color":BLUE,"bonus":"Блокирует один снаряд каждые 20 с"},
	"reactor":{"name":"Осколок реактора","rarity":"РЕДКАЯ","badge":"Профиль","color":BLUE,"bonus":"Остаётся в коллекции навсегда. Не влияет на бой"},
}
const LOOT_CARD_X=285.0
const LOOT_CARD_Y=52.0
const LOOT_CARD_W=268.0
const LOOT_CARD_H=42.0
const LOOT_SHOW_TIME=3.0
const LOOT_FADE_IN=0.24
const LOOT_FADE_OUT=0.42
const XP_WAVE_STEP=0.02
const XP_BASE=[0.75,0.80,1.60,8.00,3.00]
const CHOICE_WEAPON=100
const BONUS_POOLS=[
	["pull","extra"],["frost","ice_damage","ice_crit","slow"],
	["volt","reach","links"],["haste","amplify"],
	["teeth","saw_crit","spin","blade","orbit"],["heal","capacity","recovery"],
	["stride","sprint"],["laser","rail_speed","rail_crit"],["cycle","pierce"],["recharge"],
	["pulse","wave_radius","pulse_rate"],["acid","cloud","linger"],["mirror","reset"]
]
const BONUS_LABELS={
	"pulse":"Урон +8","wave_radius":"Радиус +6,9%","pulse_rate":"Частота +10%",
	"acid":"Урон +3","cloud":"Радиус +11,5%","linger":"Время действия +0,5 с",
	"mirror":"Возврат урона +8%","reset":"Частота отражения +12%",
	"pull":"Радиус подбора +12,8%","extra":"Монеты и опыт +10%",
	"frost":"Радиус +11,1%","ice_damage":"Урон +8","ice_crit":"Шанс крита +5%","slow":"Замедление +4%",
	"volt":"Урон +8","reach":"Дальность +9,8%","links":"Целей +1",
	"haste":"Частота атак +8%","amplify":"Частота атак +2% за уровень",
	"teeth":"Урон +8","saw_crit":"Шанс крита +5%","spin":"Скорость вращения +15%","blade":"Количество пил +1","orbit":"Радиус вращения +8,3%",
	"heal":"Лечение за золото +0,12 ОЗ","capacity":"Запас ОЗ +12","recovery":"Лечение за уровень +6 ОЗ",
	"stride":"Скорость передвижения +4,7%","sprint":"Скорость после удара +15%",
	"laser":"Урон +9,3","rail_speed":"Частота стрельбы +12%","rail_crit":"Шанс крита +5%",
	"plating":"Запас +3","recharge":"Заряд +2 за 20 убийств",
	"cycle":"Частота стрельбы +15%","pierce":"Пробитие +1 цель",
	"accel":"Скорость притяжения +10%","ward":"Восстановление +10%",
	"bounce":"Урон отражения +4","arc":"Частота молнии +8%",
	"winter":"+2 урона за уровень","momentum":"Скорость передвижения +3%",
	"burst":"Лечение +2 ОЗ за 10 убийств","conduct":"Урон рельсотрона +4%","reserve":"Запас ОЗ +2"
}
const CRATE_EXTRA={
	0:["accel"],1:["winter"],2:["arc"],3:["burst"],6:["momentum"],
	7:["conduct"],8:["conduct"],9:["ward"],12:["bounce","reserve"]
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
var pending_weapon_announce=true
var held_id=0
var saw_angle=0.0
var ice_cd=0.0
var gait=0.0
var anim_time=0.0
var kick_length=0.1
var player_vel=Vector2.ZERO
var boss_chests=[]
var boss_trophies=[]
var hearts=[]
var hearts_spawned=0
var hearts_picked=0
var heart_healed=0.0
var heart_normal_dropped=0
var heart_brute_dropped=0
var heart_normal_picked=0
var heart_brute_picked=0
var back_item=""
var backpack_cd=0.0
var backpack_aim=Vector2.RIGHT
var backpack_kick=0.0
var backpack_alt=false
var vest_owned=false
var drone_owned=false
var vest_origin=Vector2.ZERO
var vest_time=0.0
var vest_cd=0.0
var drone_cd=0.0
var drone_flash=0.0
var drone_aim=Vector2.DOWN
const BOMB_RADIUS=86.0
const BOMB_DAMAGE=42.0
const BOMB_INTERVAL=8.8
var bomb_cd=0.0
const SORTIE=0.90
const FALL=0.28
const RETURN_TIME=0.62
var drone_flight=false
var drone_mark=Vector2.ZERO
var drone_launch=Vector2.ZERO
var drone_return=0.0
var bomb_flash=0.0
var core_unlocked=false
var core_zone_timer=0.0
var damage_stats={}
var damage_panel_open=false
var damage_panel_prev_mode="run"
var damage_panel_key=KEY_F3
const ARMOR_FROM_WAVE=11
const ARMOR_REDUCTION=0.10
const RIFLE_LEAD=0.75
const SYNERGIES=[
	{"id":"storm","name":"Ледяная молния","a":1,"b":2,"desc":"Молния охлаждает поражённых: замедление 1,8 с","bonus":"Молния замедляет цели"},
	{"id":"whirl","name":"Вихрь","a":4,"b":6,"desc":"Пилы вращаются на 22% быстрее","bonus":"Визуал: ускоренное вращение"},
	{"id":"regen","name":"Регенерация","a":SHIELD,"b":5,"desc":"При полном Щите лечение на 20% эффективнее","bonus":"Визуал: зелёный импульс лечения"},
	{"id":"collect","name":"Ускоренный сбор","a":0,"b":3,"desc":"Монеты и опыт притягиваются в 1,65 раза быстрее","bonus":"Визуал: золотой след подбора"},
	{"id":"overload","name":"Перегрузка","a":ORB,"b":2,"desc":"30% шанса запустить цепную молнию при импульсе"},
	{"id":"brittle","name":"Хрупкий лёд","a":TOXIN,"b":1,"desc":"Яд наносит на 40% больше урона замедленным врагам"},
	{"id":"return","name":"Ответный импульс","a":REFLECT,"b":ORB,"desc":"Отражение приближает следующий импульс на 0,8 с"}
]
const SYNERGY_NOTICE=Rect2(560,52,268,42)
var active_synergies={}
var synergy_notice={}
var synergy_notice_time=0.0
var inventory_synergy_open=false
const ACCIDENT_CHANCE=0.20
const ACCIDENT_WARNING=2.6
const ACCIDENT_VISION=195.0
const ENERGY_NAMES=["Плазменная сфера","Цепная искра","Штормовое поле","Кристальный страж","Разрядный колосс"]
const ENERGY_COLORS=[Color("ff73c8"),Color("ffe66d"),Color("7cc7ff"),Color("9b8cff"),Color("ff8a5c")]
var accident_planned_wave=-1
var accident_stage=0
var accident_timer=0.0
var accident_alarm_cd=0.0
var accident_chest={}
var energy_zones=[]
var module_notices=[]
var module_current={}
var module_time=0.0
var inventory_cursor=0

func bonus(key):
	return perks.get(key,0)

func is_special_bonus(key):
	for pool in CRATE_EXTRA.values():
		if key in pool: return true
	return false

func keys_have_special(keys):
	for key in keys:
		if is_special_bonus(key): return true
	return false

func synergy_def(id):
	for entry in SYNERGIES:
		if entry.id==id: return entry
	return {}

func synergy_active(id):
	return bool(active_synergies.get(id,false))

func synergy_pair_ready(entry):
	return gear[int(entry.a)]>=5 and gear[int(entry.b)]>=5

func refresh_synergies():
	for entry in SYNERGIES:
		var id=entry.id
		if synergy_pair_ready(entry) and not synergy_active(id):
			active_synergies[id]=true
			synergy_queue.append(entry)
			update_synergy(0)
			sound(1)

func is_slowed(m):
	return is_chilled(m) or float(m.get("frost_stun",0.0))>0.0

func update_synergy(dt):
	synergy_notice_time=maxf(0.0,synergy_notice_time-dt)
	if synergy_notice_time<=0:
		synergy_notice={}
		if not synergy_queue.is_empty():
			synergy_notice=synergy_queue.pop_front()
			synergy_notice_time=3.0

func draw_synergy_notice():
	if synergy_notice.is_empty(): return
	var d=synergy_notice.duplicate()
	d.merge({"type":"sync","color":CYAN,"badge":"Синергия активна"})
	ui.toast(self,SYNERGY_NOTICE,d,minf(1,synergy_notice_time/0.35))

func roll_bonus(item,crate=false,pending_rank=0):
	var pool=BONUS_POOLS[item].duplicate()
	if crate: pool.append_array(CRATE_EXTRA.get(item,[]))
	if item==REFLECT and kit.ratio(self)+0.03*(pending_rank if crate else 1)+0.08>0.95001: pool.erase("mirror")
	if item==2 and coil_targets(pending_rank if crate else 1)>=10: pool.erase("links")
	if saw_radius()>=100: pool.erase("orbit")
	if bonus("blade")>=MAX_SAWS-1: pool.erase("blade")
	if bonus("slow")>=10: pool.erase("slow")
	for key in ["saw_crit","ice_crit","rail_crit"]:
		if bonus(key)>=20: pool.erase(key)
	# Если все три ограниченных улучшения пилы исчерпаны, оставляем третий вариант.
	if crate and item==4 and pool.size()<3: pool.append("reserve")
	pool.shuffle()
	var roll=randf()
	if crate: return pool.slice(0,3 if roll<0.10 else (2 if roll<0.40 else 1))
	return pool.slice(0,2 if roll<0.20 else 1)

func apply_bonuses(keys):
	for key in keys:
		perks[key]=bonus(key)+1
		if key=="plating": shield+=3
		if key in ["capacity","reserve"]:
			var extra=12 if key=="capacity" else 2
			cap+=extra
			hp+=extra

func item_color(id):
	return [WHITE,WHITE,BLUE,RARITY_EPIC][rarities[id]]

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
	texture_filter=CanvasItem.TEXTURE_FILTER_NEAREST
	for key in ITEM_ART: icons.append(art_texture(key))
	cargo_art=art_texture("cargo")
	profile.load(save_path)
	workshop.read_profile(profile)
	last_kills=int(profile.get_value("stats","last_kills",0))
	reactor=bool(profile.get_value("stats","reactor",false))
	record = profile.get_value("stats","kills",0)
	boss10 = bool(profile.get_value("stats","boss10",false))
	core_unlocked = bool(profile.get_value("stats","core_unlocked",false))
	for freq in [175,680,80,440,1100,620,825]:
		var stream = AudioStreamWAV.new()
		stream.mix_rate = 22050
		stream.format = AudioStreamWAV.FORMAT_16_BITS
		var data = PackedByteArray()
		var alarm=freq in [620,825]
		var samples=5000 if alarm else 2200
		data.resize(2*samples)
		for i in samples:
			var t = i / float(samples)
			if alarm:
				var phase=TAU*freq*i/stream.mix_rate
				var envelope=smoothstep(0,0.08,t)*smoothstep(0,0.22,1-t)
				data.encode_s16(i*2,int(3900*(sin(phase)+0.23*sin(phase*3))*envelope))
				continue
			data.encode_s16(i*2,int(6500*sin(freq*0.628*t*(1.0-0.35*t))*pow(1-t,3)))
		stream.data = data
		var player = AudioStreamPlayer.new()
		player.stream = stream
		add_child(player)
		sounds.append(player)
	music.attach(self)

func sound(i):
	if not mute and not test_mode:
		sounds[i].play()

func desired_music_key():
	for m in mobs:
		if m.kind==3:
			if wave==20 and m.phase==2: return "core_overload"
			return "boss%d"%wave
	return "run"

func sync_music():
	if mode in ["run","pause"]:
		music.play(desired_music_key())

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
	boot_trail.clear()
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
	gear.resize(LOOT.size())
	gear.fill(0)
	rarities.resize(LOOT.size())
	rarities.fill(1)
	excluded.clear()
	bans=3
	rerolls=3
	excluding=false
	crate_rank=0
	death_cause=""
	death_amount=0
	kit.reset()
	final_prize=""
	ui.reset()
	intro=0
	spirit_light=0
	spirit_range=0
	spirits_down=0
	synergy_queue.clear()
	shield=0.0
	shield_delay=0.0
	player_vel=Vector2.ZERO
	boss_chests.clear()
	boss_trophies.clear()
	hearts.clear()
	hearts_spawned=0
	hearts_picked=0
	heart_healed=0.0
	heart_normal_dropped=0
	heart_brute_dropped=0
	heart_normal_picked=0
	heart_brute_picked=0
	back_item=""
	vest_owned=false
	drone_owned=false
	vest_time=0.0
	vest_cd=0.0
	drone_cd=0.0
	drone_flash=0.0
	drone_aim=Vector2.DOWN
	drone_flight=false
	bomb_cd=3.0
	drone_return=0.0
	bomb_flash=0.0
	core_zone_timer=0.0
	module_notices.clear()
	module_current={}
	module_time=0.0
	damage_stats.clear()
	damage_panel_open=false
	active_synergies.clear()
	synergy_notice={}
	synergy_notice_time=0.0
	inventory_synergy_open=false
	accident_stage=0
	accident_timer=0.0
	accident_chest={}
	energy_zones.clear()
	accident_planned_wave=-1
	backpack_cd=0.0
	backpack_kick=0.0
	backpack_aim=Vector2.RIGHT
	backpack_alt=false
	inventory_cursor=0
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
	pending_weapon_announce=true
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
	if not test_mode:
		var accident_rng=RandomNumberGenerator.new()
		accident_rng.randomize()
		if accident_rng.randf()<ACCIDENT_CHANCE:
			var accident_pool=[]
			for w in range(2,20):
				if not w in BOSS_WAVES: accident_pool.append(w)
			accident_planned_wave=accident_pool[accident_rng.randi_range(0,accident_pool.size()-1)]
	gun = 0
	zap = 0
	saw = 0
	safe = 0
	rest = 0
	begin_wave()
	sync_music()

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
	return 0.05+0.005*(wave-11)

func can_spawn_brute():
	if left<=4: return false
	var count=0
	for enemy in mobs:
		if enemy.kind==4: count+=1
	return count<BRUTE_LIMIT

func xp_wave_scale(w):
	return 1.0+XP_WAVE_STEP*(w-1)

func enemy_xp(kind,w=0):
	if w<=0: w=wave
	if kind==5: return XP_BASE[1]*2.0*xp_wave_scale(w)
	return XP_BASE[kind]*xp_wave_scale(w)

func xp_need():
	var progress=clampf((level-1)/39.0,0.0,1.0)
	return (level+6)*(1.0+0.25*progress*progress)

func update_camera():
	cam=Vector2(clamp(pos.x-VIEW_W/2.0,0.0,WORLD_W-VIEW_W),clamp(pos.y-VIEW_H/2.0,0.0,WORLD_H-VIEW_H))

func shield_max():
	return gear[SHIELD]*SHIELD_UNIT+bonus("plating")*3

func is_combat_item(i):
	return i in COMBAT_ITEMS

func combat_count():
	var n=0
	for i in COMBAT_ITEMS:
		if gear[i]>0: n+=1
	return n

func can_offer_item(i):
	if i in excluded or i<0 or i>=LOOT.size() or gear[i]>=MAX_LEVEL: return false
	if i in [7,8] and rail_level<=0: return false
	if is_combat_item(i) and gear[i]<=0 and combat_count()>=SLOT_LIMIT: return false
	return true

func add_item_rank(item,rank):
	if not can_offer_item(item): return 0
	var gained=min(rank,MAX_LEVEL-gear[item])
	if gained<=0: return 0
	gear[item]+=gained
	if item==SHIELD: shield=min(shield_max(),shield+SHIELD_UNIT*gained)
	refresh_synergies()
	return gained

func begin_wave():
	wave_kills=kills
	intro=0
	fields.clear()
	if wave==accident_planned_wave and accident_stage==0 and wave not in BOSS_WAVES:
		accident_planned_wave=-1
		spirits_down=0
		spirit_light=0
		spirit_range=0
		accident_stage=1
		accident_timer=ACCIDENT_WARNING
		accident_alarm_cd=0.0
		left=0
		spawn_cd=0
		boxes=[]
		mobs.clear()
		notify("АВАРИЯ НА СКЛАДЕ   •   СИСТЕМА ПИТАНИЯ НЕСТАБИЛЬНА",Color("ffb14e"))
		sound(2)
		sync_music()
		return
	left = wave_enemy_count()
	spawn_cd = 0
	boxes = BOXES.duplicate()
	boxes.shuffle()
	boxes.resize(4)
	if wave in BOSS_WAVES:
		spawn(3)
		mobs.back().p=Vector2(WORLD_W,WORLD_H)*0.5
		mobs.back().aim=mobs.back().p
		intro=INTRO_SECONDS
	notify("ВОЛНА %02d   /   %d"%[wave,MAX_WAVES] + ("    •    "+BOSS_NAMES[wave] if wave in BOSS_WAVES else ""),GOLD)
	sync_music()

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
		1: return "+%d к радиусу замедления   •   +%s к урону льда"%[13*rank,num(3.25*rank)]
		2: return "+%s к урону молнии   •   Целей %d"%[num(4.7*rank),coil_targets()]
		3: return "+%s%% к темпу атак   •   +%d%% к темпу появления врагов"%[num((0.11+0.02*bonus("amplify"))*rank*100.0,1),16*rank]
		4: return "+%s к урону пилы"%num(6.2*rank)
		5: return "+%s ОЗ за золото • от 85%% ОЗ вдвое меньше"%num(PICKUP_HEAL*rank*(1.0-0.065*threat()),3)
		6: return "+%d к скорости передвижения"%[10*rank]
		SHIELD: return "+%d щита   •   Плавное восстановление после паузы"%(SHIELD_UNIT*rank)
		ORB: return "+%d к урону импульса"%(rank*7)
		TOXIN: return "+%s к урону яда"%num(rank*3.2)
		REFLECT: return "+%d%% отражённого урона"%(rank*3)
		7: return "+%s к урону рельсотрона"%num(RAIL_LASER_BONUS*rank*0.93)
		_:
			var before=max(0,gear[8]-rank)
			var gain=((1.0+IMPULSE_BOOST*gear[8])/(1.0+IMPULSE_BOOST*before)-1.0)*100.0
			return "+%s%% к темпу рельсотрона"%num(gain,1)

func weapon_loot_bonus(id,old_rank,new_rank,is_new):
	if is_new:
		var interval=weapon_interval(id,attack_pace())
		return "Урон %s   •   Интервал %s с   •   Дальность %s"%[num(weapon_damage(id,new_rank),1),num(interval,2),num(attack_range(id),2)]
	var gain=weapon_damage(id,new_rank)-weapon_damage(id,old_rank)
	var text="Урон +%s   •   Темп +15%% от базы"%num(gain,2)
	if id==1 and new_rank==4: text+="   •   +1 цель"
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
	if loot_elapsed>=loot_duration():
		loot_current={}
		loot_elapsed=0.0
		next_loot()

func loot_duration():
	return LOOT_SHOW_TIME+maxf(0,loot_card_rect().size.y-LOOT_CARD_H)/34.0

func loot_alpha():
	if loot_current.is_empty(): return 0.0
	if loot_elapsed<LOOT_FADE_IN: return clampf(loot_elapsed/LOOT_FADE_IN,0.0,1.0)
	if loot_elapsed>loot_duration()-LOOT_FADE_OUT: return clampf((loot_duration()-loot_elapsed)/LOOT_FADE_OUT,0.0,1.0)
	return 1.0

func enqueue_module_notice(id,part,source):
	module_notices.append({"id":id,"part":part,"source":source})
	if module_current.is_empty(): next_module_notice()

func next_module_notice():
	if module_current.is_empty() and not module_notices.is_empty():
		module_current=module_notices.pop_front()
		module_time=0.0

func update_module_notice(dt):
	if module_current.is_empty():
		next_module_notice()
		return
	module_time+=dt
	if module_time>=MODULE_NOTICE_TIME:
		module_current={}
		module_time=0.0
		next_module_notice()

func module_notice_alpha():
	if module_current.is_empty(): return 0.0
	if module_time<0.22: return clampf(module_time/0.22,0.0,1.0)
	if module_time>MODULE_NOTICE_TIME-0.4: return clampf((MODULE_NOTICE_TIME-module_time)/0.4,0.0,1.0)
	return 1.0

func draw_module_notice():
	if module_current.is_empty(): return
	var fade=module_notice_alpha()
	if fade<=0.0: return
	var id=int(module_current["id"]); var part=int(module_current["part"])
	ui.toast(self,MODULE_NOTICE,{"type":"module","id":[id,part],"color":workshop.COLORS[part],"name":workshop.part_name(id,part),"badge":"Открыто  •  "+WEAPONS[id]},fade)

func finish(win):
	wave_remaining=left+mobs.size()
	wave_total=wave_remaining+kills-wave_kills
	music.stop()
	pending_weapon=-1
	damage_panel_open=false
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
	boss_chests.clear()
	hearts.clear()
	module_notices.clear()
	module_current={}
	module_time=0.0
	if win: unlock_mercenary()
	bank_kills()
	sound(4 if win else 2)

func bank_kills():
	last_kills=kills
	record += kills
	if not test_mode:
		profile.set_value("stats","last_kills",last_kills)
		profile.set_value("stats","kills",record)
		profile.save(save_path)

func unlock_mercenary():
	if boss10: return
	boss10 = true
	if not test_mode:
		profile.set_value("stats","boss10",true)
		profile.save(save_path)

func leave_to_menu():
	music.stop()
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
	boss_chests.clear()
	hearts.clear()
	module_notices.clear()
	module_current={}
	module_time=0.0
	rail_pop = 0.0
	rail_show = 0.0

func _notification(what):
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT and mode=="run" and level_choices.is_empty(): mode="pause"

func open_workshop():
	workshop.gun=hero
	workshop.cursor=0
	workshop.preview_part=-1
	workshop.preview_gun=-1
	mode="workshop"

func _input(e):
	if e is InputEventMouseMotion and not level_choices.is_empty():
		for i in level_choices.size():
			if choice_rect(i).has_point(e.position): choice_cursor=i
	if mode=="workshop":
		workshop.input(self,e)
		return
	if e is InputEventKey and e.pressed and not e.echo:
		var k = e.physical_keycode
		if k==KEY_M: mute = not mute
		if intro>0 and mode in ["run","pause"] and k not in [KEY_ESCAPE,KEY_P,KEY_Q]: return
		if k==KEY_H:
			if mode in ["run","pause","won","dead"] and not inventory_open and level_choices.is_empty() and pending_weapon<0:
				damage_panel_open=not damage_panel_open
				if damage_panel_open:
					damage_panel_prev_mode=mode
					if mode=="run": mode="pause"
				elif damage_panel_prev_mode=="run": mode="run"
				return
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
			ui.reset()
			ui.step(self,0)
			inventory_synergy_open=false
		elif k==KEY_Y and inventory_open:
			inventory_synergy_open=not inventory_synergy_open
		elif k==KEY_Q and (mode=="pause" or inventory_open):
			leave_to_menu()
		elif inventory_open:
			if k in [KEY_W,KEY_UP]: ui.step(self,-1)
			elif k in [KEY_S,KEY_DOWN]: ui.step(self,1)
			elif k in [KEY_ESCAPE,KEY_P]: inventory_open = false
		elif k in [KEY_ESCAPE,KEY_P]:
			mode="pause" if mode=="run" else "run"
		elif mode=="run" and k==KEY_E:
			var chest=nearby_boss_chest()
			if accident_stage==3 and not accident_chest.is_empty() and pos.distance_to(accident_chest.p)<62.0:
				open_accident_chest(accident_chest)
			elif chest!=null: open_boss_chest(chest)
			else: buy()
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		if damage_panel_open:
			if DAMAGE_CLOSE_BUTTON.has_point(e.position): damage_panel_open=false
			return
		if pending_weapon>=0:
			for i in 3:
				if LEVEL_CARDS[i].has_point(e.position): resolve_weapon(i)
			return
		if inventory_open:
			ui.click(self,e.position)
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
			for i in 3:
				if choice_action_rect(i).has_point(e.position):
					choice_action(i)
					return
			for i in level_choices.size():
				if choice_rect(i).has_point(e.position):
					choose_item(i)
					break
		elif mode=="pause" and not inventory_open:
			if PAUSE_CONTINUE.has_point(e.position): mode="run"
			elif PAUSE_EXIT.has_point(e.position): leave_to_menu()
		elif mode in ["won","dead"]:
			if RESULT_AGAIN.has_point(e.position): start()
			elif RESULT_HEROES.has_point(e.position): mode="menu"
			elif RESULT_DAMAGE.has_point(e.position): damage_panel_open=true

func price():
	return 7+8*opened

func money(value):
	return ("%d" % int(value)) if is_equal_approx(value,round(value)) else ("%.2f"%value).replace(".",",")

func nearby():
	for p in boxes:
		if pos.distance_to(p)<49: return p
	return null

func nearby_boss_chest():
	for chest in boss_chests:
		if pos.distance_to(chest["p"])<54: return chest
	return null

func roll_boss_reward(boss_wave,roll):
	var table=BOSS_REWARD_TABLES[boss_wave]
	return table[0 if roll<BOSS_REWARD_WEIGHTS[0] else (1 if roll<1.0-BOSS_REWARD_WEIGHTS[2] else 2)]

func roll_boss_rewards(boss_wave,rare_roll,epic_roll):
	# Обычная категория (60%) пока отложена. Редкая и эпическая проверяются независимо.
	var table=BOSS_REWARD_TABLES[boss_wave]
	var rewards=[]
	if rare_roll<BOSS_REWARD_ROLLS.rare: rewards.append(table[1])
	if epic_roll<BOSS_REWARD_ROLLS.epic: rewards.append(table[2])
	return rewards

func unlock_core():
	if core_unlocked: return false
	core_unlocked=true
	if not test_mode:
		profile.set_value("stats","core_unlocked",true)
		if profile.save(save_path)!=OK: push_error("Не удалось сохранить Ядро склада")
	return true

func grant_boss_reward(id):
	if not BOSS_REWARD_INFO.has(id):
		notify("В сундуке нет особой награды",GREY)
		return
	if id=="plate" and not boss_trophies.has(id):
		cap+=20
		hp+=20
	if id=="reactor" and not reactor:
		reactor=true
		if not test_mode:
			profile.set_value("stats","reactor",true)
			if profile.save(save_path)!=OK: push_error("Не удалось сохранить осколок")
	if id in [CORE_ID,"reactor"]: final_prize=id
	var info=BOSS_REWARD_INFO[id]
	match id:
		BACKPACK_ID: back_item=id
		VEST_ID: vest_owned=true
		DRONE_ID: drone_owned=true
		CORE_ID: unlock_core()
		_:
			if not boss_trophies.has(id): boss_trophies.append(id)
	var card_type="backpack" if id==BACKPACK_ID else "unique"
	enqueue_loot({"type":card_type,"id":id,"name":info["name"],"color":info["color"],"rarity":info["rarity"],"badge":info["badge"],"bonus":info["bonus"]})
	sound(4)

func open_boss_chest(chest):
	if not boss_chests.has(chest): return
	boss_chests.erase(chest)
	var rewards=roll_boss_rewards(chest["wave"],randf(),randf())
	for id in rewards:
		grant_boss_reward(id)
	if rewards.is_empty():
		notify("Сундук пуст • обычная награда ещё не добавлена",GREY)

func weapon_color(id):
	return RARITY_EPIC if id==3 else (BLUE if id==4 else RARITY_COMMON)

func box_weapon(roll):
	if roll<RAIL_DROP_RATE: return 3
	if roll<RAIL_DROP_RATE+PLASMA_DROP_RATE: return 4
	if roll<0.20: return hero
	return -1

func weapon_allowed(id):
	return id==hero or id in [3,4]

func can_roll_weapon(id):
	return not (CHOICE_WEAPON+id) in excluded and weapon_allowed(id) and (not weapons.has(id) or ranks[id]<MAX_LEVEL)

func offer_weapon(id,announce=true):
	if not can_roll_weapon(id): return
	pending_weapon=id
	pending_weapon_announce=announce
	if not weapons.has(id) and weapons.has(-1): resolve_weapon(weapons.find(-1),announce)

func resolve_weapon(slot,announce=null):
	var id=pending_weapon
	var show_card=pending_weapon_announce if announce==null else bool(announce)
	if not can_roll_weapon(id):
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
	if show_card:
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
	var pool=item_pool()
	var id=box_weapon(randf())
	if not can_roll_weapon(id): id=-1
	if pool.is_empty() and id<0:
		notify("Улучшения исчерпаны • монеты сохранены",GREY)
		return
	boxes.erase(p)
	coins-=cost
	opened+=1
	workshop.box_reward(self)
	if id>=0:
		offer_weapon(id)
		return
	var roll=randf()
	var item=pool.pick_random()
	var rank=3 if roll<0.08 else (2 if roll<0.36 else 1)
	if is_combat_item(item) and gear[item]==0:
		offer_crate(item,rank)
	else:
		give_item(item,rank,true)

func offer_crate(item,rank):
	crate_rank=rank
	level_choices=[item]
	choice_cursor=0
	offers=[roll_bonus(item,true,rank)]
	sound(3)

func give_item(item,rank,crate=false,preview=null):
	var before=gear[item]
	var actual=add_item_rank(item,rank)
	if actual==0: return
	rarities[item]=maxi(rarities[item],rank)
	var keys=preview if preview!=null else (roll_bonus(item,true) if crate else [])
	apply_bonuses(keys)
	enqueue_loot({
		"type":"item","id":item,"name":LOOT[item],"color":item_color(item),"keys":keys,
		"special":keys_have_special(keys),
		"rarity":["","ОБЫЧНЫЙ","РЕДКИЙ","ЭПИЧЕСКИЙ"][rarities[item]],
		"badge":("Ур. %d"%gear[item]) if before==0 else ("Ур. %d → %d"%[before,gear[item]]),
		"bonus":loot_item_bonus(item,actual),
	})
	sound(4)

func choice_rect(i):
	return CRATE_CARD if crate_rank>0 else LEVEL_CARDS[i]

func finish_crate():
	level_choices.clear()
	offers.clear()
	crate_rank=0
	choice_cursor=0
	excluding=false
	open_level_choice()

func crate_alternatives():
	return COMBAT_ITEMS.filter(func(i): return gear[i]==0 and i not in level_choices and can_offer_item(i))

func choice_action_rect(i):
	return Rect2(66+282*i,438,264,44)

func choice_action(action):
	if level_choices.is_empty(): return
	if action==0:
		if bans>0: excluding=not excluding
		return
	if excluding: return
	if crate_rank>0:
		if action==2: finish_crate()
		elif action==1 and rerolls>0:
			var pool=crate_alternatives()
			if pool.is_empty(): return
			rerolls-=1
			offer_crate(pool.pick_random(),crate_rank)
		return
	if action==1 and rerolls>0:
		var fresh=roll_choices(-1.0,level_choices)
		if fresh.is_empty(): return
		rerolls-=1
		level_choices=fresh
		offers.clear()
		for id in level_choices: offers.append([] if id>=CHOICE_WEAPON else roll_bonus(id))
		choice_cursor=0
	elif action==2:
		level_choices.clear()
		offers.clear()
		choice_cursor=0
	else: return
	if level_choices.is_empty(): open_level_choice()

func exclude_choice(i):
	if bans<=0: return
	excluding=false
	bans-=1
	excluded.append(level_choices[i])
	if crate_rank>0:
		finish_crate()
		return
	var replacements=roll_choices(-1.0,level_choices)
	if replacements.is_empty():
		level_choices.remove_at(i)
		offers.remove_at(i)
		choice_cursor=maxi(0,mini(i,level_choices.size()-1))
		if level_choices.is_empty(): open_level_choice()
	else:
		var id=replacements.pick_random()
		level_choices[i]=id
		offers[i]=[] if id>=CHOICE_WEAPON else roll_bonus(id)
		choice_cursor=i

func choice_key(k):
	if k==KEY_ESCAPE:
		excluding=false
		return
	if k in [KEY_X,KEY_R,KEY_SPACE]:
		choice_action([KEY_X,KEY_R,KEY_SPACE].find(k))
		return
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
	elif k in [KEY_ENTER,KEY_E]:
		choose_item(choice_cursor)

func item_pool():
	var pool=[]
	for i in LOOT.size():
		if can_offer_item(i): pool.append(i)
	return pool

func roll_choices(force_roll=-1.0,avoid=[]):
	var roll=force_roll if force_roll>=0.0 else randf()
	var weapon=-1
	if roll<0.01: weapon=3
	elif roll<0.04: weapon=4
	elif roll<0.40 and weapons.has(hero): weapon=hero
	var pool = item_pool().filter(func(i): return i not in avoid)
	pool.shuffle()
	var choices=pool.slice(0,3)
	if can_roll_weapon(weapon) and not (CHOICE_WEAPON+weapon) in avoid:
		if choices.size()<3: choices.append(CHOICE_WEAPON+weapon)
		else: choices[randi()%3]=CHOICE_WEAPON+weapon
	for id in [hero,4,3]:
		if choices.size()<3 and not (CHOICE_WEAPON+id) in avoid and can_roll_weapon(id) and not choices.has(CHOICE_WEAPON+id):
			choices.append(CHOICE_WEAPON+id)
	return choices

func open_level_choice():
	if pending_choices<=0 or not level_choices.is_empty(): return
	pending_choices-=1
	level_choices=roll_choices()
	if level_choices.is_empty():
		pending_choices=0
		return
	offers.clear()
	for item in level_choices: offers.append([] if item>=CHOICE_WEAPON else roll_bonus(item))
	choice_cursor=0
	sound(3)

func choose_item(i):
	if level_choices.is_empty() or i<0 or i>=level_choices.size(): return
	if excluding:
		exclude_choice(i)
		return
	var choice=level_choices[i]
	if crate_rank>0:
		give_item(choice,crate_rank,true,offers[i])
		finish_crate()
		return
	if choice>=CHOICE_WEAPON:
		level_choices.clear()
		choice_cursor=0
		upgrades+=1
		var id=choice-CHOICE_WEAPON
		offer_weapon(id,false)
		if pending_weapon==id and weapons.has(id): resolve_weapon(weapons.find(id))
		return
	var item=choice
	if add_item_rank(item,1)<=0: return
	upgrades+=1
	apply_bonuses(offers[i])
	level_choices.clear()
	choice_cursor=0
	sound(4)
	if pending_choices>0:
		open_level_choice()
	else:
		notify("Уровень %d   •   %s +1"%[level,LOOT[item]],CYAN)

func elite_chance():
	return 0.0 if wave<3 else 0.035+0.006*(wave-3)+0.025*clampf((wave-16)/2.0,0,1)

func promote(m):
	m.elite=true
	m.max*=1.55
	m.life=m.max
	m.rush=2.2

func spawn(kind):
	var p = Vector2(randf_range(24,WORLD_W-24),[75,WORLD_H-70].pick_random())
	if randf()<0.5: p = Vector2([24,WORLD_W-24].pick_random(),randf_range(75,WORLD_H-70))
	if p.distance_to(pos)<240: p=Vector2(WORLD_W,WORLD_H)-p
	var life = [19,13,56,410,BRUTE_BASE_HP][kind]*wave_health_scale(wave)
	if kind==3: life*={5:1.55,10:1.65,15:1.60,20:1.55}.get(wave,1.5)*BOSS_HEALTH_BUFF.get(wave,1.0)
	var delay = SHOOT_FIRST if kind==2 else (BRUTE_FIRST if kind==4 else (2.25 if kind==3 else 2.5))
	var armored=kind in [0,1,2] and wave>=ARMOR_FROM_WAVE and int(p.x*0.37+p.y*0.71+wave*17.0)%4==0
	var m={"p":p,"kind":kind,"life":life,"max":life,"flash":0.0,"cd":delay,"aim":p,"stride":0.0,"lift":0.0,"phase":1,"pattern":0,"attack":"","dash":false,"batk":"","bdir":Vector2.RIGHT,"side":1.0 if int(p.x*0.13+p.y*0.07)%2==0 else -1.0,"ai_phase":fmod(p.x*0.017+p.y*0.011,TAU),"lunge":0.0,"ai_cd":DIVE_FIRST+fmod(abs(p.x*0.013+p.y*0.007),0.7),"armored":armored,"armor":ARMOR_REDUCTION if armored else 0.0,"frame_vel":Vector2.ZERO}
	if kind==6: m["energy"]=true
	mobs.append(m)
	if kind==3: sync_music()

func boss_damage(base):
	return round(base*float(BOSS_DAMAGE_BUFF.get(wave,1.0))*10.0)/10.0

func energy_wave(m):
	var count=18 if m.phase==2 else 12
	for i in count:
		var dir=Vector2.RIGHT.rotated(TAU*i/count+m.pattern*0.27)
		bullets.append({"owner":m,"p":m.p,"v":dir*(220 if m.phase==2 else 160),"life":6.0,"energy":true,"action":m.get("attack","pulse"),"damage":boss_damage(BOSS_ENERGY_DAMAGE)})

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
var fields=preload("res://boss_fields.gd").new()

func boss_tick(m,dt,v):
	if wave==20 and m.phase==1 and m.life<=m.max*0.5:
		m.phase=2
		fields.clear()
		m.transition=1.1
		m.pattern=0
		m.cd=1.1
		m.attack=""
		m.dash=false
		m.energy_shield=m.max*CORE_SHIELD_RATIO
		m.energy_shield_max=m.energy_shield
		notify("ФАЗА II   •   Энергощит и перегрев арены",RED)
		sync_music()
	if m.get("transition",0.0)>0: m.transition=maxf(0,m.transition-dt)
	if m.phase==2: v*=1.13
	if m.dash:
		var origin=m.p
		m.p=m.p.move_toward(m.aim,dt*(940 if m.phase==2 else 680))
		if Geometry2D.get_closest_point_to_segment(pos,origin,m.p).distance_to(pos)<34: hurt(boss_damage(32),m,"dash")
		if m.p==m.aim: m.dash=false
		return
	if wave==5 and m.attack=="" and m.cd>0.95 and not m.get("swept",false) and pos.distance_to(m.p)<100:
		m.attack="sweep"
		m.aim=m.p
		m.cd=SWEEP_DELAY
	m.cd-=dt
	if m.cd>0.95 and m.attack=="":
		m.p=m.p.move_toward(pos,dt*min(v,275 if m.phase==2 else 245))
		return
	if m.attack=="":
		var sequence={5:["slam","cross","press"],10:["dash","fan","lanes","gate"],15:["summon","pulse","mines","ring","tide"],20:["slam","half","cross","spiral","fan","pulse"]}.get(wave,["slam"])
		if m.phase==2: sequence=["dash","summon","split","spiral","surge","tide"]
		m.attack=sequence[m.pattern%sequence.size()]
		if m.attack=="summon" and m.pattern>=6: m.attack="pulse"
		m.aim=pos
		if m.attack in fields.WINDUP: m.cd=fields.prepare(self,m.attack)
		if m.attack=="surge": m.aim=m.p
		if m.attack=="ring": m.aim=pos+pos.direction_to(m.p)*110
		if m.attack=="dash":
			var dir=m.p.direction_to(pos)
			if dir==Vector2.ZERO: dir=Vector2.RIGHT
			m.aim=(m.p+dir*min(720,m.p.distance_to(pos)+50)).clamp(Vector2(30,80),Vector2(WORLD_W-30,WORLD_H-75))
	if m.cd>0:
		if m.attack not in fields.WINDUP and m.attack not in ["dash","fan","sweep","spiral","lanes","surge"]: m.p=m.p.move_toward(pos,dt*v*0.65)
		return
	match m.attack:
		"press","gate","half","split","tide":
			fields.release(self)
		"surge":
			bursts.append({"p":m.p,"surge":true,"t":1.20,"max":1.20,"struck":false})
		"ring":
			var d=pos.distance_to(m.aim)
			if d>=64 and d<=165: hurt(boss_damage(26),m)
			bursts.append({"p":m.aim,"ring":true,"t":0.32,"max":0.32})
		"spiral":
			for dir in spiral_dirs(m):
				bullets.append({"owner":m,"p":m.p,"v":dir*190,"turn":0.85,"life":3.0,"energy":true,"action":m.get("attack","pulse"),"damage":boss_damage(14)})
		"sweep":
			if pos.distance_to(m.p)<SWEEP_RADIUS: hurt(boss_damage(25),m)
			bursts.append({"p":m.p,"r":SWEEP_RADIUS,"t":0.32,"max":0.32})
		"slam":
			if pos.distance_to(m.aim)<70: hurt(boss_damage(28),m)
			effects.append([m.aim,m.aim,RED,0.3])
		"cross","mines","lanes":
			for zone in attack_zones(m):
				bursts.append({"p":zone.get_center(),"r":zone.size.x/2,"t":0.26,"max":0.26,"zone":zone,"lanes":m.attack=="lanes","cross":m.attack in ["cross","lanes"]})
				var inside=zone.has_point(pos) if m.attack in ["cross","lanes"] else zone.get_center().distance_to(pos)<zone.size.x/2
				if inside: hurt(boss_damage(29),m)
		"fan":
			for dir in fan_dirs(m):
				bullets.append({"owner":m,"p":m.p,"v":dir*260,"life":4.0,"energy":true,"action":m.get("attack","pulse"),"damage":boss_damage(BOSS_ENERGY_DAMAGE)})
		"dash": m.dash=true
		"summon":
			for i in 3: spawn(1 if i<2 else 2)
			energy_wave(m)
		"pulse": energy_wave(m)
	if m.phase==2 and m.attack=="dash": energy_wave(m)
	m.swept=m.attack=="sweep"
	if not m.swept: m.pattern+=1
	m.attack=""
	m.cd=BOSS_ATTACK_INTERVAL_P1
	if wave==20 and m.phase==1:
		m.cd=CORE_PHASE1_INTERVAL
	if m.phase==2:
		m.cd=CORE_RHYTHM[m.pattern%CORE_RHYTHM.size()]
	if fields.active and fields.kind=="tide": m.cd=maxf(m.cd,1.68)

func heart_drop_chance(kind):
	if kind==4: return HEART_BRUTE_CHANCE
	if kind in [0,1,2]: return HEART_NORMAL_CHANCE
	return 0.0

func heart_heal_ratio(kind):
	return HEART_BRUTE_HEAL if kind==4 else HEART_NORMAL_HEAL

func roll_heart_drop(kind):
	var chance=heart_drop_chance(kind)
	return chance>0.0 and randf()<chance

func record_damage(source,amount):
	if source=="" or amount<=0.0: return
	damage_stats[source]=float(damage_stats.get(source,0.0))+amount

func damage_ranked():
	var rows=[]
	for source in damage_stats:
		if damage_stats[source]>0.0: rows.append({"name":source,"damage":damage_stats[source]})
	rows.sort_custom(func(a,b): return a.damage>b.damage)
	return rows

func hit(m,damage,source=""):
	if m.life<=0: return
	var dealt=0.0
	damage*=1.0-clampf(float(m.get("armor",0.0)),0.0,0.8)
	if m.kind==3 and wave==20 and m.phase==2:
		var barrier=float(m.get("energy_shield",0.0))
		if barrier>0.0:
			var barrier_hit=minf(barrier,damage)
			m.energy_shield=barrier-barrier_hit
			dealt+=barrier_hit
			m.flash=0.09
			if m.energy_shield<=0.0001:
				m.energy_shield=0.0
				notify("ЭНЕРГОЩИТ РАЗРУШЕН",CYAN)
				bursts.append({"p":m.p,"r":58,"t":0.34,"max":0.34,"core_shield_pop":true})
			# Пока барьер был активен, здоровье не меняется даже разрушительным ударом.
			record_damage(source,dealt)
			return
	var life_before=m.life
	m.life-=damage
	if m.kind==3 and wave==20 and m.phase==1 and m.life<=m.max*0.5:
		m.life=m.max*0.5
	dealt+=maxf(0.0,life_before-maxf(m.life,0.0))
	record_damage(source,dealt)
	m.flash=0.09
	if m.life<=0:
		mobs.erase(m)
		kills+=1
		if hp>0 and kills%10==0: hp=minf(cap,hp+2*bonus("burst"))
		if kills%20==0 and bonus("recharge"): shield=min(shield_max(),shield+2*bonus("recharge"))
		workshop.killed(self,m)
		if m.kind==3:
			fields.clear()
			sync_music()
		if m.kind==3 and wave==10: unlock_mercenary()
		var center=m.p.clamp(Vector2(36,85),Vector2(WORLD_W-36,WORLD_H-86))
		if m.kind==3:
			boss_chests.append({"p":center,"wave":wave,"pulse":0.0})
		var coin_value=[1,1,2,8,4,3][m.kind]
		var reward=enemy_xp(m.kind,wave)
		if m.get("elite",false):
			coin_value*=2
			reward*=2.3 if hero==2 else 2.0
		if m.kind==5: spirits_down+=1
		drops.append([center+Vector2(-10,0),coin_value,0.0])
		drops.append([center+Vector2(10,0),0,reward])
		if roll_heart_drop(m.kind):
			var offset=Vector2.RIGHT.rotated(randf()*TAU)*randf_range(5.0,16.0)
			hearts.append({"p":(center+offset).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78)),"ratio":heart_heal_ratio(m.kind),"age":0.0,"full":m.kind==4})
			hearts_spawned+=1
			if m.kind==4: heart_brute_dropped+=1
			else: heart_normal_dropped+=1
		for i in 5:
			effects.append([m.p,m.p+Vector2.RIGHT.rotated(randf()*TAU)*randf_range(8,24),RED,0.16])

## После десятой волны каждый шаг угрозы требует четырёх выбранных карточек.
func threat():
	return mini(clampi(wave-10,0,10),int(upgrades/4.0))

const SPIRIT_NAMES=["Стрелок","Разряд","Буря","Призма","Колосс"]
const ATTACK_NAMES={
	"dash":"рывок","sweep":"удар вблизи","cross":"крест","slam":"удар по площади",
	"lanes":"три луча","fan":"веер снарядов","spiral":"спираль","mines":"мина",
	"surge":"энергетическая волна","ring":"кольцо","press":"пресс","half":"удар по сектору",
	"gate":"барьер","split":"разлом","tide":"прилив","summon":"энергетический залп",
	"pulse":"энергетический импульс","contact":"столкновение","bullet":"снаряд",
	"near":"круговой удар","far":"удар по земле","dive":"воздушный рывок"
}

func damage_source(attacker,action):
	var enemy="Враг"
	if attacker!=null:
		if attacker.kind==5:
			var spirit=attacker.energy_type
			enemy="Дух «"+SPIRIT_NAMES[spirit]+"»"
			if action!="contact": return enemy+" · "+["прицельный выстрел","цепной разряд","кольцо","залп","удар по площади"][spirit]
		elif attacker.kind==3:
			enemy=BOSS_NAMES.get(wave,"Босс")
			if action=="": action=attacker.get("attack","")
		else:
			enemy=("Элита · " if attacker.get("elite",false) else "")+["Бегун","Летучая мышь","Стрелок","","Громила"][attacker.kind]
	return enemy+" · "+ATTACK_NAMES.get(action,"удар")

func hurt(n,attacker=null,action=""):
	if safe>0 or hp<=0 or intro>0: return
	if vest_time>0.0: n*=1.0-VEST_DAMAGE_REDUCTION
	var absorbed=min(shield,n)
	shield-=absorbed
	hp-=n-absorbed
	if hp<=0:
		death_cause=damage_source(attacker,action)
		death_amount=n-absorbed
	kit.damaged(self,n-absorbed,attacker)
	shield_delay=SHIELD_RECHARGE_DELAY
	safe=0.64-0.016*threat()
	hurt_anim=0.28
	sound(2)
	if hp<=0: finish(false)

func nearest(p,limit,skip):
	if accident_dark(): limit=minf(limit,lerpf(ACCIDENT_VISION,920,spirit_range))
	var best = null
	for m in mobs:
		if skip.has(m): continue
		var d = p.distance_to(m.p)
		if d<limit:
			limit=d
			best=m
	return best

func late_mob_damage(w=0):
	if w<=0: w=wave
	return int(max(0,w-10)*0.20)

func mob_pressure_damage(w=0):
	if w<=0: w=wave
	return int(w>=7)+int(w>=11)+int(w>=15)

func mob_bullet_damage(w=0):
	if w<=0: w=wave
	return BULLET_DAMAGE+int(max(0,w-10)*0.15)+mob_pressure_damage(w)

func mob_contact_damage(kind):
	if kind==5: return energy_damage()
	var base=[12,9,20,26,18][kind]
	if kind==3: return boss_damage(base)+threat()
	var pressure=mob_pressure_damage(wave) if kind!=4 else 0
	return base+threat()+late_mob_damage()+pressure

func mob_separation(m):
	var push=Vector2.ZERO
	for o in mobs:
		if is_same(o,m) or o.kind==3: continue
		var diff=m.p-o.p
		var d2=diff.length_squared()
		if d2>0.001 and d2<58.0*58.0:
			var dist=sqrt(d2)
			push+=diff/dist*(1.0-dist/58.0)
	return push

func mob_pressure(w=0):
	if w<=0: w=wave
	return clamp((w-1)/10.0,0.0,1.0)

func mob_speed(kind):
	if kind==5: return 58.0+wave*1.8+maxf(0.0,wave-10.0)*4.0
	if kind==4: return (40.0+wave*2.6+max(0,wave-10)*11.0)*BRUTE_SPEED_MULT
	if kind==1: return minf(205,75.0+wave_speed_bonus(wave))*1.10
	if kind==0: return minf(205,75+wave_speed_bonus(wave))
	if kind==2: return minf(185,52+wave_speed_bonus(wave))
	return [75,0,52,70][kind]+wave_speed_bonus(wave)

const HOVER=0.34
const DIVE_SPEED=780.0
const DIVE_TIME=0.15
const DIVE_COOLDOWN=4.2
const DIVE_FIRST=1.8
func mob_move(m,dt,v):
	var kind=m.kind
	var pressure=mob_pressure()
	var side=float(m.get("side",1.0))
	var phase=float(m.get("ai_phase",0.0))
	var bounds_min=Vector2(24,75)
	var bounds_max=Vector2(WORLD_W-24,WORLD_H-74)
	var aim_lead=[0.14,0.08,0.18][kind]
	var lead=aim_lead*smoothstep(0.0,100.0,m.p.distance_to(pos))
	var toward=m.p.direction_to((pos+player_vel.limit_length(230.0)*lead).clamp(bounds_min,bounds_max))
	if toward==Vector2.ZERO: toward=Vector2.RIGHT
	var perp=Vector2(-toward.y,toward.x)*side
	var sep=mob_separation(m)
	if m.get("elite",false):
		if kind==0:
			m.rush-=dt
			if m.rush<=0:
				if m.rush<=-0.42: m.rush=3.0
				v*=1.45
			elif m.rush<0.4: v*=0.4
		elif kind==1 and m.lunge>0 and not m.get("split",false):
			m.split=true
			for sign_dir in [-1,1]:
				bullets.append({"owner":m,"p":m.p,"v":perp*sign_dir*150,"life":1.4,"damage":mob_bullet_damage()})
		elif kind==1 and m.lunge<=0: m.split=false
	var step=v*dt
	if kind==0:
		# Быстрые одиночки режут угол и зигзагом обходят с фланга.
		var weave=sin(anim_time*2.8+phase)
		var dir=(toward+perp*pressure*(0.22+0.18*weave)+sep*0.85).normalized()
		# Вблизи бегун сохраняет инерцию, позволяя увернуться поперёк курса.
		if m.has("heading"): dir=m.heading.slerp(dir,minf(1,dt*6.0)).normalized()
		m.heading=dir
		m.p=(m.p+dir*step).clamp(bounds_min,bounds_max)
	elif kind==1:
		# Точка рывка фиксируется в начале зависания. Урон остаётся контактным.
		m.ai_cd=m.get("ai_cd",0.0)-dt
		var gap=m.p.distance_to(pos)
		if m.get("recover",0.0)>0:
			m.recover-=dt
			return
		if m.get("hover",0.0)>0:
			m.hover=maxf(0,m.hover-dt)
			if m.hover==0: m.lunge=DIVE_TIME
			return
		if m.get("lunge",0.0)>0:
			m.p=m.p.move_toward(m.aim,minf(dt,m.lunge)*DIVE_SPEED)
			m.lunge=maxf(0,m.lunge-dt)
			if m.lunge==0: m.recover=0.5
			return
		if m.ai_cd<=0 and gap>48 and gap<210:
			m.hover=HOVER
			m.aim=m.p.move_toward(pos,DIVE_SPEED*DIVE_TIME)
			m.ai_cd=DIVE_COOLDOWN+0.6*abs(sin(phase))
			return
		var dir=(toward+perp*(0.16+pressure*0.14)+sep*0.55).normalized()
		m.p=(m.p+dir*step).clamp(bounds_min,bounds_max)
	elif kind==2:
		# Стрелок держит дистанцию и постоянно смещается поперёк линии огня.
		var radial=0.0
		if m.cd<=SHOOT_WINDOW:
			if not m.has("locked"): m.locked=shooter_aim(m)
			return
		if m.p.distance_to(pos)>215.0: radial=1.0
		elif m.p.distance_to(pos)<155.0: radial=-1.0
		var dir=(toward*radial+perp*(0.45*(0.35+0.65*pressure))+sep*0.45).normalized()
		var nxt=(m.p+dir*step).clamp(bounds_min,bounds_max)
		if nxt.distance_to(m.p)<step*0.45: m["side"]=-side
		m.p=nxt

func shooter_aim(m):
	if m.has("locked"): return m.locked
	var from=m.p
	var travel=from.distance_to(pos)/BULLET_SPEED
	var pressure=mob_pressure()
	var expected=(pos+player_vel.limit_length(230.0)*min(0.35*max(0.25,pressure),travel*0.12*max(0.25,pressure))).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
	return expected

func fire_bullet(m):
	var from=m.p
	var dir=from.direction_to(shooter_aim(m))
	m.erase("locked")
	if dir==Vector2.ZERO: dir=Vector2.RIGHT
	bullets.append({"owner":m,"p":from,"v":dir*BULLET_SPEED,"life":BULLET_LIFE,"damage":mob_bullet_damage()})
	if m.get("elite",false):
		for a in [-0.28,0.28]:
			bullets.append({"owner":m,"p":from,"v":dir.rotated(a)*BULLET_SPEED,"life":BULLET_LIFE,"damage":mob_bullet_damage()})
	effects.append([from,from+dir*16,Color("ff8fc7"),0.12])

const BASE_PACE=1.032
func attack_pace():
	return BASE_PACE+(0.11+0.02*bonus("amplify"))*gear[3]+0.08*bonus("haste")

func weapon_damage(id,rank,boss=false):
	return base_damage(id,rank)*0.93*workshop.damage(id,boss)

func weapon_interval(id,pace,rank=-1):
	if rank<0: rank=ranks[id]
	var rate=1.0+0.15*maxi(0,rank-1)
	return [PISTOL_CD,SHOTGUN_CD,RIFLE_CD,RAIL_CD/rail_speed(),0.88][id]/(pace*rate*workshop.rate(id))

func base_damage(id,rank):
	match id:
		0: return 14.0+12*(rank-1)
		1: return 14.2+15*(rank-1)
		2: return RIFLE_BASE_DAMAGE+6*(rank-1)
		3: return (19.0+10*rank+gear[7]*RAIL_LASER_BONUS+10*bonus("laser"))*(1+0.04*bonus("conduct"))
	return 21.3+12*(rank-1)

func rail_speed():
	return 1.0+IMPULSE_BOOST*gear[8]+0.12*bonus("rail_speed")+0.15*bonus("cycle")

func fire_plasma(pace):
	var target=nearest(pos,PLASMA_RANGE,[])
	if not target: return false
	face=pos.direction_to(target.p)
	if face==Vector2.ZERO: face=Vector2.RIGHT
	shots.append({"p":pos,"v":face*355,"life":1.4,"damage":weapon_damage(4,ranks[4]),"plasma":true,"source":"Плазменная пушка"})
	cooldown[4]=weapon_interval(4,pace)
	return true

func fire_pistol(pace):
	var target = nearest(pos,attack_range(0),[])
	if target==null: return false
	face=pos.direction_to(target.p)
	effects.append([pos+face*13,target.p,GOLD,0.075])
	hit(target,weapon_damage(0,ranks[0],target.kind==3)*(2 if roll_critical(0) else 1),"Пистолет")
	cooldown[0]=weapon_interval(0,pace)
	return true

func fire_shotgun(pace):
	var reach=attack_range(1)
	var primary = nearest(pos,reach,[])
	if primary==null and wave in BOSS_WAVES:
		var boss=current_boss()
		if boss!=null and pos.distance_to(boss.p)<reach+SHOT_HIT_RADIUS[3]: primary=boss
	if primary==null: return false
	face=pos.direction_to(primary.p)
	if face==Vector2.ZERO: face=Vector2.RIGHT
	var hits=[]
	for m in mobs:
		var rel=m.p-pos
		var dist=rel.length()
		if dist>reach+(SHOT_HIT_RADIUS[3] if m.kind==3 else 0): continue
		if dist>1.0 and abs(face.angle_to(rel))>SHOTGUN_ARC: continue
		hits.append([dist,m])
	hits.sort_custom(func(a,b): return a[0]<b[0])
	for i in range(min(SHOTGUN_TARGETS+int(ranks[1]>=4),hits.size())):
		var victim=hits[i][1]
		hit(victim,weapon_damage(1,ranks[1],victim.kind==3)*(2 if roll_critical(1) else 1),"Дробовик")
	var muzzle=pos+face*14.0
	for off in [-0.52,-0.26,0.0,0.26,0.52]:
		var dir=Vector2.RIGHT.rotated(face.angle()+off)
		effects.append([muzzle,pos+dir*reach*0.92,Color("ffc06b"),0.12])
	cooldown[1]=weapon_interval(1,pace)
	return true

func attack_range(id):
	return AIM_RANGES[id]*(1.15 if workshop.installed(id,5) else 1.0)*(0.5+0.5*spirit_range if accident_dark() else 1.0)

func roll_critical(id):
	return workshop.installed(id,6) and randf()<0.05

func fire_rifle(pace):
	var target = nearest(pos,attack_range(2),[])
	if target==null: return false
	var distance=pos.distance_to(target.p)
	var flight=maxf(0,distance-15)/RIFLE_SHOT_SPEED
	var velocity=target.get("frame_vel",Vector2.ZERO).limit_length(245)
	var aim_point=(target.p+velocity*flight*RIFLE_LEAD).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
	face=pos.direction_to(aim_point)
	if face==Vector2.ZERO: face=Vector2.RIGHT
	var muzzle=pos+face*minf(15,distance)
	var critical=roll_critical(2)
	var multiplier=2 if critical else 1
	shots.append({"critical":critical,"p":muzzle,"v":face*RIFLE_SHOT_SPEED,"life":RIFLE_SHOT_LIFE,"damage":weapon_damage(2,ranks[2])*multiplier,"boss_damage":weapon_damage(2,ranks[2],true)*multiplier,"source":"Автомат"})
	effects.append([muzzle,muzzle+face*11,Color("8de9ff"),0.055])
	var rifle_pace=minf(pace,RIFLE_SOFT_PACE)+RIFLE_EXTRA_PACE_GAIN*maxf(0.0,pace-RIFLE_SOFT_PACE)
	cooldown[2]=maxf(RIFLE_MIN_INTERVAL,weapon_interval(2,rifle_pace))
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
		hit(hits[i][1],damage,"Рельсотрон")
	var start=pos+dir*16.0
	beams.append({"a":start,"b":pos+dir*RAIL_RANGE,"t":0.24,"max":0.24})
	rail_cd=weapon_interval(3,pace)
	rail_show=0.28
	return true

func shot_victim(shot,dt=0.0):
	# Проверяем весь путь пули автомата между кадрами, включая выстрелы в упор.
	var start=shot.p-shot.v*dt if shot.get("source","")=="Автомат" else shot.p
	var closest=null
	var best=INF
	for m in mobs:
		var r=24.0 if m.kind==5 else SHOT_HIT_RADIUS[m.kind]
		var point=Geometry2D.get_closest_point_to_segment(m.p,start,shot.p) if start!=shot.p else shot.p
		if point.distance_squared_to(m.p)<r*r and start.distance_squared_to(point)<best:
			best=start.distance_squared_to(point)
			closest=m
	return closest

func coil_targets(extra=0):
	return mini(10,2+gear[2]+extra+bonus("links"))

func saw_radius():
	return mini(100,60+5*bonus("orbit"))

func saw_count():
	return mini(MAX_SAWS,1+bonus("blade"))

func saw_rotation():
	return (attack_pace()-BASE_PACE+1.0)*(1+0.15*bonus("spin"))*(1.22 if synergy_active("whirl") else 1.0)

func saw_damage():
	return 8+gear[4]*6.2+8*bonus("teeth")

func saw_period():
	return 0.42/(saw_rotation()*saw_count())

func combat(dt):
	kit.tick(self,dt)
	var fired_any=false
	zap-=dt
	saw=maxf(-dt,saw-dt)
	backpack_kick=max(0.0,backpack_kick-dt)
	var pace=attack_pace()
	var speed=pace-BASE_PACE+1.0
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
	if gear[1] and not gear[2] and ice_cd<=0 and (bonus("ice_damage") or bonus("winter")):
		ice_pulse()
		ice_cd=1.65/speed

	if gear[2]>0 and zap<=0:
		chain_attack()
		if gear[1]>0: ice_pulse()
		zap=1.65/(speed*(1+0.08*bonus("arc")))
	var rotation=saw_rotation()
	saw_angle+=dt*5*rotation
	while gear[4]>0 and saw<=0:
		for m in mobs.duplicate():
			if pos.distance_to(m.p)<saw_radius()+5:
				hit(m,saw_damage()*crit("saw_crit"),"Пила")
		saw+=saw_period()
	if back_item==BACKPACK_ID:
		backpack_cd-=dt
		if backpack_cd<=0:
			var target=nearest(pos,BACKPACK_RANGE,[])
			if target!=null:
				var dir=pos.direction_to(target.p)
				if dir==Vector2.ZERO: dir=Vector2.RIGHT
				backpack_aim=dir
				backpack_cd=BACKPACK_INTERVAL
				backpack_kick=0.065
				var side=Vector2(-dir.y,dir.x)*(3.0 if backpack_alt else -3.0)
				var muzzle=pos+dir*8.0+side
				backpack_alt=not backpack_alt
				shots.append({"p":muzzle,"v":dir*BACKPACK_SHOT_SPEED,"life":BACKPACK_RANGE/BACKPACK_SHOT_SPEED,"damage":BACKPACK_DAMAGE+BACKPACK_LEVEL_DAMAGE*level,"backpack":true,"source":"Рюкзак"})
				effects.append([muzzle,muzzle+dir*10.0,Color("ffe27a") if backpack_alt else Color("ffd166"),0.055])
	return fired_any

func chain_attack():
	var source=pos
	var chain=[]
	for i in coil_targets():
		var m=nearest(source,(255 if i==0 else 150)+25*bonus("reach"),chain)
		if not m: break
		chain.append(m)
		effects.append([source,m.p,CYAN,0.18])
		source=m.p
		if synergy_active("storm"): m["frost_stun"]=maxf(float(m.get("frost_stun",0.0)),1.8)
		hit(m,9+4.7*gear[2]+8*bonus("volt"),"Катушка")

func ice_pulse():
	for m in mobs.duplicate():
		if is_chilled(m): hit(m,(8+(3.25+2*bonus("winter"))*gear[1]+8*bonus("ice_damage"))*crit("ice_crit"),"Кристалл")
	if not synergy_active("storm"): effects.append([pos,pos,CYAN,0.25])

func ice_radius():
	return min(185,95+gear[1]*13)+12*bonus("frost")

func is_chilled(m):
	return gear[1]>0 and pos.distance_to(m.p)<ice_radius()

func monster_tint(m):
	if m.kind==5: return ENERGY_COLORS[int(m.get("energy_type",0))%ENERGY_COLORS.size()]
	var tint=[Color("b74158"),Color("95bb48"),Color("8260bd"),Color("eb423d"),Color("d9773a")][m.kind]
	if m.flash>0: return WHITE
	if is_slowed(m): tint=tint.lerp(ICE_TINT,0.48)
	return tint

func pickup_radius(skip_ranks=0):
	var rank=gear[0]-skip_ranks
	return (78+min(rank,1)*MAGNET_STEP+max(0,rank-1)*30+MAGNET_PULL*bonus("pull"))*PICKUP_RADIUS_MULT*(1.1 if hero==0 else 1.0)

# Разворот начинается до входа в дальность стрельбы. На сам выстрел влияет только combat.
const AIM_RANGES=[PISTOL_RANGE,SHOTGUN_RANGE,RIFLE_RANGE,RAIL_RANGE,PLASMA_RANGE]
func update_stance(dt,firing=false):
	var reach=0.0
	for id in weapons:
		if id>=0: reach=max(reach,attack_range(id))
	var target=null if intro>0 else nearest(pos,reach+64,[])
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

func brute_prediction():
	var lead=player_vel.limit_length(230.0)*BRUTE_LEAD_TIME
	return (pos+lead).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))

func brute_choose_attack(m):
	# Ближний удар выгоден, только если цель, сохраняя ход, останется в секторе
	# к концу замаха. Иначе разумнее не тратить замах впустую и бить по площади.
	var future=(pos+player_vel.limit_length(230.0)*BRUTE_SWEEP_WINDUP).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
	var close_enough=pos.distance_to(m.p)<=BRUTE_NEAR_RANGE+25.0
	return "near" if close_enough and m.p.distance_to(future)<=BRUTE_SWEEP_RADIUS*0.90 else "far"

func brute_tick(m,dt,v):
	m.lift=move_toward(m.lift,float(m.cd<=BRUTE_WINDUP),dt*4)
	m.cd-=dt
	if m["batk"]=="":
		if m.cd<=BRUTE_WINDUP:
			if brute_choose_attack(m)=="near":
				m["batk"]="near"
				m["bdir"]=(pos-m.p).normalized()
				if m["bdir"]==Vector2.ZERO: m["bdir"]=Vector2.RIGHT
				m.aim=m.p
			else:
				m["batk"]="far"
				m.aim=brute_prediction()
			m.lift=move_toward(m.lift,1.0,dt*4)
		else:
			m.aim=brute_prediction()
			var before=m.p
			var chase=pos+player_vel.limit_length(160)*0.12*smoothstep(75.0,200.0,m.p.distance_to(pos))
			m.p=m.p.move_toward(chase,v*dt*(1.0-m.lift)*smoothstep(0.0,0.24,m.cd-BRUTE_WINDUP))
			m.stride+=before.distance_to(m.p)*0.065
			return
	if m.cd>0: return
	if m.get("elite",false):
		for i in 6:
			bullets.append({"owner":m,"p":m.p,"v":Vector2.RIGHT.rotated(i*TAU/6)*140,"life":1.6,"damage":mob_bullet_damage()})
	if m["batk"]=="far":
		if pos.distance_to(m.aim)<BRUTE_RADIUS: hurt(BRUTE_DAMAGE+late_mob_damage(),m,"far")
		bursts.append({"p":m.aim,"r":BRUTE_RADIUS,"t":0.38,"max":0.38})
	else:
		var rel=pos-m.p
		var dist=rel.length()
		if dist<=BRUTE_SWEEP_RADIUS and (dist<1.0 or abs(m["bdir"].angle_to(rel))<=BRUTE_SWEEP_HALF):
			hurt(BRUTE_SWEEP_DAMAGE+late_mob_damage(),m,"near")
		bursts.append({"p":m.p,"r":BRUTE_SWEEP_RADIUS,"dir":m["bdir"],"half":BRUTE_SWEEP_HALF,"t":0.32,"max":0.32,"sweep":true})
	m.cd=BRUTE_COOLDOWN
	m["batk"]=""

func drone_position():
	return pos+Vector2.RIGHT.rotated(anim_time*1.85+0.7)*47.0+Vector2(0,sin(anim_time*4.2)*4.0-3.0)

func update_vest(dt):
	if not vest_owned:
		vest_time=0.0
		vest_cd=0.0
		return
	vest_time=max(0.0,vest_time-dt)
	vest_cd=max(0.0,vest_cd-dt)
	if vest_time>0.0 or vest_cd>0.0: return
	if nearest(pos,VEST_TRIGGER_RADIUS,[])==null: return
	vest_origin=pos
	vest_time=VEST_DURATION
	vest_cd=VEST_COOLDOWN
	for m in mobs.duplicate():
		if m.kind==3: continue
		var rel=m.p-pos
		var d=rel.length()
		if d>=VEST_PUSH_RADIUS: continue
		var dir=rel.normalized() if d>0.1 else Vector2.RIGHT
		var weight=1.0-0.45*(d/VEST_PUSH_RADIUS)
		if m.kind==4: weight*=0.40
		m.p=(m.p+dir*VEST_PUSH_DISTANCE*weight).clamp(Vector2(24,75),Vector2(WORLD_W-24,WORLD_H-74))

# Орбита остаётся точкой расчёта дальности для всех трёх целей.
func flying_drone():
	if drone_flight:
		var t=1.0-smoothstep(FALL,SORTIE,bomb_cd)
		return drone_launch.lerp(drone_mark+Vector2(0,-39),t)+Vector2(0,-32*sin(PI*t))
	if drone_return>0:
		var t=smoothstep(0.0,RETURN_TIME,drone_return)
		return drone_position().lerp(drone_mark+Vector2(0,-39),t)+Vector2(0,-25*sin(PI*t))
	return drone_position()

func detonate_bomb():
	drone_flight=false
	drone_return=RETURN_TIME
	bomb_flash=0.42
	bomb_cd=BOMB_INTERVAL-SORTIE
	for enemy in mobs.duplicate():
		if enemy.p.distance_squared_to(drone_mark)<=BOMB_RADIUS*BOMB_RADIUS:
			hit(enemy,BOMB_DAMAGE,"Дрон")

func update_drone(dt):
	bomb_flash=maxf(0,bomb_flash-dt)
	drone_return=maxf(0,drone_return-dt)
	drone_flash=max(0.0,drone_flash-dt)
	if not drone_owned:
		drone_cd=0.0
		drone_flight=false
		drone_return=0.0
		bomb_flash=0.0
		return
	drone_cd=max(0.0,drone_cd-dt)
	var origin=drone_position()
	var targets=[]
	for m in mobs:
		var distance=origin.distance_to(m.p)
		if distance<=DRONE_RANGE: targets.append([distance,m])
	targets.sort_custom(func(a,b): return a[0]<b[0])
	var has_target=not targets.is_empty()
	drone_aim=origin.direction_to(targets[0][1].p) if has_target else Vector2.RIGHT.rotated(anim_time*1.25)
	if not drone_flight and bomb_cd<=0 and has_target:
		drone_flight=true
		drone_launch=origin
		bomb_cd=SORTIE
		drone_mark=targets[0][1].p
	bomb_cd=maxf(0,bomb_cd-dt)
	if drone_flight:
		if bomb_cd>FALL and has_target:
			drone_mark=drone_mark.move_toward(targets[0][1].p,dt*230)
		if bomb_cd<=0: detonate_bomb()
	if drone_cd>0.0: return
	if not has_target: return
	if bomb_flash>0: targets=targets.filter(func(entry): return mobs.has(entry[1]))
	if targets.is_empty(): return
	origin=flying_drone()
	drone_cd=DRONE_INTERVAL
	drone_flash=0.36
	var damage=DRONE_DAMAGE+DRONE_LEVEL_DAMAGE*level
	for i in min(DRONE_TARGETS,targets.size()):
		var victim=targets[i][1]
		if not mobs.has(victim): continue
		effects.append([origin,victim.p,Color("7de8ff"),0.22])
		hit(victim,damage,"Дрон")

func core_boss():
	return current_boss() if wave==20 else null

func current_boss():
	for m in mobs:
		if m.kind==3: return m
	return null

func core_phase2_active():
	var boss=core_boss()
	return boss!=null and boss.phase==2

func update_core_hazard(dt):
	var boss=core_boss()
	if boss==null or boss.phase!=2 or boss.get("transition",0.0)>0.0:
		core_zone_timer=0.0
		return
	if CORE_SAFE_RECT.has_point(pos):
		core_zone_timer=0.0
		return
	core_zone_timer+=dt
	while core_zone_timer>=CORE_HAZARD_TICK and mode=="run":
		core_zone_timer-=CORE_HAZARD_TICK
		var amount=maxf(CORE_HAZARD_MIN_DAMAGE,cap*CORE_HAZARD_HP_PER_TICK)
		hp-=amount
		kit.damaged(self,amount,null)
		hurt_anim=maxf(hurt_anim,0.22)
		effects.append([pos,pos,RED,0.24])
		if hp<=0.0:
			death_cause="Ядро склада · за пределами контура"
			death_amount=amount
			hp=0.0
			finish(false)
			return

func accident_dark():
	return accident_stage==2

func energy_damage():
	return (13.5+0.92*wave)*spirit_power()

func spirit_power():
	return 1+0.05*mini(4,spirits_down)

func spawn_energy(index):
	var center=Vector2(WORLD_W/2.0,WORLD_H/2.0)
	var p=(center+Vector2.RIGHT.rotated(-PI/2.0+TAU*index/5.0)*255.0).clamp(Vector2(45,95),Vector2(WORLD_W-45,WORLD_H-90))
	var life=(82+30*(wave-2)+2.8*pow(wave-2,2))*[1.0,1.08,0.93,1.12,1.45][index]
	var m={"p":p,"kind":5,"energy_type":index,"life":life,"max":life,"flash":0.0,"cd":1.0+0.2*index,"aim":p,"stride":0.0,"lift":0.0,"phase":1,"pattern":0,"attack":"","dash":false,"batk":"","bdir":Vector2.RIGHT,"side":1.0 if index%2==0 else -1.0,"ai_phase":index*1.13,"lunge":0.0,"ai_cd":1.5,"armored":false,"armor":0.0,"frame_vel":Vector2.ZERO,"energy_cd":0.65+0.15*index,"energy_release":0.0}
	mobs.append(m)

func energy_tick(m,dt):
	var etype=int(m.energy_type)
	var c=pos-m.p
	var d=maxf(c.length(),0.01)
	var toward=c/d
	var perp=Vector2(-toward.y,toward.x)*float(m.side)
	var desired=[165.0,105.0,225.0,125.0,70.0][etype]
	var dir=toward
	if d>desired+24.0: dir=toward
	elif d<desired-28.0: dir=-toward*0.75+perp*0.45
	else: dir=(perp+toward*0.12).normalized()
	var speed=mob_speed(5)*spirit_power()*[1.1,1.3,0.84,1.0,1.44][etype]
	if is_slowed(m): speed*=0.68
	if m.energy_release>0:
		m.energy_release=maxf(0,m.energy_release-dt)
		if m.energy_release>0: return
		for j in (6 if etype==3 else 1):
			var ray=m.bdir.rotated(TAU*j/6.0)
			bullets.append({"owner":m,"p":m.p,"v":ray*(180 if etype==3 else 285),"life":3.4,"damage":energy_damage()*(1.12 if etype==0 else 1.0),"energy":true,"spirit":etype})
		return
	if etype==2: dir+=perp*0.7
	if etype==4 and d<120: dir=toward
	m.p=(m.p+dir.normalized()*speed*dt).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
	m.energy_cd-=dt
	if m.energy_cd>0: return
	if etype==4 and d>176: return
	m.energy_cd=[1.95,2.55,3.15,2.7,2.95][etype]
	if etype in [0,3]:
		m.energy_release=0.56
		m.bdir=Vector2.RIGHT.rotated(m.ai_phase+m.pattern*0.44) if etype==3 else m.p.direction_to(pos+player_vel*0.16)
		if m.bdir==Vector2.ZERO: m.bdir=Vector2.RIGHT
		m.pattern+=1
		return
	for j in (3 if etype==1 else 1):
		var marker=pos
		if etype==1:
			var lane=player_vel.normalized() if player_vel.length()>50 else perp
			var offset=j if player_vel.length()>50 else j-1
			marker=(pos+lane*offset*78).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
		if etype==4: marker=m.p
		var delay=[0,0.64+0.2*j,1.05,0,0.9][etype]
		energy_zones.append({"owner":m,"type":etype,"p":marker,"r":[0,46,132,0,145][etype],"inner":54 if etype==2 else 0,"t":delay,"max":delay})

func update_accident(dt):
	# Меняем только освещение. Дальность автоатак восстанавливается как в 0.9.1.
	spirit_range=move_toward(spirit_range,spirits_down/5.0,dt*0.48)
	spirit_light=move_toward(spirit_light,spirits_down/5.0,dt*0.20)
	if accident_stage==1:
		accident_timer=maxf(0.0,accident_timer-dt)
		accident_alarm_cd-=dt
		if accident_alarm_cd<=0.0:
			accident_alarm_cd=0.28
			sound(5+int((ACCIDENT_WARNING-accident_timer)/0.28)%2)
		if accident_timer<=0.0:
			accident_stage=2
			for i in 5: spawn_energy(i)
			notify("АВАРИЯ   •   СВЕТ ПОГАС   •   5 ЭНЕРГЕТИЧЕСКИХ СУЩЕСТВ",Color("ff9770"))
	elif accident_stage==2:
		for z in energy_zones.duplicate():
			z.t-=dt
			if z.t<=0.0:
				var distance=pos.distance_to(z.p)
				if distance<=z.r and distance>=z.inner: hurt(energy_damage()*[1.0,1.08,1.12,1.0,1.22][z.type],z.owner)
				for j in 10:
					var v=Vector2.RIGHT.rotated(j*TAU/10)
					effects.append([z.p+v*z.inner,z.p+v*z.r,ENERGY_COLORS[z.type],0.2])
				energy_zones.erase(z)
				if mode!="run": return
		if mobs.is_empty():
			accident_stage=3
			bullets.clear()
			energy_zones.clear()
			accident_chest={"p":Vector2(WORLD_W/2.0,WORLD_H/2.0+70.0),"wave":wave,"pulse":0.0}
			notify("АВАРИЯ УСТРАНЕНА   •   АВАРИЙНЫЙ ЯЩИК ЖДЁТ",Color("ffb14e"))
			sound(4)

func draw_energy_overlay():
	for m in mobs:
		if m.energy_release<=0: continue
		var c=ENERGY_COLORS[m.energy_type]
		for j in (6 if m.energy_type==3 else 1):
			var v=m.bdir.rotated(j*TAU/6)
			draw_line(m.p,m.p+v*(134 if m.energy_type==3 else 405),Color(c,0.8),2)
			draw_circle(m.p+v*(16+30*(0.56-m.energy_release)),4,WHITE)
	for z in energy_zones:
		var c=ENERGY_COLORS[z.type]
		var charge=1-z.t/z.max
		draw_arc(z.p,(z.r+z.inner)*0.5,0,TAU,64,Color(c,0.07+0.1*charge),z.r-z.inner)
		if z.inner: draw_arc(z.p,z.inner,0,TAU,48,c,2)
		draw_arc(z.p,z.r,0,TAU,64,c,2)
		draw_arc(z.p,lerpf(z.r,z.inner+2,charge),0,TAU,64,Color(WHITE,0.67),2)
		if z.type==1:
			draw_polyline(PackedVector2Array([z.p+Vector2(7,-20),z.p-Vector2(6,0),z.p+Vector2(6,0),z.p+Vector2(-7,20)]),c,3)
		elif z.type==4:
			for i in 8:
				var v=Vector2.RIGHT.rotated(TAU*i/8)
				draw_line(z.p+v*z.r,z.p+v*(z.r-19),c,4)
	for b in bullets:
		var c=ENERGY_COLORS[b.get("spirit",0)]
		draw_line(b.p,b.p-b.v*0.08,c,4)
		draw_circle(b.p,6,c)
		draw_circle(b.p,3,WHITE)

var shade
func draw_accident_lighting():
	if accident_stage==1:
		var a=smoothstep(0,0.32,ACCIDENT_WARNING-accident_timer)
		var y=98-42*(1-a)
		rect(268,y,424,45,Color("421e23",a))
		rect(268,y,424*accident_timer/ACCIDENT_WARNING,3,Color(GOLD,a))
		for i in [278,661]: rect(i,y+10,20,25,Color("ff6736",a*(0.55+0.45*sin(clock*16))))
		label(480,y+30,"ВНИМАНИЕ: СБОЙ ЭЛЕКТРОСЕТИ",18,Color("ffdfaa",a),0.5)
	elif accident_dark() or (spirits_down==5 and spirit_light<1):
		if shade==null:
			shade=GradientTexture2D.new()
			shade.width=512
			shade.height=512
			shade.fill=GradientTexture2D.FILL_RADIAL
			shade.fill_from=Vector2(0.5,0.5)
			shade.fill_to=Vector2(0.61,0.5)
			shade.gradient=Gradient.new()
			shade.gradient.offsets=PackedFloat32Array([0.45,0.73,1.0])
			shade.gradient.colors=PackedColorArray([Color("03081b00"),Color("03081b60"),Color("03081bd8")])
		var c=(pos-cam)*ZOOM
		var size=Vector2.ONE*ACCIDENT_VISION*ZOOM*12.5
		draw_texture_rect(shade,Rect2(c-size*0.5,size),false,Color(1,1,1,1-spirit_light))
		for lamp in [Vector2(125,150),Vector2(WORLD_W-125,150),Vector2(125,WORLD_H-130),Vector2(WORLD_W-125,WORLD_H-130)]:
			var lp=(lamp-cam)*ZOOM
			for i in 20: draw_circle(lp,8+7*i,Color("ff5935",0.028*(1-spirit_light)*(1+0.4*sin(clock*5))))
		if accident_dark():
			rect(341,97,278,23,Color("061525db"))
			label(480,113,"АВАРИЯ    /    ДУХИ   %d    •    СВЕТ   %d%%"%[mobs.size(),roundi(100*spirit_light)],13,Color("ffce93"),0.5)

const EMERGENCY_ART=[
	"..000000000000000..",".03445555555554430.","0321655777775561230","0216555666666556120",
	"0215500700700705510","0215007007007005510","0111111333331111110","0000003755573000000",
	"0555553750753555550","0655613707053165560","0216613750753166120","0216511377731156120",
	"0322555111115552230",".01166666666666110.","..000000000000000.."]
func draw_accident_chest(chest):
	var p=chest.p
	glow(p,52+5*sin(clock*6),Color("ff7429"))
	equipment_pixels(p,3,EMERGENCY_ART,Color("ff5526"),1)
	label(p.x,p.y-31,"АВАРИЙНЫЙ ЯЩИК  •  БЕСПЛАТНО",11,Color("ffd166"),0.5)

func accident_epic_chance():
	return clampf(0.10+0.05*(wave-11),0,0.5) if wave>=11 else 0.0

func open_accident_chest(chest):
	if accident_stage!=3 or accident_chest.is_empty() or chest!=accident_chest: return
	accident_chest={}
	accident_stage=0
	var used=[]
	for j in (3 if wave>=15 else 2):
		var rank=(3 if randf()<accident_epic_chance() else 2) if j==0 else (2 if randf()<wave*0.026 else 1)
		var pool=item_pool().filter(func(i): return gear[i]+rank<=MAX_LEVEL)
		var fresh=pool.filter(func(i): return not used.has(i))
		if not fresh.is_empty(): pool=fresh
		if not pool.is_empty():
			var item=pool.pick_random()
			used.append(item)
			give_item(item,rank)
		else:
			var pay=(10+wave)*rank
			coins+=pay
			enqueue_loot({"type":"item","id":0,"name":"Запас монет","rarity":["","ОБЫЧНЫЙ","РЕДКИЙ","ЭПИЧЕСКИЙ"][rank],"color":[WHITE,WHITE,BLUE,RARITY_EPIC][rank],"badge":"+%d М"%pay})
	rest=0.35
	sound(4)

func move_hero(dt,direction):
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
	light*=1+0.03*bonus("momentum")
	if kit.boots>0: light*=1.15
	pos=(pos+direction*dt*light*(1+0.15*bonus("sprint") if safe>0 else 1.0)*(190.0+gear[6]*10.0+9*bonus("stride"))).clamp(Vector2(30,88),Vector2(WORLD_W-30,WORLD_H-78))
	for trace in boot_trail.duplicate():
		trace.life-=dt
		if trace.life<=0.0: boot_trail.erase(trace)
	if kit.boots>0 and "boots" in boss_trophies:
		if boot_trail.is_empty() or boot_trail[0].p.distance_to(pos)>2.2:
			boot_trail.push_front({"p":pos,"life":0.25})
		else:
			boot_trail[0].life=0.25
		while boot_trail.size()>15: boot_trail.pop_back()

func tick(dt,direction):
	if intro>0: return
	safe-=dt
	if shield_delay>0.0:
		shield_delay=max(0.0,shield_delay-dt)
	elif shield_max()>0 and shield<shield_max():
		shield=min(shield_max(),shield+shield_max()/SHIELD_REFILL_TIME*dt*(1+0.10*bonus("ward")))
	note_time-=dt
	if loot_current.is_empty() or not ui.blocked(self,loot_card_rect()): update_loot(dt)
	if module_current.is_empty() or not ui.blocked(self,MODULE_NOTICE): update_module_notice(dt)
	if synergy_notice.is_empty() or not ui.blocked(self,SYNERGY_NOTICE): update_synergy(dt)
	workshop.show_rewards(self)
	rail_pop=max(0.0,rail_pop-dt)
	rail_show=max(0.0,rail_show-dt)
	var old_pos=pos
	move_hero(dt,direction)
	fields.update(self,dt,old_pos)
	if mode!="run": return
	if accident_stage>0 or (spirits_down==5 and spirit_light<1):
		update_accident(dt)
		if mode!="run": return
	var instant_vel=(pos-old_pos)/max(dt,0.0001)
	player_vel=player_vel.lerp(instant_vel,min(1.0,dt*10.0))
	update_camera()
	for f in effects.duplicate():
		f[3]-=dt
		if f[3]<=0: effects.erase(f)
	for beam in beams.duplicate():
		beam.t-=dt
		if beam.t<=0: beams.erase(beam)
	for burst in bursts.duplicate():
		burst.t-=dt
		if burst.has("surge") and not burst.struck:
			var radius=surge_radius(burst)
			if abs(pos.distance_to(burst.p)-radius)<=15:
				burst.struck=true
				hurt(boss_damage(20),core_boss(),"surge")
				if mode!="run": return
		if burst.t<=0: bursts.erase(burst)
	if left>0 and mobs.size()<32:
		spawn_cd-=dt
		if spawn_cd<=0:
			var roll=randf()
			var brute=brute_chance()
			if roll<brute and can_spawn_brute():
				spawn(4)
			else:
				var pick=(roll-brute)/(1.0-brute) if roll>=brute else randf()
				spawn(2 if wave>=3 and pick<0.2+0.045*sin(wave) else (1 if wave>=2 and pick<0.47+0.055*cos(wave) else 0))
			if wave>=3 and randf()<elite_chance():
				promote(mobs.back())
			left-=1
			spawn_cd=wave_spawn_delay()
			if mobs.size()>21: spawn_cd+=min(0.50,(mobs.size()-21)*0.045)
	var fired=combat(dt)
	update_vest(dt)
	update_drone(dt)
	update_stance(dt,fired)
	for m in mobs.duplicate():
		m.flash-=dt
		m["frost_stun"]=maxf(0.0,float(m.get("frost_stun",0.0))-dt)
		var before_mob_move=m.p
		var d=pos.distance_to(m.p)
		var v=mob_speed(m.kind)
		if is_slowed(m): v*=(0.68-0.04*bonus("slow"))*(1+0.035*threat())
		if m.kind==3:
			boss_tick(m,dt,v)
			if mode!="run": return
		elif m.kind==4:
			brute_tick(m,dt,v)
			if mode!="run": return
		elif m.kind==2:
			m.cd-=dt
			if m.cd<=0:
				fire_bullet(m)
				m.cd=SHOOT_EVERY
			mob_move(m,dt,v)
		elif m.kind==5:
			energy_tick(m,dt)
		else:
			mob_move(m,dt,v)
		m["frame_vel"]=(m.p-before_mob_move)/maxf(dt,0.0001)
		if pos.distance_to(m.p)<[19,17,25,34,32,22][m.kind]:
			hurt(mob_contact_damage(m.kind)*(0.9 if hero==1 else 1.0),m,"dive" if m.kind==1 and m.get("lunge",0)>0 else "contact")
			if mode!="run": return
	update_core_hazard(dt)
	if mode!="run": return
	for shot in shots.duplicate():
		shot.p+=shot.v*dt
		shot.life-=dt
		if shot.life<=0 or shot.p.x<-12 or shot.p.x>WORLD_W+12 or shot.p.y<-12 or shot.p.y>WORLD_H+12:
			shots.erase(shot)
			continue
		var victim=shot_victim(shot,dt)
		if victim!=null:
			var damage=shot.damage
			shots.erase(shot)
			if shot.has("plasma"):
				bursts.append({"p":shot.p,"r":74,"t":0.32,"max":0.32,"plasma":true})
				for m in mobs.duplicate():
					if shot.p.distance_to(m.p)<=74: hit(m,damage,shot.get("source",""))
			else: hit(victim,shot.get("boss_damage",damage) if victim.kind==3 else damage,shot.get("source",""))
	for b in bullets.duplicate():
		if b.has("turn"): b.v=b.v.rotated(b.turn*dt)
		b.p+=b.v*dt
		b.life-=dt
		if b.life<=0 or b.p.x<0 or b.p.x>WORLD_W or b.p.y<0 or b.p.y>WORLD_H:
			bullets.erase(b)
		elif pos.distance_to(b.p)<14:
			bullets.erase(b)
			effects.append([b.p,b.p+b.v.normalized()*10,Color("ff9bd0"),0.12])
			if kit.block(self): continue
			hurt(b.get("damage",BULLET_DAMAGE),b.get("owner"),b.get("action","bullet"))
			if mode!="run": return
	for heart in hearts.duplicate():
		heart["age"]=heart.get("age",0.0)+dt
		if hp<cap-0.01 and pos.distance_to(heart["p"])<HEART_PICKUP_RADIUS:
			var amount=min(cap-hp,cap*float(heart["ratio"]))
			hp+=amount
			heart_healed+=amount
			hearts_picked+=1
			if bool(heart.get("full",false)): heart_brute_picked+=1
			else: heart_normal_picked+=1
			hearts.erase(heart)
			effects.append([heart["p"],heart["p"]+Vector2(0,-18),Color("7dffad"),0.22])
			sound(1)
	var radius=pickup_radius()
	var collect_synergy=synergy_active("collect")
	for drop in drops.duplicate():
		if pos.distance_to(drop[0])<radius:
			var pull=1.0
			if collect_synergy:
				if drop.size()==3: drop.append(0.0)
				drop[3]=move_toward(drop[3],1.0,dt*5.5)
				pull=lerpf(0.55,1.65,smoothstep(0,1,drop[3]))*lerpf(0.55,1.0,smoothstep(16,90,pos.distance_to(drop[0])))
			drop[0]=drop[0].move_toward(pos,dt*570*pull*(1+0.10*bonus("accel")))
			if pos.distance_to(drop[0])<16:
				drops.erase(drop)
				sound(1)
				if drop[1]>0:
					resources+=drop[1]*bonus("extra")
					coins+=drop[1]+int(resources/10.0)
					resources%=10
					var heal=(PICKUP_HEAL*gear[5]+PICKUP_HEAL_BONUS*bonus("heal"))*(1-0.065*threat())
					if hp>=cap*0.85: heal*=0.5
					var regen_boost=synergy_active("regen") and shield>=shield_max()-0.01
					if regen_boost: heal*=1.20
					hp=min(cap,hp+heal)
					if regen_boost: effects.append([pos,pos+Vector2(0,-24),Color("7dffad"),0.30])
					if collect_synergy: effects.append([drop[0],drop[0]+Vector2(0,-10),GOLD,0.16])
					continue
				xp+=drop[2]*(1.0+0.10*bonus("extra"))
				if collect_synergy: effects.append([drop[0],drop[0]+Vector2(0,-10),GOLD,0.16])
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
	if left==0 and mobs.is_empty() and accident_stage==0:
		if not boss_chests.is_empty():
			rest=5
		elif wave==MAX_WAVES: finish(true)
		elif rest<=0: rest=5
		else:
			rest-=dt
			if rest<=0:
				wave+=1
				begin_wave()

func impact_age():
	# Акценты партитуры в долях от начала темы.
	var cue={5:4*60.0/112,10:6*60.0/160,15:5*60.0/120,20:6*60.0/136}
	return INTRO_SECONDS-intro-cue.get(wave,2.25)

func held(a,b):
	return int(Input.is_physical_key_pressed(a) or Input.is_physical_key_pressed(b))

func _process(delta):
	clock+=delta
	var choosing=mode=="run" and (not level_choices.is_empty() or pending_weapon>=0)
	music.set_context(mode=="pause" or inventory_open,choosing,mute)
	if mode=="run" and not inventory_open and not choosing:
		var dir=Vector2(held(KEY_D,KEY_RIGHT)-held(KEY_A,KEY_LEFT),held(KEY_S,KEY_DOWN)-held(KEY_W,KEY_UP)).normalized()
		if intro>0:
			var dt=minf(delta,0.05)
			var before=pos
			move_hero(dt,dir)
			player_vel=(pos-before)/maxf(0.0001,dt)
			update_stance(dt)
			update_camera()
			intro=maxf(0,intro-delta)
			var age=impact_age()
			if age>=0 and age<0.28:
				cam+=Vector2(sin(age*114),cos(age*86))*(1-age/0.28)**2*(7 if wave==10 else 4)/ZOOM
			if intro==0: safe=maxf(safe,0.65)
		else:
			tick(min(delta,0.05),dir)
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
func draw_boot_trail():
	if boot_trail.size()<2: return
	for side in [-1.0,1.0]:
		for i in range(boot_trail.size()-1,0,-1):
			var a=boot_trail[i]; var b=boot_trail[i-1]
			if a.p.distance_to(b.p)>46.0: continue
			var flow=(b.p-a.p).normalized()
			if flow==Vector2.ZERO: continue
			var foot=flow.orthogonal()*side*5.5+Vector2(0,14.0)
			var strength=clampf(b.life/0.25,0.0,1.0)
			var pa=a.p+foot; var pb=b.p+foot
			draw_line(pa,pb,Color("2fc5ea",0.07+0.16*strength),4.5+4.0*strength,true)
			draw_line(pa,pb,Color("7fe6ff",0.16+0.38*strength),1.5+2.0*strength,true)
			draw_line(pa,pb,Color("edfcff",0.08+0.30*strength),0.8+0.9*strength,true)
		if not boot_trail.is_empty():
			var newest=boot_trail[0]; var prev=boot_trail[mini(1,boot_trail.size()-1)]
			var flow=(newest.p-prev.p).normalized()
			if flow==Vector2.ZERO: flow=Vector2.RIGHT
			var strength=clampf(newest.life/0.25,0.0,1.0)
			draw_circle(newest.p+flow.orthogonal()*side*5.5+Vector2(0,14.0),5.5+3.5*strength,Color("5bdcff",0.13*strength))

func worker(p,s):
	var t=clock if mode=="menu" else anim_time
	if mode!="menu" and "boots" in boss_trophies: draw_boot_trail()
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
		if mode!="menu" and "boots" in boss_trophies:
			# Модель ботинок остаётся на месте; энергия рисуется отдельным плавным следом под ногами.
			if kit.boots>0:
				draw_arc(boot+Vector2(0,2),7.0+1.0*sin(t*9+side),0,TAU,14,Color("66dfff",0.55),1.3,true)
	sprite(torso-Vector2(0,s),rows,pal,s)
	if hero==0:
		rect(torso.x+(2*look.x-0.5)*s,torso.y-5*s,s,s,WHITE)
	elif hero==1:
		for side in [-1,1]:
			if look.x==0 or side==look.x: rect(torso.x+side*2*s-s/2,torso.y+s,s,2*s,GOLD)
	else:
		rect(torso.x-4*s,torso.y-4*s,8*s,s,pal[3])
		if look.y>=0: rect(torso.x+(1+2*look.x)*s,torso.y-3*s,2*s,s,RED)

	if mode!="menu" and vest_owned:
		# Начало шестого ряда корпуса совпадает с нижним краем головы.
		var chest=Vector2(round(torso.x),round(torso.y))
		var armor=[".32....23.","0213333120","0156556510","0215775120","0216556120","0123333210","0632222360","0111331110"]
		if look.y<0:
			armor=[".32....23.","0211111120","0123333210","0126556210","0123333210","0121111210","0632222360","0111331110"]
		if look.x!=0:
			armor=[".32..2.","0223310","0126550","0125750","0126550","0123310","0622220","0113310"]
			if look.x<0: armor=armor.map(func(row): return row.reverse())
			chest.x+=look.x
		equipment_pixels(chest+Vector2(0,4),1.0,armor,CYAN if vest_time>0 else Color("ffb04e"),1.0)

	if mode!="menu" and "plate" in boss_trophies:
		var mount=torso+Vector2(look.x,5)
		if vest_owned or (look.y<0 and back_item==BACKPACK_ID):
			for side in [-1,1]:
				equipment_pixels(mount+Vector2(side*7,0),1,[".330","0450","0250","0220",".00."],BLUE,1)
		else:
			equipment_pixels(mount,1,[".03333330.","0344444430","0235555320","0123333210",".01222210.","..001100.."],BLUE,1)

func brute_sprite(m,tint):
	var pal=[DARK,tint,tint.lightened(0.35),Color("495568"),GOLD,WHITE]
	var step=sin(m.stride)*(1-m.lift)
	var center=m.p+Vector2(0,-2*abs(step)-4*m.lift)
	for side in [-1,1]:
		sprite(m.p+Vector2(13*side,22+4*step*side),["03330","03130","00000"],pal,4)
		var near=m["batk"]=="near"
		var fist=center+Vector2(32*side,7-18*m.lift+4*step*side)
		if near: fist=center+Vector2(side*(32+14*m.lift),7-8*m.lift+4*step*side)
		sprite(fist,[".00000.","0322210","0311110","0113110","0000000","0434340","0111110","0131310",".00000."],pal,4)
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
	sprite(center+Vector2(0,-8),[".0000000.","033333330","030000030","014454410",".0111110.","..03030.."],pal,3)
	for side in [-1,1]:
		sprite(center+Vector2(side*18,-10),[".220.","21110","01310","03330"],pal,3)

func spiral_dirs(m):
	var dirs=[]
	var count=12 if m.phase==2 else 8
	for i in count:
		dirs.append(Vector2.RIGHT.rotated(m.p.angle_to_point(m.aim)+i*TAU/count))
	return dirs

func surge_radius(burst):
	return lerpf(40,310,1.0-clampf(burst.t/burst.max,0,1))

# Разные силуэты остаются читаемыми и без цвета.
func radial_marks(center,radius,count,angle,color,length):
	for i in count:
		var axis=Vector2.RIGHT.rotated(angle+TAU*i/count)
		var tip=center+axis*radius
		draw_line(tip,tip+axis*length,color,3,true)

func lane_arrows(zone,progress,color):
	for i in 6:
		var point=zone.position+Vector2(zone.size.x/2,20+92*i+progress*26)
		for side in [-1,1]:
			draw_line(point,point+Vector2(12*side,-11),color,3,true)

func boss_warning(m):
	if m.attack in fields.WINDUP: return
	var charge=clampf(1-m.cd/0.95,0,1)
	if m.attack=="surge":
		draw_arc(m.p,175,0,TAU,96,Color("ff3b94",0.16),270)
		for radius in [40,310]:
			draw_arc(m.p,radius,0,TAU,96,Color("ff638d"),2)
		draw_arc(m.p,40+270*(1-m.cd/0.95),0,TAU,96,GOLD,3)
		radial_marks(m.p,40+270*charge,24,0,GOLD,-14)
		label(m.p.x,m.p.y-66,"ВОЛНА ЯДРА",15,WHITE,0.5)
		return
	if m.attack=="ring":
		draw_arc(m.aim,114.5,0,TAU,80,Color(RARITY_EPIC,0.28),101)
		for radius in [64,165]: draw_arc(m.aim,radius,0,TAU,80,RARITY_EPIC,3)
		draw_arc(m.aim,64+101*m.cd/0.95,0,TAU,80,WHITE,1)
		radial_marks(m.aim,165,16,charge,Color("d693ff"),-16)
		radial_marks(m.aim,64,8,-charge,WHITE,10)
		return
	if m.attack=="spiral":
		for dir in spiral_dirs(m):
			var points=PackedVector2Array([m.p])
			for i in 16:
				dir=dir.rotated(0.085)
				points.append(points[-1]+dir*19)
			draw_polyline(points,Color(RARITY_EPIC,0.72),2)
		return
	if m.attack=="lanes":
		var pulse=(sin(clock*15.0)+1.0)*0.5
		for zi in attack_zones(m).size():
			var zone=attack_zones(m)[zi]
			# Три отдельных луча: каждая полоса ярко обведена, заполняется сверху
			# по мере готовности залпа и подписана общим таймером.
			draw_rect(zone,Color("ff214f",0.23+0.10*charge+0.06*pulse))
			draw_rect(Rect2(zone.position,Vector2(zone.size.x,zone.size.y*charge)),Color("ffc857",0.22+0.12*charge))
			draw_rect(zone.grow(-3),Color("ff526e",0.95),false,1.5)
			draw_rect(zone,Color(WHITE,0.72+0.24*pulse),false,3.0)
			draw_line(Vector2(zone.position.x+4,zone.position.y),Vector2(zone.position.x+4,zone.end.y),Color("ffd166",0.8),2.0)
			draw_line(Vector2(zone.end.x-4,zone.position.y),Vector2(zone.end.x-4,zone.end.y),Color("ffd166",0.8),2.0)
			lane_arrows(zone,charge,Color(WHITE,0.88))
			var front_y=zone.position.y+zone.size.y*charge
			draw_line(Vector2(zone.position.x,front_y),Vector2(zone.end.x,front_y),Color(WHITE,0.95),3.0)
			for side in [-1,1]:
				draw_line(Vector2(zone.position.x if side<0 else zone.end.x,zone.position.y),Vector2(zone.position.x if side<0 else zone.end.x,zone.end.y),Color("ff335d"),6.0)
		var label_x=clampf(m.aim.x,cam.x+178.0,cam.x+VIEW_W-178.0)
		var label_y=maxf(cam.y+112.0,m.aim.y-120.0)
		rect(label_x-164,label_y-32,328,74,Color(DARK,0.94))
		draw_rect(Rect2(label_x-164,label_y-32,328,74),Color("ffd166",0.92),false,2)
		label(label_x,label_y-10,"ТРИ ЛУЧА  •  ЗАЛП ЧЕРЕЗ %.1f с"%m.cd,16,Color("ffe9a3"),0.5)
		rect(label_x-112,label_y+1,224,8,Color("431a2c"))
		rect(label_x-112,label_y+1,224*charge,8,Color("ff526e"))
		draw_rect(Rect2(label_x-112,label_y+1,224,8),Color(WHITE,0.65),false,1)
		label(label_x,label_y+30,"Выйди из красных полос — между ними проход",11,Color("ffd6df"),0.5)
		return
	if m.attack=="dash" or m.dash:
		draw_line(m.p,m.aim,Color(RED,0.22),68)
		var normal=m.p.direction_to(m.aim).orthogonal()*34
		for side in [-1,1]: draw_line(m.p+normal*side,m.aim+normal*side,RED,2)
		draw_line(m.p,m.aim,GOLD,3)
	elif m.attack=="fan":
		for dir in fan_dirs(m):
			draw_line(m.p,m.p+dir*550,Color(GOLD,0.65),2)
	elif m.attack in ["cross","mines"]:
		for zone in attack_zones(m):
			if m.attack in ["cross","lanes"]:
				draw_rect(zone,Color(RED,0.19))
				draw_rect(zone,RED,false,2)
				draw_rect(zone.grow(-20*(1-m.cd)),GOLD,false,1)
				if m.attack=="lanes": lane_arrows(zone,charge,GOLD)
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
		radial_marks(m.aim,70,8,PI/8,GOLD,8+14*(1-charge))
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

func boss_sprite(m,portrait=false):
	var p=m.p.round()
	var t=clock if portrait else anim_time
	var tint={5:RED,10:GOLD,15:RARITY_EPIC,20:RED if m.phase==2 else CYAN}[wave]
	if not portrait and is_chilled(m): tint=tint.lerp(ICE_TINT,0.42)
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
			if portrait: axis=Vector2.RIGHT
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
			if overload:
				var opening=1.0-m.get("transition",0.0)/1.1
				var hot=Color("ff3686").lerp(Color("ff8934"),0.35+0.3*sin(t*8))
				if m.flash>0: hot=WHITE
				glow(p,86+9*sin(t*7),hot)
				var rim=24+opening*16+sin(t*6)*2
				if opening<1:
					draw_arc(p,30+opening*88,0,TAU,64,Color(hot,1-opening),6)
				for k in 6:
					var arc=t*1.6+k*TAU/6
					var anchor=p+Vector2.RIGHT.rotated(arc)*rim
					draw_line(p,anchor,Color(hot,0.6),2)
					draw_arc(p,rim,arc-0.31,arc+0.31,12,DARK,10)
					draw_arc(p,rim,arc-0.26,arc+0.26,12,hot,5)
					sprite(anchor,["..0..",".030.","03230","02120",".040.","..0.."],[DARK,hot,WHITE,Color("77345d"),GOLD],3)
				var blazing=[DARK,hot,Color("ffb762"),Color("582744"),GOLD,WHITE]
				sprite(p,["...00...00...",".00320002300.","0331122211330","0311000001130",".01024442010.",".01245554210.","0012455542100",".01245554210.",".01024442010.","0311000001130","0331122211330",".00320002300.","...00...00..."],blazing,4)
				draw_circle(p,4+charge*4,WHITE)
				return
			var radius=31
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
	if k==3 and intro>0:
		if intro<=ARRIVAL: ui.arrival(self,m)
		return
	var p=m.p.round()
	if k==5:
		draw_energy_monster(m,p)
		return
	var s=[3,2,4,6,4][k]
	if m.get("elite",false):
		var accent=RED if k==0 and m.rush<0.4 else GOLD
		equipment_pixels(p-Vector2(0,6*s+5),2,["5..7..5","5557555",".65556."],accent,1)
		for side in [-1,1]:
			equipment_pixels(p+Vector2(side*s*4,-s),2,[".75.","5566","6621",".50."],accent,1)
	draw_circle(p+Vector2(0,s*3),s*4,Color(0,0,0,0.3))
	var tint=monster_tint(m)
	if k==3:
		boss_warning(m)
		boss_sprite(m)
		return

	if k==4 and m["batk"]=="far":
		var charge=clamp(1.0-m.cd/BRUTE_WINDUP,0.0,1.0)
		draw_circle(m.aim,BRUTE_RADIUS,Color(1.0,0.55,0.12,0.11+0.13*charge))
		draw_arc(m.aim,BRUTE_RADIUS,0,TAU,64,Color("ff9b3d"),3.0)
		draw_arc(m.aim,max(2.0,BRUTE_RADIUS*m.cd/BRUTE_WINDUP),0,TAU,64,Color("ffd166"),4.0)
	elif k==4 and m["batk"]=="near":
		var charge=clamp(1.0-m.cd/BRUTE_SWEEP_WINDUP,0.0,1.0)
		var a0=m["bdir"].angle()-BRUTE_SWEEP_HALF
		var fan=PackedVector2Array([p])
		for j in 13:
			fan.append(p+Vector2.RIGHT.rotated(a0+BRUTE_SWEEP_HALF*2.0*j/12.0)*BRUTE_SWEEP_RADIUS)
		draw_colored_polygon(fan,Color(1.0,0.55,0.12,0.12+0.15*charge))
		draw_arc(p,BRUTE_SWEEP_RADIUS,a0,a0+BRUTE_SWEEP_HALF*2.0,32,Color("ff9b3d"),3.0)
		draw_line(p,p+Vector2.RIGHT.rotated(a0)*BRUTE_SWEEP_RADIUS,Color("ff9b3d"),2.0)
		draw_line(p,p+Vector2.RIGHT.rotated(a0+BRUTE_SWEEP_HALF*2.0)*BRUTE_SWEEP_RADIUS,Color("ff9b3d"),2.0)
		draw_arc(p,max(2.0,BRUTE_SWEEP_RADIUS*m.cd/BRUTE_SWEEP_WINDUP),a0,a0+BRUTE_SWEEP_HALF*2.0,32,Color("ffd166"),4.0)
	if k==4:
		brute_sprite(m,tint)
		return
	var t=anim_time+m.get("ai_phase",0.0)
	var pal=[DARK,tint,tint.lightened(0.38),GOLD,tint.darkened(0.44),WHITE,Color("3c465e")]
	var bob=Vector2(0,sin(t*8)*1.6)
	if k==0:
		for side in [-1,1]:
			var step=sin(t*12)*side
			sprite(p+Vector2(side*6,10+step*2),["040","010","000"],pal,2)
			sprite(p+Vector2(side*11,3-step*2),["020","010",".40",".30"],pal,2)
		sprite(p+bob,[".0.........0.",".20.......02.",".120.000.021.",".04121112140.","..012222210..",".04111111140.",".01000000010.",".04330003340.","..012444210..","..041505140..","...0400040...","....00000...."],pal,2)
	elif k==1:
		var charging=m.get("hover",0.0)>0
		if charging:
			var progress=1.0-m.hover/HOVER
			draw_line(p,m.aim,Color(GOLD,0.22),13)
			draw_dashed_line(p,m.aim,GOLD,1.5,6)
			draw_arc(m.aim,8,0,TAU,16,GOLD,2)
			draw_arc(p,16,-PI/2,-PI/2+TAU*progress,24,GOLD,2)
		if m.get("lunge",0.0)>0:
			draw_line(p,p-p.direction_to(m.aim)*24,Color(tint,0.55),6)
		var center=p+Vector2(0,-3 if charging else 2*sin(t*6))
		for side in [-1,1]:
			var flap=-5 if charging else sin(t*20)*4
			var tip=center+Vector2(14*side,flap-5)
			draw_colored_polygon(PackedVector2Array([center,tip,center+Vector2(side*10,5),center+Vector2(side*6,2)]),pal[4])
			draw_line(center,tip,pal[2],2)
			draw_line(tip,tip+Vector2(-3*side,5),pal[1],2)
		sprite(center,["..00000..",".0211120.","021222120","010000010",".0435340.","..01110..","..04140..","...030..."],pal,2)
	else:
		var gun=p+p.direction_to(pos)*15
		for side in [-1,1]:
			sprite(p+bob+Vector2(13*side,1),[".00.","0210","0110","0640","0300",".00."],pal,3)
		sprite(p+bob,["0...000...0","10.01210.01","02112221120","04166666140",".060000060.",".010353010.",".011000110.",".041222140.","..0411140..","..0600060..","..00...00.."],pal,3)
		draw_circle(gun,5,DARK)
		draw_circle(gun,3,pal[2])
		draw_circle(gun,1.5,GOLD)

	if k==2 and m.cd<=SHOOT_WINDOW:
		draw_dashed_line(p,p+p.direction_to(shooter_aim(m))*100,Color("ff94bf",0.6),1.5,6)
		var charge=clamp(1.0-m.cd/SHOOT_WINDOW,0.0,1.0)
		draw_arc(p,25+charge*5,0,TAU,28,Color("ff6bb5",0.35+0.4*charge),2.0)
		draw_circle(p+Vector2(0,-4),2.0+2.5*charge,Color("ffe27a",0.55+0.35*charge))
	if m.get("armored",false) and k in [0,1,2]: draw_armor_overlay(p,k)

const SPIRIT_ART=[
	[".....5.....","....575....","...57775...","..5611165..",".561777165.","56115751165",".561111165.","..5666665..","...55655...","....555....",".....5....."],
	["5.........5","55...7...55",".55.575.55.",".655555556.","..1677761..","..1555551..","..5611165..",".56.555.65.","55..656..55","...5...5..."],
	["..5.....5..",".5..555..5.","5.5566655.5","55611111655",".617757716.","..6155516..","...66166...","..5.555.5..",".5..5.5..5.","...5...5..."],
	[".5...7...5.","..5.555.5..","...56165...","55567776555",".516757615.","55567776555","...56165...","..5.555.5..",".5...7...5."],
	["...33333...","..3566653..","55111711155","56177577165","56611111665","35655555653","35165756153","55316761355","66.35553.66","...6...6..."]]
func draw_energy_monster(m,p):
	var i=m.energy_type
	var c=ENERGY_COLORS[i] if m.flash<=0 else WHITE
	var point=p+Vector2(0,4*sin(clock*3+m.ai_phase))
	glow(point,36,c)
	for j in 4:
		var q=point+Vector2(8*sin(clock*4+j*4),15+4*j)
		draw_rect(Rect2(q,Vector2.ONE*(5-j)),Color(c,0.72-0.16*j))
	equipment_pixels(point,4 if i==4 else 3,SPIRIT_ART[i],c,1)

func draw_armor_overlay(p,k):
	var r=[13.0,15.0,18.0][k]
	var center=p+Vector2(0,[0.0,1.0,3.0][k])
	draw_arc(center,r+1.0,-PI*0.94,-PI*0.06,18,DARK,6)
	draw_arc(center,r+1.0,-PI*0.94,-PI*0.06,18,Color("cbdce8"),3.2)
	for side in [-1,1]:
		var bolt=center+Vector2(side*(r-1.0),1.5)
		draw_circle(bolt,2.8,DARK)
		draw_circle(bolt,1.7,Color("f4fbff"))
	draw_arc(center,r*0.63,PI*1.10,PI*1.90,12,DARK,5)
	draw_arc(center,r*0.63,PI*1.10,PI*1.90,12,Color("8eaec4"),2)

func draw_saw(center,angle):
	if synergy_active("whirl"):
		for j in 3:
			var a=angle+j*TAU/3
			for i in 8:
				draw_arc(center,14+i*0.9,a+i*0.21,a+(i+1)*0.21,4,Color("b8edff",0.48-i*0.052),2.6-i*0.22,true)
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

func equipment_pixels(p,s,rows,tint,fade):
	var palette=[DARK,Color("263951"),Color("516d89"),Color("95afc4"),Color("dfedf6"),tint,tint.darkened(0.5),Color("fff2cb")]
	for i in palette.size(): palette[i]=Color(palette[i],fade)
	var top=p-Vector2(rows[0].length(),rows.size())*s*0.5
	for y in rows.size():
		var row=rows[y]
		for x in row.length():
			if row[x]!=".":
				var a=(top+Vector2(x,y)*s).round()
				var b=(top+Vector2(x+1,y+1)*s).round()
				draw_rect(Rect2(a,b-a),palette[int(row[x])])

func draw_vest_model(p,s,fade=1.0):
	equipment_pixels(p,s,[
		"..0000....0000..",".034430..034430.",".03223000032230.",
		"0321123333211230","0226500000561220","0125503330552110",
		".01230575032110.",".03210555012320.",".02221060122220.",
		".01233200233210.",".06612222221660.",".05560033006550.",
		".01661233216610.","..000000000000.."],Color("ffb04e"),fade)

func draw_drone_model(p,s,aim=Vector2.RIGHT,fade=1.0):
	equipment_pixels(p,s,[
		".....00000000.....","....0344444430....","000032233332230000",
		"034301000000103430","032101255552101230","055601577775106550",
		"016601255552106610","002003100001300200",".01..02233220..10.",
		".05...000000...50."],CYAN,fade)
	draw_circle(p+aim*1.6*s,1.3*s,Color(WHITE,fade))

func draw_core_model(p,s,fade=1.0):
	var gold=Color("ffe066",fade); var cyan=Color("7de8ff",fade); var ink=Color(DARK,fade)
	draw_circle(p,11*s,Color(gold,0.10*fade))
	draw_arc(p,10*s,0,TAU,6,Color(gold,0.48*fade),1.0*s)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-8.5)*s,p+Vector2(7,-4.5)*s,p+Vector2(7,4.5)*s,p+Vector2(0,8.5)*s,p+Vector2(-7,4.5)*s,p+Vector2(-7,-4.5)*s]),ink)
	draw_colored_polygon(PackedVector2Array([p+Vector2(0,-6.5)*s,p+Vector2(5.2,-3.4)*s,p+Vector2(5.2,3.4)*s,p+Vector2(0,6.5)*s,p+Vector2(-5.2,3.4)*s,p+Vector2(-5.2,-3.4)*s]),Color("356486",fade))
	draw_arc(p,4.0*s,0,TAU,16,gold,1.1*s)
	draw_circle(p,2.2*s,cyan)
	draw_circle(p+Vector2(-0.6,-0.7)*s,0.9*s,Color(WHITE,fade))
	for i in 4:
		var d=Vector2.RIGHT.rotated(i*PI/2+clock*0.6)
		draw_line(p+d*8.5*s,p+d*11*s,gold,1.0*s)

func draw_backpack_model(p,s,aim=Vector2.RIGHT,fade=1.0):
	var hub=p+Vector2(0,-5)*s
	var axis=aim.normalized()
	var tip=hub+axis*(12.0-1.6*backpack_kick/0.065)*s
	draw_line(hub,tip,Color(DARK,fade),6*s)
	for j in [-1,1]:
		var shift=axis.orthogonal()*j*1.35*s
		draw_line(hub+shift,tip+shift,Color("91a8c0",fade),1.25*s)
	for offset in [1,5]:
		var a=tip-axis*offset*s
		draw_line(a-axis*1.6*s,a,Color("33485e",fade),6*s)
	draw_line(tip-axis*s,tip,Color("ffcd69",fade),4*s)
	equipment_pixels(p,s,[
		"....000000....","...03444430...","..0322112230..",
		".002105501200.","03221066012230","02130000003120",
		"06510233301560","06510122201560","06510155501560",
		"06510122201560","02130233303120","01021100112010",
		".001666666100.","...00000000..."],RARITY_EPIC,fade)

func draw_boss_chest(chest):
	var p=chest.p.round()
	var c=BOSS_REWARD_INFO[BOSS_REWARD_TABLES[chest.wave][2]].color
	var pulse=(sin(anim_time*4+p.x)+1)*0.5
	glow(p,43+pulse*4,c)
	rect(p.x-23,p.y+12,46,7,Color(0,0,0,0.42))
	equipment_pixels(p,BOSS_CHEST_SCALE,[
		"....0000000000000....","...034444444444430...","..03266666666666230..",
		".0320533333333350230.","032105012222210501230","021005000000000500120",
		"015552210555012255510","010001105575501100010","032210210555012012230",
		"022310021050120013220","012610022101220016210","016510002222200015610",
		".0552033333333302550.",".0112222222222222110.","..00000.......00000.."],c,1.0)
	var crest=p+Vector2(0,-29+sin(anim_time*3)*2)
	equipment_pixels(crest,BOSS_CHEST_SCALE*0.75,["0...0...0","50.050.05","650575056","655555556",".6666666.",".5555555."],c,1.0)
	label(p.x,p.y-41,"ТРОФЕЙ  •  %02d"%chest.wave,11,c,0.5)

func draw_bomb():
	var amber=Color("ffb14e")
	if drone_flight:
		var t=clampf(1-bomb_cd/FALL,0,1)
		draw_circle(drone_mark,BOMB_RADIUS,Color(CYAN,0.055))
		draw_arc(drone_mark,BOMB_RADIUS,0,TAU,64,Color(CYAN,0.45),1.5)
		draw_arc(drone_mark,BOMB_RADIUS,0,TAU*(1-bomb_cd/SORTIE),64,CYAN,2.5)
		var p=flying_drone()+Vector2(0,11+28*t*t-7*sin(PI*t))
		if t>0: draw_line(p-Vector2(0,6+12*t),p,Color(CYAN,0.6),3)
		glow(p,17,amber)
		equipment_pixels(p,1.3,[".030.030.",".0122210.","..05550..",".0311130.","031565130","021575120","012555210",".0122210.","..00000.."],amber,1)
	if bomb_flash<=0: return
	var life=bomb_flash/0.42
	var front=1-life*life
	draw_circle(drone_mark,BOMB_RADIUS,Color(CYAN,life*0.18))
	draw_arc(drone_mark,BOMB_RADIUS,0,TAU,64,Color(CYAN,life),2)
	draw_circle(drone_mark,32*life,Color("fff0b0",life))
	draw_arc(drone_mark,BOMB_RADIUS*front,0,TAU,64,Color(CYAN,life),1+4*life)
	for i in 12:
		var dir=Vector2.RIGHT.rotated(TAU*i/12.0)
		var tip=drone_mark+dir*front*(BOMB_RADIUS-10*(i%3))
		draw_line(tip-dir*life*14,tip,Color(amber if i%2 else WHITE,life),1+life*3)

func draw_core_hazard_zone():
	var r=CORE_SAFE_RECT
	var pulse=(sin(clock*4.2)+1.0)*0.5
	var danger=Color("ff496c")
	var under=Color("220b19",0.46)
	# Опасная часть — вся арена за пределами светящегося контура.
	draw_rect(Rect2(0,0,WORLD_W,r.position.y),under)
	draw_rect(Rect2(0,r.end.y,WORLD_W,WORLD_H-r.end.y),under)
	draw_rect(Rect2(0,r.position.y,r.position.x,r.size.y),under)
	draw_rect(Rect2(r.end.x,r.position.y,WORLD_W-r.end.x,r.size.y),under)
	for yy in range(24,int(WORLD_H),46):
		for xx in range(22,int(WORLD_W),62):
			var q=Vector2(xx+34*((int(yy/46))%2),yy)
			if r.has_point(q): continue
			var warn=Color(danger,0.24+0.15*pulse)
			draw_line(q+Vector2(-7,-5),q+Vector2(7,5),warn,2.0)
			draw_line(q+Vector2(-7,5),q+Vector2(7,-5),Color(danger,0.15+0.10*pulse),1.3)
	var edge=Color("ffd166")
	draw_rect(r,Color(edge,0.16+0.08*pulse),false,11)
	draw_rect(r,edge,false,3)
	draw_rect(r.grow(-5),Color(danger,0.55),false,1)
	var c=18.0
	for corner in [r.position,r.position+Vector2(r.size.x,0),r.position+Vector2(0,r.size.y),r.end]:
		var sx=-1.0 if corner.x>r.position.x else 1.0
		var sy=-1.0 if corner.y>r.position.y else 1.0
		draw_line(corner+Vector2(sx*c,0),corner+Vector2(-sx*c,0),Color(WHITE,0.95),5)
		draw_line(corner+Vector2(0,sy*c),corner+Vector2(0,-sy*c),Color(WHITE,0.95),5)
	label(r.get_center().x,r.position.y+23,"БЕЗОПАСНЫЙ КОНТУР",13,Color("ffe8a3"),0.5)
	label(r.end.x-18,r.position.y+23,"ЗА КОНТУРОМ  −%d%% ОЗ / %.1f с"%[roundi(CORE_HAZARD_HP_PER_TICK*100),CORE_HAZARD_TICK],12,danger.lightened(0.25),1)

func draw_core_shield(m):
	var layer=float(m.get("energy_shield",0.0))
	if layer<=0.0: return
	var max_layer=maxf(float(m.get("energy_shield_max",layer)),1.0)
	var ratio=clampf(layer/max_layer,0.0,1.0)
	var radius=62.0+sin(anim_time*6.5)*1.6
	var hit=clampf(m.flash/0.09,0.0,1.0)
	var tint=Color("76f2ff").lerp(WHITE,hit*0.8)
	draw_circle(m.p,radius,Color(tint,0.055+0.05*hit))
	draw_arc(m.p,radius,0,TAU,64,Color(tint,0.82),3.2+hit*2.2)
	draw_arc(m.p,radius+4.0,-1.15+anim_time*0.7,0.45+anim_time*0.7,22,Color(WHITE,0.68),1.6)
	draw_arc(m.p,radius+4.0,PI-1.15+anim_time*0.7,PI+0.45+anim_time*0.7,22,Color(WHITE,0.42),1.6)
	var pts=PackedVector2Array()
	for i in 7:
		pts.append(m.p+Vector2.RIGHT.rotated(TAU*i/6.0+anim_time*0.35)*(radius-7.0))
	draw_polyline(pts,Color(tint,0.34+0.22*ratio),1.6)
	for i in 6:
		var hp0=m.p+Vector2.RIGHT.rotated(TAU*i/6.0+anim_time*0.35)*(radius-6.0)
		draw_circle(hp0,2.0+hit,Color(WHITE,0.72))

func arena_world():
	kit.draw(self)
	if core_phase2_active(): draw_core_hazard_zone()
	fields.draw(self)
	for b in boxes:
		var close=pos.distance_to(b)<49
		var pulse=(sin(anim_time*3+b.x)+1)*0.5
		glow(b,32+4*pulse,CYAN if close else GOLD)
		draw_rect(Rect2(b+Vector2(-20,12),Vector2(40,7)),Color(0,0,0,0.42))
		draw_texture_rect(cargo_art,Rect2(b-Vector2(22,26),Vector2.ONE*CARGO_DRAW_SIZE),false)
		draw_circle(b-Vector2(0,2),6+3*pulse,Color(CYAN,0.16*pulse))
		var ink=CYAN if close else GOLD
		rect(b.x-25,b.y+15,50,19,DARK)
		rect(b.x-21,b.y+15,42,1,Color(ink,0.75))
		label(b.x,b.y+30,"%s М"%money(price()),14,ink,0.5)
	for chest in boss_chests: draw_boss_chest(chest)
	if accident_stage==3 and not accident_chest.is_empty(): draw_accident_chest(accident_chest)
	for heart in hearts:
		var hp0=heart["p"]
		var big=bool(heart.get("full",false))
		var pulse=(sin(anim_time*5.0+hp0.x*0.07)+1.0)*0.5
		var r=9.0 if big else 7.0
		var tint=Color("ff8a5c") if big else Color("ff5f7d")
		glow(hp0,31.0 if big else 25.0,tint)
		draw_circle(hp0+Vector2(0,11),r*1.25,Color(0,0,0,0.32))
		if big: draw_arc(hp0,r+5.0+pulse*2.0,0,TAU,28,Color(GOLD,0.55+0.25*pulse),1.8)
		draw_circle(hp0+Vector2(-r*0.47,-r*0.22),r*0.56,tint)
		draw_circle(hp0+Vector2(r*0.47,-r*0.22),r*0.56,tint)
		draw_colored_polygon(PackedVector2Array([hp0+Vector2(-r*0.98,-r*0.02),hp0+Vector2(r*0.98,-r*0.02),hp0+Vector2(0,r*1.12)]),tint)
		draw_circle(hp0+Vector2(-r*0.58,-r*0.42),r*0.22,Color("fff2f3"))
		draw_arc(hp0,r+0.7,0,TAU,24,Color(DARK,0.72),1.5)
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
		draw_arc(pos,saw_radius(),0,TAU,64,GREY,1)
		for i in saw_count():
			var blade=pos+Vector2.RIGHT.rotated(saw_angle+i*TAU/saw_count())*saw_radius()
			draw_saw(blade,saw_angle*2.4)
	if vest_owned and vest_time>0.0:
		var age=VEST_DURATION-vest_time
		var alpha=minf(1,vest_time/0.24)
		var radius=29+sin(anim_time*6)*0.8
		draw_circle(pos,radius,Color("6de8ff",0.11*alpha))
		draw_arc(pos,radius,0,TAU,60,Color("84edff",0.76*alpha),1.6)
		draw_arc(pos,radius-3,3.55,4.7,16,Color("efffff",0.75*alpha),2)
		if age<0.34:
			var progress=age/0.34
			draw_arc(vest_origin,lerpf(18,VEST_PUSH_RADIUS,progress),0,TAU,80,Color(GOLD,1-progress),4)
			draw_arc(vest_origin,lerpf(12,VEST_PUSH_RADIUS-8,progress),0,TAU,80,Color(WHITE,0.65*(1-progress)),2)
	for m in mobs: monster(m)
	if core_phase2_active(): draw_core_shield(core_boss())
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
		if shot.has("backpack"):
			var tail=shot.p-dir*9.0
			draw_line(tail,shot.p,Color("ffd166",0.35),5.0)
			draw_line(tail,shot.p,Color("ffe9a8"),2.4)
			draw_circle(shot.p,2.8,WHITE)
			continue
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
		if f[0]==f[1] and f[2]!=Color("7de8ff"):
			if f[2]==RED:
				var strength=clampf(f[3]/0.3,0,1)
				radial_marks(f[0],70-45*strength,16,PI/8,Color(GOLD,strength),20)
				draw_circle(f[0],70,Color(GOLD,0.43*strength))
			draw_arc(f[0],70 if f[2]==RED else ice_radius(),0,TAU,64,f[2],5)
		elif f[2]==Color("7de8ff"):
			var pulse_fade=clampf(f[3]/0.22,0.0,1.0)
			draw_line(f[0],f[1],Color("66e5e0",0.28*pulse_fade),7.0)
			draw_line(f[0],f[1],Color("7de8ff",0.95*pulse_fade),2.8)
			draw_line(f[0],f[1],Color(WHITE,0.85*pulse_fade),1.0)
			draw_circle(f[0],4.0*pulse_fade,Color("d7fbff",pulse_fade))
			draw_arc(f[1],9.0+10.0*(1.0-pulse_fade),0,TAU,20,Color("7de8ff",pulse_fade),2.0)
		elif f[2]==CYAN:
			var mid=f[0].lerp(f[1],0.5)+Vector2(8,-9)
			draw_polyline(PackedVector2Array([f[0],mid,mid+Vector2(-16,18),f[1]]),CYAN,3)
		else: draw_line(f[0],f[1],f[2],2)
	for burst in bursts:
		var fade=clamp(burst.t/burst.max,0.0,1.0)
		var growth=1.0-fade
		if burst.has("core_shield_pop"):
			draw_circle(burst.p,burst.r*(0.25+0.75*growth),Color(CYAN,0.18*fade))
			draw_arc(burst.p,burst.r*(0.40+0.95*growth),0,TAU,56,Color("9bf7ff",fade),3.0+4.0*fade)
			draw_arc(burst.p,burst.r*(0.25+0.65*growth),0,TAU,48,Color(WHITE,0.65*fade),1.5)
			continue
		if burst.has("ring"):
			radial_marks(burst.p,64+growth*101,24,growth*0.25,Color(WHITE,fade),-12)
			draw_arc(burst.p,114.5,0,TAU,80,Color(RARITY_EPIC,0.65*fade),101)
			continue
		if burst.has("sweep"):
			var a0=burst["dir"].angle()-burst["half"]
			var a1=burst["dir"].angle()+burst["half"]
			var rr=burst.r*(0.72+0.28*growth)
			draw_arc(burst.p,rr,a0,a1,32,Color("ffd166",0.85*fade),12.0*fade+2.0)
			draw_arc(burst.p,rr*0.86,a0,a1,32,Color("ff9b3d",0.55*fade),5.0)
			draw_line(burst.p,burst.p+Vector2.RIGHT.rotated(a0)*rr,Color("ffd166",0.55*fade),3.0)
			draw_line(burst.p,burst.p+Vector2.RIGHT.rotated(a1)*rr,Color("ffd166",0.55*fade),3.0)
			continue
		if burst.has("surge"):
			var radius=surge_radius(burst)
			draw_arc(burst.p,radius,0,TAU,96,Color("fa3087",0.46),30)
			draw_arc(burst.p,radius+12,0,TAU,96,Color("ff98c2"),4)
			draw_arc(burst.p,radius-9,0,TAU,96,GOLD,2)
			radial_marks(burst.p,radius+12,24,0,WHITE,-22)
			continue
		if burst.has("zone"):
			if burst.cross:
				if burst.get("lanes",false):
					draw_rect(burst.zone,Color("ff315e",fade*0.48))
					draw_rect(burst.zone,Color("ffe066",fade),false,3.0)
					draw_rect(burst.zone.grow(-7.0),Color(WHITE,0.9*fade),false,1.5)
					var center=burst.zone.get_center()
					draw_line(Vector2(center.x,burst.zone.position.y),Vector2(center.x,burst.zone.end.y),Color("fff4bf",fade),5.0+12.0*fade)
					draw_line(Vector2(burst.zone.position.x+7,burst.zone.position.y),Vector2(burst.zone.position.x+7,burst.zone.end.y),Color("ffd166",fade),2.0)
					draw_line(Vector2(burst.zone.end.x-7,burst.zone.position.y),Vector2(burst.zone.end.x-7,burst.zone.end.y),Color("ffd166",fade),2.0)
				else:
					draw_rect(burst.zone,Color(GOLD,fade*0.6))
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
	if back_item==BACKPACK_ID and upper_facing.y>=0: draw_backpack_model(body+Vector2(-14 if upper_facing.x>=0 else 14,-2),1.23,backpack_aim)
	worker(body,3)
	if back_item==BACKPACK_ID and upper_facing.y<0: draw_backpack_model(body+Vector2(0,4),1.22,backpack_aim)
	if not behind: draw_held_weapon(grip,ang,held_id)
	if drone_owned:
		draw_bomb()
		var dp=flying_drone()
		glow(dp,26,Color("66e5e0"))
		draw_drone_model(dp,1.35,drone_aim,1.0)
		if drone_flash>0.0:
			draw_arc(dp,12+drone_flash*24,0,TAU,24,Color("c8fbff",clampf(drone_flash/0.36,0.0,1.0)),1.6)
	var cp=pos+Vector2.RIGHT.rotated(-anim_time*0.92+2.2)*34.0+Vector2(0,sin(anim_time*3.1)*3.0-4.0)
	if "sphere" in boss_trophies:
		kit.draw_sphere(self,cp,grip+aim*10)
	if core_unlocked:
		glow(cp,24,Color("ffe066"))
		draw_core_model(cp,0.82,1.0)

	if intro>0: return
	var boss_chest=nearby_boss_chest()
	var accident_near=accident_stage==3 and not accident_chest.is_empty() and pos.distance_to(accident_chest.p)<78.0
	if accident_near:
		var x=clamp(pos.x,170,WORLD_W-170)
		var y=pos.y-57 if pos.y-cam.y>125 else pos.y+32
		rect(x-160,y,320,27,DARK)
		draw_rect(Rect2(x-160,y,320,27),Color("ff9b4a"),false,1)
		label(x,y+19,"E   Аварийный ящик — бесплатно",14,Color("ffd166"),0.5)
	elif boss_chest!=null:
		var x=clamp(pos.x,170,WORLD_W-170)
		var y=pos.y-57 if pos.y-cam.y>125 else pos.y+32
		rect(x-156,y,312,27,DARK)
		label(x,y+19,"E   Забрать награду босса — бесплатно",14,GOLD,0.5)
	elif nearby()!=null:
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
	# Постоянная область справа от плашки модуля, на той же высоте.
	var lines=loot_current.get("keys",[]).size()
	if loot_current.get("type","") in ["unique","backpack"]: lines=2
	return Rect2(LOOT_CARD_X,LOOT_CARD_Y,LOOT_CARD_W,LOOT_CARD_H+lines*17)

func draw_loot_notice():
	if loot_current.is_empty(): return
	var d=loot_current.duplicate()
	d.badge=d.rarity+"  •  "+d.badge
	ui.toast(self,loot_card_rect(),d,loot_alpha())

func arena_hud():
	for box in boxes: marker(box,GOLD)
	for chest in boss_chests: marker(chest["p"],RARITY_EPIC)
	if not accident_chest.is_empty(): marker(accident_chest.p,Color("ff8335"))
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
		var core_shield=float(boss.get("energy_shield",0.0)) if wave==20 and boss.phase==2 else 0.0
		var core_shield_max=maxf(float(boss.get("energy_shield_max",1.0)),1.0)
		label(452 if core_shield>0.0 else 478,19,"%02d   /   %s   •   %d%%"%[wave,title,ceil(100*(boss.life/boss.max))],14,WHITE,0.5)
		if core_shield>0.0:
			# Голубая полоса барьера всегда НАД шкалой здоровья и исчезает при пробитии.
			rect(344,26,268,5,Color("153043"))
			rect(344,26,268*clampf(core_shield/core_shield_max,0.0,1.0),5,Color("70efff"))
			draw_rect(Rect2(344,26,268,5),Color("9bf7ff",0.9),false,1)
			rect(344,33,268,7,Color("422938"))
			rect(344,33,268*boss.life/boss.max,7,RED)
			label(633,19,"ЩИТ  %d%%"%ceil(100*core_shield/core_shield_max),11,Color("9bf7ff"),1)
		else:
			rect(344,29,268,7,Color("422938"))
			rect(344,29,268*boss.life/boss.max,7,RED)
	else:
		label(480,29,"ВОЛНА  %02d / %d"%[wave,MAX_WAVES],21,WHITE,0.5)
	label(635,28,"ВРАГИ   %02d"%(left+mobs.size()),15,GREY)
	label(777,28,"%s М"%money(coins),18,GOLD)
	label(942,28,"II",15,GREY,1)
	if threat()>0: label(933,94,"УГРОЗА   %d / 10"%threat(),14,GOLD,1)
	if rest>0: label(480,124,"Передышка   •   %d"%ceil(rest),18,GOLD,0.5)
	if note_time>0:
		var space=panel_origin().x-6
		rect(0,500,space,40,DARK)
		var width=ThemeDB.fallback_font.get_string_size(notice,HORIZONTAL_ALIGNMENT_LEFT,-1,16).x
		label(space/2,526,notice,mini(16,floori(16*(space-16)/maxf(1,width))),note_color,0.5)
	weapon_slots()
	draw_loot_notice()
	draw_module_notice()
	draw_synergy_notice()

func draw_item_icon(i,p,dim,fade=1.0,size_px=44.0):
	var size=Vector2.ONE*size_px
	var opacity=fade*(0.56 if dim else 1.0)
	if i>=10:
		kit.icon(self,i,p,size_px/14.0,opacity)
		return
	var tint=Color("acc8dc") if dim else Color.WHITE
	var origin=(p-size*0.5).round()
	draw_texture_rect(icons[i],Rect2(origin+Vector2(0,2),size),false,Color(0,0,0,opacity*0.4))
	draw_texture_rect(icons[i],Rect2(origin,size),false,Color(tint,opacity))

var weapon_art=preload("res://weapon_art.gd").new()

func art_mask(id):
	if id==3: return int(gear[7]>0)*8+int(gear[8]>0)*16
	if id==4: return 0
	return workshop.visual_mask(id) if mode=="workshop" else workshop.active[id]

func draw_weapon_icon(id,p,fade=1.0,px=3):
	var dim=Vector2(300,150) if px==12 else Vector2(56,28)
	draw_texture_rect(weapon_art.texture(id,art_mask(id)),Rect2(p-dim*0.5,dim),false,Color(1,1,1,fade))

func draw_held_weapon(p,ang,id):
	var scale_px=0.38 if id==0 else 0.36
	draw_set_transform((p-cam)*ZOOM,ang,Vector2(1,shoulder)*scale_px*ZOOM)
	draw_texture(weapon_art.held_texture(id,art_mask(id)),-weapon_art.GRIPS[id])
	rect(-1.5,0,4,3,Color("7792ac"))
	draw_set_transform(-cam*ZOOM,0.0,Vector2.ONE*ZOOM)

func weapon_badge(r,level,c):
	var bx=r.position.x+r.size.x-34
	var by=r.position.y+r.size.y-19
	rect(bx,by,30,16,Color("09141f"))
	draw_rect(Rect2(bx,by,30,16),Color(c,0.8),false,1)
	label(bx+15,by+12,"+%d"%level,12,c,0.5)

func panel_origin():
	var scale_factor=get_viewport_transform().get_scale().abs()
	return get_viewport_rect().end-PANEL_SIZE-Vector2.ONE*PANEL_MARGIN/scale_factor

func weapon_slots():
	var origin=panel_origin()
	for slot in 2:
		var id=weapons[slot]
		var box=Rect2(origin+Vector2(266+68*slot,0),Vector2(60,60))
		var color=weapon_color(id) if id>=0 else Color("355065")
		draw_rect(box,Color("101c30"))
		draw_rect(box,color,false,2)
		if id<0:
			label(box.get_center().x,box.get_center().y+7,"+",22,color,0.5)
			continue
		if id==3 and rail_pop>0: glow(box.get_center(),50,color)
		draw_weapon_icon(id,box.get_center()-Vector2(0,6))
		weapon_badge(box,ranks[id],color)
	draw_equipment_slots(origin)

func draw_equipment_slots(origin,small=false):
	var ids=[CORE_ID,DRONE_ID,VEST_ID,BACKPACK_ID]
	var have=[core_unlocked,drone_owned,vest_owned,back_item==BACKPACK_ID]
	var names=["ЯДРО","ПОМОЩНИК","КОРПУС","СПИНА"]
	for i in 4:
		var r=Rect2(origin+Vector2(64*i,0),Vector2(66 if i==3 else 60,60))
		if small: r=Rect2(origin+Vector2(i*67,0),Vector2(63,54))
		var c=BOSS_REWARD_INFO[ids[i]].color if have[i] else Color("7690a1")
		var center=r.get_center()+Vector2(0,6)
		draw_rect(r,Color("102131"))
		draw_rect(r,c,false,1.5)
		label(center.x,r.position.y+12,names[i],9 if i==1 else 10,c,0.5)
		if have[i]:
			match i:
				0: draw_core_model(center,1.5)
				1: draw_drone_model(center,2.1)
				2: draw_vest_model(center,2.25)
				3: draw_backpack_model(center-Vector2(4,0),2.1)
		else:
			var glyph=[
				["...1...","..1.1..",".1...1.","1..1..1",".1...1.","..1.1..","...1..."],
				["..111..","11...11","1.111.1","1.....1",".1...1.","..111.."],
				[".1...1.","1.111.1","1.....1",".1.1.1.",".1...1.",".11111."],
				["..111..",".1...1.","1.111.1","1.....1","1.111.1","1.....1",".11111."]][i]
			sprite(center,glyph,[DARK,Color("456275")],3)
		if i==2 and vest_owned:
			var ratio=vest_time/VEST_DURATION if vest_time>0 else 1.0-vest_cd/VEST_COOLDOWN
			rect(r.position.x+2,r.end.y-4,(r.size.x-4)*ratio,2,CYAN if vest_time>0 else c)

func gun_stats(id,rank):
	var interval=weapon_interval(id,attack_pace(),rank)
	return "%.1f урона   /   %.2f с   /   дальность %d%%"%[weapon_damage(id,rank),interval,roundi(attack_range(id)/AIM_RANGES[id]*100.0)]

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
			label(x,394,action,17,GOLD,0.5)
		else: draw_rect(box,Color("06101abf"))
	label(480,470,"Игра на паузе",15,GREY,0.5)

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

func item_category(i):
	if is_combat_item(i): return "БОЕВОЙ АКСЕССУАР"
	if i in [7,8]: return "МОДУЛЬ РЕЛЬСОТРОНА"
	return "ПАССИВНЫЙ АКСЕССУАР"

func stat_text(v,unit):
	var s=num(v,1 if unit in ["%","pp","px","radius"] else 2)
	if unit=="%": return s+"%"
	if unit=="pp": return s+" п.п."
	if unit=="px": return ("+" if v>0.0 else "")+s+" px/с"
	if unit=="radius": return ("+" if v>0.0 else "")+s+" px"
	if unit=="hp": return ("+" if v>0.0 else "")+s+" ОЗ"
	return s

func stat_gain_text(row):
	var v=float(row["gain"]); var unit=row["unit"]
	if v<=0.0001: return stat_text(v,unit)
	if unit in ["radius","px","hp"]: return stat_text(v,unit)
	return "+"+stat_text(v,unit)

func item_stat_rows(i):
	var n=max(1,gear[i])
	var rows=[]
	var add=func(label,base,current,unit=""):
		rows.append({"label":label,"base":base,"current":current,"gain":current-base,"unit":unit})
	match i:
		0:
			var base_radius=78*PICKUP_RADIUS_MULT*(1.1 if hero==0 else 1.0)
			add.call("Бонус к подбору",base_radius*MAGNET_STEP/78,pickup_radius()-base_radius,"radius")
			add.call("Монеты и опыт",0.0,10.0*bonus("extra"),"%")
			add.call("Общий радиус, px",base_radius,pickup_radius(),"")
			add.call("Скорость притяжения",0,10*bonus("accel"),"%")
		1:
			add.call("Радиус замедления",108.0,ice_radius(),"radius")
			add.call("Урон льда",11.25,8.0+(3.25+2*bonus("winter"))*n+8.0*bonus("ice_damage"),"")
			add.call("Крит льда",0.0,5.0*bonus("ice_crit"),"pp")
			add.call("Замедление",32.0,32.0+4.0*bonus("slow"),"%")
		2:
			add.call("Урон молнии",13.7,9.0+4.7*n+8.0*bonus("volt"),"")
			add.call("Целей",3.0,coil_targets(),"")
			add.call("Первая цель",255.0,255.0+25.0*bonus("reach"),"radius")
			add.call("Переход",150.0,150.0+25.0*bonus("reach"),"radius")
			add.call("Темп разрядов",0,8*bonus("arc"),"%")
		3:
			add.call("Темп атак",11.0,(11.0+2.0*bonus("amplify"))*n+8.0*bonus("haste"),"%")
			add.call("Темп появления врагов",16.0,16.0*n,"%")
			add.call("Лечение за 10 убийств",0,2*bonus("burst"),"hp")
		4:
			add.call("Урон за удар",14.2,saw_damage(),"")
			add.call("Средний DPS",14.2/0.42,saw_damage()*(1+0.05*bonus("saw_crit"))/saw_period())
			add.call("Крит пилы",0.0,5.0*bonus("saw_crit"),"pp")
			add.call("Скорость вращения",0.0,100*(saw_rotation()-1),"%")
			add.call("Количество пил",1.0,saw_count(),"")
			add.call("Радиус вращения",60,saw_radius(),"radius")
		5:
			add.call("Лечение за золото",PICKUP_HEAL,PICKUP_HEAL*n+PICKUP_HEAL_BONUS*bonus("heal"),"")
			add.call("Лечение за уровень",0.0,6.0*bonus("recovery"),"hp")
			add.call("Запас здоровья",0.0,12.0*bonus("capacity"),"hp")
		6:
			add.call("Скорость движения",10.0,10.0*n+9.0*bonus("stride"),"px")
			add.call("Ускорение после удара",0.0,15.0*bonus("sprint"),"%")
			add.call("Бонус скорости",0,3*bonus("momentum"),"%")
		7:
			add.call("Урон рельсотрона",RAIL_LASER_BONUS*0.93,RAIL_LASER_BONUS*0.93*n+9.3*bonus("laser"),"")
			add.call("Темп луча",0.0,12.0*bonus("rail_speed"),"%")
			add.call("Крит луча",0.0,5.0*bonus("rail_crit"),"pp")
		8:
			add.call("Темп рельсотрона",IMPULSE_BOOST*100.0,IMPULSE_BOOST*100.0*n+15.0*bonus("cycle"),"%")
			add.call("Пробитие",0.0,float(bonus("pierce")),"")
		ORB,TOXIN,REFLECT: kit.stats(self,i,add)
		_:
			add.call("Ёмкость щита",8.0,float(shield_max()),"hp")
			add.call("Темп зарядки",0,10*bonus("ward"),"%")
			add.call("Заряд за 20 убийств",0,2*bonus("recharge"))
	if i in [7,8]: add.call("Бонус к урону луча",0,4*bonus("conduct"),"%")
	return rows

func signed_num(value,decimals=1,suffix=""):
	return ("+" if value>=0.0 else "−")+num(absf(value),decimals)+suffix

func item_heading(i):
	return "%s • Уровень %d"%[LOOT[i],maxi(1,gear[i])]

func item_bonus_lines(i):
	# Короткие подписанные бонусы для инвентаря. Все линейные величины — в % от базы.
	var n=maxi(1,gear[i]); var lines=[]
	match i:
		0:
			var base=78.0*PICKUP_RADIUS_MULT*(1.1 if hero==0 else 1.0)
			lines.append({"text":"Радиус подбора "+signed_num((pickup_radius()/base-1.0)*100.0,1,"%")})
			if bonus("extra")>0: lines.append({"text":"Монеты и опыт +%d%%"%(10*bonus("extra"))})
			if bonus("accel")>0: lines.append({"text":"Скорость притяжения +%d%%"%(10*bonus("accel"))})
		1:
			if ice_radius()>108.0: lines.append({"text":"Радиус замедления "+signed_num((ice_radius()/108.0-1.0)*100.0,1,"%")})
			var ice_bonus=3.25*(n-1)+8.0*bonus("ice_damage")
			if ice_bonus>0.0: lines.append({"text":"Урон "+signed_num(ice_bonus,2)})
			if bonus("ice_crit")>0: lines.append({"text":"Шанс крита +%d%%"%(5*bonus("ice_crit"))})
			if bonus("slow")>0: lines.append({"text":"Замедление +%d%%"%(4*bonus("slow"))})
			if bonus("winter")>0: lines.append({"text":"+%d урона за уровень"%(2*bonus("winter")),"special":true})
		2:
			lines.append({"text":"Урон "+signed_num(9.0+4.7*n+8.0*bonus("volt"),2)})
			lines.append({"text":"Целей: %d"%coil_targets()})
			if bonus("volt")>0: lines.append({"text":"Урон +%d"% (8*bonus("volt"))})
			if bonus("reach")>0: lines.append({"text":"Дальность "+signed_num(25.0*bonus("reach")/255.0*100.0,1,"%")})
			if bonus("arc")>0: lines.append({"text":"Частота +%d%%"%(8*bonus("arc"))})
		3:
			lines.append({"text":"Частота атак "+signed_num((attack_pace()/BASE_PACE-1.0)*100.0,1,"%")})
			if bonus("amplify")>0: lines.append({"text":"Частота атак +%d%% за уровень"%(2*bonus("amplify"))})
			if bonus("haste")>0: lines.append({"text":"Частота атак +%d%%"%(8*bonus("haste"))})
			lines.append({"text":"Враги появляются чаще на %d%%"%(16*n),"negative":true})
			if bonus("burst")>0: lines.append({"text":"Лечение +%d ОЗ за 10 убийств"%(2*bonus("burst"))})
		4:
			lines.append({"text":"Урон "+signed_num(saw_damage(),2)})
			if bonus("teeth")>0: lines.append({"text":"Урон +%d"%(8*bonus("teeth"))})
			if bonus("saw_crit")>0: lines.append({"text":"Шанс крита +%d%%"%(5*bonus("saw_crit"))})
			if bonus("spin")>0: lines.append({"text":"Скорость вращения +%d%%"%(15*bonus("spin"))})
			if saw_count()>1: lines.append({"text":"Количество пил +%d"%(saw_count()-1)})
			if bonus("orbit")>0: lines.append({"text":"Радиус вращения "+signed_num(5.0*bonus("orbit")/60.0*100.0,1,"%")})
		5:
			lines.append({"text":"Лечение за золото "+signed_num(PICKUP_HEAL*n+PICKUP_HEAL_BONUS*bonus("heal"),3," ОЗ")})
			if bonus("heal")>0: lines.append({"text":"Лечение +%s ОЗ"%(num(PICKUP_HEAL_BONUS*bonus("heal"),2))})
			if bonus("recovery")>0: lines.append({"text":"Лечение за уровень +%d ОЗ"%(6*bonus("recovery"))})
			if bonus("capacity")>0 or bonus("reserve")>0: lines.append({"text":"Запас ОЗ +%d"%(12*bonus("capacity")+2*bonus("reserve"))})
		6:
			lines.append({"text":"Скорость передвижения "+signed_num((10.0*n+9.0*bonus("stride"))/190.0*100.0,1,"%")})
			if bonus("stride")>0: lines.append({"text":"Скорость передвижения +%s%%"%(num(9.0*bonus("stride")/190.0*100.0,1))})
			if bonus("sprint")>0: lines.append({"text":"Скорость после удара +%d%%"%(15*bonus("sprint"))})
			if bonus("momentum")>0: lines.append({"text":"Скорость передвижения +%d%%"%(3*bonus("momentum"))})
		7:
			lines.append({"text":"Урон "+signed_num(RAIL_LASER_BONUS*0.93*n+9.3*bonus("laser"),2)})
			if bonus("laser")>0: lines.append({"text":"Урон +%s"%(num(9.3*bonus("laser"),2))})
			if bonus("rail_speed")>0: lines.append({"text":"Частота стрельбы +%d%%"%(12*bonus("rail_speed"))})
			if bonus("rail_crit")>0: lines.append({"text":"Шанс крита +%d%%"%(5*bonus("rail_crit"))})
			if bonus("conduct")>0: lines.append({"text":"Урон рельсотрона +%d%%"%(4*bonus("conduct"))})
		8:
			lines.append({"text":"Частота выстрелов "+signed_num((rail_speed()-1.0)*100.0,1,"%")})
			if bonus("cycle")>0: lines.append({"text":"Частота стрельбы +%d%%"%(15*bonus("cycle"))})
			if bonus("pierce")>0: lines.append({"text":"Пробитие +%d"%(bonus("pierce"))})
			if bonus("conduct")>0: lines.append({"text":"Урон рельсотрона +%d%%"%(4*bonus("conduct"))})
		9:
			lines.append({"text":"Запас +%d"%roundi(shield_max())})
			if bonus("ward")>0: lines.append({"text":"Восстановление +%d%%"%(10*bonus("ward"))})
			if bonus("recharge")>0: lines.append({"text":"Заряд +%d за 20 убийств"%(2*bonus("recharge"))})
		10:
			lines.append({"text":"Урон "+signed_num(kit.pulse_damage(self),1)})
			if bonus("pulse")>0: lines.append({"text":"Урон +%d"%(8*bonus("pulse"))})
			if kit.pulse_radius(self)>175.0: lines.append({"text":"Радиус "+signed_num((kit.pulse_radius(self)/175.0-1.0)*100.0,1,"%")})
			if bonus("pulse_rate")>0: lines.append({"text":"Частота +%d%%"%(10*bonus("pulse_rate"))})
		11:
			lines.append({"text":"Урон "+signed_num(kit.acid(self),2)})
			if bonus("acid")>0: lines.append({"text":"Урон +%d"%(3*bonus("acid"))})
			if kit.duration(self)>2.5: lines.append({"text":"Время действия +%s с"%(num(kit.duration(self)-2.5,1))})
			if kit.radius(self)>78.0: lines.append({"text":"Радиус "+signed_num((kit.radius(self)/78.0-1.0)*100.0,1,"%")})
		12:
			lines.append({"text":"Возврат урона "+signed_num(kit.ratio(self)*100.0,1,"%")})
			if bonus("mirror")>0: lines.append({"text":"Возврат урона +%d%%"%(8*bonus("mirror"))})
			if bonus("reset")>0: lines.append({"text":"Частота отражения +%d%%"%(12*bonus("reset"))})
			if bonus("bounce")>0: lines.append({"text":"Урон отражения +%d"%(4*bonus("bounce"))})
	return lines

func inventory_row_rect(i):
	return ui.row(i)

func inventory():
	ui.draw(self)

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
	var tint=RED if excluding else (weapon_color(id) if is_weapon else item_color(choice))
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
	var cx=x+w/2.0
	var cy=y+58
	glow(Vector2(cx,cy),44 if chosen else 30,tint)
	rect(cx-34,cy-34,68,68,Color("091724"))
	draw_rect(Rect2(cx-34,cy-34,68,68),Color(tint,edge),false,1)
	if is_weapon:
		draw_weapon_icon(id,Vector2(cx,cy))
		var owned=weapons.has(id)
		var old=ranks[id]
		var target=max(1,old+int(owned))
		var weapon_heading=WEAPONS[id] if not owned else "%s • Уровень %d"%[WEAPONS[id],target]
		var weapon_size=23 if id==4 else 25
		var weapon_width=ThemeDB.fallback_font.get_string_size(weapon_heading,HORIZONTAL_ALIGNMENT_LEFT,-1,weapon_size).x
		if weapon_width>w-18: weapon_size=maxi(14,floori(weapon_size*(w-18)/weapon_width))
		label(cx,y+128,weapon_heading,weapon_size,tint.lightened(0.25) if chosen else Color("dfe9f2"),0.5)
		label(cx,y+153,"Новое оружие" if not owned else ["Обычный","Обычный","Обычный","Эпический","Редкий"][id],15,tint,0.5)
		label(cx,y+174,gun_stats(id,target),13,WHITE if chosen else Color("c3d3de"),0.5)
	else:
		draw_item_icon(choice,Vector2(cx,cy),false,1.0,60.0)
		var old=gear[choice]
		var target=old+1
		var heading=LOOT[choice] if old==0 else "%s • Уровень %d"%[LOOT[choice],target]
		var heading_size=20 if choice in [8,10,11] else 23
		var heading_width=ThemeDB.fallback_font.get_string_size(heading,HORIZONTAL_ALIGNMENT_LEFT,-1,heading_size).x
		if heading_width>w-18: heading_size=maxi(13,floori(heading_size*(w-18)/heading_width))
		label(cx,y+128,heading,heading_size,WHITE if chosen else Color("dbe7ef"),0.5)
		label(cx,y+153,"Новый предмет" if old==0 else ["Обычный","Редкий","Эпический"][rarities[choice]],15,tint,0.5)
		var many=offers[slot].size()>=3
		for j in offers[slot].size():
			ui.fit(self,Vector2(x+12,y+(168 if many else 174)+j*(15 if many else 19)),BONUS_LABELS[offers[slot][j]],240,13 if many else 14,WHITE)

	if chosen:
		rect(x+12,y+h-37,w-24,26,Color(tint,0.16))
		draw_rect(Rect2(x+12,y+h-37,w-24,26),Color(tint,0.75),false,1)
		label(cx,y+h-19,"Исключить" if excluding else "Взять",14,tint,0.5)
	else:
		label(cx,y+h-19,"Исключить" if excluding else "Взять",13,RED if excluding else Color("6f8ba1"),0.5)

func level_offer():
	rect(0,0,960,540,Color(0.02,0.04,0.07,0.9))
	if crate_rank>0:
		ui.crate_card(self,level_choices[0])
	else:
		glow(Vector2(480,92),215,RED if excluding else GOLD)
		label(480,52,"СКЛАД  07   /   ПОВЫШЕНИЕ УРОВНЯ",13,Color("93afc2"),0.5)
		label(480,112,"ИСКЛЮЧЕНИЕ" if excluding else "НОВЫЙ УРОВЕНЬ  %d"%level,42,RED if excluding else GOLD,0.5)
		label(480,147,"Выбери карточку, чтобы убрать её до конца смены" if excluding else "Выбери одно улучшение",16,WHITE,0.5)
		for slot in level_choices.size():
			level_card(slot,level_choices[slot],slot==choice_cursor)
	for i in 3:
		var caption=["Исключить","Обновить","Пропустить"][i]
		var active=[bans>0,rerolls>0 and not excluding,not excluding][i]
		if i==1 and crate_rank>0 and crate_alternatives().is_empty(): active=false
		if i==0 and excluding: caption="Отмена"
		pause_button(choice_action_rect(i),caption,[RED,CYAN,WHITE][i] if active else GREY.darkened(0.5))
	label(480,512,"Исключение действует до конца смены" if excluding else "Выберите одно улучшение",13,GREY,0.5)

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
		label(x+w-14,y+36,["Бдительность · +10% подбор","Выносливость · −10% при контакте","Боевой опыт · +15% опыта за элиту"][i],12,accent,1)
	else:
		label(x+16,y+19,HERO[i],19,Color("8299ab"),0)
		label(x+16,y+36,"Оружие: "+HERO_WEAPON[i],13,Color("829bad"),0)
		if i==1:
			label(x+w-14,y+19,"Убить 150 мобов суммарно",13,Color("c3d3de"),1)
			label(x+w-14,y+36,"Выносливость · −10% при контакте",13,CYAN,1)
		else:
			label(x+w-14,y+19,"Победить босса 10-й волны",13,Color("c3d3de"),1)
			label(x+w-14,y+36,"Боевой опыт · +15% опыта за элиту",13,CYAN,1)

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
	label(155,57,"СКЛАД   07     /     23:50     •     v0.9.3",15,GREY)
	label(53,144,"ПОСЛЕДНЯЯ",60)
	label(50,232,"СМЕНА",92,GOLD)
	label(59,274,"Переживи %d волн до рассвета."%MAX_WAVES,19)
	for i in HERO.size():
		hero_row(i)
	var ready=hero_unlocked(hero)
	rect(58,434,395,44,GOLD if ready else GREY)
	label(255,464,"Начать смену" if ready else "ПЕРСОНАЖ ЗАКРЫТ",20,DARK,0.5)
	pause_button(workshop.BUTTON,"МАСТЕРСКАЯ   •   %d/21"%(workshop.count_parts(0)+workshop.count_parts(1)+workshop.count_parts(2)),CYAN)
	label(59,501,"Собирай трофеи между волнами и развивай аксессуары.",15,GREY)
	label(59,524,"Убийств за прошлый забег: %d"%last_kills,15,CYAN)
	if reactor: kit.icon(self,"reactor",Vector2(607,344+sin(clock*2)*4),1.6)
	if core_unlocked:
		draw_core_model(Vector2(780,344+sin(clock*2)*4),2.1)
		label(922,531,"ОСКОЛОК ЯДРА   •   ОТКРЫТ",12,GOLD,1)

func result_button(r,text,tint,filled=false):
	var hover=r.has_point(get_local_mouse_position())
	var x=r.position.x; var y=r.position.y; var w=r.size.x; var h=r.size.y
	rect(x+3,y+4,w,h,Color(0,0,0,0.35))
	var base=Color(tint,0.94 if filled else (0.24 if hover else 0.12))
	rect(x,y,w,h,base if filled else Color("10283a").lerp(Color(tint,1.0),0.10 if hover else 0.02))
	draw_rect(r,Color(tint,1.0 if hover or filled else 0.68),false,2)
	rect(x,y,w,3,Color(tint,1.0 if hover or filled else 0.55))
	label(x+w/2.0,y+h/2.0+8,text,22,DARK if filled else WHITE.lerp(tint,0.22 if hover else 0.0),0.5)

func draw_result_screen(win):
	var tint=GOLD if win else RED
	var partner=CYAN if win else Color("ff9b6a")
	rect(0,0,960,540,Color("07111b"))
	for i in 20:
		rect(i*50-10,0,24,540,Color(partner,0.025 if i%2==0 else 0.012))
	for i in 7:
		draw_line(Vector2(250+i*77,0),Vector2(90+i*142,540),Color(partner,0.065),2.0)
	draw_circle(Vector2(480,238),340,Color(tint,0.035))
	draw_circle(Vector2(480,238),244,Color(partner,0.035))
	for i in 36:
		var px=fmod(71.0*i+19*i*i,960.0)
		var py=fmod(43.0*i+29*i*i+clock*8.0*(1.0 if i%2==0 else -0.6),540.0)
		rect(px,py,2.6 if i%3 else 4.0,2.6 if i%3 else 4.0,Color(tint,0.18+0.18*(i%4)/3.0))
	var panel=Rect2(142,72,676,416)
	rect(panel.position.x+5,panel.position.y+7,panel.size.x,panel.size.y,Color(0,0,0,0.34))
	draw_rect(panel,Color("0c1c2b"))
	draw_rect(panel,Color(tint,0.75),false,2)
	rect(panel.position.x,panel.position.y,panel.size.x,5,tint)
	rect(panel.position.x+28,panel.position.y+5,70,2,partner)
	rect(panel.end.x-99,panel.position.y+5,70,2,partner)
	label(480,107,"СКЛАД 07   /   ИТОГИ СМЕНЫ",13,Color(partner.lightened(0.25),0.95),0.5)
	label(480,163,"РАССВЕТ" if win else "СМЕНА ПРОВАЛЕНА",48,tint.lightened(0.20),0.5)
	if win: label(480,195,"Все %d волн пройдены. Склад остался под контролем."%MAX_WAVES,15,WHITE,0.5)
	else:
		var why=death_cause+"   •   −"+num(death_amount,2)+" ОЗ" if death_cause!="" else "Здоровье закончилось"
		label(480,195,why,17,Color("ffb49a"),0.5)
		label(480,347,"Осталось врагов    %d из %d"%[wave_remaining,wave_total],16,WHITE,0.5)
	rect(200,220,560,1,Color(tint,0.34))
	draw_circle(Vector2(480,220),4,tint)
	var stats=[["ВОЛНА","%d / %d"%[wave,MAX_WAVES]],["УБИЙСТВ","%d"%kills],["УРОВЕНЬ","%d"%level],["ВСЕГО УБИЙСТВ","%d"%record]]
	for i in stats.size():
		var sx=174.0+i*156.0
		rect(sx,241,144,82,Color("112a3d"))
		draw_rect(Rect2(sx,241,144,82),Color(tint if i==0 else partner,0.38),false,1)
		rect(sx,241,144,2,Color(tint if i==0 else partner,0.72))
		label(sx+72,260,stats[i][0],11,Color("8faabd"),0.5)
		label(sx+72,294,stats[i][1],26,tint.lightened(0.22) if i==0 else WHITE,0.5)
	if win and final_prize!="":
		var info=BOSS_REWARD_INFO[final_prize]
		ui.icon(self,final_prize,Vector2(214,342),29)
		label(489,347,info.rarity+"  •  "+info.name+"  •  Спутник сохранён в профиле",14,info.color,0.5)
	result_button(RESULT_AGAIN,"Ещё раз",tint,true)
	result_button(RESULT_HEROES,"Выбор героя",partner)
	result_button(RESULT_DAMAGE,"Статистика урона",CYAN)
	label(480,475,"Результат записан в профиль   •   H — статистика урона",11,tint.lightened(0.25),0.5)

func draw_damage_panel():
	rect(0,0,960,540,Color(0.02,0.04,0.07,0.94))
	var panel=Rect2(120,64,720,420)
	rect(panel.position.x+5,panel.position.y+6,panel.size.x,panel.size.y,Color(0,0,0,0.35))
	rect(panel.position.x,panel.position.y,panel.size.x,panel.size.y,Color("0b1928"))
	draw_rect(panel,Color("64d8ec",0.78),false,2)
	rect(panel.position.x,panel.position.y,panel.size.x,5,CYAN)
	label(480,105,"СТАТИСТИКА УРОНА",27,WHITE,0.5)
	label(480,127,"Фактический урон по здоровью и энергощиту • без урона сверх остатка",12,Color("8fb8c9"),0.5)
	pause_button(DAMAGE_CLOSE_BUTTON,"Закрыть",CYAN)
	var rows=damage_ranked()
	if rows.is_empty():
		label(480,280,"Урон ещё не нанесён",22,GREY,0.5)
		label(480,310,"Откройте панель после первых попаданий или на экране итогов",13,Color("6d8796"),0.5)
		return
	var total=0.0
	for row in rows: total+=row.damage
	var maximum=maxf(rows[0].damage,1.0)
	label(154,160,"ИСТОЧНИК",11,Color("7b9bae"),0)
	label(655,160,"ФАКТИЧЕСКИЙ УРОН",11,Color("7b9bae"),1)
	label(810,160,"ДОЛЯ",11,Color("7b9bae"),1)
	var pal=[Color("ffd166"),Color("5be0ff"),Color("ff7da8"),Color("a79cff"),Color("79efb1"),Color("ffad6b")]
	for i in range(min(rows.size(),11)):
		var row=rows[i]; var y=184+i*28
		rect(146,y-18,674,25,Color("102b3f") if i%2==0 else Color("0d2234"))
		rect(146,y-18,3,25,pal[i%pal.size()])
		label(160,y-1,"%d. %s"%[i+1,row.name],15,WHITE,0)
		rect(394,y-13,210,14,Color("07131f"))
		rect(394,y-13,210*clampf(row.damage/maximum,0.0,1.0),14,pal[i%pal.size()])
		label(738,y-1,"%s"%num(row.damage,1),15,WHITE,1)
		label(810,y-1,"%d%%"%roundi(100*row.damage/total),13,Color("b7d8e8"),1)
	if rows.size()>11: label(190,467,"Ещё %d"%(rows.size()-11),12,GREY,0.5)
	label(480,467,"Всего: %s урона"%num(total,1),13,CYAN,0.5)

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
	draw_accident_lighting()
	if accident_dark():
		draw_set_transform(-cam*ZOOM,0.0,Vector2.ONE*ZOOM)
		draw_energy_overlay()
		draw_set_transform(Vector2.ZERO)
	arena_hud()
	if intro>ARRIVAL and mode=="run" and not inventory_open:
		ui.intro(self)
		return
	if damage_panel_open:
		draw_damage_panel()
		return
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
			label(480,302,"Смена приостановлена",16,GREY,0.5)
			pause_button(PAUSE_CONTINUE,"Продолжить",CYAN)
			pause_button(PAUSE_EXIT,"Выйти в меню",GOLD)
		else:
			draw_result_screen(mode=="won")
