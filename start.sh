#!/usr/bin/env bash
set -euo pipefail

PROJECT_DIR="$(cd "$(dirname "${BASH_SOURCE[0]}")" && pwd)"
cd "$PROJECT_DIR"
PORT="${PORT:-3000}"
[[ "$PORT" =~ ^[0-9]+$ ]] || { echo "PORT must be numeric: $PORT" >&2; exit 1; }
export PORT PROJECT_DIR
BUILD_DIR="${BUILD_DIR:-dist}"
export BUILD_DIR

timed() { /usr/bin/time -p "$@"; }

# Build existing projects when present; this repository currently has no app manifest,
# so the self-contained dinosaur arena is generated into the in-project static build.
if [[ -f package.json ]]; then
  if [[ -f package-lock.json ]]; then timed npm ci; else timed npm install; fi
  if timed node -e 'process.exit(require("./package.json").scripts?.build ? 0 : 1)'; then
    timed npm run build
  fi
fi

case "$BUILD_DIR" in
  /*|*..*) echo "BUILD_DIR must be a safe project-relative directory" >&2; exit 1 ;;
esac
STATIC_DIR="$PROJECT_DIR/$BUILD_DIR"
timed mkdir -p "$STATIC_DIR"

if [[ -f "$STATIC_DIR/index.html" ]]; then
  echo "Using existing static build at $STATIC_DIR"
elif [[ -f index.html ]]; then
  timed cp index.html "$STATIC_DIR/index.html"
else
  timed tee "$STATIC_DIR/index.html" >/dev/null <<'GAME_HTML'
<!doctype html>
<html lang="en">
<head>
<meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1,maximum-scale=1,user-scalable=no"><meta name="theme-color" content="#07100f">
<title>FERAL — Cretaceous Clash</title>
<style>
@import url('https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@500;600;700;800;900&family=DM+Mono:wght@400;500&display=swap');
:root{color-scheme:dark;--acid:#d8ff47;--coral:#ff6b50;--ink:#07100f;--muted:#9bb0a0}*{box-sizing:border-box}body{margin:0;min-height:100vh;background:radial-gradient(ellipse at 50% -20%,#28453a 0,#111d19 42%,#07100f 78%);color:#f3f5e9;font-family:'DM Mono',monospace;display:flex;justify-content:center;overflow-x:hidden}.wrap{width:min(1120px,100%);padding:22px 28px 20px}.top{display:flex;align-items:center;justify-content:space-between;margin-bottom:14px}.brand{font:900 25px 'Barlow Condensed',sans-serif;letter-spacing:.16em}.brand em{color:var(--acid);font-style:normal}.season{font-size:10px;color:#a6b3a5;letter-spacing:.2em}.gamebox{position:relative;border:1px solid #536459;border-radius:8px;overflow:hidden;background:#101b17;box-shadow:0 20px 70px #0009}.hud{position:absolute;z-index:2;left:0;right:0;top:0;padding:17px 20px;display:grid;grid-template-columns:1fr 92px 1fr;gap:14px;align-items:center;background:linear-gradient(#08100fe8,transparent)}.fighter{min-width:0}.fighter.opponent{text-align:right}.name{display:flex;gap:8px;align-items:baseline;font:800 21px 'Barlow Condensed',sans-serif;letter-spacing:.04em}.opponent .name{justify-content:flex-end}.tag{font:10px 'DM Mono',monospace;letter-spacing:.14em;color:#a6b3a5}.bar{height:9px;margin-top:8px;background:#1f2c26;border:1px solid #425247;transform:skewX(-11deg);overflow:hidden}.bar i{display:block;width:100%;height:100%;background:linear-gradient(90deg,#96c82c,var(--acid));transition:width .18s}.opponent .bar i{margin-left:auto;background:linear-gradient(90deg,#ff9a54,var(--coral))}.round{text-align:center}.round small{display:block;color:#9bad9d;font-size:9px;letter-spacing:.2em}.timer{font:700 27px 'Barlow Condensed',sans-serif;color:var(--acid);line-height:1.15}.arena{display:block;width:100%;aspect-ratio:1000/500;touch-action:none}.splash{position:absolute;inset:0;z-index:3;display:grid;place-items:center;background:linear-gradient(90deg,#07100fd9,#07100f83,#07100fd9);text-align:center;transition:opacity .25s}.splash.hidden{opacity:0;pointer-events:none}.intro{padding:24px}.eyebrow{font-size:10px;letter-spacing:.3em;color:var(--acid)}h1{font:900 clamp(48px,8vw,88px)/.86 'Barlow Condensed',sans-serif;letter-spacing:-.02em;margin:12px 0 15px;text-shadow:0 5px 0 #0008}h1 span{color:var(--acid)}.intro p{font-size:11px;color:#c5cec2;line-height:1.7;margin:0 auto 20px}.play{border:0;background:var(--acid);color:#122013;padding:12px 27px;font:900 18px 'Barlow Condensed',sans-serif;letter-spacing:.12em;cursor:pointer;clip-path:polygon(5% 0,100% 0,95% 100%,0 100%);transition:transform .15s,filter .15s}.play:hover{transform:translateY(-2px);filter:brightness(1.08)}.below{display:grid;grid-template-columns:1fr auto;align-items:center;gap:20px;padding:13px 3px 0}.controls{display:flex;gap:18px;flex-wrap:wrap;font-size:10px;color:#a8b7aa}.controls b{color:#eaf1e4;font-weight:500}.controls span{white-space:nowrap}.status{font-size:9px;letter-spacing:.18em;color:var(--acid);text-align:right}.touch{display:none;grid-template-columns:repeat(5,1fr);gap:8px;margin-top:12px}.touch button{min-height:48px;border:1px solid #46584b;border-radius:5px;background:#14211bdc;color:#ecf0e2;font:700 11px 'DM Mono',monospace;touch-action:none}.touch button:active,.touch button.on{background:#40511f;border-color:var(--acid);color:var(--acid)}.touch button small{display:block;font:9px 'DM Mono',monospace;color:#9cac9d;margin-top:3px}.foot{margin-top:14px;display:flex;justify-content:space-between;color:#697a6d;font-size:9px;letter-spacing:.12em}.foot strong{font-weight:500;color:#a4b49f}@media(max-width:650px){.wrap{padding:12px 12px 16px}.top{margin-bottom:9px}.brand{font-size:21px}.season{font-size:8px}.hud{padding:10px 10px;grid-template-columns:1fr 55px 1fr;gap:8px}.name{font-size:15px}.tag{font-size:8px}.bar{height:7px;margin-top:5px}.timer{font-size:22px}.round small{font-size:7px}.below{display:block;padding-top:10px}.controls{display:none}.status{text-align:center;font-size:8px}.touch{display:grid}.foot{font-size:8px;margin-top:11px}.intro p{font-size:10px}h1{font-size:54px}.play{padding:10px 22px}}
</style>
</head>
<body><main class="wrap" id="game" data-game-ready="true">
<header class="top"><div class="brand">FERAL<em> / </em>FIGHT CLUB</div><div class="season">PRIMAL ARENA · EST. 66M BCE</div></header>
<section class="gamebox" aria-label="Dinosaur fighting game">
<div class="hud"><div class="fighter"><div class="name">RIPTOR <span class="tag">THE RED MAW</span></div><div class="bar"><i id="hp1"></i></div></div><div class="round"><small>ROUND 01</small><div class="timer" id="timer">60</div></div><div class="fighter opponent"><div class="name"><span class="tag">THE IRON JAW</span>DOZER</div><div class="bar"><i id="hp2"></i></div></div></div>
<canvas class="arena" id="arena" width="1000" height="500" aria-label="Riptor battles Dozer in a volcanic jungle"></canvas>
<div class="splash" id="splash"><div class="intro"><div class="eyebrow">ONE ARENA. TWO APEX PREDATORS.</div><h1>TEETH OUT.<br><span>NO MERCY.</span></h1><p>Fight for the last patch of dry land.<br>MOVE <b>A / D</b> &nbsp; JUMP <b>W</b> &nbsp; BITE <b>J</b> &nbsp; TAIL WHIP <b>K</b></p><button class="play" id="play">ENTER THE ARENA&nbsp; ↗</button></div></div>
</section>
<div class="below"><div class="controls"><span><b>A / D</b> &nbsp;MOVE</span><span><b>W</b> &nbsp;JUMP</span><span><b>J</b> &nbsp;BITE</span><span><b>K</b> &nbsp;TAIL WHIP</span><span><b>L</b> &nbsp;ROAR</span></div><div class="status" id="status">CHOOSE YOUR MOMENT. MAKE IT COUNT.</div></div>
<div class="touch" aria-label="Touch fight controls"><button data-key="a">◀<small>MOVE</small></button><button data-key="w">▲<small>JUMP</small></button><button data-hit="bite">BITE<small>J</small></button><button data-hit="tail">TAIL<small>K</small></button><button data-key="d">▶<small>MOVE</small></button></div>
<footer class="foot"><span>AN UNFAIR FIGHT IN A HOSTILE WORLD</span><strong>NO PREHISTORIC PARKING</strong></footer>
</main>
<script>
(()=>{'use strict';const c=document.querySelector('#arena'),x=c.getContext('2d'),W=1000,H=500,ui={hp1:document.querySelector('#hp1'),hp2:document.querySelector('#hp2'),timer:document.querySelector('#timer'),status:document.querySelector('#status'),splash:document.querySelector('#splash')};let live=false,last=0,seconds=60,keys={},dust=[],shake=0;const p={x:270,y:375,vx:0,vy:0,hp:100,face:1,act:'idle',at:0,ground:true,stun:0},e={x:720,y:375,vx:0,vy:0,hp:100,face:-1,act:'idle',at:0,ground:true,stun:0,ai:0};
function reset(){Object.assign(p,{x:270,y:375,vx:0,vy:0,hp:100,face:1,act:'idle',at:0,ground:true,stun:0});Object.assign(e,{x:720,y:375,vx:0,vy:0,hp:100,face:-1,act:'idle',at:0,ground:true,stun:0,ai:.5});seconds=60;live=true;ui.status.textContent='FIGHT! RIPTOR, MAKE YOUR MOVE.';ui.splash.classList.add('hidden');last=performance.now()}
document.querySelector('#play').addEventListener('click',reset);window.addEventListener('keydown',ev=>{let k=ev.key.toLowerCase();if([' ','arrowleft','arrowright','arrowup'].includes(k))ev.preventDefault();keys[k]=true;if(!live&&(k==='enter'||k===' '))reset();if(live&&['j','k','l'].includes(k)&&!ev.repeat)attack(p,k==='j'?'bite':k==='k'?'tail':'roar')});window.addEventListener('keyup',ev=>keys[ev.key.toLowerCase()]=false);
document.querySelectorAll('.touch button').forEach(b=>{b.addEventListener('pointerdown',ev=>{ev.preventDefault();b.classList.add('on');if(b.dataset.key)keys[b.dataset.key]=true;if(b.dataset.hit&&live)attack(p,b.dataset.hit)});for(const n of ['pointerup','pointercancel','lostpointercapture'])b.addEventListener(n,()=>{b.classList.remove('on');if(b.dataset.key)keys[b.dataset.key]=false})});
function attack(d,kind){if(!live||d.stun>0)return;d.act=kind;d.at=kind==='roar'?.7:.32;if(d===p&&kind!=='roar'){const reach=kind==='bite'?118:155,hit=Math.abs((e.x-p.x)-p.face*reach*.55)<reach*.55+30&&Math.abs(e.y-p.y)<100;if(hit&&Math.sign(e.x-p.x)===p.face){const damage=kind==='bite'?12:17;e.hp=Math.max(0,e.hp-damage);e.stun=.38;e.vx=p.face*(kind==='bite'?210:290);shake=kind==='bite'?5:10;for(let i=0;i<14;i++)dust.push({x:e.x,y:e.y-55,vx:(Math.random()-.5)*250,vy:-Math.random()*180,life:.5,color:i%2?'#d8ff47':'#ff7755'});ui.status.textContent=kind==='bite'?'CLEAN BITE! THE CROWD GOES WILD.':'TAIL WHIP! THAT ONE LANDED.'}}}
function update(dt){if(!live)return;seconds=Math.max(0,seconds-dt);ui.timer.textContent=Math.ceil(seconds);if(seconds===0||p.hp===0||e.hp===0){live=false;ui.status.textContent=p.hp===0?'DOZER TAKES THE ARENA. TAP ENTER TO REMATCH.':e.hp===0?'RIPTOR RULES THE WASTELAND! TAP ENTER TO REMATCH.':'TIME! MOST HEALTH TAKES THE CROWN.';return}p.face=e.x>=p.x?1:-1;e.face=-p.face;if(p.stun>0)p.stun-=dt;else{let move=(keys.d||keys.arrowright?1:0)-(keys.a||keys.arrowleft?1:0);p.vx=move*250;if(move&&p.ground&&p.act==='idle')p.act='walk';if(!move&&p.act==='walk')p.act='idle';if((keys.w||keys.arrowup)&&p.ground){p.vy=-520;p.ground=false;p.act='jump'}}if(e.stun>0)e.stun-=dt;else{e.ai-=dt;const gap=p.x-e.x,dir=Math.sign(gap);e.vx=Math.abs(gap)>115?dir*145:0;if(e.ai<=0&&Math.abs(gap)<175){attack(e,Math.random()<.57?'bite':'tail');e.ai=.95+Math.random()*.8}else if(e.ai<=0)e.ai=.4}for(const d of [p,e]){d.x+=d.vx*dt;d.y+=d.vy*dt;d.vy+=1250*dt;if(d.y>=375){d.y=375;d.vy=0;d.ground=true}d.x=Math.max(90,Math.min(910,d.x));if(d.at>0){d.at-=dt;if(d.at<=0&&d.act!=='walk'&&d.act!=='jump')d.act='idle'}if(d.stun>0)d.vx*=Math.pow(.05,dt);else d.vx*=Math.pow(d===p?.001:.025,dt)}if(Math.abs(e.x-p.x)<72){const push=Math.sign(p.x-e.x)||1;p.x+=push*2;p.vx+=push*20}ui.hp1.style.width=p.hp+'%';ui.hp2.style.width=e.hp+'%';dust=dust.filter(q=>(q.life-=dt)>0);dust.forEach(q=>{q.x+=q.vx*dt;q.y+=q.vy*dt;q.vy+=500*dt});shake=Math.max(0,shake-dt*25)}
function tree(px,py,s,col){x.fillStyle=col;x.fillRect(px-5*s,py-90*s,10*s,90*s);x.beginPath();x.moveTo(px,py-160*s);x.lineTo(px-42*s,py-80*s);x.lineTo(px+40*s,py-80*s);x.lineTo(px,py-160*s);x.fill();x.beginPath();x.moveTo(px,py-130*s);x.lineTo(px-35*s,py-55*s);x.lineTo(px+35*s,py-55*s);x.fill()}
function bg(){let g=x.createLinearGradient(0,0,0,H);g.addColorStop(0,'#1c3530');g.addColorStop(.58,'#52634a');g.addColorStop(1,'#253429');x.fillStyle=g;x.fillRect(0,0,W,H);x.fillStyle='#ffb15c';x.beginPath();x.arc(800,120,49,0,7);x.fill();x.fillStyle='#344940';x.beginPath();x.moveTo(0,300);x.lineTo(140,145);x.lineTo(280,300);x.lineTo(455,130);x.lineTo(640,300);x.lineTo(820,155);x.lineTo(1000,310);x.fill();x.fillStyle='#1f3830';x.beginPath();x.moveTo(0,335);x.lineTo(190,205);x.lineTo(375,335);x.lineTo(555,210);x.lineTo(790,345);x.lineTo(930,220);x.lineTo(1000,280);x.lineTo(1000,400);x.lineTo(0,400);x.fill();for(let i=0;i<9;i++){let px=i*135+35;tree(px,383,.62+(i%3)*.17,i%2?'#182e27':'#203a30')}let floor=x.createLinearGradient(0,375,0,500);floor.addColorStop(0,'#5c4532');floor.addColorStop(1,'#171c17');x.fillStyle=floor;x.fillRect(0,375,W,125);x.strokeStyle='#c48c4d';x.lineWidth=2;x.beginPath();x.moveTo(0,376);x.lineTo(W,376);x.stroke();for(let i=0;i<18;i++){let xx=(i*173+42)%W, yy=397+(i*37)%85;x.fillStyle=i%2?'#9c7042':'#48604a';x.fillRect(xx,yy,3+(i%3)*2,2)}}
function dino(d,enemy){x.save();x.translate(d.x,d.y);x.scale(d.face,1);let flash=d.stun>0&&Math.floor(performance.now()/65)%2===0,skin=flash?'#f2df9e':enemy?'#697b60':'#ba5140',dark=enemy?'#34483b':'#702e2d',light=enemy?'#aab27c':'#ee9360',walk=Math.sin(performance.now()/75+(enemy?2:0))*(d.act==='walk'?8:2),lean=d.act==='bite'?8:d.act==='tail'?-7:0;x.rotate(lean*.009);x.fillStyle='#0007';x.beginPath();x.ellipse(0,0,86,13,0,0,7);x.fill();
// tail and long torso
x.fillStyle=dark;x.beginPath();x.moveTo(-44,-77);x.quadraticCurveTo(-100,-100,-160,-54);x.quadraticCurveTo(-109,-46,-57,-54);x.closePath();x.fill();x.fillStyle=skin;x.beginPath();x.ellipse(-5,-70,67,40,0,0,7);x.fill();
// legs
for(let i=0;i<2;i++){let off=i?15:-23;x.fillStyle=i?dark:skin;x.beginPath();x.moveTo(-36+off,-52);x.lineTo(-27+off,walk);x.lineTo(-43+off,0);x.lineTo(-6+off,0);x.lineTo(0+off,-51);x.fill();x.fillStyle=light;x.fillRect(-45+off,-2,40,5)}
// neck and head
x.fillStyle=skin;x.beginPath();x.moveTo(24,-91);x.quadraticCurveTo(45,-138,71,-128);x.lineTo(91,-119);x.lineTo(81,-93);x.lineTo(53,-83);x.closePath();x.fill();x.beginPath();x.ellipse(75,-132,38,25,-.17,0,7);x.fill();if(d.act==='bite'&&d.at>.12){x.fillStyle='#ffdfab';x.beginPath();x.moveTo(80,-115);x.lineTo(115,-102);x.lineTo(76,-101);x.fill()}else{x.fillStyle=dark;x.beginPath();x.moveTo(70,-114);x.lineTo(113,-113);x.lineTo(80,-103);x.fill()}x.fillStyle='#f6d84b';x.beginPath();x.arc(87,-138,6,0,7);x.fill();x.fillStyle='#1a2017';x.beginPath();x.arc(89,-138,2.4,0,7);x.fill();
// back plates
x.fillStyle=light;for(let i=0;i<5;i++){let xx=-44+i*19;x.beginPath();x.moveTo(xx,-96);x.lineTo(xx+8,-120+(i%2)*5);x.lineTo(xx+17,-94);x.fill()}if(d.act==='roar'){x.fillStyle='#ff9f61';x.globalAlpha=.35+Math.random()*.25;x.beginPath();x.arc(125,-139,38+Math.random()*8,-.7,.7);x.fill();x.globalAlpha=1}if(d.act==='tail'){x.strokeStyle='#f9db67';x.lineWidth=6;x.beginPath();x.arc(-70,-58,83,-.5,.5);x.stroke()}x.restore()}
function draw(){x.save();if(shake)x.translate((Math.random()-.5)*shake,(Math.random()-.5)*shake);bg();dino(p,false);dino(e,true);for(const q of dust){x.globalAlpha=Math.min(1,q.life*2);x.fillStyle=q.color;x.beginPath();x.arc(q.x,q.y,3+q.life*4,0,7);x.fill()}x.globalAlpha=1;x.restore();requestAnimationFrame(draw)}function loop(now){let dt=Math.min(.034,(now-last)/1000||0);last=now;update(dt);requestAnimationFrame(loop)}
function size(){let r=c.getBoundingClientRect();let d=Math.min(devicePixelRatio||1,2);c.width=Math.round(r.width*d);c.height=Math.round(r.height*d);x.setTransform(c.width/W,0,0,c.height/H,0,0)}new ResizeObserver(size).observe(c);size();draw();requestAnimationFrame(loop);})();
</script></body></html>
GAME_HTML
fi

[[ -s "$STATIC_DIR/index.html" ]] || { echo "Build did not produce index.html" >&2; exit 1; }
if [[ -n "${OPENCODE_WEB_DIR:-}" ]]; then
  timed mkdir -p "$OPENCODE_WEB_DIR"
  timed node -e 'const fs=require("node:fs"); fs.writeFileSync(process.argv[1], JSON.stringify({project:process.env.PROJECT_DIR,directory:process.argv[2]}))' \
    "$OPENCODE_WEB_DIR/deployment-output.json" "$STATIC_DIR"
fi

# Node's built-in HTTP server keeps the app in the foreground for the controller's tmux session.
timed node -e '
const http = require("node:http"), fs = require("node:fs"), path = require("node:path");
const root = path.resolve(process.env.PROJECT_DIR, process.env.BUILD_DIR || "dist");
const types = { ".html":"text/html; charset=utf-8", ".css":"text/css; charset=utf-8", ".js":"text/javascript; charset=utf-8", ".png":"image/png", ".svg":"image/svg+xml", ".ico":"image/x-icon" };
http.createServer((req,res) => {
  let pathname; try { pathname = decodeURIComponent(new URL(req.url, "http://localhost").pathname); } catch { res.writeHead(400).end("Bad request"); return; }
  let file = path.resolve(root, "." + pathname);
  if (!file.startsWith(root + path.sep) && file !== root) { res.writeHead(403).end("Forbidden"); return; }
  try { if (fs.statSync(file).isDirectory()) file = path.join(file, "index.html"); } catch {}
  fs.readFile(file, (err, body) => {
    if (err) { fs.readFile(path.join(root,"index.html"),(fallback,e)=>{ if(e){res.writeHead(404).end("Not found");return;} res.writeHead(200,{"Content-Type":"text/html; charset=utf-8","Cache-Control":"no-store"}).end(fallback); }); return; }
    res.writeHead(200,{"Content-Type":types[path.extname(file)]||"application/octet-stream","Cache-Control":"no-store"}).end(body);
  });
}).listen(Number(process.env.PORT), "0.0.0.0", () => console.log(`Dinosaur arena serving ${root} on port ${process.env.PORT}`));
'
