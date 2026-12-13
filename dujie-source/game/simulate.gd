extends SceneTree
const Rules=preload("res://rules.gd")
func _init():
	var data=JSON.parse_string(FileAccess.get_file_as_string("res://balance.json"))
	var n=10000
	var passes=[0,0,0,0,0]
	var bins=[0,0,0,0]
	var args=OS.get_cmdline_user_args()
	if args.size(): data.strategy=JSON.parse_string(args[0])
	for seed_id in n:
		var g=Rules.new(data,seed_id)
		while g.phase not in ["win","lose"]:
			if g.phase=="shop":
				passes[g.stage]+=1
				g.advance()
			elif g.phase=="next": g.advance()
			elif g.can(4) and (g.mult>=data.strategy[g.stage] or g.score+g.points()>=g.level()[1] or not g.can(3)): g.act(4)
			elif g.risk()==1 and g.can(1): g.act(1)
			elif g.risk()==1 and g.can(2): g.act(2)
			elif g.risk()==1 and g.can(4): g.act(4)
			elif g.risk()>0 and g.can(0) and g.draws: g.act(0)
			elif g.risk()>0 and g.can(1): g.act(1)
			else: g.act(3)
		if g.phase=="win": passes[-1]+=1
		bins[int(g.peak>=5)+int(g.peak>=10)+int(g.peak>=20)]+=1
	print("N=",n," strategy=",data.strategy," passed=",passes," win%=",passes[-1]*100.0/n," peak [<5,5-10,10-20,20+)=",bins)
	quit()
