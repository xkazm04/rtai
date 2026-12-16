#!/usr/bin/env node
// Rebuild the offline concept browser. Generation masters stay outside git.
import { createHash } from 'node:crypto';
import { readFileSync, writeFileSync } from 'node:fs';
import { join } from 'node:path';
import { ROOT, readJson } from '../lib/repo.mjs';

const manifest = readJson(join(ROOT, 'art_src/campaign_modes.manifest.json'));
const folder = join(ROOT, manifest.masters);
const cards = manifest.concepts.map(({ prompt, sha256, ...entry }) => {
  const path = join(folder, entry.file);
  const digest = createHash('sha256').update(readFileSync(path)).digest('hex');
  if (sha256 !== digest) throw Error('Wrong concept image ' + entry.file);
  return entry;
});
for (const item of cards) {
  if (!item.next.every(id => cards.some(c => c.number === id))) throw Error('Unknown route ' + item.name);
}
const page = `<!doctype html>
<html lang="en"><head><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1">
<title>RTAI • The missing shipment</title>
<style>
*{box-sizing:border-box}html{background:#10182c;color:#f7f3e7;font:16px/1.48 "Segoe UI",sans-serif}body{margin:0}
main{width:min(95%,1780px,calc(155vh + 50px));margin:auto}header,.row,nav,footer{display:flex;align-items:center;justify-content:space-between;gap:14px;flex-wrap:wrap}
header{padding:18px 0;border-bottom:1px solid #536280}h1,h2,p{margin:0}h1,i{font:italic 1000 clamp(26px,3vw,49px)/1 Arial;letter-spacing:-.05em;text-transform:uppercase}i{color:#ffbe47;font-size:30px}
button,a{color:inherit;cursor:pointer;background:none;text-decoration:none;font:inherit;border:0;padding:0}
a{text-decoration:underline;text-underline-offset:4px}button:hover,a:hover{color:#67f8e6}button:focus-visible,a:focus-visible{outline:2px solid #fff}
small,b,.cap{font:700 13px/1.35 Consolas,monospace;text-transform:uppercase;letter-spacing:.07em;color:#a6badf}
nav{padding:19px 0}.cap{color:#68f1dc}#count{color:#ffbe47}.arrow{background:#243452;border:1px solid #405782;border-radius:4px;font:bold 24px/1 Arial;padding:9px 16px}
.frame{display:grid;grid-template-columns:minmax(0,1fr) clamp(285px,23vw,370px);gap:clamp(20px,2.1vw,36px);align-items:start}
#image{display:block;width:100%;aspect-ratio:16/9;object-fit:contain;background:#091325}
aside{display:grid;gap:18px}aside>div+div{padding-top:16px;border-top:1px solid #394867}h2{font-size:clamp(20px,1.65vw,28px);line-height:1.13;letter-spacing:-.035em;margin:4px 0 9px}
p{color:#d5dff2;font-size:clamp(14px,1.05vw,17px)}small{display:block;margin-bottom:6px;color:#ffbe47}#links{display:grid;gap:8px;margin-top:12px}
#links button{padding:10px 15px;background:#1f3655;text-align:left;border-left:3px solid #5ae6dd;font-weight:650}#links b{color:#68f1dc;margin-right:12px}
#links button:after{content:"↗";float:right;color:#5ae6dd}
#deck{display:grid;grid-template-columns:repeat(10,minmax(0,1fr));gap:10px;margin:20px 0 24px}
#deck img{display:block;width:100%;aspect-ratio:16/9;object-fit:cover;opacity:.76;margin-bottom:6px}#deck button{text-align:left;font-size:14px;line-height:1.24;align-self:start;font-weight:600}
#deck button[aria-pressed=true],#deck button[aria-pressed=true] b{color:#ffbe47}#deck button[aria-pressed=true] img,#deck button:hover img{outline:3px solid #ffbe47;outline-offset:-3px;opacity:1}
#deck b{display:block;font-size:12px;margin-bottom:1px}
footer{padding:16px 0 22px;border-top:1px solid #38496b;color:#b9c9e6;font-size:14px}
@media(min-width:1001px) and (max-height:850px){header{padding:10px 0}nav{padding:12px 0}aside{gap:12px}aside>div+div{padding-top:10px}#links button{padding:6px 12px}}
@media(max-width:1150px){#deck{grid-template-columns:repeat(5,1fr)}}
@media(max-width:1000px){.frame{grid-template-columns:1fr}aside{grid-template-columns:1fr 1fr;gap:12px}aside>div+div{border:none;padding-top:0}aside>div:last-child{grid-column:1/-1}#links{grid-template-columns:1fr 1fr}}
@media(max-width:600px){header,nav,.row{gap:9px}#deck{grid-template-columns:repeat(2,1fr)}aside,#links{grid-template-columns:1fr}.cap,small,b{font-size:11px}.arrow{font-size:20px;padding:8px 13px}}
</style></head>
<body><main>
<header><div class="row"><i>RTAI</i><strong>The missing shipment</strong></div><div class="cap">Express Blue &nbsp; / &nbsp; Ten campaign concepts</div></header>
<nav><div class="row"><h1 id="title"></h1></div><div class="row"><b id="count"></b>
<button class="arrow" id="prev" aria-label="Previous">←</button><button class="arrow" id="next" aria-label="Next">→</button></div></nav>
<section class="frame"><a id="zoom" target="_blank" rel="noopener"><img id="image" alt=""></a>
<aside><div><small>Proposed mode</small><h2 id="genre"></h2><p id="story"></p></div>
<div><small>First prototype</small><p id="scope"></p></div>
<div><small>Back to the campaign</small><p id="end"></p><div id="links"></div></div></aside></section>
<div id="deck"></div>
<footer><span>AI concept art · proposed gameplay · select the image for full size</span><span>Use ← and → to browse the ten modes</span></footer>
</main><script>
const cards=${JSON.stringify(cards).replaceAll('<', '\\u003c')};
const q=id=>document.getElementById(id);
let index=0;
function go(j){location.hash=cards[(j+cards.length)%cards.length].number}
function button(area,label,fn){const b=document.createElement('button');b.innerHTML=label;b.onclick=fn;q(area).append(b)}
cards.forEach((c,j)=>button('deck','<img alt="" src="'+c.file+'"><b>'+c.number+'</b>'+c.name,()=>go(j)));
function show(){
 index=Math.max(0,cards.findIndex(c=>c.number===location.hash.slice(1)));
 const c=cards[index];q('image').src=q('zoom').href=c.file;
 q('image').alt=c.name+' — '+c.scene;q('genre').textContent=c.genre;q('title').textContent=c.name;
 q('count').textContent=c.number+' / '+cards.length;
 q('story').textContent=c.scene;q('scope').textContent=c.prototype;q('end').textContent=c.outcome;
 q('links').replaceChildren();
 for(const target of c.next){
  const k=cards.findIndex(x=>x.number===target);
  button('links','<b>'+target+'</b>'+cards[k].name,()=>go(k));
 }
 Array.from(q('deck').children).forEach((el,j)=>el.setAttribute('aria-pressed',String(index===j)));
 window.scrollTo(0,0);
}
q('prev').onclick=()=>go(index-1);q('next').onclick=()=>go(index+1);
window.onhashchange=show;window.onkeydown=e=>{
 if(!e.altKey&&!e.ctrlKey&&!e.metaKey&&['ArrowLeft','ArrowRight'].includes(e.key))go(index+(e.key==='ArrowRight'?1:-1));
};
show();
</script></body></html>`;
const output = join(folder, 'index.html');
writeFileSync(output, page);
console.log(output);
