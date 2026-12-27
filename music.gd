extends Node

## Самостоятельный контроллер. Никаких изменений шины Master или звуков боя.
const TITLES={
	"run":"Ночная погрузка",
	"boss5":"Надзиратель · Пресс",
	"boss10":"Таран · Полоса разгона",
	"boss15":"Призыватель · Контур",
	"boss20":"Ядро · Давление",
	"core_overload":"Ядро · Срыв защиты",
}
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

func attach(node):
	if host!=null: return
	host=node
	name="ShiftMusic"
	process_mode=Node.PROCESS_MODE_ALWAYS
	node.add_child(self)
	muted=host.mute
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
	var old=current
	var phase=old=="boss20" and key=="core_overload"
	_transition(key,PHASE_FADE if phase else FADE)
	_start_current()

func _start_current():
	if current=="" or host.test_mode or muted or paused: return
	var p=players[current]
	if p.playing: return
	var start=resume_run if current=="run" else 0.0
	if current=="core_overload" and players.has("boss20") and players.boss20.playing:
		start=fmod(players.boss20.get_playback_position(),track_length(current))
	p.volume_db=-80
	p.play(start)

func stop():
	resume_run=0.0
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
	if from_weights.is_empty() and duck_gain==duck_target: return
	duck_time=minf(duck_time+delta,duck_duration)
	duck_gain=lerpf(duck_start,duck_target,smoothstep(0.0,duck_duration,duck_time))
	elapsed=minf(duration,elapsed+delta)
	var t=smoothstep(0.0,duration,elapsed)
	for key in players:
		var p=players[key]
		if not from_weights.is_empty():
			# Интерполируем мощность. При частой смене цели стартуем с текущего микса.
			weights[key]=lerpf(from_weights[key],float(key==current),t)
		var gain=sqrt(maxf(0,weights[key]))*duck_gain
		p.volume_db=maxf(-80,BASE_DB+linear_to_db(maxf(gain,0.00001)))
		if t>=1 and key!=current and p.playing:
			if key=="run" and current!="":
				resume_run=fmod(p.get_playback_position(),track_length(key))
			p.stop()
	if t>=1: from_weights.clear()
