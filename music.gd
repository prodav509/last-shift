extends Node

## Самостоятельный контроллер. Никаких изменений шины Master или звуков боя.
const TITLES={
	"run":"Ночная погрузка",
	"boss5":"Надзиратель · Пресс",
	"boss10":"Таран · Полоса разгона",
	"boss15":"Призыватель · Контур",
	"boss20":"Ядро · Давление",
	"core_overload":"Ядро · Срыв защиты",
	"boss25":"Феррум · Полюса",
	"boss30":"Резонатор · Стоячая волна",
	"boss35":"Двойник · В унисон",
	"twin_split":"Двойник · Противофаза",
	"boss40":"Диспетчер · Допуск",
	"dispatch_lock":"Диспетчер · Закрытый сектор",
	"dispatch_critical":"Диспетчер · Последняя команда",
}
const PHASES={
	20:["boss20","core_overload"],
	35:["boss35","twin_split"],
	40:["boss40","dispatch_lock","dispatch_critical"]
}
const SIGNALS=["arrival","warn","fire","break","fall","step","link","phase"]
const LENGTHS=[1.54,0.37,0.62,0.86,1.42,0.3,0.43,1.22]
const ROBOTS=["intercept","repair","push","jet"]
const GAINS=[-11,-13,-13,-14,-12,-23,-21,-12]
var voices={}
var banks={}
var previous=""
var accent=0.0
var accent_gain=1.0
const BASE_DB=-9.0
const DUCK=0.45
const FADE=1.65
const PHASE_FADE=0.82
var current=""
var tracks={}
var players={}
var weights={}
var from_weights={}
var elapsed=0.0
var duration=FADE
var resume_run=0.0
var duck_gain=1.0
var duck_start=1.0
var duck_target=1.0
var duck_time=0.0
var duck_duration=0.38
var paused=false
var muted=false
var host

func boss_key(wave,phase=1):
	if PHASES.has(wave):
		return PHASES[wave][clampi(int(phase)-1,0,PHASES[wave].size()-1)]
	return "boss%d"%wave

# Разрезаем банк звуков при загрузке, исключая синтез в бою.
func _load_bank(wave):
	var path="res://audio/signals%d.wav"%wave
	var source=load(path) if ResourceLoader.exists(path) else AudioStreamWAV.load_from_file(path)
	if not source or source.format!=AudioStreamWAV.FORMAT_16_BITS or source.stereo:
		push_error("Ошибка банка звуков %s"%path)
		return
	var bytes=source.data
	var offset=0
	banks[wave]=[]
	for length in LENGTHS:
		var clip=AudioStreamWAV.new()
		clip.mix_rate=source.mix_rate
		clip.format=source.format
		var end=offset+2*roundi(length*source.mix_rate)
		clip.data=bytes.slice(offset,end)
		banks[wave].append(clip)
		offset=end

func cue(action):
	if host.mute or host.test_mode or muted or paused: return
	var robot=action in ROBOTS
	var wave=0 if robot else host.wave
	if not banks.has(wave) or not voices.has(action): return
	var id=ROBOTS.find(action) if robot else SIGNALS.find(action)
	var voice=voices[action]
	if voice.playing and (robot or action in ["step","link","warn","fire","fall"]): return
	voice.stream=banks[wave][id]
	voice.volume_db=-20 if robot else GAINS[id]
	voice.play()
	if action in ["arrival","warn","phase","break","fall"]:
		accent=0.31 if action=="warn" else 0.52

func attach(node):
	if host!=null: return
	host=node
	name="ShiftMusic"
	process_mode=Node.PROCESS_MODE_ALWAYS
	node.add_child(self)
	muted=host.mute
	for wave in range(0,41,5): _load_bank(wave)
	for action in SIGNALS+ROBOTS:
		var voice=AudioStreamPlayer.new()
		voices[action]=voice
		add_child(voice)
	for key in TITLES:
		var path="res://audio/%s.ogg"%key
		var stream: AudioStreamOggVorbis
		if ResourceLoader.exists(path):
			stream=load(path)
		if stream==null and FileAccess.file_exists(path):
			stream=AudioStreamOggVorbis.load_from_file(path)
		if stream==null or stream.get_length()<=0:
			push_warning("Не найдена дорожка %s"%key)
			continue
		stream.loop=true
		stream.loop_offset=0.0
		tracks[key]=stream
		var p=AudioStreamPlayer.new()
		p.name=key
		p.stream=stream
		p.volume_db=-80.0
		add_child(p)
		players[key]=p
		weights[key]=0.0

func track_length(key):
	return tracks[key].get_length() if tracks.has(key) else 0.0

func play(key):
	if key==current or not players.has(key): return
	previous=current
	var phase=false
	for group in PHASES.values():
		if previous in group and key in group: phase=true
	if phase: cue("phase")
	if key=="run" and previous!="": cue("fall")
	_transition(key,PHASE_FADE if phase else FADE)
	_start_current()

func _start_current():
	if current=="" or host.test_mode or muted or paused: return
	var p=players[current]
	if p.playing: return
	var start=resume_run if current=="run" else 0.0
	if duration==PHASE_FADE and players.has(previous) and players[previous].playing:
		start=fmod(players[previous].get_playback_position(),track_length(current))
	p.volume_db=-80
	p.play(start)

func stop():
	resume_run=0.0
	for voice in voices.values(): voice.stop()
	accent=0
	accent_gain=1
	if current!="": _transition("",0.65)
	# Даже если игра была на паузе, не оставляем замороженные дорожки.
	if paused or muted: _silence()

func _transition(key,seconds):
	current=key
	from_weights=weights.duplicate()
	elapsed=0.0
	duration=seconds

func _silence():
	for key in players:
		players[key].stop()
		weights[key]=0.0
	from_weights.clear()

func set_context(hard_pause,quiet,off):
	if paused==hard_pause and muted==off and duck_target==(DUCK if quiet else 1.0): return
	var hold=hard_pause or off
	for voice in voices.values():
		if off: voice.stop()
		voice.stream_paused=hard_pause and not off
	paused=hard_pause
	muted=off
	var goal=DUCK if quiet else 1.0
	if goal!=duck_target:
		duck_start=duck_gain
		duck_target=goal
		duck_time=0.0
		duck_duration=0.38 if quiet else 0.60
	for key in players:
		var p=players[key]
		if p.stream_paused!=hold:
			p.stream_paused=hold
	if muted and current=="": _silence()
	if not hold: _start_current()

func _process(delta):
	if muted or (paused and current!=""): return
	if from_weights.is_empty() and duck_gain==duck_target and accent<=0 and accent_gain==1: return
	accent=maxf(0,accent-delta)
	accent_gain=move_toward(accent_gain,0.74 if accent>0 else 1.0,delta*(6.0 if accent>0 else 1.0))
	duck_time=minf(duck_time+delta,duck_duration)
	duck_gain=lerpf(duck_start,duck_target,smoothstep(0.0,duck_duration,duck_time))
	elapsed=minf(duration,elapsed+delta)
	var t=smoothstep(0.0,duration,elapsed)
	for key in players:
		var p=players[key]
		if not from_weights.is_empty():
			# Интерполируем мощность. При частой смене цели стартуем с текущего микса.
			weights[key]=lerpf(from_weights[key],float(key==current),t)
		var gain=sqrt(maxf(0,weights[key]))*duck_gain*accent_gain
		p.volume_db=maxf(-80,BASE_DB+linear_to_db(maxf(gain,0.00001)))
		if t>=1 and key!=current and p.playing:
			if key=="run" and current!="":
				resume_run=fmod(p.get_playback_position(),track_length(key))
			p.stop()
	if t>=1: from_weights.clear()
