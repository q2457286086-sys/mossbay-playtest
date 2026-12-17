'use strict';
const proof=[
 ['追引','chase',[
  ['chase','入阵','三才，先拿稳 209 分','这一手打出三张露和一面盾。按 C 追一张，或按空格收手。试阵公开了下一张，正式局需要用预知、法宝或道誓才能看见。'],
  ['chase1','第一张','追到泉，209 → 347','牌面增加基数，额外倍率 +0.45。「扶摇扇」同时让终算从 1 变成 1.105。'],
  ['chase2','第二张','雷落盾碎，347 → 773','盾抵掉这一张雷，挡雷增幅与「避雷鼎」一起生效。下一张是海。盾已耗尽，之后再遇雷就会丢掉整手。'],
  ['chase3','第三张','现在收手能拿 2,026 分','海入阵，「逐浪舟」因追得两张灵气被触发。预知显示下一张必为雷，右侧显示实爆率 100%。'],
  ['bust','第四张','再追一次，整手归零','此处故意追到第四张，实收 0 分并欠一笔雷债。此前已经收下的分数保留。普通出手的锁仓与保底不拦追引爆雷。']
 ]],
 ['排序与共鸣','order',[
  ['order','换位前','先看眼前这 1,740 分','「叠云塔」需要倍率至少为 5。此时轮到它时倍率只有 3.65，后面的点金笔来迟了一步。点金笔已选中，按一次向左移即可换位。'],
  ['order2','换位后','同一手，预览变为 3,351 分','点金笔把倍率推至 5.03，叠云塔触发。回澜镜复制叠云塔，又刚好让叠浪充满三格，额外重放一次。'],
  ['explain','分数明细','终算乘数升至 6.484','出手雷提供 ×2，叠云塔、映照、共鸣再乘三次 1.48。各步终算取三位小数。点分数可看整手的触发顺序。'],
  ['formation','出手','一雷一盾，出手爆率为零','这一手的盾抵掉了出手雷。盾不会在追引时重复使用。选择收手，进入逐项结算。'],
  ['tally07','加倍率','先让点金笔生效','灵石转为倍率，先把门槛跨过去。手牌、法宝和道誓的效果用同一条计分记录依次演出。'],
  ['tally08','乘终算','叠云塔为终算乘上 1.48','条件在轮到当前法宝时检查。改动顺序会改变后续法宝能否触发。'],
  ['tally10','共鸣','重放数值，不会重复成长','镜类不能互相复制。被触发的数值法宝连续匹配词条，第三格亮起后就会重放，并清空这个词条的充能。'],
  ['total','入账','这一手实际入账 3,351 分','三段依次为 102.75、5.03、6.484。手牌与排序和预览一致。演出可点按跳过，设置中可切换 1 / 2 / 4 倍速度。']
 ]],
 ['商店与控袋','shop',[
  ['shop1','符箓','每次只摆两种不同符箓','透视、驱雷、重洗、锁仓中随机抽两种。灵匣和预知在同一页。试阵额外备好灵石，方便逐件试用。'],
  ['chest','灵匣','三件中只买一件','先看效果和词条，再决定是否购买。点返回不会扣灵石。法宝槽位已满时仍可查看。'],
  ['shop2','炼牌','净化、炼雷、剔除轮换出现','净化删除一张普通雷，炼雷把一张普通雷改为低风险劫雷，剔除移走一张指定灵气。可以刷新寻找不同选择。'],
  ['forge','重铸','留下成长，换掉词条','选一件法宝，重铸成邻近法宝常常触发的词条，或让起手阵法直接带动充能。'],
  ['remove','净化','买下前再看一眼牌袋','净化减少下一关起的普通雷数量，对经常追引的构筑有帮助，也会减少能主动打出的雷。'],
  ['shop0','法宝','点开商品，再确认购买','阵图同时提高阵基和倍率。离店之前还能调整法宝顺序，下一战继续沿用。']
 ]],
 ['灵根开局','roots',[
  ['roots','六种灵根','一局从牌袋和本命法宝开始','首个常规局从惊蛰出发。每通关一次常规局，依次解锁苍雷、玄岩、鎏金、长风、清涟。试阵可以直接选任一种。'],
  ['roots5','清涟','多两张低阶灵气，养成同数阵','清涟以潮生佩起手，成功打出同数阵会提高之后的倍率加成。六种灵根的牌袋构成与本命法宝均不同。'],
  ['rootsplay','入局','带着自己的本命法宝入关','左上角能查看法宝的触发条件与成长进度，右上角从小劫起就能查看本劫劫主的异象。']
 ]],
 ['道誓与异象','pact',[
  ['pact','劫主之后','三道誓言，选一条走下一劫','每条都给出一项收益和一项代价，持续下一劫的三关。旧誓随本劫结束而失效。'],
  ['pactsel','取舍','选掘金，灵石与目标一起涨','每关多得 3 枚灵石，三关目标都提高 15%。点选后还需确认，随后才进商店。'],
  ['road','预告','还在小劫，就能看到劫主规则','下一劫的牌局提前列出三关目标，劫主牌上显示异象。封顶改为只对超出 ×10 的部分按 58% 计，速决保留三手并调低目标。'],
  ['room','实战','打出前就能核对风险','选牌后随时核对基数、倍率、终算与爆率。卡牌下方显示实际面值，悬停法宝查看触发条件。']
 ]]
];
let group=0, slide=0;
const byId=x=>document.getElementById(x);
function button(title,active,fn){
 const b=document.createElement('button');
 b.type='button';b.textContent=title;b.setAttribute('aria-pressed',String(active));b.onclick=fn;return b
}
function show(g,i){
 const set=proof[g], [file,short,label,copy]=set[2][i];
 group=g;slide=i;
 byId('still').src='shots/'+file+'.jpg';byId('still').alt=label;byId('zoom').href=byId('still').src;
 byId('caption').textContent=label;byId('copy').textContent=copy;
 byId('demo').href='../?trial='+set[1];byId('demo').textContent='试一试'+set[0]+' ↗';
 [...byId('chapters').children].forEach((t,k)=>t.setAttribute('aria-pressed',String(k===g)));
 const c=byId('frames');c.replaceChildren();
 set[2].forEach((s,k)=>c.appendChild(button(s[1],k===i,e=>{show(g,k);byId('frames').children[k].focus({preventScroll:true})})))
}
proof.forEach((p,k)=>{let t=button(p[0],k===0,()=>show(k,0));t.className='tab';byId('chapters').appendChild(t)});
show(0,0);
byId('frames').onkeydown=e=>{
 if(!['ArrowLeft','ArrowRight'].includes(e.key))return;
 e.preventDefault();const n=proof[group][2].length;
 show(group,(slide+n+(e.key==='ArrowRight'?1:-1))%n);byId('frames').children[slide].focus({preventScroll:true});
};
const choose=byId('which');
function graph(){
 const entry=curves[choose.value], pass=entry[1];
 const rate=v=>(v/100).toFixed(2)+'%';
 byId('fdesc').textContent=entry[0]+' · 10,000 局，过第八劫 '+pass[23].toLocaleString('en-US')+' 局';
 let table='';
 for(let i=0;i<8;i++){
  const n=pass[i*3+2],p=rate(n),before=i?pass[i*3-1]:10000, el=document.querySelectorAll('.phase')[i];
  el.querySelector('.flow').style.height=p;
  el.querySelector('b').textContent=p;
  el.querySelector('small').textContent=n.toLocaleString('en-US');
  table+='<tr><td>第 '+(i+1)+' 劫</td><td>'+pass[3*i]+'</td><td>'+pass[3*i+1]+'</td><td>'+n+'</td><td>'+p+'</td><td>'+(n/before*100).toFixed(2)+'%</td></tr>'
 }
 byId('frows').innerHTML=table
}
choose.onchange=graph;graph();
