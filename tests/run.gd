extends SceneTree
func _initialize():
	call_deferred("check")
func check():
	var g=load("res://warehouse.tscn").instantiate()
	root.add_child(g)
	g.test_mode=true
	g.record=0
	g.set_process(false)
	g.start()
	g.pos=g.boxes[0]
	g.buy()
	assert(g.coins==0 and g.boxes.size()==3)
	g.hurt(999)
	assert(g.mode=="dead")
	g.start()
	g.gear[1]=1
	g.gear[2]=1
	g.spawn(0)
	g.mobs[0].p=g.pos+Vector2(30,0)
	g.combat(0.1)
	assert(g.kills==1)
	seed(42)
	g.start()
	var bosses=0
	var last=0
	for i in 30000:
		if g.wave!=last:
			last=g.wave
			print("wave ",last," hp ",g.hp," gear ",g.gear)
			if last%5==0:
				assert(g.mobs[0].kind==3)
				bosses+=1
			g.queue_redraw()
			await process_frame
		var goal=Vector2(480+320*cos(i*0.024),270+140*sin(i*0.024))
		if g.rest>0 and g.coins>=g.price() and g.boxes.size(): goal=g.boxes[0]
		if g.nearby()!=null and g.coins>=g.price(): g.buy()
		g.tick(0.033,g.pos.direction_to(goal))
		if g.mode!="run": break
	print(g.mode," kills ",g.kills," bosses ",bosses)
	quit(0 if g.mode=="won" and bosses==2 and g.kills==247 else 1)

