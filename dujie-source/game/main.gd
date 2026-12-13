extends "res://art.gd"
const Rules=preload("res://rules.gd")
var d=JSON.parse_string(FileAccess.get_file_as_string("res://balance.json"))
var g
var hits={}
var fx=0.0
var action=-1
var help=false
var sound=true
var logbook=[]
var run_seed
var player=AudioStreamPlayer.new()
var names=["透视","驱雷","重洗","抽  牌","收功落袋"]

func _ready():
	add_child(player)
	restart()

func restart():
	run_seed=randi()
	g=Rules.new(d,run_seed)
	logbook=[]
	record("开局")

func record(a):
	logbook.append([run_seed,g.stage+1,g.turn,a,g.last,g.bag.size(),g.bag.count(7),g.risk(),g.mult,g.score,g.phase])

func export_log():
	var bytes=(JSON.stringify(["种子","关","轮","操作","末牌编号","余牌","雷","抽后爆率","倍率","累计","阶段"])+"\n").to_utf8_buffer()
	for row in logbook: bytes.append_array((JSON.stringify(row)+"\n").to_utf8_buffer())
	if OS.has_feature("web"): JavaScriptBridge.download_buffer(bytes,"dujie.jsonl")
	else:
		var file=FileAccess.open("user://dujie.jsonl",FileAccess.WRITE)
		if file:
			file.store_buffer(bytes)
			file.close()
			OS.shell_open(ProjectSettings.globalize_path("user://"))

func play():
	if not sound: return
	var stream=AudioStreamWAV.new()
	stream.mix_rate=22050
	stream.format=AudioStreamWAV.FORMAT_16_BITS
	var data=PackedByteArray()
	data.resize(22050)
	var freq=240+minf(1200,45*g.mult)
	for i in 11025:
		var t=i/22050.0
		var a=t*TAU*freq
		var v=sin(a)+sin(2.01*a)*.3
		if action==4: v+=sin(a*1.5)+sin(a*1.25)
		if g.result=="bust": v=randf_range(-1,1)+sin(t*310)*1.6
		data.encode_s16(i*2,int(v*exp(-8*t)*minf(1,t*200)*6500))
	stream.data=data
	player.stream=stream
	player.play()

func trigger(i):
	if i==10: help=not help
	elif i==11: sound=not sound
	elif i==12: export_log()
	elif help: return
	elif fx>.28: return
	elif g.phase=="play" and i in range(5) and g.can(i):
		action=i
		g.act(i)
		record(names[i])
		fx=.62 if g.result!="" else .46 if i==3 else .29
		play()
	elif i>=20 and g.phase!="play":
		if g.phase in ["lose","win"]: restart()
		else:
			if g.phase=="shop": record(d.relics[g.choices[i-20]][0])
			g.advance(i-20)
			record("起手")
		fx=0
		action=-1

func _input(e):
	if not g: return
	if e is InputEventMouseButton and e.pressed and e.button_index==1:
		for id in hits:
			if hits[id].has_point(e.position):
				trigger(id)
				return
	if e is InputEventKey and e.pressed and not e.echo:
		if e.keycode==KEY_ESCAPE: help=false
		if e.keycode==KEY_SPACE: trigger(3)
		if e.keycode==KEY_ENTER: trigger(4 if g.phase=="play" else 20 if g.phase!="shop" else -1)
		if e.keycode in [KEY_1,KEY_2,KEY_3]: trigger(e.keycode-KEY_1+(20 if g.phase=="shop" else 0))

func _process(dt):
	time+=dt
	fx=maxf(0,fx-dt)
	position=Vector2(sin(time*66),cos(time*58))*(fx*9 if g.result=="bust" else 1.2 if g.mult>=d.shake and g.phase=="play" else 0)
	queue_redraw()

func button(id,x,y,w,h,title,enabled=true,primary=false,size=21):
	var rect=Rect2(x,y,w,h)
	if enabled: hits[id]=rect
	var hover=enabled and rect.has_point(get_local_mouse_position())
	var c=gold if enabled else Color("627778")
	draw_rect(rect,ivory if primary and hover else gold if primary else Color("214146") if hover else Color("0c242a"))
	draw_rect(rect,c,false,1.2)
	txt(x+w/2,y+h/2+size*.36,title,size,ink if primary else ivory if hover else c,true)

func _draw():
	if not g: return
	hits.clear()
	sky()
	txt(55,68,"渡 劫",44,gold)
	box(178,32,35,35,Color("a83b28"))
	txt(195,58,"试",21,ivory,true)
	for i in 5:
		var x=388+126*i
		if i: line(x-56,48,x-16,48,Color(gold,.5))
		gem(x,48,8,gold if i<=g.stage else muted)
		if i>g.stage: gem(x,48,6,ink)
		txt(x+17,55,d.stages[i][0],19,gold if i==g.stage else muted)
	button(11,1025,28,88,38,"有声" if sound else "静音",true,false,17)
	button(10,1128,28,100,38,"牌谱",true,false,17)
	line(52,88,1228,88,Color(gold,.38))
	panel(55,138,289,327)
	txt(81,183,"第%s劫   ·   %s"%["一二三四五"[g.stage],g.level()[0]],26,gold)
	txt(81,226,"累计得分",17,muted)
	txt(81,276,g.score,43)
	txt(219,275,"/  %d"%g.level()[1],23,muted)
	box(81,295,237,5,Color("345150"))
	box(81,295,237*minf(1,float(g.score)/g.level()[1]),5,jade)
	txt(81,345,"本劫尝试",18,muted)
	for i in int(d.attempts): gem(236+34*i,338,10,gold if i<g.turn else Color("405b5c"))
	txt(81,393,"第 %d / %d 轮"%[g.turn,d.attempts],24)
	txt(81,435,"目标已达，完成三轮即可过劫" if g.score>=g.level()[1] else "距过劫还需 %d 分"%(g.level()[1]-g.score),16,jade)
	panel(936,138,289,327)
	var warn=g.risk()>=d.warning
	var c=red if warn else gold
	txt(962,181,"下一抽爆率",21,muted)
	txt(962,243,"%.1f%%"%(g.risk()*100),49,c)
	if warn: txt(1128,235,"高危",22,red)
	for i in g.bag.size():
		box(963+i*12,264,8,18,c if i<g.bag.count(7) else Color("496764"))
	txt(962,319,"余牌  %d     /     劫雷  %d"%[g.bag.size(),g.bag.count(7)],20)
	txt(962,362,"护盾  %d"%g.shield,20,jade)
	txt(962,422,"下张   "+(d.cards[g.bag.back()] if g.seen else "未知" if g.bag else "已抽空"),24,ivory)
	var idx=g.last
	var flip=clampf(fx/.46,0,1) if action==3 else 0.0
	if flip>.5: idx=-1
	var sub="灵 气 袋"
	if idx>=0: sub="+ %.1f"%d.gain[idx] if idx<4 else ["倍率翻倍","抵消一雷","恢复透视","天雷降临"][idx-4]
	talisman("劫" if idx<0 else d.cards[idx],sub,red if idx==7 else jade if idx in [5,6] else gold,flip)
	box(484,438,312,38,Color(ink,.86))
	txt(640,465,g.note,20,ivory,true)
	txt(640,524,g.level()[3],18,muted,true)
	txt(56,523,"法宝  "+("尚未获得" if not g.relics else "  ".join(g.relics.map(func(i): return d.relics[i][0]))),17,gold)
	line(52,548,1228,548,Color(gold,.38))
	for i in 3:
		button(i,55+i*128,585,114,70,names[i]+" %d"%g.tools[i],g.can(i),false,20)
		txt(112+i*128,683,["查看下张","移除一雷","洗匀余牌"][i],16,muted,true)
	txt(591,601,"本轮倍率",18,muted,true)
	txt(591,657,"× %.1f"%g.mult,42+int(fx*17),gold,true)
	button(3,748,582,205,78,names[3],g.can(3),g.can(3),28)
	button(4,975,582,250,78,"收功  +%d"%(0 if g.result=="bust" else g.points()),g.can(4),false,25)
	txt(850,687,"空格键",15,muted,true)
	txt(1100,687,"回车键",15,muted,true)
	if fx>0 and g.result=="bust":
		box(0,0,1280,720,Color(gold,fx*.4))
		var p=Vector2(723,0)
		for i in 14:
			var q=Vector2(640+sin(time*43+i*31.7)*57,i*30)
			for w in [25,10,3]: draw_line(p,q,Color(gold,fx*7/w),w,true)
			p=q
	if fx>0 and g.result=="bank":
		for i in 60:
			var p=Vector2(640,300)+Vector2.from_angle(i*2.4)*(1-fx)*((i%7)*48+100)
			gem(p.x,p.y,fx*9,gold)
	if g.phase!="play" and fx<.25: overlay()
	if help: guide()

func overlay():
	hits.clear()
	box(0,0,1280,720,Color(ink,.78))
	panel(150,113,980,493)
	var shop=g.phase=="shop"
	var over=g.phase in ["win","lose"]
	var title={"shop":"渡劫成功  ·  法宝三选一","win":"五劫已渡","lose":"渡劫未成","next":g.note}[g.phase]
	txt(640,203,title,39,red if g.phase=="lose" else gold,true)
	txt(640,261,"本轮 +%d    ·    本劫 %d / %d    ·    最高倍率 ×%.1f"%[g.points() if g.result=="bank" else 0,g.score,g.level()[1],g.peak],22,ivory,true)
	if shop:
		for i in 3:
			var x=192+i*307
			var item=d.relics[g.choices[i]]
			button(20+i,x,308,282,162,"",true)
			txt(x+141,378,item[0],29,gold,true)
			txt(x+141,428,item[1],17,ivory,true)
		txt(640,542,"下一劫   "+d.stages[g.stage+1][0]+"   ·   "+d.stages[g.stage+1][3],19,muted,true)
	else:
		txt(640,344,g.review() if over else "剩余 %d 次尝试，已落袋的分数保留。"%(d.attempts-g.turn),23,ivory,true)
		button(20,500,405,280,72,"再渡一局" if over else "下一轮",true,true,26)
		button(12,556,511,168,43,"导出本局日志",true,false,17)

func guide():
	hits.clear()
	box(0,0,1280,720,Color(ink,.88))
	panel(140,67,1000,586)
	txt(193,133,"渡劫牌谱",32,gold)
	button(10,970,97,120,45,"返回")
	var rows=["每劫三轮。抽到首牌后可收功，得分 = %d × 倍率。三轮累计达标过劫。"%d.base,
	"劫雷清空本轮未收功的分数。透视后按已知下张计算爆率，有盾时爆率为零。",
	"透视、驱雷、重洗每劫各一次。驱雷优先移除已看见的雷，重洗会清除透视。",
	"露 +%.1f    泉 +%.1f    溪 +%.1f    海 +%.1f    双倍 ×%d    护盾挡一雷    回溯恢复一次透视"%(d.gain+[d.double]),
	"空格抽牌，回车收功或继续。数字 1、2、3 使用术法或选择法宝。",
	"本劫初始牌袋    "]
	for i in 8: rows[5]+=d.cards[i]+"×"+str(int(g.level()[2][i]))+"  "
	for i in rows.size(): txt(193,188+i*43,rows[i],19,muted if i==5 else ivory)
	for i in g.relics.size():
		var item=d.relics[g.relics[i]]
		txt(193,460+i*39,item[0]+"    "+item[1],18,gold)
	button(12,909,559,181,49,"导出本局日志",true,false,17)
