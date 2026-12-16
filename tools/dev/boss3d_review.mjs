// A file:// review, with only relative image references. Confirm completeness before replacing the page.
import { existsSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { readJson } from '../lib/repo.mjs';

export function writeReview(folder, bosses, styles) {
  const { schema, runs } = readJson(join(folder, 'runs.json'));
  if (schema !== 'gtai.boss3d_review/1' || runs.length !== bosses.length * styles.length) {
    throw Error('Review is incomplete');
  }
  for (const { id } of bosses) {
    const reference = runs.find(r => r.boss === id);
    for (const art of styles) {
      const row = runs.find(r => r.boss === id && r.art === art);
      const label = id + '/' + art;
      if (!row || row.finish < 1 || !row.frames.reveal || !row.frames.phase || !row.frames.finish) {
        throw Error('Missing fight or milestones for ' + label);
      }
      for (const key of ['hp', 'returns', 'finish', 'frames']) {
        if (JSON.stringify(row[key]) !== JSON.stringify(reference[key])) throw Error('Divergence at ' + label + ' / ' + key);
      }
      for (const mark of Object.keys(row.frames)) {
        if (!/^[a-z_]+$/.test(mark) || !existsSync(join(folder, id, art, mark + '.png'))) {
          throw Error('Missing frame ' + label + '/' + mark);
        }
      }
    }
  }
  const file = join(folder, 'index.html');
  const payload = JSON.stringify({ runs, bosses: bosses.map(b => [b.id, b.style]) }).replaceAll('<', '\\u003c');
  writeFileSync(file, page.replace('/*DATA*/', () => payload));
  return file;
}

const page = `<!doctype html>
<html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RTAI • 3D boss workshop</title>
<style>
*{box-sizing:border-box}body{background:#12131b;color:#fff4d8;font:16px/1.45 system-ui,sans-serif;margin:0}
main{width:min(95%,1550px);margin:auto}header,nav,footer,.row{display:flex;align-items:center;justify-content:space-between;flex-wrap:wrap;gap:12px}
h1,h2,p{margin:0}header{padding:24px 0 19px}h1{font:italic 1000 clamp(24px,3vw,40px)/1 Arial;letter-spacing:-.05em;text-transform:uppercase}
h1 span,b,.tag{color:#ffbe47}small,.tag{font:600 13px/1.3 Consolas,monospace;text-transform:uppercase;letter-spacing:.06em}
nav,footer{border-block:1px solid #3b3d45;padding:15px 0}.row{gap:5px;justify-content:flex-start}
button,select{background:#282936;color:#fff3dd;border:1px solid transparent;padding:8px 13px;cursor:pointer;font:600 15px system-ui}
select{color:#80ead6}button:hover,select:hover{border-color:#ffbe47}button[aria-pressed=true]{color:#191822;background:#ffbe47}
section{display:grid;grid-template-columns:repeat(2,minmax(0,1fr));gap:16px;margin:14px 0 22px}
article{min-width:0}article header{padding:5px 0 10px}h2{font:italic 900 23px/1.1 Arial;letter-spacing:-.04em}
a{color:inherit;text-underline-offset:4px}img{display:block;width:100%;aspect-ratio:8/5;background:#23242f}
small,p,footer{color:#b6b7c8}p{font-size:14px;margin-top:8px}footer{margin-bottom:20px;justify-content:flex-start;border-bottom:none;font-size:14px}
@media(max-width:850px){section{grid-template-columns:1fr}button,select{font-size:13px;padding:8px}}
</style>
<main><header><h1><span>RTAI</span> &nbsp;3D Boss Workshop</h1><div class="row"><label for="boss">Opponent &nbsp;</label><select id="boss"></select></div></header>
<nav aria-label="Fight moment"><div class="row" id="beats"></div><small id="status"></small></nav>
<section></section><footer>Godot · fixed 60 Hz pilot · select a frame for full size · use ← and → to step through the fight</footer>
</main><script>
const {runs,bosses}=/*DATA*/;
const get=q=>document.querySelector(q);
const marks={opener:'2D opening',orbit:'Camera turn',reveal:'Reveal',tell:'Wind-up',counter:'Counter',break:'Stagger',phase:'Phase two',slam:'Air slam',finish:'Finish'};
const moves={drop:'Single drop',sweep:'Rotor sweep',sort:'Sorting line',clamp:'Twin press',vent:'Furnace jet',rush:'Piston rush',pulse:'Shockwave'};
for(const [id,title] of Object.entries(moves)){
 marks[id]=title;marks[id+'_tell']=title+' · lock';
}
marks.punish='Punish';marks.slip='Perfect dodge';
const select=get('#boss'); let mark=location.hash.slice(1).split('/')[1]||'reveal',available=[];
for(const [id] of bosses)select.add(new Option(runs.find(r=>r.boss===id).title,id));
if(bosses.some(([id])=>id===location.hash.slice(1).split('/')[0]))select.value=location.hash.slice(1).split('/')[0];
function draw(){
 const list=runs.filter(r=>r.boss===select.value), row=list[0];
 const preferred=bosses.find(([id])=>id===row.boss)[1];
 available=Object.keys(marks).filter(k=>row.frames[k]).sort((a,b)=>row.frames[a]-row.frames[b]);
 if(!available.includes(mark))mark='reveal';
 history.replaceState(null,'','#'+row.boss+'/'+mark);
 get('#beats').replaceChildren();get('section').replaceChildren();
 for(const key of available){
  const btn=document.createElement('button');btn.textContent=marks[key];
  btn.setAttribute('aria-pressed',String(mark===key));btn.onclick=()=>{mark=key;draw();get('[aria-pressed=true]').focus({preventScroll:true})};
  btn.title='Frame '+row.frames[key];get('#beats').append(btn);
 }
 get('#status').textContent='Frame '+row.frames[mark]+' / '+(row.frames[mark]/60).toFixed(2)+' s';
 list.sort((a,b)=>Number(b.art===preferred)-Number(a.art===preferred));
 for(const r of list){
  const item=document.createElement('article');
  item.innerHTML='<header><h2></h2><small></small></header><a target="_blank" rel="noopener"><img></a><p></p>';
  item.querySelector('h2').textContent=r.style;
  const note=item.querySelector('small');
  note.textContent=r.art===preferred?'Default':'View PNG ↗';if(r.art===preferred)note.className='tag';
  const picture=item.querySelector('img');picture.alt=r.title+' / '+r.style+' / '+marks[mark];
  item.querySelector('a').href=picture.src=r.boss+'/'+r.art+'/'+mark+'.png';
  item.querySelector('p').textContent='Victory on frame '+r.finish+' · '+r.hp+' HP remaining';
  get('section').append(item);
 }
}
select.onchange=draw;window.onkeydown=e=>{
 if(e.target===select||e.altKey||e.ctrlKey||e.metaKey||!['ArrowLeft','ArrowRight'].includes(e.key))return;
 e.preventDefault();mark=available[(available.indexOf(mark)+(e.key==='ArrowRight'?1:-1)+available.length)%available.length];draw();
};
draw();
</script></html>`;
