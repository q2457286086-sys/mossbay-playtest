extends SceneTree
const Rules=preload("res://rules.gd")
var d=JSON.parse_string(FileAccess.get_file_as_string("res://balance.json"))
func _init():
	var g=Rules.new(d,12)
	assert(is_equal_approx(g.risk(),2.0/17))
	g.bag=[7,3,7]
	g.act(0)
	assert(g.risk()==1)
	g.act(1)
	assert(not g.seen and g.bag==[7,3])
	g.act(3)
	g.act(4)
	assert(g.phase=="next" and g.score==300)
	g.advance()
	g.bag=[7,4,2]
	g.act(3)
	g.act(3)
	assert(g.mult==5 and g.risk()==1)
	g.act(3)
	assert(g.phase=="next" and g.score==300 and g.lost==500)
	g.advance()
	g.bag=[0]
	g.act(3)
	g.act(4)
	assert(g.phase=="shop" and g.score==450 and g.choices.size()==3)
	g.advance(2)
	assert(g.stage==1 and g.score==0 and g.relics.size()==1 and g.turn==1)
	g.relics=[0,1,2,3,4,5,6,7]
	g.begin()
	assert(g.seen)
	g.bag=[7,1,0,7]
	g.act(2)
	assert(g.bag.count(7)==1 and not g.seen)
	g.act(1)
	assert(g.seen and not g.bag.has(7))
	g.bag=[7,5,6,0]
	g.seen=false
	g.act(3)
	assert(g.seen)
	g.act(3)
	assert(g.tools[0]==2)
	g.act(3)
	assert(g.shield==1 and g.risk()==0)
	g.act(3)
	assert(g.shield==0 and g.mult==3)
	g.act(4)
	assert(g.tools[2]==1)
	g.advance()
	g.bag=[7]
	g.act(3)
	g.advance()
	assert(g.shield==2)
	g.bag=[0]
	g.act(3)
	g.act(4)
	assert(g.phase=="lose")
	g.stage=4
	g.begin()
	for i in 3:
		g.bag=[4,3]
		g.act(3)
		g.act(3)
		g.act(4)
		g.advance()
	assert(g.phase=="win" and g.score==1800)
	print("PASS: risks, tools, 8 relics, specials, banking, bust, shop, win, loss")
	quit()
