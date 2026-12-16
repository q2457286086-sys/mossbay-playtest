'use strict';
const $=key=>document.getElementById(key)
const stamps={"burst":[0,200,400,600,800,1000,1200,1400,1600,1800,2000,2200,2400],"combo":[0,200,400,600,800,1000,1200,1400,1600,1800,2000,2200,2400,2600,2800],"deal":[0,70,140,210,280,350,420,490],"pair":[0,200,400,600,800,1000,1200,1400,1600,1800,2000,2200],"rise":[0,200,400,600,800,1000,1200,1400,1600,1800]}
const clips={
 deal:['发牌','八张入手','牌从右下方依次飞来，翻到正面才显示数字。左上角看能否成阵，底部看每张牌能加多少分。','先找相同的数字。\n一手最多可以选 5 张。','intro',4],
 pair:['一对','两张露，36 分','点两张 1，组成一对。结算先亮出阵法，随后逐张加分，最后把 36 分送入进度条。','一对底分 10，倍率 2\n两张露各加 4\n18 × 2 = 36','intro',4],
 combo:['护盾连招','三才 · 引雷入阵','聚灵阵先把三才的底分提高到 63。三张露、盾和引雷针加到 83。紫电葫芦将倍率加到 3.65。盾抵消风险，雷照常翻倍。','30 × 2.1 + 12 + 3 + 5 = 83\n(3 + 0.65) × 2 = 7.3\n83 × 7.3 ≈ 606','combo',8],
 burst:['爆雷','五雷阵 · 必爆保半','五张雷让倍率连翻五次。这一阵必爆，闪电命中时保留一半得分，下一关增加一张雷。','100 × 32 = 3,200\n保留一半，实收 1,600','thunder',9],
 rise:['飞升','天门开 · 第二引','这是同一试阵的第二引。第一引抽到泉，第二引命中雷。雷柱落下，牌升向天门，随后可以进入无尽。','100,000 × 1.39 = 139,000\n多得 39,000 分','rise',5]
}
function button(label,cb){let b=document.createElement('button');b.type='button';b.textContent=label;b.onclick=cb;return b}
function active(parent,b){for(const node of $(parent).children)node.setAttribute('aria-pressed',String(node===b))}
let current='combo',frame=0,running=0,ready=0,token=0
function src(key,i){return 'frames/'+key+'-'+String(stamps[key][i]).padStart(4,'0')+'.jpg'}
function stop(){
 clearTimeout(running);running=0;token++;$('play').textContent='播放'
}
function set(i,auto=false){
 if(!auto)stop()
 let times=stamps[current];frame=(i+times.length)%times.length
 $('still').src=src(current,frame)
 $('still').alt=clips[current][1]+'，第 '+times[frame]+' 毫秒'
 $('time').value=times[frame]+' ms'
 $('slider').value=frame
 $('counter').textContent=(frame+1)+' / '+times.length
 let activeThumb=$('thumbs').children[frame]
 active('thumbs',activeThumb)
 const thumbs=$('thumbs'),a=activeThumb.getBoundingClientRect(),b=thumbs.getBoundingClientRect()
 if(a.left<b.left||a.right>b.right)thumbs.scrollLeft+=a.left-b.left-(b.width-a.width)/2
}
function take(k,b){
 current=k;active('takes',b)
 let t=stamps[k],x=clips[k]
 $('slider').max=t.length-1
 $('period').textContent=t.length+' 帧　·　间隔 '+t[1]+' 毫秒'
 $('chapter').textContent=x[1];$('why').textContent=x[2];$('formula').textContent=x[3]
 $('launch').href='../?trial='+x[4]
 $('thumbs').replaceChildren()
 t.forEach((stamp,i)=>{
  const q=button(stamp+' ms',()=>set(i))
  const image=new Image(128,72);image.alt='';image.loading='lazy';image.src=src(k,i);q.prepend(image)
  $('thumbs').appendChild(q)
 })
 set(x[5])
}
for(let [k,d] of Object.entries(clips)){
 const b=button(d[0],()=>take(k,b));$('takes').appendChild(b)
 if(k==='combo')take(k,b)
}
$('slider').oninput=e=>set(Number(e.target.value))
$('next').onclick=()=>set(frame+1);$('prev').onclick=()=>set(frame-1)
$('play').onclick=async()=>{
 if(running){stop();return}
 let key=++token
 running=-1;$('play').textContent='暂停'
 await Promise.all(Array.from($('thumbs').querySelectorAll('img'), im=>{im.loading="eager";return im.decode().catch(()=>null)}))
 if(key!==token)return
 let times=stamps[current];set(0,true)
 function step(){
  if(key!==token)return
  if(frame+1===times.length){stop();return}
  running=setTimeout(()=>{set(frame+1,true);step()},Math.max(142,times[1]))
 }
 step()
}
document.addEventListener('visibilitychange',()=>{if(document.hidden)stop()})
const sounds={cast:'出牌',stroke:'逐张计分',guard:'护盾',pluck:'琴弦',palm:'落掌',break:'爆雷',money:'成交',heaven:'飞升'}
for(let [key,name] of Object.entries(sounds)){
 const b=button('▷ '+name,()=>{let p=$('sample');p.pause();p.src='voice/'+key+'.wav';p.volume=.68;active('sounds',b);p.play().catch(()=>{});p.setAttribute('aria-label',name+'音效')})
 $('sounds').append(b)
}
$('sample').onplay=()=>document.querySelector('video').pause()
$('sample').onended=()=>active('sounds',null)
document.querySelector('video').addEventListener('play',()=>{$('sample').pause();stop()})
let imgs=[...document.querySelectorAll('.gallery a')],group,selected=0
function filter(section,b){
 group=imgs.filter(a=>a.dataset.group===section)
 imgs.forEach(a=>a.hidden=!group.includes(a))
 active('scenes',b)
}
for(const label of new Set(imgs.map(a=>a.dataset.group))){
 const b=button(label,()=>filter(label,b))
 $('scenes').append(b)
}
$('scenes').firstChild.click()
function open(i){
 selected=(group.length+i)%group.length
 const a=group[selected]
 $('full').src=a.href
 $('full').alt=a.textContent
 $('source').href=a.href
 $('caption').textContent=a.textContent
 if(!$('light').open)$('light').showModal()
}
imgs.forEach(a=>a.addEventListener('click',ev=>{if(ev.metaKey||ev.ctrlKey||ev.shiftKey)return;ev.preventDefault();open(group.indexOf(a))}))
$('done').onclick=()=>$('light').close()
$('light').onclick=e=>{if(e.target===$('light')&&e.clientY<e.currentTarget.getBoundingClientRect().top)$('light').close()}
$('back').onclick=()=>open(selected-1)
$('advance').onclick=()=>open(selected+1)
document.addEventListener('keydown',e=>{
 if(!['ArrowLeft','ArrowRight'].includes(e.key)||e.target.matches('input,video,audio'))return
 let diff=e.key==='ArrowLeft'?-1:1
 if($('light').open){e.preventDefault();open(selected+diff);return}
 let r=$('screen').getBoundingClientRect()
 if(r.bottom>innerHeight*.3&&r.top<innerHeight*.7){e.preventDefault();set(frame+diff)}
})
