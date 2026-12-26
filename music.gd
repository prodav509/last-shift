extends RefCounted

## Шесть оригинальных петель, синтезированных только для «Последней смены».
## Файлы — канонический WAV PCM16 mono 22050 Гц: 44-байтный заголовок и данные.
const SAMPLE_RATE=22050
const VOLUME_DB=-8.0
const TRACK_PATHS={
	"run":"res://audio/run_shift.wav",
	"boss5":"res://audio/boss_warden.wav",
	"boss10":"res://audio/boss_ram.wav",
	"boss15":"res://audio/boss_summoner.wav",
	"boss20":"res://audio/boss_core.wav",
	"core_overload":"res://audio/boss_core_overload.wav",
}
const TITLES={
	"run":"Смена идёт",
	"boss5":"Надзиратель · Марш надзора",
	"boss10":"Таран · Три полосы",
	"boss15":"Призыватель · Ритуал",
	"boss20":"Ядро склада · Сердце склада",
	"core_overload":"Ядро склада · Перегрузка",
}
var player: AudioStreamPlayer
var owner_node
var tracks={}
var current=""

func _load_track(path):
	var bytes=FileAccess.get_file_as_bytes(path)
	if bytes.size()<=44: return null
	var stream=AudioStreamWAV.new()
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	stream.mix_rate=SAMPLE_RATE
	stream.stereo=false
	stream.data=bytes.slice(44)
	stream.loop_mode=AudioStreamWAV.LOOP_FORWARD
	stream.loop_begin=0
	stream.loop_end=(bytes.size()-44)/2
	return stream

func attach(node):
	owner_node=node
	for key in TRACK_PATHS: tracks[key]=_load_track(TRACK_PATHS[key])
	player=AudioStreamPlayer.new()
	player.name="Music"
	player.volume_db=VOLUME_DB
	player.stream=null
	node.add_child(player)

func play(key):
	if not TRACK_PATHS.has(key): return
	current=key
	if player==null: return
	if player.playing and player.stream==tracks.get(key): return
	player.stop()
	player.stream=tracks.get(key)
	player.volume_db=-80.0 if owner_node!=null and owner_node.mute else VOLUME_DB
	player.stream_paused=false
	if owner_node==null or not owner_node.test_mode:
		if tracks.get(key)!=null: player.play()

func stop():
	current=""
	if player!=null: player.stop()

func set_paused(paused,muted=false):
	if player==null: return
	player.volume_db=-80.0 if muted else VOLUME_DB
	player.stream_paused=paused or muted

func track_length(key):
	var stream=tracks.get(key)
	if stream==null: return 0.0
	return stream.data.size()/2.0/SAMPLE_RATE
