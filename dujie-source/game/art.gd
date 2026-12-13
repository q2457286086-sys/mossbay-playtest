extends Node2D
const gold=Color("e9be73")
const ivory=Color("fff2d0")
const jade=Color("89decc")
const muted=Color("aec8bd")
const red=Color("ff8965")
const ink=Color("081b21")
const font=preload("res://Dujie.otf")
var paper=preload("res://mountains.png")
var time=0.0

func box(x,y,w,h,c):
	draw_rect(Rect2(x,y,w,h),c)

func line(x,y,a,b,c,w=1.0):
	draw_line(Vector2(x,y),Vector2(a,b),c,w,true)

func txt(x,y,s,size,c=ivory,center=false):
	s=str(s)
	if center: x-=font.get_string_size(s,HORIZONTAL_ALIGNMENT_LEFT,-1,size).x/2
	draw_string(font,Vector2(x,y),s,HORIZONTAL_ALIGNMENT_LEFT,-1,size,c)

func gem(x,y,r,c):
	draw_colored_polygon(PackedVector2Array([Vector2(x,y-r),Vector2(x+r,y),Vector2(x,y+r),Vector2(x-r,y)]),c)

func sky():
	draw_texture(paper,Vector2.ZERO)
	for i in 70:
		var x=fposmod(28+421*i+sin(time*.45+i)*18,1280)
		var y=fposmod(577*i-time*(5+i%9),720)
		gem(x,y,1+i%3,Color(gold,.42+.32*sin(i+time)))
	for i in 7:
		var x=370+i*21
		var y=160-6*i+sin(i)*13
		line(x-7,y-2,x,y+2,ink,1.7)
		line(x,y+2,x+5,y-4,ink,1.4)
	for i in 5:
		var x=861
		var y=381+i*14
		var w=13+i*4
		box(x-w*.56,y,w*1.12,15,ink)
		for j in [-1,1]:
			line(x,y-9,x+j*w,y,ink,5)
			line(x+j*w,y,x+j*(w+5),y-4,ink,2)
			box(x+6*j,y+4,2,4,gold)
	line(861,352,861,380,ink,2)
	draw_colored_polygon(PackedVector2Array([Vector2(822,448),Vector2(902,448),Vector2(936,473),Vector2(985,493),Vector2(1010,541),Vector2(797,537),Vector2(755,512),Vector2(807,488)]),ink)
	for r in [175,181]:
		draw_arc(Vector2(640,303),r,0,TAU,160,Color(gold,.52),1.1,true)
	for i in 48:
		var p=Vector2.from_angle(time*.05+i*TAU/48)*178+Vector2(640,303)
		gem(p.x,p.y,4 if i%6==0 else 1.4,gold)

func panel(x,y,w,h):
	box(x,y,w,h,Color("06191ef0"))
	draw_rect(Rect2(x,y,w,h),Color(gold,.38),false)
	for a in [x,x+w]:
		for b in [y,y+h]:
			line(a,b,a+(17 if a==x else -17),b,gold,2)
			line(a,b,a,b+(13 if b==y else -13),gold,2)

func talisman(title,sub,c,flip):
	var f=absf(cos(PI*flip))
	draw_set_transform(Vector2(640,300-16*sin(flip*PI)),0,Vector2(maxf(.015,f),1))
	for k in range(2,-1,-1):
		var b=Vector2(k*6,k*4)
		var poly=PackedVector2Array()
		for p in [Vector2(-79,-126),Vector2(79,-126),Vector2(94,-111),Vector2(94,111),Vector2(79,126),Vector2(-79,126),Vector2(-94,111),Vector2(-94,-111),Vector2(-79,-126)]: poly.append(p+b)
		draw_colored_polygon(poly,Color("0a282d"))
		draw_polyline(poly,c,2,true)
	draw_rect(Rect2(-84,-116,168,232),Color(c,.5),false)
	for i in [-1,1]:
		for j in [-1,1]:
			gem(76*i,108*j,5,c)
			line(76*i,98*j,76*i,77*j,c)
			line(66*i,108*j,44*i,108*j,c)
	for i in 3:
		draw_arc(Vector2(0,-10),65+i*2,-PI*.83+i*.21,PI*.91,100,Color(c,.45),1.5,true)
	gem(0,-92,8,c)
	gem(0,-92,4,ink)
	txt(0,14,title,70 if title.length()==1 else 45,c,true)
	txt(0,93,sub,19,ivory,true)
	draw_set_transform(Vector2.ZERO)
