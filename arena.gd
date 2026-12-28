extends RefCounted

const FLOOR=preload("res://art/terminal/floor.png")
const ISLANDS=[Rect2(111,375,93,110),Rect2(205,316,238,205),Rect2(154,599,297,224),Rect2(1480,303,267,213),Rect2(1464,600,278,229),Rect2(1720,685,93,105)]
const RACKS=[Rect2(46,45,138,49),Rect2(193,40,124,39),Rect2(1134,40,123,39),Rect2(1263,45,126,49),Rect2(29,659,166,92),Rect2(1241,659,167,92),Rect2(19,135,13,51),Rect2(19,517,13,48),Rect2(1406,135,16,51),Rect2(1406,517,16,48)]
const CRATES=[Vector2(565,331),Vector2(935,340),Vector2(1350,363),Vector2(612,552),Vector2(1300,560),Vector2(527,778),Vector2(998,744),Vector2(1350,803),Vector2(310,556),Vector2(1590,556)]
var bounds=Rect2(24,74,1392,688)
var blocks=[]
var cargo=[]
var grids={}
var second=false

func configure(is_second,boxes):
	second=is_second
	bounds=Rect2(68,234,1784,700) if second else Rect2(24,74,1392,688)
	blocks=(ISLANDS if second else RACKS).duplicate()
	cargo.clear()
	for p in boxes: blocks.append(Rect2(p-Vector2(23,21),Vector2(46,42)))
	grids.clear()

func obstacle(p,r):
	for area in blocks:
		if area.grow(r).has_point(p): return area.grow(r)
	for area in cargo:
		if area.grow(r).has_point(p): return area.grow(r)
	return Rect2()

func clear_point(p,r=12):
	var edge=bounds.grow(-r)
	p=p.clamp(edge.position,edge.end-Vector2.ONE)
	var box=obstacle(p,r)
	if not box.has_area(): return p
	var best=null
	var distance=INF
	for a in [box.position.x-1,box.end.x+1,p.x]:
		for b in [box.position.y-1,box.end.y+1,p.y]:
			var q=Vector2(a,b)
			if edge.has_point(q) and p.distance_squared_to(q)<distance and not obstacle(q,r).has_area():
				best=q
				distance=p.distance_squared_to(q)
	if best!=null: return best
	for n in range(1,38):
		for j in 16:
			var q=p+Vector2.RIGHT.rotated(j*PI/8)*n*16
			if edge.has_point(q) and not obstacle(q,r).has_area(): return q
	return bounds.get_center()

func slide(p,delta,r=12):
	var edge=bounds.grow(-r)
	p=clear_point(p,r)
	var steps=maxi(1,ceili(delta.length()/10))
	var d=delta/steps
	for i in steps:
		var q=(p+d).clamp(edge.position,edge.end-Vector2.ONE)
		if not obstacle(q,r).has_area(): p=q
		elif not obstacle(Vector2(q.x,p.y),r).has_area(): p.x=q.x
		elif not obstacle(Vector2(p.x,q.y),r).has_area(): p.y=q.y
	return p

func crosses(box,p,q):
	return AABB(Vector3(box.position.x,box.position.y,-1),Vector3(box.size.x,box.size.y,2)).intersects_segment(Vector3(p.x,p.y,0),Vector3(q.x,q.y,0))!=null

func steer(p,target,r=12):
	var direct=p.direction_to(target)
	var blocked=false
	for area in blocks:
		if crosses(area.grow(r),p,target):
			blocked=true
			break
	for area in cargo:
		if crosses(area.grow(r),p,p+direct*68):
			return p.direction_to(area.get_center()+Vector2(signf(p.x-area.get_center().x)*72,signf(p.y-area.get_center().y)*72))
	if not blocked: return direct
	var radius=ceilf(r/6.0)*6.0
	if not grids.has(radius):
		var grid=AStarGrid2D.new()
		grid.region=Rect2i(0,0,97,57)
		grid.cell_size=Vector2(20,20)
		grid.diagonal_mode=AStarGrid2D.DIAGONAL_MODE_ONLY_IF_NO_OBSTACLES
		grid.default_compute_heuristic=AStarGrid2D.HEURISTIC_OCTILE
		grid.default_estimate_heuristic=AStarGrid2D.HEURISTIC_OCTILE
		grid.update()
		for x in 97:
			for y in 57:
				var q=Vector2(x,y)*20
				if not bounds.grow(-radius).has_point(q) or blocks.any(func(area): return area.grow(radius).has_point(q)): grid.set_point_solid(Vector2i(x,y))
		grids[radius]=grid
	var nav=grids[radius]
	var path=nav.get_point_path(cell(nav,p),cell(nav,clear_point(target,radius)),true)
	for i in range(mini(4,path.size()-1),-1,-1):
		if p.distance_to(path[i])<6: continue
		var ok=true
		for area in blocks:
			if crosses(area.grow(r),p,path[i]): ok=false; break
		if ok: return p.direction_to(path[i])
	# В узком проходе между погрузчиком и стеной может не быть узла сетки.
	var best=INF
	var escape=direct
	for area in blocks:
		var margin=area.grow(r+1)
		if not margin.grow(32).has_point(p): continue
		for point in [margin.position,margin.end,Vector2(margin.position.x,margin.end.y),Vector2(margin.end.x,margin.position.y)]:
			if p.distance_to(point)<3 or not bounds.grow(-r).has_point(point): continue
			if blocks.any(func(box): return crosses(box.grow(r),p,point)): continue
			var cost=p.distance_to(point)+point.distance_to(target)
			if cost<best:
				best=cost
				escape=p.direction_to(point)
	return escape

func cell(nav,p):
	var base=Vector2i((p/20).round())
	if not nav.is_point_solid(base): return base
	for n in range(1,8):
		for x in range(-n,n+1):
			for y in range(-n,n+1):
				var q=base+Vector2i(x,y)
				if nav.is_in_boundsv(q) and not nav.is_point_solid(q): return q
	return base

func draw(g):
	g.draw_texture_rect(FLOOR,Rect2(0,0,1920,1120),false)
	for p in [Vector2(707,93),Vector2(1218,93),Vector2(960,948),Vector2(812,226),Vector2(1100,226)]:
		g.actors.light(g,p,104,Color(1,0.5,0.07,0.15+0.03*sin(g.clock*2+p.x)))
