extends RefCounted
const BOLT=7
var d
var rng=RandomNumberGenerator.new()
var stage=0
var turn=0
var score=0
var peak=1.0
var relics=[]
var tools=[]
var choices=[]
var bag=[]
var seen=false
var shield=0
var mult=1.0
var last=-1
var phase="play"
var result=""
var note=""
var busts=0
var draws=0
var danger=0.0
var lost=0
var safe=0

func _init(data,s):
	d=data
	rng.seed=s
	begin()

func shuffle(a):
	for i in range(a.size()-1,0,-1):
		var j=rng.randi_range(0,i)
		var tmp=a[i]
		a[i]=a[j]
		a[j]=tmp

func level():
	return d.stages[stage]

func begin():
	tools=d.tools.duplicate()
	score=0
	turn=0
	start()

func start():
	turn+=1
	shield=0
	if relics.has(2) and turn==d.attempts: shield+=int(d.shield)
	if relics.has(7) and result=="bust": shield+=int(d.shield)
	bag.clear()
	for i in level()[2].size():
		for j in int(level()[2][i]): bag.append(i)
	shuffle(bag)
	seen=relics.has(0)
	last=-1
	mult=d.start
	draws=0
	phase="play"
	result=""
	note="抽牌累积倍率，收功才计分"

func points():
	return roundi(d.base*mult) if draws else 0

func risk():
	if shield or bag.is_empty(): return 0.0
	if seen: return float(bag.back()==BOLT)
	return float(bag.count(BOLT))/bag.size()

func can(i):
	if phase!="play": return false
	if i==4: return draws>0
	if bag.is_empty(): return false
	if i==3: return true
	if tools[i]<=0: return false
	return [not seen,bag.has(BOLT),bag.size()>1][i]

func act(i):
	if not can(i): return
	if i==4:
		score+=points()
		if relics.has(4): tools[2]+=d.tools[2]
		finish("bank")
		return
	if i==3:
		draw_card()
		return
	tools[i]-=1
	if i==0:
		seen=true
		note="已看清下一张"
	elif i==1:
		remove_bolt()
		seen=(seen or relics.has(6)) and not bag.is_empty()
		note="已移除一道劫雷"
	else:
		if relics.has(1): remove_bolt()
		shuffle(bag)
		seen=false
		note="余牌已重新洗匀"

func remove_bolt():
	if not bag.has(BOLT): return
	if seen and bag.back()==BOLT:
		bag.pop_back()
		seen=false
	else: bag.erase(BOLT)

func draw_card():
	var before=risk()
	last=bag.pop_back()
	seen=false
	draws+=1
	match last:
		7:
			if not shield:
				busts+=1
				danger=before
				lost=points() if draws>1 else 0
				finish("bust")
				return
			shield-=1
			note="护盾挡下劫雷"
			if relics.has(5):
				mult*=d.double
				note+="，倍率翻倍"
		6:
			tools[0]+=d.echo
			note="回溯术法，恢复一次透视"
		5:
			shield+=int(d.shield)
			note="护盾可抵消一次劫雷"
		4:
			mult*=d.double
			note="灵气翻倍"
		_:
			mult+=d.gain[last]
			seen=last==0 and relics.has(3) and not bag.is_empty()
			note="灵气入体   +%.1f"%d.gain[last]
	peak=max(peak,mult)

func finish(kind):
	result=kind
	note="劫雷落下，本轮归零" if kind=="bust" else "收功落袋   +%d"%points()
	phase="next"
	if turn<d.attempts: return
	if score<level()[1]:
		phase="lose"
	elif stage+1==d.stages.size():
		phase="win"
	else:
		phase="shop"
		choices.clear()
		for i in d.relics.size():
			if not relics.has(i): choices.append(i)
		shuffle(choices)
		choices.resize(int(d.choices))

func advance(i=0):
	if phase=="next": start()
	elif phase=="shop":
		relics.append(choices[i])
		stage+=1
		begin()

func review():
	if busts: return "共爆雷 %d 次，最近一次在 %.1f%% 风险下损失 %d 分。"%[busts,100*danger,lost]
	return "全程未爆雷，末劫还差 %d 分，可尝试延后收功。"%(level()[1]-score) if phase=="lose" else "全程未爆雷，末劫超出目标 %d 分。"%(score-level()[1])
