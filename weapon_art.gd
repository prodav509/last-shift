extends RefCounted

# Все координаты относятся к одному пиксельному полотну. Результат кэшируется
# по комплектации, поэтому рука, карточка и мастерская используют один спрайт.
const EDGE=Color("06111e")
const DEEP=Color("10263a")
const SHADE=Color("24405a")
const MID=Color("466680")
const STEEL=Color("718ea8")
const LIT=Color("b2c9da")
const WHITE=Color("e5f4ff")
const TEAL=Color("38f7dc")
const GLASS=Color("157c83")
const RED=Color("ff5963")
const GRIPS=[Vector2(24,21),Vector2(19,20),Vector2(22,21)]
var cache={}
var canvas:Image

func r(x,y,w,h,c):
	canvas.fill_rect(Rect2i(x,y,w,h),c)

func slash(x,y,n,c):
	for i in n: r(x-i,y+i,2,1,c)

func stock(light):
	for j in 4:
		r(3+abs(1-j),11+j,14,1,[LIT,STEEL,STEEL,MID][j])
	r(3,14,3,9,MID)
	r(4,22,4,2,STEEL)
	for j in 7: r(6+j,22-j,3,2,MID)
	r(12,15,7,2,MID)
	r(13,12,6,2,LIT)
	r(15,14,5,1,STEEL)
	if light:
		r(5,14,8,2,DEEP)
		r(6,14,6,1,TEAL)
		r(5,15,6,1,GLASS)
		r(4,21,2,1,LIT)
		r(6,22,2,1,LIT)

func magazine(x,y,w,extended):
	var h=7 if extended else 5
	r(x-1,y,w+2,1,STEEL)
	r(x,y+1,w,h,DEEP)
	r(x+1,y+2,w-2,h-1,GLASS if extended else SHADE)
	for dx in [2,w-3]:
		r(x+dx,y+2,1,2,Color("befff6") if extended else STEEL)
	if extended:
		r(x-1,y+4,2,3,SHADE)
		r(x+w-1,y+4,2,3,SHADE)
		r(x,y+6,w,1,TEAL)
		r(x+1,y+7,w-2,1,GLASS)
	else: r(x,y+h,w,1,MID)

func ammo(x,y,mask):
	r(x,y,10,5,DEEP)
	r(x+1,y,8,1,MID)
	var c=Color("ffbc50") if mask & 4 else (RED if mask & 8 else Color("81caff"))
	if mask & 28:
		for j in 3:
			var a=x+2+3*j
			if mask & 8: slash(a,y+2,2,c)
			elif mask & 4:
				r(a,y+1,1,3,c)
				r(a,y+2,1,1,WHITE)
			else:
				r(a-1,y+1,2,1,c)
				r(a,y+2,2,1,c)
				r(a-1,y+3,2,1,c)

func rifle(mask):
	stock(mask & 2)
	for j in 7: r(21-int(j/3.0),19+j,5,1,SHADE if j<6 else DEEP)
	slash(21,21,2,MID)
	magazine(29,20,9,mask & 1)
	r(18,10,29,9,DEEP)
	r(16,10,3,8,MID)
	r(16,10,3,1,LIT)
	r(19,12,33,5,SHADE)
	for j in 5:
		var offset=maxi(0,2-j)
		r(20+offset,8+j,21-offset,1,LIT if j==0 else STEEL)
		r(23,12+j,17-j,1,MID if j==1 else SHADE)
	r(23,12,15,1,STEEL)
	r(23,13,14,1,STEEL)
	r(25,14,11,1,DEEP)
	r(29,18,8,2,SHADE)
	slash(31,8,3,LIT)
	slash(33,8,3,LIT)
	r(23,8,9,1,WHITE)
	r(41,8,8,2,STEEL)
	ammo(40,9,mask)
	r(42,5,4,2,STEEL)
	r(42,5,4,1,LIT)
	r(49,11,3,7,MID)
	r(49,11,3,2,LIT)
	r(52,12,3,4,DEEP)
	r(54,12,2,4,STEEL)
	r(54,12,2,1,WHITE)
	r(39,17,10,2,DEEP)
	r(40,17,8,1,GLASS if mask & 2 else MID)
	r(41,18,6,1,GLASS if mask & 2 else SHADE)
	if mask & 2: r(42,17,3,1,TEAL)
	if mask & 32:
		r(26,5,10,3,DEEP)
		r(24,3,14,3,MID)
		r(25,3,12,1,LIT)
		r(26,4,9,1,SHADE)
		for x in [23,36]:
			r(x,2,3,5,STEEL)
			r(x,2,3,1,WHITE)
			r(x,4,3,2,GLASS)
		r(38,3,1,3,TEAL)
		r(30,2,3,1,STEEL)
	else:
		r(25,5,11,3,DEEP)
		r(26,4,9,2,STEEL)
		r(26,4,9,1,LIT)
	if mask & 64:
		r(41,19,10,3,DEEP)
		r(42,19,7,1,STEEL)
		r(44,20,6,1,RED)
		r(49,19,2,3,RED)
		r(50,20,1,1,WHITE)
		r(52,20,5,1,Color("f93061"))

func pistol(mask):
	# Наклонная рукоять и короткий затвор.
	for j in 10:
		var x=21-int(j/3.0)
		r(x,15+j,8,1,DEEP)
		r(x+1,15+j,5,1,SHADE)
		if j%3==0: r(x+1,15+j,5,1,GLASS if mask & 2 else MID)
		if mask & 2 and j<8: r(x+2,15+j,2,1,TEAL)
	r(27,16,8,2,SHADE)
	r(32,18,2,3,MID)
	r(27,20,6,1,STEEL)
	r(29,17,1,2,LIT)
	if mask & 1:
		r(16,23,11,4,DEEP)
		r(17,24,9,1,TEAL)
		r(18,26,7,1,GLASS)
	else: r(17,24,9,1,STEEL)
	r(16,10,26,6,SHADE)
	r(18,7,24,5,STEEL)
	r(19,7,22,1,LIT)
	r(18,5,3,2,MID)
	r(38,5,2,2,STEEL)
	r(42,9,2,5,MID)
	r(42,9,2,1,WHITE)
	r(20,12,21,1,DEEP)
	for i in 3: slash(21+i*3,9,3,DEEP)
	r(22,14,4,1,LIT)
	ammo(30,9,mask)

func shotgun(mask):
	# Длинные парные стволы и подвижное цевьё.
	for j in 11:
		r(3+j,17-int(j*0.45),4,7,Color("875234"))
		r(3+j,17-int(j*0.45),4,2,Color("e5a667"))
	r(2,17,2,8,DEEP)
	r(2,18,1,5,STEEL)
	r(13,12,18,7,SHADE)
	r(15,10,16,4,STEEL)
	r(16,10,15,1,LIT)
	r(14,15,6,2,MID)
	for j in 6: r(17-int(j/3.0),18+j,5,1,DEEP)
	ammo(20,12,mask)
	magazine(24,19,7,mask & 1)
	r(31,9,25,4,MID)
	r(31,9,25,1,WHITE)
	r(31,13,25,1,EDGE)
	r(31,14,24,3,SHADE)
	r(31,14,23,1,STEEL)
	for x in [32,51,55]:
		r(x,8,2,9,DEEP)
		r(x,9,2,3,STEEL)
	r(34,16,15,4,GLASS if mask & 2 else Color("a05e37"))
	r(35,16,13,1,TEAL if mask & 2 else Color("ffbf76"))
	for x in [36,39,42,45]:
		r(x,17,1,3,DEEP)
		if mask & 2: r(x+1,17,1,2,TEAL)
	r(36,20,11,1,SHADE)

func texture(id,mask):
	var key=id*128+mask
	if cache.has(key): return cache[key]
	canvas=Image.create_empty(60,30,false,Image.FORMAT_RGBA8)
	match id:
		0: pistol(mask)
		1: shotgun(mask)
		2: rifle(mask)
	var img=canvas.duplicate()
	for y in range(1,29):
		for x in range(1,59):
			if canvas.get_pixel(x,y).a==0: continue
			for dx in range(-1,2):
				for dy in range(-1,2):
					if canvas.get_pixel(x+dx,y+dy).a==0: img.set_pixel(x+dx,y+dy,EDGE)
	cache[key]=ImageTexture.create_from_image(img)
	return cache[key]
