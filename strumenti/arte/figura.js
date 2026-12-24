// Pennello: ogni massa ha base sfumata, ombra propria, controluce caldo a destra, contorno a spessore variabile
const hx=h=>[1,3,5].map(i=>parseInt(h.substr(i,2),16)),mx=(a,b,t)=>{const p=typeof a==='string'?hx(a):a,q=typeof b==='string'?hx(b):b;return p.map((v,i)=>v+(q[i]-v)*t)},cs=(c,a=1)=>`rgba(${(typeof c==='string'?hx(c):c).map(v=>v|0)},${a})`;
const hh=c=>'#'+c.map(v=>(v|0).toString(16).padStart(2,'0')).join('');
const P2=d=>typeof d==='string'?new Path2D(d):d;
export class Pn{constructor(g){this.g=g}
 m(d,col,o={}){const g=this.g,p=P2(d),sh=o.sh||mx(col,'#1c1846',.52),li=o.li||mx(col,'#fff0c8',.38),b=o.b||[0,0,640,1040];
  if(o.ink!==0){g.lineJoin='round';g.lineCap='round';g.strokeStyle=cs(mx(col,'#160f26',.82));g.lineWidth=o.ink||5;g.stroke(p)}
  const q=g.createLinearGradient(b[0],b[1],b[0]+(b[2]-b[0])*.35,b[3]);q.addColorStop(0,cs(mx(col,'#ffe9c0',.12)));q.addColorStop(.5,cs(col));q.addColorStop(1,cs(mx(col,sh,.55)));g.fillStyle=q;g.fill(p);
  g.save();g.clip(p);const off=(dx,dy,c,a)=>{const s=new Path2D();s.rect(-2600,-3200,6000,6600);s.addPath(p,new DOMMatrix().translate(dx,dy));g.fillStyle=cs(c,a);g.fill(s,'evenodd')};
  const k=o.k??1;off(15*k,-9*k,sh,.55);off(8*k,-5*k,sh,.5);off(-4.5*k,2.5*k,'#ffc27a',o.rim??.8);if(o.f)o.f(g,this,sh,li);g.restore();return p}
 s(d,c,w=2,a=1){const g=this.g;g.strokeStyle=cs(c,a);g.lineWidth=w;g.lineCap='round';g.lineJoin='round';g.stroke(P2(d))}
 f(d,c,a=1){this.g.fillStyle=cs(c,a);this.g.fill(P2(d))}
 // ciocca o piega: curva quadratica che si assottiglia
 t(x0,y0,cx,cy,x1,y1,w,c,a=1,w1=0){const L=[],R=[];for(let i=0;i<=16;i++){const t=i/16,u=1-t,x=u*u*x0+2*u*t*cx+t*t*x1,y=u*u*y0+2*u*t*cy+t*t*y1,dx=2*u*(cx-x0)+2*t*(x1-cx),dy=2*u*(cy-y0)+2*t*(y1-cy),l=Math.hypot(dx,dy)||1,k=(w*(1-t)**.8*(.45+Math.min(1,t*3)*.55)+w1*t)/1;L.push([x-dy/l*k,y+dx/l*k]);R.unshift([x+dy/l*k,y-dx/l*k])}const p=new Path2D();[...L,...R].forEach(([x,y],i)=>i?p.lineTo(x,y):p.moveTo(x,y));p.closePath();if(c)this.f(p,c,a);return p}
 e(x,y,a,b,c,al=1,r=0){const g=this.g;g.fillStyle=cs(c,al);g.beginPath();g.ellipse(x,y,a,b,r,0,7);g.fill()}
}
const folds=(p,L,sh,li)=>{for(const [a,b,c,d,e,f,w] of L){p.t(a,b,c,d,e,f,w,sh,.75);p.t(a-w*1.1,b,c-w*1.1,d,e,f,w*.4,li,.6)}};
export function nora(g,o={}){const p=new Pn(g),{Y='#dd8f2a',INK='#1a1228',SK='#e2a27a',HA='#22404a',PA='#2c4654',BO='#6d4530',ST='#8fb4bd',riga='#2f7f8a',maglia='#dfe9e6',polo='arpione',occhiali=1,corda=1,lenti=0,barba=0,iride,treccia=0}=o;
 // arpione dietro la mano
 const arp=()=>{if(!polo)return;if(polo==='asta'){for(let i=0;i<9;i++){const y=60+i*100;p.m(`M${184+i*2.2} ${y} l11 0 l2.2 100 l-11 0z`,i%2?'#d2574a':'#f0eadc',{k:.25,ink:4})}return}if(polo==='lanterna'){p.m('M186 140 L195 139 L214 962 L204 963Z','#6d4a34',{k:.25,ink:4.5});p.m('M160 60 L216 60 L210 132 L166 132Z','#ffd36a',{k:.2,rim:0,sh:'#ff9a3a'});p.m('M150 62 L188 24 L226 62Z','#4a4650',{k:.3});p.m('M160 130 h56 v14 h-56z','#4a4650',{k:.2});p.s('M188 60 V132 M160 96 H214','#4a4650',4);p.e(188,98,14,20,'#fff6cc');return}if(polo==='remo'){p.m('M184 60 L195 60 L214 962 L204 963Z','#a87a4c',{k:.25,ink:4.5});p.m('M172 -40 C196 -52 208 -40 206 20 L198 90 L184 90 L174 30Z','#a87a4c',{k:.3});return}p.m('M184 96 L193 95 L214 962 L204 963Z','#8a5f3e',{k:.25,ink:4.5});for(const y of [250,262,274,286,520,532,544])p.s(`M${186+(y-96)*.0235} ${y} l12 3`,'#d9c49a',4);
  p.m('M188 2 C197 26 200 44 199 62 L214 82 L200 80 L198 104 L180 104 L178 80 L164 86 L179 62 C178 42 181 24 188 2Z',ST,{k:.35,ink:4.5,f:(g,p)=>{p.f('M188 2 L189 104 L180 104 L178 60Z','#e8f6f6',.75)}});p.m('M178 104 L200 104 L201 122 L179 122Z','#c9973f',{k:.25,ink:4})};
 // capelli dietro
 p.m('M262 130 C250 170 254 214 268 236 C300 252 350 250 384 226 C410 240 440 232 462 214 C430 214 412 196 404 160 L392 110Z',hh(mx(HA,'#0a0a20',.35)),{k:.6});
 // falda del cappotto dietro
 p.m('M262 440 C244 560 228 640 214 716 C260 742 330 730 372 736 C430 742 486 728 536 690 C486 640 440 560 404 440Z','#8a4f24',{k:1,f:(g,p,sh)=>{folds(p,[[330,480,320,600,300,740,12],[392,500,430,620,470,730,14]],sh,'#c98a44')}});
 // gambe
 p.m('M276 470 C262 560 262 640 268 742 L326 744 C332 650 332 580 334 490Z',PA,{f:(g,p,sh,li)=>folds(p,[[318,500,306,560,276,580,9],[322,640,300,664,272,660,8],[270,690,296,706,322,696,7]],sh,li)});
 p.m('M326 482 C334 580 344 650 356 744 L414 736 C410 640 402 560 384 466Z',PA,{f:(g,p,sh,li)=>folds(p,[[342,510,364,570,398,566,9],[350,652,378,676,406,652,8]],sh,li)});
 const boot=(x,s)=>{p.m(`M${x-34} 724 C${x-34} 800 ${x-30} 850 ${x-34} 902 C${x-46-s*8} 926 ${x-58*(s<0?1:.75)} 938 ${x-54*(s<0?1:.75)} 952 L${x+40*(s>0?1.25:.9)} 952 C${x+42*(s>0?1.2:.9)} 926 ${x+34} 906 ${x+30} 880 C${x+34} 830 ${x+36} 780 ${x+34} 720Z`,BO,{f:(g,p,sh,li)=>{folds(p,[[x+22,800,x,826,x-28,812,7],[x+22,858,x,884,x-30,872,8]],sh,li);p.f(`M${x-70} 938 h150 v20 h-150z`,'#2c1c20',.85)}});p.m(`M${x-41} 716 C${x-14} 730 ${x+16} 730 ${x+41} 712 L${x+38} 756 C${x+14} 770 ${x-14} 772 ${x-38} 760Z`,'#96643e',{k:.5});p.m(`M${x-34} 822 L${x+32} 818 L${x+32} 832 L${x-34} 836Z`,'#4a2e26',{k:.2,ink:3});p.f(`M${x-8} 818 h16 v18 h-16z`,'#e0b050')};
 boot(296,-1);boot(388,1);
 // busto
 p.m('M268 250 C262 330 270 400 268 486 C300 500 360 500 394 482 C392 400 398 330 384 250Z',maglia,{f:(g,p,sh,li)=>{if(riga)for(let y=262;y<480;y+=20)p.s(`M262 ${y} Q325 ${y+13} 400 ${y-3}`,riga,7,.9);folds(p,[[300,300,318,360,296,420,7],[362,300,346,370,366,430,8]],sh,li)}});
 // cintura e tasche
 p.m('M264 448 C300 464 360 464 398 444 L399 472 C360 492 300 492 264 476Z','#7a4a30',{k:.4});p.m('M316 452 h30 v32 h-30z','#e3b455',{k:.3,ink:4});p.f('M323 459 h16 v18 h-16z','#5a3424');p.m('M272 468 h36 l3 42 q-20 10 -42 0z','#8d5a38',{k:.4});p.f('M286 484 h9 v9 h-9z','#e3b455');
 // collo
 p.m('M302 196 C303 222 300 234 288 246 L324 284 L366 244 C352 234 350 220 351 194Z',SK,{k:.5,f:(g,p)=>{p.f('M296 196 L360 190 L356 226 C334 244 312 238 298 222Z','#8d4a52',.62)}});p.s('M300 250 Q324 280 356 246','#4a3040',3);p.m('M326 270 c9 5 9 20 -1 27 c-9 -8 -8 -22 1 -27z','#f4ead2',{k:.2,ink:3});
 // cappotto davanti: due falde aperte, mosse dal vento
 p.m('M268 238 C238 246 224 262 220 286 C226 360 240 420 236 470 C228 560 214 640 196 704 C222 722 250 724 272 716 C284 640 292 540 288 470 C286 390 288 320 296 262Z',Y,{f:(g,p,sh,li)=>{folds(p,[[262,470,262,590,232,716,11],[244,330,262,380,250,440,8],[282,500,276,600,262,700,6]],sh,li);p.s('M282 262 C276 330 276 390 278 470 C281 560 272 640 261 716',mx(Y,'#fff2c8',.5),2.5,.9);for(const y of [320,372,424])p.e(270,y,5.5,5.5,'#5a3424')}});
 p.m('M382 236 C412 244 430 260 436 288 C430 360 416 410 420 462 C446 550 500 610 548 654 C520 700 460 726 410 722 C392 650 380 560 376 470 C372 390 372 320 356 260Z',Y,{f:(g,p,sh,li)=>{folds(p,[[402,470,430,580,498,690,13],[388,480,402,610,434,722,8],[412,320,396,370,404,440,8]],sh,li);p.s('M368 262 C380 330 382 390 386 470 C390 560 402 640 420 722',mx(Y,'#fff2c8',.5),2.5,.9)}});
 // cappuccio ripiegato
 p.m('M268 226 C244 232 238 252 252 264 C276 276 298 270 322 300 C344 268 380 276 404 258 C414 244 404 228 380 222 C372 240 350 248 324 276 C300 250 280 246 268 226Z',hh(mx(Y,'#ffffff',.08)),{k:.6});
 // corda a tracolla con ganci
 if(corda){for(const d of [0,1,2]){p.s(`M${392-d*6} ${250+d*3} C${368-d*6} 340 ${318-d*6} 410 ${262-d*3} ${440+d*7}`,'#4a3428',9);p.s(`M${392-d*6} ${250+d*3} C${368-d*6} 340 ${318-d*6} 410 ${262-d*3} ${440+d*7}`,'#d8bf8c',5.5)}p.g.setLineDash([3,7]);p.s('M392 250 C368 340 318 410 262 440','#8d6d44',5.5);p.g.setLineDash([])}
 // braccio destro (a dx di chi guarda), mano sul fianco
 p.m('M408 250 C440 256 456 290 466 340 C474 372 474 388 462 400 C442 424 418 444 402 456 L382 432 C400 412 416 392 424 376 C414 340 404 300 400 280Z',Y,{f:(g,p,sh,li)=>folds(p,[[440,290,432,330,452,372,8],[470,372,444,376,420,384,8],[446,414,426,412,408,424,6]],sh,li)});p.m('M404 424 L418 444 L400 464 L382 442Z',hh(mx(Y,'#6a3a1a',.35)),{k:.3});p.m('M390 440 C404 452 402 470 386 476 C370 480 360 472 364 460 C370 448 380 442 390 440Z','#5a3b30',{k:.35});
 arp();
 // braccio sinistro che impugna l'arpione
 p.m('M246 246 C220 254 206 284 196 328 C186 362 178 384 176 402 L214 420 C224 398 236 380 246 358 C256 330 262 290 262 268Z',Y,{f:(g,p,sh,li)=>folds(p,[[222,280,236,320,214,352,8],[238,350,214,356,192,350,8],[230,382,208,384,186,376,6]],sh,li)});p.m('M172 392 L216 408 L210 432 L168 414Z',hh(mx(Y,'#6a3a1a',.35)),{k:.3});p.m('M170 418 C178 410 204 416 212 426 C216 440 214 456 206 464 C192 470 176 464 170 454 C166 440 166 428 170 418Z','#5a3b30',{k:.4,f:(g,p)=>{for(const y of [430,441,452])p.s(`M168 ${y} q18 6 34 2`,'#2a1820',2.4)}});
 testa(p,{SK,HA,INK,occhiali,lenti,barba,iride,treccia});}
export function testa(p,{SK,HA,INK,occhiali,lenti,barba,iride='#2aa79a',treccia,corti=0,barbaCol,adulto=0}){const g=p.g;
 p.m('M392 142 C404 134 410 150 402 168 C398 178 390 180 388 174Z',SK,{k:.3});
 // viso, girato di poco a sinistra
 p.m('M270 118 C266 146 268 168 278 184 C290 202 304 214 316 216 C338 214 368 196 382 176 C394 152 396 124 390 104 C360 70 290 76 270 118Z',SK,{k:.62,rim:.55,f:(g,p)=>{p.f('M262 96 L400 84 L400 132 C376 142 356 124 330 134 C306 142 290 130 266 142Z','#8d4a52',.42);p.e(296,180,14,7,'#e2605a',.32);p.e(360,176,15,7,'#e2605a',.32)}});
 const occ=(x,w,s)=>{const y=158;g.save();const E=new Path2D(`M${x-w} ${y+2} C${x-w*.7} ${y-15} ${x+w*.6} ${y-16} ${x+w} ${y-2} C${x+w*.8} ${y+13} ${x-w*.6} ${y+14} ${x-w} ${y+2}Z`);p.f(E,'#fbf6f0');g.clip(E);const ix=x-2.5;p.e(ix,y-1,9.6,13,mx(iride,'#101028',.6));p.e(ix,y+2,8,10,iride);p.e(ix,y+6,6,5.5,mx(iride,'#ffffff',.5),.9);p.e(ix,y-1,3.8,5.4,'#08161c');p.f(`M${x-20} ${y-17} h40 v9 h-40z`,'#3a2438',.42);p.e(ix-4,y-6,3.4,4.2,'#ffffff');p.e(ix+4,y+6,1.8,2.2,'#ffffff',.9);g.restore();
  p.s(`M${x-w-1} ${y+2} C${x-w*.7} ${y-16} ${x+w*.6} ${y-17} ${x+w+1} ${y-3}`,INK,4.6);p.t(x+s*w,y-3+(s<0?4:0),x+s*(w+4),y-8,x+s*(w+8),y-10,2.4,INK);p.s(`M${x-w*.6} ${y+12} Q${x} ${y+15} ${x+w*.6} ${y+11}`,'#7a4048',1.6,.8);p.s(`M${x-w*.7} ${y-18} Q${x} ${y-23} ${x+w*.8} ${y-17}`,'#8d4a52',1.4,.8)};
 if(adulto){g.save();g.translate(0,160*.26);g.scale(1,.74);occ(296,12,-1);occ(350,15,1);g.restore();p.t(314,142,298,131,278,140,6,mx(HA,'#10101c',.3),1,2);p.t(332,142,352,130,376,140,6.5,mx(HA,'#10101c',.3),1,2)}else{occ(296,13,-1);occ(350,16.5,1)}
 p.t(311,136,298,129,280,133,3.6,mx(HA,'#10101c',.45),1,1);p.t(334,137,352,127,373,134,4,mx(HA,'#10101c',.45),1,1);
 p.s('M313 170 C309 178 306 183 309 186 C312 188 316 187 318 186','#96505a',2.2);p.e(311,180,1.8,2.6,'#fff0dc',.85);
 p.s('M303 199 C311 197 322 200 334 194','#6a2c3c',2.8);p.t(333,195,337,193,339,190,1.4,'#6a2c3c');p.s('M312 206 Q319 208 326 205','#b06060',1.6,.7);
 if(lenti){for(const[x,a]of[[296,19],[350,22]]){p.s(`M${x-a} 158 a${a} 17 0 1 0 ${2*a} 0 a${a} 17 0 1 0 ${-2*a} 0`,'#7a5424',3);p.e(x,158,a-1,16,'#d8f0ff',.16)}p.s('M315 154 Q322 150 328 154','#7a5424',3)}
 if(barba)p.m('M274 176 C282 186 292 190 304 190 C312 184 324 184 336 188 C352 190 370 182 382 168 C390 200 372 240 330 262 C296 250 274 218 274 176Z',barbaCol||HA,{k:.6,f:(g,p,sh,li)=>{folds(p,[[300,196,304,226,322,256,6],[350,192,346,226,332,258,6],[374,184,368,216,350,236,5]],sh,li);p.f('M304 199 Q320 205 334 197 Q322 194 304 199Z','#5a2434')}});
 if(treccia)for(let i=5;i>=0;i--)p.m(`M${392-i*4} ${190+i*30} c26 -8 34 16 8 40 c-28 -2 -32 -26 -8 -40z`,HA,{k:.4});
 // capelli davanti: massa e ciocche mosse dal vento verso destra
 const cap='M262 150 C246 92 276 48 330 46 C384 44 414 84 408 134 C408 158 404 170 398 178 C396 158 392 146 386 136 C372 128 356 118 346 100 C338 118 318 128 300 130 C286 134 274 142 268 160Z';const W=[[300,84,262,110,252,176,15],[288,104,252,150,264,214,14],[330,76,300,112,282,146,14],[346,78,330,118,316,140,12],[352,76,372,112,404,126,15],[366,78,404,104,420,152,16],[384,108,410,150,428,184,14],[390,130,404,184,452,206,13],[384,150,392,206,424,232,12],[392,96,436,116,462,150,10]];
 if(corti){W.length=0;W.push([300,84,262,104,258,142,14],[288,100,262,120,268,160,10],[326,78,296,104,288,134,13],[340,78,326,104,318,130,13],[352,78,360,104,350,130,13],[366,80,388,104,382,136,13],[384,104,404,130,402,168,11],[384,70,410,72,416,100,10])}const all=new Path2D(cap);for(const w of W)all.addPath(p.t(...w));p.m(all,HA,{k:.7,ink:6,f:(g,p,sh)=>{}});
 for(const w of W){const q=p.t(...w);g.save();g.clip(q);p.t(w[0]+w[6]*.7,w[1],w[2]+w[6]*.7,w[3],w[4],w[5],w[6]*.7,mx(HA,'#14102c',.55),.7);p.t(w[0]-w[6]*.3,w[1]+8,w[2]-w[6]*.3,w[3],w[4],w[5],w[6]*.26,mx(HA,'#e8fff4',.42),.75);g.restore();p.s(q,mx(HA,'#0c0c1c',.75),1.4,.65)}
 p.f('M286 78 C306 60 350 58 374 76 C350 70 312 70 286 78Z',mx(HA,'#f4fff8',.6),.55);if(!corti){p.t(402,120,440,120,470,136,2,HA);p.t(396,170,436,200,474,196,2,HA)}
 if(!occhiali)return;// occhialoni da immersione
 p.m('M256 108 C290 80 368 74 410 98 L411 114 C368 92 292 98 257 124Z','#5a3a2c',{k:.25,ink:4});for(const [x,y,a,r] of [[300,94,21,-.16],[352,88,23,.06]]){p.e(x,y,a+3,17.5+3,'#1a1228',1,r);p.e(x,y,a,17.5,'#c08a3a',1,r);p.e(x-1,y-1.5,a-2.5,15,'#f0c870',.8,r);p.e(x,y,a-5.5,12.5,'#123540',1,r);p.e(x,y+2,a-7.5,9.5,'#2f8f98',.9,r);p.t(x-a+9,y+5,x-6,y-9,x+4,y-9,3.2,'#d8fff4',.85)}p.m('M320 90 h11 v7 h-11z','#8a5a2c',{k:.1,ink:3});
}
// Dal disegno al pixel: riduzione per media, tavolozza limitata, contorno scuro
export function inPixel(cv, w, h, n = 32, occhi = null) {
  const W = cv.width, H = cv.height, s = cv.getContext('2d', { willReadFrequently: true }).getImageData(0, 0, W, H).data, o = [], kx = W / w, ky = H / h;
  for (let y = 0; y < h; y++) for (let x = 0; x < w; x++) { let r = 0, g = 0, b = 0, a = 0, c = 0; for (let j = y * ky | 0; j < (y + 1) * ky; j++) for (let i = x * kx | 0; i < (x + 1) * kx; i++) { const q = (j * W + i) * 4, A = s[q + 3] / 255; r += s[q] * A; g += s[q + 1] * A; b += s[q + 2] * A; a += A; c++; } o.push(a / c > .42 ? [r / a, g / a, b / a] : null); }
  return { w, h, o, occhi };
}
// Tavolozza comune a tutti i fotogrammi di un personaggio: i colori non tremano da una posa all'altra
export function tavolozza(F, n = 36) {
  const px = F.flatMap(f => f.o.filter((c, i) => c && i % 3 === 0)), rg = (q, k) => { let a = 999, b = 0; for (const c of q) { a = Math.min(a, c[k]); b = Math.max(b, c[k]); } return b - a; }, ax = q => { const r = [0, 1, 2].map(k => rg(q, k)); return r.indexOf(Math.max(...r)); }, sp = q => q.length < 2 ? 0 : Math.max(rg(q, 0), rg(q, 1), rg(q, 2)) * Math.pow(q.length, .4);
  const B = [px]; while (B.length < n) { B.sort((a, b) => sp(b) - sp(a)); const q = B.shift(), k = ax(q); q.sort((a, b) => a[k] - b[k]); const m = q.length >> 1; B.push(q.slice(0, m), q.slice(m)); }
  return B.map(q => q.reduce((s, c) => [s[0] + c[0], s[1] + c[1], s[2] + c[2]], [0, 0, 0]).map(v => v / q.length));
}
export function dipingi(f, pal, iride, chiusi, contorno = '#1d1430') {
  const { w, h, o } = f, c = document.createElement('canvas'); c.width = w; c.height = h; const x = c.getContext('2d', { willReadFrequently: true }), I = x.createImageData(w, h);
  o.forEach((p, i) => { if (!p) return; let b = 0, d = 1e9; pal.forEach((q, k) => { const e = (q[0] - p[0]) ** 2 * .9 + (q[1] - p[1]) ** 2 * 1.3 + (q[2] - p[2]) ** 2 * .8; if (e < d) { d = e; b = k; } }); I.data.set([...pal[b].map(v => Math.max(0, Math.min(255, (v - 128) * 1.12 + 134))), 255], i * 4); }); x.putImageData(I, 0, 0);
  x.fillStyle = contorno; for (let j = 0; j < h; j++) for (let i = 0; i < w; i++) if (!o[j * w + i] && [[1, 0], [-1, 0], [0, 1], [0, -1]].some(([a, b]) => i + a >= 0 && i + a < w && j + b >= 0 && j + b < h && o[(j + b) * w + i + a])) x.fillRect(i, j, 1, 1);
  if (f.occhi) { const st = f.stile || {}, cil = st.ciglia || '#1d1430', scuro = '#1d1430', chiara = mx(iride, '#ffffff', .4), fonda = mx(iride, '#140c28', .5);
    for (const [ex, ey, l] of f.occhi) { const X = Math.round(ex), Y = Math.round(ey), s = st.lato ? 1 : l, d = (a, b, k) => { x.fillStyle = typeof k === 'string' ? k : cs(k); x.fillRect(X + a * s, Y + b, 1, 1); }; // a > 0: verso l'esterno del viso
      const alti = st.fem ? 2 : 1;
      if (chiusi) { for (const a of [-1, 0, 1]) d(a, 1, scuro); if (st.fem) d(2, 1, scuro); }
      else if (st.lato) { d(-1, -1, scuro); d(0, -1, scuro); if (st.fem) d(-2, -1, scuro); d(0, 0, scuro); d(-1, 0, '#ffffff'); d(0, 1, fonda); d(-1, 1, '#ffffff'); if (alti > 1) { d(0, 1, iride); d(0, 2, chiara); d(-1, 2, '#e8e0ea'); } else if (!st.eta) d(0, 1, iride); }
      else { for (const a of [-1, 0, 1]) d(a, -1, scuro); if (st.fem) d(2, 0, scuro); d(1, 0, '#ffffff'); d(0, 0, scuro); d(-1, 0, fonda); d(1, 1, alti > 1 ? '#f2ecf4' : '#e8e0ea'); d(0, 1, iride); d(-1, 1, iride); if (alti > 1) { d(0, 2, chiara); d(-1, 2, chiara); d(0, 0, '#ffffff'); d(1, 0, scuro); d(-1, 0, scuro); } }
      const sy = st.fem ? -3 : st.severo ? -2 : -3; for (const a of st.lato ? [-1, 0] : [-1, 0, 1]) d(a, sy + (st.severo && a < 0 ? 1 : 0) + (st.eta && a > 0 ? 1 : 0), cil); } }
  return c;
}
