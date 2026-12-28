extends RefCounted

const HEROES=preload("res://art/shift/LastShift_Heroes_Final_096.png")
const MOBS=preload("res://art/shift/LastShift_Mobs_Normal_Elite_096.png")
const SPIRITS=preload("res://art/shift/LastShift_Spirits_Aligned_096.png")
const FLOOR=preload("res://art/shift/LastShift_Warehouse_096.png")
var heroes=[]
var robots=[]
var spirits=[]
var lamp
var terminal_art=preload("res://terminal_art.gd").new()
var grid_uv=PackedVector2Array()
var grid_indices=PackedInt32Array()
var small_icons={}

func portrait(g,alpha):
	terminal_art.portrait(g,alpha)

func terminal(g,m):
	terminal_art.draw(g,m)

func mesh(g,points,tint,tex):
	RenderingServer.canvas_item_add_triangle_array(g.get_canvas_item(),grid_indices,points,PackedColorArray([tint]),grid_uv,PackedInt32Array(),PackedFloat32Array(),tex.get_rid())

func setup_grid():
	for y in 9:
		for x in 9:
			grid_uv.append(Vector2(x,y)/8)
			if not (x<8 and y<8): continue
			var a=y*9+x
			grid_indices.append_array(PackedInt32Array([a,a+1,a+10,a,a+10,a+9]))


func tile(sheet,region,width):
	var img=sheet.get_region(region)
	img=img.get_region(img.get_used_rect())
	img.fix_alpha_edges()
	img.resize(width,roundi(width*float(img.get_height())/img.get_width()),Image.INTERPOLATE_LANCZOS)
	return ImageTexture.create_from_image(img)

func setup():
	setup_grid()
	terminal_art.setup(self)
	var sheet=HEROES.get_image()
	for i in 3: heroes.append(tile(sheet,Rect2i(i*1112,0,1112,1390),176))
	sheet=MOBS.get_image()
	var regions=[Rect2i(164,268,224,210),Rect2i(587,299,238,140),Rect2i(1019,244,311,252),Rect2i(1454,189,692,386),
		Rect2i(154,1021,232,218),Rect2i(574,1053,250,146),Rect2i(1014,992,319,265),Rect2i(1449,941,707,393)]
	for i in 8: robots.append(tile(sheet,regions[i],[72,60,92,144][i%4]))
	sheet=SPIRITS.get_image()
	var cuts=[0,400,810,1230,1650,2172]
	for i in 5: spirits.append(tile(sheet,Rect2i(cuts[i],0,cuts[i+1]-cuts[i],724),108))
	lamp=GradientTexture2D.new()
	lamp.width=256
	lamp.height=256
	lamp.fill=GradientTexture2D.FILL_RADIAL
	lamp.fill_from=Vector2(0.5,0.5)
	lamp.fill_to=Vector2(1,0.5)
	lamp.gradient=Gradient.new()
	lamp.gradient.offsets=PackedFloat32Array([0,0.38,1])
	lamp.gradient.colors=PackedColorArray([Color.WHITE,Color(1,1,1,0.4),Color(1,1,1,0)])

func light(g,p,r,c):
	g.draw_texture_rect(lamp,Rect2(p-Vector2.ONE*r,Vector2.ONE*2*r),false,c)

func warehouse(g):
	var power=g.spirit_light if g.accident_dark() or g.spirits_down==5 else 1.0
	var tint=Color("85899f").lerp(Color("e5e8f1"),power)
	g.draw_texture_rect(FLOOR,Rect2(-37,-96,1514,928),false,tint)
	g.draw_texture_rect_region(FLOOR,Rect2(-37,832,1514,8),Rect2(0,934,1672,7),tint)
	var door=Rect2(620,-24,196,83)
	if g.build.gate>0:
		var u=smoothstep(0,1,g.build.gate)
		g.draw_rect(door,Color("060d15"))
		for i in 5:
			g.rect(638+36*i,48,20,3,Color("51d8cb"))
		var h=83*(1-u)
		if h>0.5: g.draw_texture_rect_region(FLOOR,Rect2(620,-24,196,h),Rect2(726,158-h/0.986,216,h/0.986),tint)
		light(g,Vector2(720,55),86,Color(g.CYAN,0.23*u))
	var led=g.CYAN if g.build.keycard else g.GOLD
	g.rect(851,15,32,48,g.DARK)
	g.rect(853,17,28,40,Color("374254"))
	g.rect(856,22,22,14,led.darkened(0.37))
	g.rect(859,25,9,7,led)
	g.rect(857,43,20,5,g.DARK)
	if fmod(g.clock,8)>0.12: g.rect(858,44,18,2,led)
	for p in [Vector2(720,54),Vector2(275,65),Vector2(1178,65),Vector2(38,163),Vector2(1408,163),Vector2(38,540),Vector2(1408,540),Vector2(277,736),Vector2(717,736),Vector2(1170,736)]:
		var c=Color("ff4926").lerp(Color("ffc25b"),power)
		c.a=0.115-0.032*pow(maxf(0,cos(g.clock*0.67+p.x*0.07)),260)+(1-power)*(0.12+0.07*sin(g.clock*2.7))
		light(g,p,117,c)

func slice(g,tex,origin,size,x,y,w,h,offset,tint,stretch=Vector2.ONE):
	var uv=Vector2(x,y)
	var span=Vector2(w,h)
	var a=origin+uv*size+offset
	var b=origin+(uv+span*stretch)*size+offset
	g.draw_texture_rect_region(tex,Rect2(a,b-a),Rect2(uv*tex.get_size(),span*tex.get_size()),tint)

func bob(g):
	var run=smoothstep(190,350,g.player_vel.length())
	var cycle=sin(g.walk_phase)
	return Vector2(0,0.44*sin(g.anim_time*2.7)-cycle*cycle*g.gait*(1.55+0.9*run))

func sleeves(g,p,grip,ang,id):
	# The sleeves share an anchor with each glove in the weapon's local frame.
	var side=signf((grip-p).x)
	var arm=p+bob(g)+Vector2(9*side,6)
	var elbow=arm.lerp(grip,0.45)+Vector2(1.7*side,2)
	g.draw_line(arm,elbow,g.DARK,6)
	g.draw_line(elbow,grip,g.DARK,5)
	g.draw_line(arm,elbow,g.HERO_COAT[g.hero],4)
	g.draw_line(elbow,grip,Color("415368"),3)
	if id!=0:
		var support=grip+Vector2.RIGHT.rotated(ang)*10.08
		g.draw_line(grip,support,g.DARK,4)
		g.draw_line(grip,support,Color("405269"),2)

func glove(g,point):
	g.draw_rect(Rect2(point-Vector2(7,4),Vector2(14,12)),g.DARK)
	g.draw_rect(Rect2(point-Vector2(5,2),Vector2(10,8)),Color("485870"))
	g.draw_rect(Rect2(point-Vector2(4,2),Vector2(7,3)),Color("9fb1c6"))

func orbit_speed(rate):
	return 5*minf(2,rate)+4*tanh(maxf(0,rate-2)*0.4)

func saw_trail(g,angle,rate):
	var radius=g.saw_radius()
	var arc=orbit_speed(rate)*0.058
	for j in 6:
		g.draw_arc(g.pos,radius,angle-arc*(j+1)/6,angle-arc*j/6,4,Color("8fd7f2",(6-j)*0.045),1.6,true)
	var intensity=smoothstep(1.5,4,rate)
	if intensity<0.01: return
	for j in 3:
		var a=angle-(j+1)*arc*0.34
		var point=g.pos+Vector2.RIGHT.rotated(a)*radius
		var rim=PackedVector2Array()
		for tooth in 10:
			var dir=Vector2.RIGHT.rotated(a*1.2+tooth*TAU/10)
			rim.append(point+dir*9)
			rim.append(point+dir.rotated(0.39)*14)
		g.draw_colored_polygon(rim,Color("b1dcf8",intensity*(3-j)*0.065))

func worker(g,p,_s):
	var menu=g.mode=="menu"
	var tex=heroes[g.hero]
	var h=153.0 if menu else 43.0
	var size=Vector2(h*0.74,h)
	var t=g.clock if menu else g.anim_time
	var look=Vector2.DOWN if menu else g.upper_facing
	var step=0 if menu else sin(g.walk_phase)*g.gait
	var pain=0.0 if menu else sin(PI*g.hurt_anim/0.28)
	var c=Color.WHITE.lerp(Color(1.7,0.47,0.48),pain)
	var breath=sin(t*2.35+0.3*g.hero)
	var bounce=Vector2(0,breath*2.8) if menu else bob(g)
	var origin=p-size/2
	var boots=not menu and "boots" in g.boss_trophies
	var speed=g.player_vel.length()
	var running=smoothstep(185,350,speed)
	var stride=g.player_vel.normalized()*(1.5+running*1.65)
	if boots: g.draw_boot_trail()
	for i in 2:
		var side=i*2-1
		var lift=maxf(0,step*side)
		var foot=Vector2.ZERO if menu else stride*cos(g.walk_phase)*g.gait*side-Vector2(0,lift*(2.45+1.6*running))
		if not menu:
			g.draw_line(p+bounce+Vector2(side*5,9),p+Vector2(side*6,15)+foot,g.DARK,6.0)
		slice(g,tex,origin,size,i*0.5,0.764,0.5,0.236,foot,c)
		if boots:
			var q=p+Vector2(side*6.4,17)+foot
			g.equipment_pixels(q,1,[".0222220.","034222430","025111520","015555510",".0000000."],g.CYAN,1)
			if g.kit.boots>0: g.draw_line(q+Vector2(0,2),q+Vector2(-g.player_vel.x*0.03,7+2*sin(t*26)),g.CYAN,2)
	slice(g,tex,origin,size,0.29,0.468,0.42,0.319,bounce,c,Vector2(1,1-bounce.y/(h*0.319)))
	for i in 2:
		var side=i*2-1
		var arm=bounce+Vector2(0,side*step*1.55)
		if menu: g.draw_line(p+bounce+Vector2(side*17,20),p+bounce+Vector2(side*31,20),g.DARK,24)
		if menu: arm+=Vector2(side*(1.25-breath),0.85*sin(t*2.35+i))
		elif side==g.shoulder:
			arm+=g.gun_dir*(0.8-1.6*sin(PI*g.attack_kick/g.kick_length))
		else:
			arm-=stride*cos(g.walk_phase)*g.gait*side*0.64
		slice(g,tex,origin,size,i*0.71,0.468,0.29,0.318,arm,c)
	var head=bounce+Vector2(look.x*h*0.027,0)
	if menu: head+=Vector2(1.6*sin(t*1.15),0.72*sin(t*2.35-0.8))
	if look.x>0:
		g.draw_texture_rect_region(tex,Rect2(origin+head,Vector2(-size.x,size.y*0.49)),Rect2(Vector2.ZERO,tex.get_size()*Vector2(1,0.49)),c)
	else: slice(g,tex,origin,size,0,0,1,0.49,head,c)
	if menu: return
	if look.y<0:
		g.equipment_pixels(p+head+Vector2(0,-5),1,["0000000000000000000","0222222222222222220","0111111111111111110","0112222222222222110",".01222155555122210.","..011111111111110..","...0000000000000..."],g.HERO_COAT[g.hero],1)
	elif look==Vector2.DOWN:
		g.equipment_pixels(p+head+Vector2(0,-6),1,["00000000000000000","06555555555555560","06557775555555560","06555555555555560","00000000000000000"],g.CYAN,1)
	var chest=p+bounce+Vector2(look.x,5)
	if g.vest_owned: g.draw_vest_model(chest,1.14)
	if "plate" in g.boss_trophies:
		var layered=g.vest_owned or g.rewards.body
		if layered:
			g.equipment_pixels(chest+Vector2(-look.x,3),1,["03444444430","02522222520",".022333220.","..0000000.."],g.CYAN,1)
		else: g.equipment_pixels(chest,1.05,["..0000000..",".034444430.","03255555230","02233333220","01221112210",".022555220.","..0111110..","...00000..."],g.CYAN,1)

func enemy(g,m):
	var spirit=m.kind==5
	var elite=m.get("elite",false)
	var i=m.energy_type if spirit else mini(m.kind,3)
	var tex=spirits[i] if spirit else robots[i+(4 if elite else 0)]
	var width=[43,44,46,46,56][i] if spirit else [27,24,37,77][i]*(1.1 if elite else 1.0)
	var age=smoothstep(0,0.3,m.get("spawn_age",0.3))
	var size=tex.get_size()*width/tex.get_width()*(0.76+0.24*age)
	var t=g.anim_time+m.get("ai_phase",0)
	var hit=clampf(m.flash/0.09,0,1)
	var c=Color(1+hit,1+hit,1+hit,0.45+age*0.55)
	if g.is_chilled(m): c=c.lerp(g.ICE_TINT,0.25)
	var p=m.p
	var v=m.get("frame_vel",Vector2.ZERO)
	var step=sin(t*(7 if i==3 else 13))*minf(1,v.length()/60)
	g.draw_texture_rect(lamp,Rect2(p+Vector2(-width*0.54,size.y*0.29),Vector2(width*1.08,width*0.35)),false,Color(0,0,0,0.73))
	p.y-=10*(1-age)
	if age<1: g.draw_arc(m.p,width*(0.75-age*0.36),0,TAU,12,Color(g.GOLD,1-age),1)
	if spirit:
		var charge=m.get("energy_release",0)>0
		p.y+=sin(t*3)*3-4
		light(g,p,width*0.9,Color(g.ENERGY_COLORS[i],0.47 if charge else 0.21))
		for j in 3:
			var sway=sin(t*(3+i)+j*2)*(1.2 if j!=1 else 0.3)
			slice(g,tex,p-size/2,size,j/3.0,0,1.0/3,1,Vector2(0,sway),c)
		if charge: g.draw_arc(p,width*0.56,t*6,t*6+5,28,g.ENERGY_COLORS[i],2)
	elif i==1:
		p.y+=2*sin(6*t)-3
		var flap=-4 if m.get("hover",0)>0 else sin(t*23)*2.5
		for j in 3: slice(g,tex,p-size/2,size,j/3.0,0,1.0/3,1,Vector2(0,0 if j==1 else flap),c)
	else:
		var top=p-size/2
		var charge=clampf(1-m.cd/0.75,0,1) if i==2 or m.get("batk","")!="" else 0
		var split=0.8 if i!=3 else 0.77
		var arms=0.24 if i==3 else 0.2
		for side in [-1,1]:
			var x=0 if side<0 else 0.5
			slice(g,tex,top,size,x,split,0.5,1-split,Vector2(0,minf(step*side,0)*3),c)
			slice(g,tex,top,size,0 if side<0 else 1-arms,0,arms,split+0.055,Vector2(0,-absf(step)*0.8+side*step-2.25*charge),c)
		slice(g,tex,top,size,arms,0,1-2*arms,split+0.03,Vector2(0,-absf(step)*1.25-hit),c)
	if elite: crown(g,p,size)

func crown(g,p,size):
	var mark=p-Vector2(0,size.y*0.5+8)
	mark.y=maxf(mark.y,g.cam.y+63)
	g.equipment_pixels(mark,1.55,[".0...0...0.","070.070.070","05507570550","06555555560",".055575550.",".066666660.",".077777770.",".000000000."],g.GOLD,1)

# Two samples per pixel give metal edges and luminous cores the same scale as the SVG insignia.
func icon(g,id,p,size,fade):
	if not small_icons.has(id):
		var rows=g.kit.ART[id] if id<13 else (g.build.ART[id-13] if id<17 else g.loadout.ART[id-17])
		var side=maxi(rows.size(),rows[0].length())*2+4
		var art=Image.create(side,side,false,Image.FORMAT_RGBA8)
		var primary=g.ITEM_COLORS[id]
		var palette=[g.DARK,Color("19324a"),Color("4a6f90"),Color("a0bbcf"),Color("eefaff"),primary,primary.darkened(0.44),Color("fffad8")]
		for y in rows.size():
			for x in rows[y].length():
				var digit=rows[y][x]
				if digit==".": continue
				var tint=palette[int(digit)]
				var at=Vector2i(side/2-rows[0].length()+x*2,side/2-rows.size()+y*2)
				var amount=0.16-0.09*y/rows.size()
				art.fill_rect(Rect2i(at,Vector2i(2,2)),tint)
				art.set_pixelv(at,tint.lightened(amount))
				art.set_pixelv(at+Vector2i(0,1),tint.darkened(0.08))
				art.set_pixelv(at+Vector2i(1,1),tint.darkened(0.16))
		var ink=art.duplicate()
		for y in range(1,side-1):
			for x in range(1,side-1):
				if art.get_pixel(x,y).a>0: continue
				for d in [Vector2i.LEFT,Vector2i.RIGHT,Vector2i.UP,Vector2i.DOWN]:
					if art.get_pixelv(Vector2i(x,y)+d).a>0:
						ink.set_pixel(x,y,Color("061324"))
						break
		small_icons[id]=ImageTexture.create_from_image(ink)
	var rect=Rect2((p-Vector2.ONE*size*0.5).round(),Vector2.ONE*size)
	g.draw_texture_rect(small_icons[id],rect,false,Color(1,1,1,fade))
