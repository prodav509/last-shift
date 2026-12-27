extends RefCounted

# Области исходных листов. Последнее число задаёт ширину в мире.
const SHEETS=[
	preload("res://art/bosses/LastShift_05_Nadziratel_and_Guards.png"),
	preload("res://art/bosses/LastShift_Taran_Pixel.png"),
	preload("res://art/bosses/LastShift_Summoner_Final.png"),
	preload("res://art/bosses/LastShift_20_Core_and_Guards.png")]
const PARTS={
	5:[0,120,36,725,708,96],"bare":[0,1028,40,555,706,73],
	"jailer":[0,330,789,490,475,56],"scout":[0,975,789,376,477,43],
	10:[1,19,4,997,716,116],"bulwark":[1,1030,251,691,455,71],"drone":[1,1713,248,440,442,49],
	15:[2,5,4,883,826,107],"binder":[2,900,302,423,425,57],"ghost":[2,1370,295,512,459,60],
	20:[3,243,58,650,634,105],"open":[3,1110,24,913,732,131],
	"healer":[3,462,852,337,356,54],"protector":[3,873,791,503,456,66],"amplifier":[3,1445,816,396,432,55]}
var tiles={}
var debris=[]
var voices={}
var last_sound={}

func setup(g):
	for i in SHEETS.size():
		var sheet=SHEETS[i].get_image()
		if sheet.is_compressed(): sheet.decompress()
		for key in PARTS:
			var r=PARTS[key]
			if r[0]!=i: continue
			var img=sheet.get_region(Rect2i(r[1],r[2],r[3],r[4]))
			img.fix_alpha_edges()
			img.resize(r[5]*2,roundi(2.0*r[5]*r[4]/r[3]),Image.INTERPOLATE_LANCZOS)
			tiles[key]=ImageTexture.create_from_image(img)
	for action in ["arrival","step","fire","break","fall","link"]:
		var player=AudioStreamPlayer.new()
		g.add_child(player)
		voices[action]=player

func cue(g,action):
	if g.mute or g.test_mode or not g.wave in g.BOSS_WAVES: return
	var v=voices[action]
	if action in ["step","link"] and v.playing: return
	var id=str(g.wave)+action
	if not last_sound.has(id): last_sound[id]=synthesize(g.wave,action)
	v.stream=last_sound[id]
	v.volume_db=-22 if action in ["step","link"] else -14
	v.play()

func synthesize(w,action):
	var clip=AudioStreamWAV.new()
	clip.mix_rate=22050
	clip.format=AudioStreamWAV.FORMAT_16_BITS
	var length={"arrival":1.28,"break":0.76,"fall":1.05,"step":0.29,"fire":0.48,"link":0.34}[action]
	var n=roundi(length*clip.mix_rate)
	var data=PackedByteArray()
	data.resize(n*2)
	var rng=RandomNumberGenerator.new()
	rng.seed=w
	var low=0.0
	for i in n:
		var u=float(i)/n
		var t=u*length
		var freq={5:63,10:93,15:176,20:83}[w]
		var phase=TAU*freq*t*(1.0+0.38*(1-u))*(1.8 if action=="link" else 1.0)
		var noise=rng.randf_range(-1,1)
		low+=0.12*(noise-low)
		var x=0.0
		match w:
			5: x=tanh(1.7*sin(phase+low*1.6)+sin(phase*1.52))*(0.68+0.23*sin(t*92))
			10: x=0.52*sin(phase)+0.26*sin(phase*3.48)+low*0.8+noise*0.22*sin(73*t)
			15: x=0.43*sin(phase+sin(phase*1.03)*2.1)+low*sin(t*24)+0.19*sin(phase*1.51)
			20: x=0.5*sin(phase)+0.26*sin(phase*2.03)+0.22*noise*pow(sin(t*39),12)
		if action=="break": x=0.36*sin(phase*4.25)+0.2*sin(phase*7.1)+noise*(0.37+0.31*sin(55*t))+low
		if action in ["step","fall","break"]: x=x*0.58+0.62*sin(TAU*t*(102-51*u))*exp(-7*u)
		if action=="fire": x=0.75*x+0.35*sin(phase*(3.3-u))
		data.encode_s16(i*2,roundi(25700*tanh(x)*smoothstep(0,0.008,t)*pow(1-u,1.65)))
	clip.data=data
	return clip

func key_for(g,m):
	if m.has("role"): return m.role
	if g.wave==5 and m.get("shed",false): return "bare"
	if g.wave==20 and m.phase==2: return "open"
	return g.wave

func advance(g,m,dt,previous):
	var distance=m.p.distance_to(previous)
	var old=m.get("stride",0.0)
	var heavy=g.wave==10
	var speed=minf(distance/maxf(dt,0.001),135)
	var travel=m.p-previous
	if distance>0.01: m.travel=m.get("travel",Vector2.ZERO).lerp(travel.normalized(),1-exp(-12*dt))
	m.stride=old+speed*dt*(0.076 if heavy else 0.105)
	var wind=clampf(1-m.cd/maxf(0.01,m.get("windup",0.95)),0,1) if m.attack!="" else 0.0
	m.pose=lerpf(m.get("pose",0),smoothstep(0,0.85,wind),1-exp(-14*dt))
	m.breath=m.get("breath",0.0)+dt*(2.4 if heavy else 3.1)
	m.walk=move_toward(m.get("walk",0.0),1.0 if distance>0.01 else 0.0,dt*8)
	m.recoil=maxf(0,m.get("recoil",0)-dt)
	if m.kind==3 and g.wave<=10 and int(old/PI)!=int(m.stride/PI): cue(g,"step")
	var aim=m.aim if m.attack!="" and m.aim!=m.p else g.pos
	var d=aim-m.p
	if d.length()>1:
		var face=Vector2(signf(d.x),0) if absf(d.x)>absf(d.y) else Vector2(0,signf(d.y))
		m.look=m.get("look",Vector2.ZERO).move_toward(face,dt*7)

func scatter(g,m,plates=false):
	var key=key_for(g,m)
	if not tiles.has(key): return
	debris.append({"tex":tiles[key],"p":m.p,"age":0.0,"plates":plates,"color":Color("ffb336") if g.wave<=10 else Color("da78ff")})
	cue(g,"break" if plates else "fall")

func tick(dt):
	for i in range(debris.size()-1,-1,-1):
		debris[i].age+=dt
		if debris[i].age>=0.86: debris.remove_at(i)

func fragments(g):
	for d in debris:
		var u=smoothstep(0,0.86,d.age)
		var size=d.tex.get_size()/4
		for i in 16:
			var cell=Vector2(i%4,floori(i/4.0))
			var axis=cell-Vector2(1.5,1.5)
			if d.plates and absf(axis.x)<1 and absf(axis.y)>1: continue
			var p=d.p+axis*size*0.5+axis.normalized()*(42+i%5*9)*(2-u)*u+Vector2(0,130*u*u-82*u)
			g.draw_texture_rect_region(d.tex,Rect2(p-size*0.25*(1-u),size*0.5*(1-u)),Rect2(cell*size,size),Color(1,1,1,1-u))
			g.draw_line(p,p+axis*5,Color(d.color,1-u),2)
		g.draw_arc(d.p,15+82*u,0,TAU,32,Color(d.color,1-u),3)
		if u<0.24: g.draw_circle(d.p,43,Color(1,0.94,0.72,0.68-u*2.8))

func portrait(g,alpha):
	var tex=tiles[g.wave]
	var size=tex.get_size()*minf(92.0/tex.get_height(),114.0/tex.get_width())
	g.draw_texture_rect(tex,Rect2(-size/2,size),false,Color(1,1,1,alpha))

# Общие вершины на стыках конечностей и корпуса исключают щели.
func draw(g,m,arrival=false):
	var key=key_for(g,m)
	var tex=tiles[key]
	var size=tex.get_size()*0.5
	var t=g.anim_time+m.get("ai_phase",0)
	var flying=key not in [5,10,"bare","jailer","scout","bulwark"]
	var step=sin(m.get("stride",0))*m.get("walk",0)
	var wind=m.get("pose",0.0)
	var cast=wind+maxf(0,m.get("channel",0))
	var kick=m.get("recoil",0)/0.22
	var look=m.get("look",Vector2.DOWN)
	var center=m.p
	var fade=1.0-smoothstep(0,0.5,m.get("birth",0))
	var flash=clampf(m.flash/0.09,0,1)
	var tint=Color(1+flash,1+flash,1+flash,fade)
	if not arrival and g.is_chilled(m): tint=tint.lerp(Color(g.ICE_TINT,fade),0.32)
	if not arrival:
		g.draw_line(center+size*Vector2(-0.25,0.43),center+size*Vector2(0.25,0.43),Color(0,0,0,0.37*fade),size.x*0.19,true)
	var pulse=m.get("breath",t*2.6)
	var rise=step*step*(1.6 if key in [10,"bulwark"] else 2.2)
	center.y+=sin(pulse)*3-3-wind*2 if flying else -rise
	center.y-=(1-fade)*(16 if flying else 8)
	if fade<1: g.draw_arc(center,12+size.x*fade*0.45,0,TAU,32,Color(g.squad.TINT.get(key,"ffbc32"),sin(PI*fade)),2)
	center-=look*flash*1.8
	size*=0.76+0.24*fade
	var core=key in [20,"open"]
	var transition=m.get("transition",0)/maxf(0.01,m.get("transition_length",1))
	transition=smoothstep(0,1,transition)
	if transition>0:
		var closed=tiles[20]
		g.draw_texture_rect(closed,Rect2(center-closed.get_size()/4,closed.get_size()/2),false,Color(1,1,1,transition))
		tint.a=1-transition
		size.x*=1-0.28*transition
		g.radial_marks(center,56+25*sin(transition*PI),14,t*2,Color("d25fff",transition),26)
	var points=[]
	var uv=[]
	const N=8
	for y in N+1:
		for x in N+1:
			var coord=Vector2(x,y)/N
			var q=coord*2-Vector2.ONE
			var side=smoothstep(0.3,0.85,absf(q.x))
			var foot=smoothstep(0.32,0.94,q.y)
			var delta=Vector2.ZERO
			if core:
				var lens=maxf(0,1-q.length()*1.45)
				delta=look*(lens*9+side*2)
				delta+=q*(sin(t*5)*1.1+cast*3-kick*3)
				delta.x+=q.x*side*(look.x*q.x*4+transition*6)
				delta.y+=q.y*absf(q.y)*look.y*q.y*4
			elif flying:
				delta.x=foot*sin(t*4+q.y*3)*3+q.x*cast*4
				delta.y=side*(sin(t*4+q.x)*2.1-9*cast+5*kick)
				if m.get("role")=="drone": delta+=look*(cast*4-kick*6)
			else:
				var piston=key in [10,"bulwark"]
				var arm=side*smoothstep(-0.5,0.42,q.y)
				if key in ["bulwark"]: arm=0
				var leg=foot*(1-arm)
				var stride=step*signf(q.x)
				var lift=pow(maxf(0,stride),2)
				var swing=cos(m.get("stride",0))*m.get("walk",0)*signf(q.x)
				delta+=leg*(m.get("travel",Vector2.ZERO)*swing*4+Vector2(0,rise-lift*(4 if piston else 6)))
				delta+=arm*Vector2(q.x*wind*3-swing*2,stride*3-(7 if piston else 10)*wind+5*kick)
				delta+=(1-foot)*(look*(kick*4-wind*2)+Vector2(step*1.1,sin(pulse)*0.85+wind*2))
			points.append(center+size*q*0.5+delta)
			uv.append(coord)
	var colors=PackedColorArray([tint])
	for y in N:
		for x in N:
			var a=y*(N+1)+x
			var b=a+N+1
			g.draw_polygon(PackedVector2Array([points[a],points[a+1],points[b+1],points[b]]),colors,PackedVector2Array([uv[a],uv[a+1],uv[b+1],uv[b]]),tex)
	if core:
		var p=center+look*9
		g.glow(p,17+cast*10+sin(t*7)*2,Color("c12aff"))
		g.draw_circle(p,3+cast*3,Color("fff0ff"))
		if transition>0: g.draw_circle(center,62,Color(1,0.71,1,0.66*sin(transition*PI)))
	elif g.wave==15 and m.kind==3:
		for side in [-1,1]:
			var p=center+Vector2(24*side,22-8*cast)
			g.draw_arc(p,7+2*sin(t*6)+cast*4,t*5,t*5+4,16,Color("f599ff"),1.5)
	elif cast>0:
		g.draw_arc(center,size.x*0.54,-PI/2,-PI/2+TAU*minf(1,cast),32,Color(g.squad.TINT.get(key,"ffbc32"),0.84),2)
