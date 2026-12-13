extends SceneTree
const ink=Color("081b21")
func _init():
	var img=Image.create(1280,720,false,Image.FORMAT_RGB8)
	var rng=RandomNumberGenerator.new()
	rng.seed=120
	var n=FastNoiseLite.new()
	n.seed=93
	n.frequency=0.009
	var heights=[]
	for i in 6:
		var layer=[]
		for x in 1280:
			var edge=absf(x-640.0)/640
			var t=230+71*i-edge*105+98*n.get_noise_2d(x*0.65,i*479)+18*n.get_noise_2d(x*4,i*117)
			layer.append(t)
		heights.append(layer)
	for x in 1280:
		for y in 720:
			var r=Vector2(x-640,y-300).length()
			var fog=n.get_noise_2d(x*.45,y*1.7)
			var v=clampf(1.08-r/550+fog*.24,0,1)
			var c=Color("081c23").lerp(Color("83ab98"),v)
			if r<161: c=c.lerp(Color("ffcf74"),.65+fog*.26)
			for i in 6:
				var h=y-heights[i][x]
				if h>0:
					var a=clampf(.15+h/140+fog*.48,0,1)
					c=c.lerp(Color("031722").lerp(Color("619d91"),a),.45+i*.1)
			var grain=rng.randf_range(-.025,.025)
			c=c.lerp(ink,clampf((y-415)/180.0,0,1)*.95)
			c+=Color(grain,grain,grain,0)
			img.set_pixel(x,y,c)
	img.save_png("res://mountains.png")
	var icon=Image.new()
	icon.load_svg_from_string(FileAccess.get_file_as_string("res://icon.svg"))
	icon.save_png("res://splash.png")
	quit()

