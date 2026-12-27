extends RefCounted

# Одно полотно для мастерской, слотов и оружия в руке.
const GRIPS=[Vector2(36,33),Vector2(32,34),Vector2(36,35),Vector2(31,33),Vector2(32,34)]
const INK=Color("050f1b")
const DARK=Color("102437")
const NAVY=Color("1c354c")
const BLUE=Color("294761")
const MID=Color("47657f")
const STEEL=Color("6b87a1")
const LIGHT=Color("9fb6cb")
const ICE=Color("cedeea")
const MINT=Color("50ffea")
const GLASS=Color("19808c")
const RED=Color("ff7069")
var canvas:Image
var cache={}

func r(x,y,w,h,color):
	canvas.fill_rect(Rect2i(x,y,w,h),color)

# Ступенчатая фаска с независимым наклоном краёв.
func facet(y,h,left,right,dx,dx2,color):
	for i in h:
		var t=float(i)/maxi(1,h-1)
		var x=left+roundi(dx*t)
		r(x,y+i,right+roundi(dx2*t)-x+1,1,color)

func glow(x,y,w,h,c):
	for i in range(3,0,-1):
		for a in range(x-i,x+w+i):
			for b in range(y-i,y+h+i):
				var old=canvas.get_pixel(a,b)
				if old.a>0: canvas.set_pixel(a,b,old.lerp(c,0.07))
	r(x,y,w,h,c)

func stock(light):
	facet(17,4,7,22,-2,0,STEEL)
	facet(17,2,7,22,-1,0,ICE)
	r(5,20,3,6,STEEL)
	r(7,25,3,11,STEEL)
	r(7,34,5,2,LIGHT if light else STEEL)
	facet(25,11,19,22,-10,-10,STEEL)
	r(18,24,9,2,MID)
	r(20,19,10,5,STEEL)
	r(22,19,7,1,ICE)
	r(8,20,12,2,MID)
	facet(22,9,10,19,0,-8,INK)
	if light:
		facet(20,5,10,20,-3,-3,DARK)
		glow(10,22,6,1,MINT)
		facet(21,2,11,17,-1,-1,MINT)
		r(9,33,4,1,ICE)

func box_mag(x,y,w,lit):
	r(x-1,y,w+2,2,MID)
	r(x-1,y+1,w+2,1,STEEL)
	r(x,y+2,w,8,INK)
	r(x,y+3,w,6,NAVY)
	r(x+1,y+4,w-2,5,BLUE)
	for i in [x+2,x+w-4]:
		if lit: glow(i,y+4,2,3,Color("98fff5"))
		else: r(i,y+4,2,3,STEEL)
	if lit:
		r(x-2,y+5,2,3,GLASS)
		r(x+w,y+5,2,3,GLASS)
		glow(x-1,y+9,w+2,1,MINT)
	else: r(x,y+9,w,1,NAVY)

func chamber(x,y,mask):
	r(x-1,y-1,15,10,INK)
	r(x,y,13,7,NAVY)
	r(x,y,12,1,STEEL)
	r(x,y+1,13,1,MID)
	r(x,y+8,13,1,MID)
	if not (mask&28): return
	var c=RED if mask&8 else (Color("ffc456") if mask&4 else Color("85ceff"))
	r(x,y+2,13,5,c.darkened(0.78))
	for i in 3:
		var a=x+2+i*4
		if mask&8:
			facet(y+2,5,a+1,a+3,-2,-2,Color("68353f"))
			facet(y+3,3,a+1,a+2,-2,-2,c)
		elif mask&4:
			r(a,y+3,2,3,c)
			r(a,y+3,2,1,ICE)
		else:
			facet(y+2,2,a-1,a,1,1,c)
			facet(y+4,2,a,a+1,-1,-1,c)

func sight(x,y,scope):
	r(x-2,y+4,18,3,DARK)
	r(x-1,y,16,6,INK)
	r(x,y+1,14,4,STEEL)
	r(x,y+1,14,1,ICE)
	if not scope: return
	r(x-2,y,18,5,BLUE)
	r(x-2,y,18,1,LIGHT)
	r(x+5,y-2,4,2,MID)
	r(x+5,y-2,4,1,ICE)
	for a in [x-3,x+13]:
		r(a,y-1,4,7,MID)
		r(a,y-1,4,1,ICE)
		r(a,y+1,4,4,GLASS)
	glow(x+15,y+1,2,4,MINT)
	r(x+1,y+2,10,1,STEEL)

func laser(x,y):
	r(x,y,13,5,INK)
	r(x+1,y+1,10,3,MID)
	r(x+2,y+2,8,2,NAVY)
	r(x+9,y,3,5,STEEL)
	glow(x+11,y+1,2,3,RED)
	r(x+12,y+2,1,1,ICE)
	r(x+14,y+2,6,1,RED)

func grip(x,y):
	r(x,y,9,3,NAVY)
	facet(y+3,8,x,x+5,-3,-2,BLUE)
	facet(y+4,4,x,x,-3,-3,MID)

func rifle(mask):
	stock(mask&2)
	grip(36,30)
	box_mag(49,33,14,mask&1)
	r(31,13,36,17,DARK)
	r(58,14,34,12,BLUE)
	r(30,15,5,13,INK)
	r(30,15,4,11,BLUE)
	r(30,15,4,1,LIGHT)
	r(30,25,4,1,MID)
	r(35,17,41,8,BLUE)
	facet(24,4,49,66,4,-4,BLUE)
	facet(13,5,38,70,-3,0,STEEL)
	facet(17,5,39,62,0,-4,STEEL)
	facet(18,5,62,63,-4,-4,NAVY)
	r(39,21,20,1,NAVY)
	r(38,13,32,1,LIGHT)
	facet(13,4,48,57,-3,-3,ICE)
	sight(47,4,mask&32)
	r(74,9,6,4,STEEL)
	r(74,9,6,1,LIGHT)
	chamber(71,13,mask)
	r(84,18,5,10,MID)
	r(84,18,5,1,ICE)
	r(84,19,5,2,STEEL)
	r(84,25,5,3,NAVY)
	r(89,19,5,7,INK)
	r(90,20,4,5,MID)
	r(90,20,4,1,ICE)
	r(90,21,4,2,STEEL)
	facet(28,4,68,82,-3,-3,DARK)
	facet(28,3,69,82,-2,-2,GLASS if mask&2 else MID)
	if mask&2: glow(70,28,5,2,Color("94fff7"))
	if mask&64: laser(73,31)

func pistol(mask):
	# Наклонная рукоять, скоба и короткий затвор.
	facet(24,17,32,48,-6,-6,DARK)
	facet(25,15,33,46,-5,-5,MID)
	facet(26,13,35,45,-5,-5,NAVY)
	for j in 3:
		facet(28+3*j,2,36-j,42-j,-1,-1,GLASS if mask&2 else BLUE)
	if mask&2: facet(27,11,35,36,-4,-4,MINT)
	r(25,40,18,2,STEEL)
	if mask&1:
		r(24,40,20,4,BLUE)
		glow(25,42,18,1,MINT)
		for a in [30,36]: r(a,40,2,2,ICE)
	r(44,34,11,2,STEEL)
	facet(26,9,56,58,-3,-3,MID)
	facet(26,5,49,50,2,2,STEEL)
	r(26,16,49,8,DARK)
	r(30,21,40,6,BLUE)
	r(60,25,10,2,MID)
	facet(12,9,29,74,-4,0,STEEL)
	r(29,12,46,2,LIGHT)
	facet(12,5,47,54,-4,-4,ICE)
	r(26,20,47,2,MID)
	for x in [32,36,40]: facet(15,5,x,x+1,-2,-2,NAVY)
	r(31,23,8,1,LIGHT)
	r(28,9,5,3,MID)
	r(69,9,4,3,STEEL)
	r(74,14,4,9,MID)
	r(74,14,4,2,ICE)
	chamber(57,14,mask)
	if mask&32: sight(36,5,true)
	if mask&64: laser(62,27)

func shotgun(mask):
	# Широкий приклад, два длинных ствола и ребристое цевьё.
	var walnut=Color("904525")
	var grain=Color("c57539")
	facet(17,10,23,32,-18,-7,walnut)
	facet(17,10,23,25,-18,-18,Color("ffc781"))
	facet(19,8,22,26,-13,-13,grain)
	facet(25,11,6,24,0,-14,Color("602c20"))
	facet(25,9,7,23,0,-14,walnut)
	facet(26,5,12,16,-5,-5,grain)
	facet(21,5,22,23,-7,-7,Color("673422"))
	r(5,26,3,11,MID)
	r(5,26,1,9,LIGHT)
	grip(30,28)
	box_mag(40,32,11,mask&1)
	r(25,17,30,13,DARK)
	facet(14,9,30,54,-7,0,STEEL)
	r(30,14,25,1,LIGHT)
	facet(14,4,35,40,-3,-3,ICE)
	r(26,22,27,5,BLUE)
	facet(23,2,28,37,-2,-2,MID)
	chamber(40,16,mask)
	for y in [13,20]:
		r(55,y,40,6,NAVY)
		r(55,y,40,3,STEEL if y==13 else MID)
		r(55,y,40,1,ICE if y==13 else LIGHT)
	for x in [55,88,93]:
		r(x,12,3,15,BLUE)
		r(x,12,3,2,LIGHT)
		r(x,15,3,3,MID)
	r(89,10,2,2,STEEL)
	facet(24,8,57,79,3,-3,DARK)
	facet(25,6,58,78,2,-2,walnut)
	r(58,25,21,1,MINT if mask&2 else Color("ffc781"))
	for x in range(61,77,4):
		facet(26,4,x,x+1,-1,-1,Color("54291b"))
		facet(26,3,x+2,x+2,-1,-1,grain)
		if mask&2: facet(26,3,x+2,x+2,-1,-1,MINT)
	if mask&32: sight(31,7,true)
	if mask&64: laser(77,27)

func module_icon(id,part,lit):
	var key=1024+id*32+part*2+int(lit)
	if cache.has(key): return cache[key]
	canvas=Image.create_empty(40,40,false,Image.FORMAT_RGBA8)
	var accent=MINT if lit else LIGHT
	match part:
		0:
			var w=[16,22,25][id]
			var x=(40-w)>>1
			var y=[6,9,10][id]
			r(x,y,w,31-y,NAVY)
			r(x+1,y+2,w-2,27-y,BLUE)
			r(x+2,y+2,2,27-y,MID)
			r(x-1,y,w+2,3,accent)
			r(x-2,28,w+4,3,STEEL)
			r(x,31,w,2,accent)
			for i in [x+4,x+w-7]:
				glow(i,16,3,8,accent)
		1:
			if id==2:
				facet(9,7,8,35,-4,0,STEEL)
				r(8,9,27,2,ICE)
				r(5,15,6,16,STEEL)
				r(6,29,8,3,LIGHT)
				facet(15,16,27,33,-17,-17,STEEL)
				facet(15,6,13,28,-5,-5,DARK)
				facet(15,3,14,24,-2,-2,accent)
			elif id==0:
				facet(6,26,15,32,-9,-9,MID)
				facet(8,21,17,30,-7,-7,NAVY)
				facet(8,18,17,19,-6,-6,accent)
				for i in 4: r(22-i*2,11+i*4,5,2,STEEL)
				r(6,30,18,3,LIGHT)
			else:
				facet(12,16,4,35,4,-4,BLUE)
				r(4,12,32,3,accent)
				for x in [10,16,22,28]: facet(16,9,x,x+2,-2,-2,accent if lit else STEEL)
		2,3,4:
			var c=[Color("ffc456"),RED,Color("81caff")][part-2] if lit else STEEL
			for i in 3:
				var x=11+10*i
				if part==3:
					facet(14,12,x-1,x+4,-7,-7,c)
					facet(14,2,x-1,x+4,-1,-1,c.lightened(0.3))
				elif part==4:
					facet(12,8,x-6,x-2,6,6,c)
					facet(20,8,x,x+4,-6,-6,c)
				else:
					var y=[12,10,7][id]
					r(x-4,y+4,7,26-y,c)
					facet(y,5,x-3,x+1,-1,1,c.lightened(0.3))
					r(x-3,y+5,1,21-y,ICE)
					r(x-4,25,7,2,NAVY)
					r(x-4,29,7,2,LIGHT)
		5:
			var x=[10,6,4][id]
			r(x,14,40-2*x,12,BLUE)
			r(x,14,40-2*x,2,LIGHT)
			r(16,10,8,4,STEEL)
			r(13,26,14,3,MID)
			for a in [x,34-x]:
				r(a,12,6,16,STEEL)
				r(a,12,6,2,ICE)
				r(a,16,6,9,GLASS if lit else MID)
			glow(37-x,16,3,8,accent)
		6:
			var x=[7,4,5][id]
			r(x+2,11,16,4,STEEL)
			r(x,15,23,12,NAVY)
			r(x,15,19,3,LIGHT)
			r(x+3,20,11,4,MID)
			r(x+17,14,6,14,STEEL)
			glow(x+20,17,4,8,RED if lit else LIGHT)
			r(x+24,20,13-x,2,RED if lit else MID)
	return finish(key)

func finish(key):
	var img=canvas.duplicate()
	for y in range(2,canvas.get_height()-2):
		for x in range(2,canvas.get_width()-2):
			if canvas.get_pixel(x,y).a==0: continue
			for dy in range(-2,3):
				for dx in range(-2,3):
					if abs(dx)+abs(dy)>3: continue
					if canvas.get_pixel(x+dx,y+dy).a==0: img.set_pixel(x+dx,y+dy,INK)
	cache[key]=ImageTexture.create_from_image(img)
	return cache[key]

# Для маленького повёрнутого спрайта сглаживаем контур заранее.
# Сохраняем широкие светящиеся вставки при уменьшении.
func held_texture(id,mask):
	var key=2048+id*128+mask
	if cache.has(key): return cache[key]
	var img=texture(id,mask).get_image()
	if id<3 and mask&1:
		var mag=[Vector2i(25,41),Vector2i(39,40),Vector2i(48,41)][id]
		img.fill_rect(Rect2i(mag,Vector2i([18,13,16][id],3)),MINT)
	if id<3 and mask&32:
		var lens=[Vector2i(50,6),Vector2i(45,8),Vector2i(61,5)][id]
		img.fill_rect(Rect2i(lens,Vector2i(4,5)),MINT)
	if id<3 and mask&64:
		var beam=[Vector2i(74,28),Vector2i(89,28),Vector2i(85,32)][id]
		img.fill_rect(Rect2i(beam,Vector2i(8,3)),RED)
	img.fix_alpha_edges()
	img.resize(54,27,Image.INTERPOLATE_LANCZOS)
	img.resize(100,50,Image.INTERPOLATE_BILINEAR)
	cache[key]=ImageTexture.create_from_image(img)
	return cache[key]

func railgun(mask):
	var hot=Color("ff619f")
	grip(30,29)
	facet(15,8,7,30,-4,0,STEEL)
	facet(16,3,8,30,-2,0,ICE)
	r(4,23,6,9,BLUE)
	facet(23,8,20,25,-10,-10,MID)
	facet(12,18,29,53,-5,4,NAVY)
	facet(12,10,30,51,-4,4,STEEL)
	r(31,12,20,2,ICE)
	r(47,20,47,5,Color("5e2753"))
	glow(51,21,42,2,hot)
	for y in [12,26]:
		facet(y,6,54,94,-3,-3,BLUE)
		r(54,y,40,2,LIGHT)
		r(88,y,4,6,STEEL)
	for x in [36,43,50]:
		facet(16,13,x,x+5,-4,-4,DARK)
		facet(17,10,x+1,x+3,-3,-3,hot)
		r(x,19,3,2,ICE)
	if mask&8:
		r(33,6,24,5,MID)
		glow(54,6,4,5,hot)
	if mask&16:
		for x in [53,60,67]:
			r(x,32,5,6,NAVY)
			glow(x+1,33,3,4,MINT)

	if mask&32: glow(81,19,4,10,ICE)

func plasma(mask):
	grip(31,29)
	facet(12,19,19,49,-6,4,BLUE)
	facet(12,9,19,48,-4,6,STEEL)
	r(20,12,26,2,ICE)
	for x in [21,27,33]: facet(18,8,x,x+2,-3,-3,MINT)
	for i in 33:
		var w=roundi(sqrt(256-(i-16)*(i-16)))
		r(59-w,7+i,w*2+1,1,DARK)
		if w>=4: r(63-w,7+i,2*w-7,1,GLASS)
		if w>=8: r(67-w,7+i,2*w-15,1,MINT)
	glow(55,18,7,7,ICE)
	for y in [8,31]:
		facet(y,7,45,77,5,6,MID)
		r(46,y,32,2,LIGHT)
	r(77,15,8,17,NAVY)
	r(78,15,4,16,STEEL)
	r(85,18,5,11,GLASS)
	glow(87,19,3,8,MINT)
	if mask&8:
		for y in [10,33]: glow(70,y,12,3,MINT)
	if mask&16: glow(56,19,9,9,Color("ffbaff"))
	if mask&32:
		for x in [20,27,34]: glow(x,25,4,5,ICE)

func texture(id,mask):
	var key=id*128+mask
	if cache.has(key): return cache[key]
	canvas=Image.create_empty(100,50,false,Image.FORMAT_RGBA8)
	match id:
		0: pistol(mask)
		1: shotgun(mask)
		2: rifle(mask)
		3: railgun(mask)
		4: plasma(mask)
	return finish(key)
