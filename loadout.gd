extends RefCounted

const PASSIVE=[0,3,5,6,17,18,19,20]
const POOL=Rect2(541,469,165,46)
const HELP=Rect2(815,16,130,34)
const BACK=Rect2(733,475,190,43)
const LESSONS=[
	["Снаряжение","До старта выбери 7 боевых и 6 пассивных предметов. Они смогут выпасть во время смены."],
	["Движение","WASD или стрелки двигают героя. Он стреляет сам, когда цель в пределах досягаемости."],
	["Трофеи","Подходи к монетам. Золотые оплачивают ящики, синие дают опыт. Для покупки у ящика нажми E."],
	["Повышение уровня","Нажми на карточку, чтобы усилиться. Обновить и Исключить можно по три раза за забег. Исключение завершает выбор."],
	["Сборка","Боевых слотов четыре. Пассивные предметы занимают отдельную вкладку. Нажми T для просмотра инвентаря и синергий."],
	["Опасность","Выходи из подсвеченных зон до удара. С фазовым ускорителем нажимай Shift в движении. После босса открой сундук клавишей E."]]
const ART=[
	["...00000...","..0344430..",".042222240.","04255555240","04257775240","04255755240",".042555240.","..0422240..","...04440...","....000...."],
	["..000000...","..043340...","..042240...","..045740...","...0550....",".00044000..","0344222430.","0422555240.","0444444440.","0000000000."],
	[".000000000.","04333333340","04300000340","04205750240","02205750220","04205550240","04300000340","04333333340",".000000000."],
	["..0055500..",".054000450.","05405550450","04057775040","05057775050","04057775040","05405550450",".054000450.","..0055500.."]]
var combat=[1,2,4,9,13,14,16]
var passive=[0,3,5,6,17,18]
var taught=false
var launch=false
var page=0
var focus=1
var warning=""
var last_wave=0
var last_extra=0

func read(g):
	taught=g.profile.get_value("stats","tutorial",false)
	last_wave=g.profile.get_value("stats","wave",0)
	last_extra=g.profile.get_value("stats","extra",0)
	for pair in [["combat",combat,g.COMBAT_ITEMS],["passive",passive,PASSIVE]]:
		var v=g.profile.get_value("loadout",pair[0],false)
		if v is Array:
			pair[1].clear()
			for i in pair[2]:
				if i in v: pair[1].append(i)

func save(g):
	if g.test_mode: return
	g.profile.set_value("loadout","combat",combat)
	g.profile.set_value("loadout","passive",passive)
	g.profile.set_value("stats","tutorial",taught)
	g.profile.save(g.save_path)

func valid(): return combat.size()==7 and passive.size()==6
func lesson(g,begin):
	launch=begin
	page=0
	g.mode="lesson"

func row(i):
	var j=i if i<11 else i-11
	return Rect2(36+(j%3)*299,(98 if i<11 else 303)+floori(j/3.0)*44,288,39)

func toggle(g,id):
	var pool=passive if id in PASSIVE else combat
	warning=""
	if id in pool: pool.erase(id)
	elif pool.size()<(6 if id in PASSIVE else 7): pool.append(id)
	else: warning="Сначала сними предмет из этой категории"
	save(g)

func input(g,e):
	var key=e.physical_keycode if e is InputEventKey and e.pressed and not e.echo else 0
	var click=e is InputEventMouseButton and e.pressed and e.button_index==1
	var p=e.position if click else Vector2(-1,-1)
	if g.mode=="menu":
		if key==KEY_L or POOL.has_point(p): g.mode="pool"; warning=""; return true
		if HELP.has_point(p): lesson(g,false); return true
	if g.mode=="pool":
		if key==KEY_ESCAPE or BACK.has_point(p): g.mode="menu"; return true
		var ids=g.COMBAT_ITEMS+PASSIVE
		for i in ids.size():
			if row(i).has_point(p): toggle(g,ids[i])
		return true
	if g.mode=="lesson":
		var skip=key==KEY_ESCAPE or Rect2(180,368,220,44).has_point(p)
		if key in [KEY_ENTER,KEY_SPACE] or Rect2(560,368,220,44).has_point(p): page+=1
		if skip or page>=LESSONS.size():
			taught=true
			save(g)
			g.mode="menu"
			if launch: g.start()
		return true
	if g.mode=="run" and g.junction:
		if key in [KEY_ENTER,KEY_E] or Rect2(160,319,308,54).has_point(p): g.branch(false)
		elif key==KEY_O or Rect2(492,319,308,54).has_point(p): g.branch(true)
		return true
	return false

func gate(g):
	g.rect(0,0,960,540,Color("010b19ba"))
	g.rect(127,151,706,251,Color("0a1a2a"))
	g.rect(127,151,706,4,g.GOLD)
	g.label(480,195,"СКЛАД   /   ДОСТУП РАЗРЕШЁН" if g.wave==20 else "ТЕРМИНАЛ   /   СИСТЕМА ОТКЛЮЧЕНА",15,g.CYAN,0.5)
	g.label(480,243,"Ворота открыты" if g.wave==20 else "Смена завершена",36,g.WHITE,0.5)
	g.label(480,281,"Сохрани сборку и выбери следующий этап. Сверхурочные волны становятся опаснее.",15,g.GREY,0.5)
	g.pause_button(Rect2(160,319,308,54),"E   /   В терминал" if g.wave==20 else "E   /   Завершить победой",g.GOLD)
	g.pause_button(Rect2(492,319,308,54),"O   /   Сверхурочная  +%d"%(g.extra+1),g.CYAN)

func draw(g):
	g.rect(0,0,960,540,Color("081522"))
	if g.mode=="lesson":
		g.rect(146,101,668,341,Color("10283b"))
		g.rect(146,101,668,4,g.CYAN)
		g.label(180,151,"ВВОДНЫЙ ИНСТРУКТАЖ    /    %02d   ИЗ   06"%(page+1),15,g.CYAN)
		g.label(180,212,LESSONS[page][0],34,g.GOLD)
		var lines=g.wrap_text(LESSONS[page][1],583,20)
		for j in lines.size(): g.label(180,256+j*28,lines[j],20)
		g.pause_button(Rect2(180,368,220,44),"Пропустить",g.GREY)
		g.pause_button(Rect2(560,368,220,44),"Далее" if page<5 else ("Начать" if launch else "В меню"),g.GOLD)
		return
	g.label(36,43,"СНАРЯЖЕНИЕ",28,g.GOLD)
	g.label(925,42,"Выбор определяет возможные находки в забеге",16,g.GREY,1)
	g.label(36,82,"БОЕВЫЕ   %d / 7     •     В забеге можно носить четыре"%combat.size(),16,g.CYAN)
	g.label(36,290,"ПАССИВНЫЕ   %d / 6"%passive.size(),16,g.CYAN)
	var ids=g.COMBAT_ITEMS+PASSIVE
	for i in ids.size():
		var id=ids[i]
		var r=row(i)
		var on=id in combat or id in passive
		var hover=r.has_point(g.get_local_mouse_position())
		if hover: focus=id
		g.draw_rect(r,Color("204056") if hover else Color("123043" if on else "0e1e2d"))
		g.draw_rect(r,g.GOLD if hover else (g.CYAN if on else Color("254255")),false,1)
		g.draw_item_icon(id,r.position+Vector2(24,19),false,1,32)
		g.label(r.position.x+48,r.position.y+25,g.LOOT[id],16,g.WHITE if on else g.GREY)
		if on: g.label(r.end.x-20,r.position.y+25,"✓",17,g.CYAN,0.5)
	var style="Поддержка"
	if focus in [2,3,4,10,14]: style="Урон • быстрые убийства, слабая защита"
	if focus in [5,9,12,15,17]: style="Защита • больше живучести, меньше урона"
	if focus in [1,11,13,20]: style="Контроль • сдерживает толпу, слабее против боссов"
	if focus in [6,16]: style="Мобильность • уклонение вместо защиты"
	g.label(36,455,style,15,g.CYAN)
	g.label(36,481,g.DESC[focus],15,g.WHITE)
	g.label(36,511,warning if warning!="" else ("Набор сохранён" if valid() else "Добавь боевых предметов %d, пассивных %d"%[7-combat.size(),6-passive.size()]),15,g.GOLD)
	g.pause_button(BACK,"В меню",g.CYAN)
