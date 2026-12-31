
{
const BASE='';let NOW=new Date().getFullYear(),EST_TWH=null,NEVER=0;
const $=id=>document.getElementById(id);
const css=getComputedStyle(document.documentElement),cv_=k=>css.getPropertyValue(k).trim();
const TH={};function readTH(){Object.assign(TH,{sea:cv_('--sea'),land:cv_('--mland'),landN:cv_('--mlandn')||cv_('--mland'),border:cv_('--mborder'),sel:cv_('--msel'),selb:cv_('--mselb'),label:cv_('--mlabel')})}
readTH();document.addEventListener('themechange',readTH);
const fmt=d3.format(',');
const RM=matchMedia('(prefers-reduced-motion:reduce)').matches;
const ALIAS={'Czech Republic':'Czechia','UAE':'United Arab Emirates','UK':'United Kingdom','USA':'United States of America'};
const NICE={USA:'the United States',UK:'the United Kingdom',UAE:'the United Arab Emirates'};
const nice=c=>NICE[c]||c,Nice=c=>{const n=nice(c);return n[0].toUpperCase()+n.slice(1)};
const esc=s=>String(s??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const C={run:'#FFBF00',build:'#DF6336',susp:'#9DC1A3',closed:'#C5D7E7'};
const DESIGN=[['PWR','Pressurised water','#FFBF00'],['BWR','Boiling water','#DF6336'],['HW','Heavy water','#9DC1A3'],['OTH','Gas-cooled, graphite, fast','#F4F4F4']];
const designOf=t=>t==='PWR'?'PWR':t==='BWR'?'BWR':['PHWR','HWLWR','SGHWR','HWGCR'].includes(t)?'HW':'OTH';
const AGE=[[0,'Under 10 years','#FFF2CC'],[10,'10–19','#FFE499'],[20,'20–29','#FFD666'],[30,'30–39','#FFC933'],[40,'40 or more','#FFBF00']];
const MON=['Jan','Feb','Mar','Apr','May','Jun','Jul','Aug','Sep','Oct','Nov','Dec'];
const day=s=>{const p=s.split('-');return (+p[2])+' '+MON[+p[1]-1]};
const dec=s=>{if(!s)return null;const p=s.split('-').map(Number);return p[0]+((p[1]||7)-1)/12+((p[2]||15)-1)/365};

let R=[],PL=[],YRS={},EV=[],CUM=null,features=[],byName=new Map(),proj,paths=new Map(),T=d3.zoomIdentity,W=0,H=0,dpr=1,zoom;
let year=new Date().getFullYear(),mode='status',sel={type:'world'},hoverPl=null;
const cv=$('map'),ctx=cv?cv.getContext('2d'):null;

let PERF={},FL={},FF=[];
function st(r,y){const t=y+.9999;
 if(r.tS!=null&&r.tS<=t){if(r.s==='X'&&r.tShut!=null&&r.tShut<=t)return 'closed';const sp=r.tSusp??(r.s==='S'?r.tShut:null);if(sp!=null&&sp<=t)return 'susp';return 'run'}
 if(r.tC!=null&&r.tC<=t){if(r.tShut!=null&&r.tShut<=t)return null;return 'build'}
 return null}
function plantState(p,y){const o={run:0,build:0,susp:0,closed:0,rmw:0,bmw:0,smw:0,cmw:0,units:[]};
 for(const r of p.units){const s=st(r,y);if(!s)continue;o[s]++;o[s[0]+'mw']+=(r.mw||300);o.units.push([r,s])}return o}

Promise.all([fetch('/api/front').then(r=>r.json()),fetch(FRONT.topo).then(r=>r.json())]).then(([D,topo])=>{
 NOW=D.year;NEVER=D.never_operated||0;EST_TWH=D.cum.est;PERF=D.perf;FL=D.fleet;FF=D.fields;EV=D.events;CUM=D.cum;
 R=D.r.map(a=>{const o={};D.cols.forEach((k,i)=>o[k]=a[i]);o.name=(o.plant+' '+o.unit).trim();o.tS=dec(o.start);o.tShut=dec(o.shut);o.tSusp=dec(o.susp);o.tC=dec(o.cs);o.gy=o.grid?+o.grid.slice(0,4):null;o.d=designOf(o.tech);return o});
 const g=d3.group(R.filter(r=>r.lat!=null),r=>r.plant+'|'+r.country);
 PL=[...g].map(([k,units])=>({key:k,name:units[0].plant,country:units[0].country,units,lat:d3.mean(units,u=>u.lat),lon:d3.mean(units,u=>u.lon),mw:d3.sum(units,u=>u.mw||0)}));
 features=topojson.feature(topo,topo.objects.countries).features.filter(f=>f.properties.name!=='Antarctica');
 features.forEach(f=>byName.set(f.properties.name,f));
 if(FRONT.page==='plant'){plantPage(FRONT.plant);return}
 if(FRONT.page==='reactor'){reactorPage(FRONT.reactor);return}
 $('loading').remove();setup();
});

function setup(){
 resize();addEventListener('resize',()=>{resize()});
 zoom=d3.zoom().scaleExtent([1,60]).on('start',()=>cv.classList.add('drag')).on('end',()=>cv.classList.remove('drag')).on('zoom',e=>{T=e.transform;hideTip()});
 d3.select(cv).call(zoom).on('dblclick.zoom',null);
 $('zin').onclick=()=>d3.select(cv).transition().duration(350).call(zoom.scaleBy,1.8);
 $('zout').onclick=()=>d3.select(cv).transition().duration(350).call(zoom.scaleBy,1/1.8);
 cv.addEventListener('pointermove',onMove);cv.addEventListener('pointerleave',hideTip);
 let down=null;cv.addEventListener('pointerdown',e=>down=[e.clientX,e.clientY]);
 cv.addEventListener('click',e=>{if(down&&Math.hypot(e.clientX-down[0],e.clientY-down[1])>5)return;onClick(e)});
 $('year').oninput=e=>{stopPlay();setYear(+e.target.value)};$('play').onclick=togglePlay;
 document.querySelectorAll('.seg button').forEach(b=>b.onclick=()=>{mode=b.dataset.m;document.querySelectorAll('.seg button').forEach(x=>x.setAttribute('aria-pressed',x===b));legend()});
 $('home').onclick=e=>{e.preventDefault();select({type:'world'})};
 const total=R.length,countries=new Set(R.map(r=>r.country)).size;
 
 search();legend();select({type:'world'},true);requestAnimationFrame(loop);
 if(FRONT.country&&R.some(r=>r.country===FRONT.country))select({type:'country',country:FRONT.country});
}
function resize(){
 dpr=Math.min(2,devicePixelRatio||1);const b=cv.getBoundingClientRect();W=b.width;H=b.height;cv.width=W*dpr;cv.height=H*dpr;
 const bottom=W<700?70:84;
 proj=d3.geoEqualEarth().fitExtent([[12,24],[W-12,H-bottom]],{type:'MultiPoint',coordinates:[[-128,-40],[150,-40],[-128,68],[150,68],[10,72],[10,-42]]});
 const gp=d3.geoPath(proj);paths.clear();features.forEach(f=>paths.set(f,new Path2D(gp(f))));
 PL.forEach(p=>{const q=proj([p.lon,p.lat]);p.x=q[0];p.y=q[1]});
}

/* ---------- drawing: flat fills, hairlines, no glow ---------- */
const radius=mw=>Math.max(2.2,Math.sqrt(mw)*.1)*(1+Math.log2(T.k)*.22);
function draw(now=0){
 ctx.setTransform(dpr,0,0,dpr,0,0);ctx.fillStyle=TH.sea;ctx.fillRect(0,0,W,H);
 ctx.setTransform(dpr*T.k,0,0,dpr*T.k,dpr*T.x,dpr*T.y);
 const selF=sel.type!=='world'?byName.get(ALIAS[sel.country]||sel.country):null;
 ctx.lineWidth=.5/T.k;ctx.strokeStyle=TH.border;
 for(const [f,p] of paths){ctx.fillStyle=f===selF?TH.sel:TH.land;ctx.fill(p);ctx.stroke(p)}
 if(selF){ctx.lineWidth=1/T.k;ctx.strokeStyle=TH.selb;ctx.stroke(paths.get(selF))}
 ctx.setTransform(dpr,0,0,dpr,0,0);
 const items=[];
 for(const p of PL){const s=plantState(p,year);if(!s.units.length)continue;p.s=s;const x=T.x+T.k*p.x,y=T.y+T.k*p.y;if(x<-30||y<-30||x>W+30||y>H+30)continue;items.push([p,x,y])}
 items.sort((a,b)=>rank(a[0])-rank(b[0])||b[0].mw-a[0].mw);
 const dim=sel.type!=='world';
 for(const [p,x,y] of items){
  const s=p.s,focus=!dim||p.country===sel.country;const A=focus?1:.3;ctx.globalAlpha=A;
  if(mode==='status'){
   if(s.run){const r=radius(s.rmw);
    if(!RM&&focus){const ph=((now/4200)+(p.x*.013+p.y*.007))%1;ctx.globalAlpha=(1-ph)*.55*A;ctx.strokeStyle=C.run;ctx.lineWidth=.75;ctx.beginPath();ctx.arc(x,y,r+2+ph*r*2.2,0,7);ctx.stroke();ctx.globalAlpha=A}
    dot(x,y,r,C.run);if(s.build)ring(x,y,radius(s.rmw+s.bmw)+3,C.build,2)}
   else if(s.build)ring(x,y,radius(s.bmw),C.build,2.2);
   else if(s.susp)dot(x,y,radius(s.smw)*.75,C.susp);
   else hollow(x,y,radius(s.cmw)*.7,C.closed,.7);
  }else if(mode==='design'){
   const act=s.units.filter(u=>u[1]==='run'||u[1]==='build'),pool=act.length?act:s.units;
   const by=d3.rollup(pool,v=>d3.sum(v,u=>u[0].mw||300),u=>u[0].d),top=[...by].sort((a,b)=>b[1]-a[1])[0][0],col=DESIGN.find(d=>d[0]===top)[2];
   if(s.run)(top==='OTH'?hollow(x,y,radius(s.rmw+s.bmw),col,1):dot(x,y,radius(s.rmw+s.bmw),col));else if(s.build)ring(x,y,radius(s.bmw),col,2.2);else hollow(x,y,radius(s.cmw+s.smw)*.7,col,.6);
  }else{
   if(!s.run){ctx.globalAlpha=A*.5;hollow(x,y,radius(s.bmw+s.cmw+s.smw)*.6,'#C5D7E7',.6);ctx.globalAlpha=1;continue}
   const run=s.units.filter(u=>u[1]==='run'),age=d3.sum(run,u=>(year+.5-u[0].tS)*(u[0].mw||300))/d3.sum(run,u=>u[0].mw||300);
   dot(x,y,radius(s.rmw),AGE[Math.min(4,Math.max(0,Math.floor(age/10)))][2]);
  }
  ctx.globalAlpha=1;
  if(p===hoverPl||(sel.type==='plant'&&sel.key===p.key)){ctx.strokeStyle=TH.label;ctx.lineWidth=1.5;ctx.beginPath();ctx.arc(x,y,radius(Math.max(s.rmw+s.bmw,s.cmw+s.smw,300))+5,0,7);ctx.stroke()}
 }
 if(T.k>=5){ctx.font='400 12px "Public Sans",system-ui,sans-serif';ctx.textBaseline='middle';const min=Math.max(0,3500-T.k*220),taken=[];
  for(const [p,x,y] of items.slice().sort((a,b)=>b[0].mw-a[0].mw)){if(p.mw<min)continue;const r=radius(p.s.rmw+p.s.bmw||p.s.cmw||300),tx=x+r+6,w=ctx.measureText(p.name).width;
   if(taken.some(b=>tx<b[0]+b[2]&&tx+w>b[0]&&Math.abs(y-b[1])<14))continue;taken.push([tx,y,w]);
   ctx.lineWidth=3;ctx.strokeStyle=TH.land;ctx.strokeText(p.name,tx,y);ctx.fillStyle=TH.label;ctx.fillText(p.name,tx,y)}}
 PL.vis=items;
}
const NUC={};function nucSet(y){return NUC[y]||(NUC[y]=new Set(R.filter(r=>st(r,y)==='run').map(r=>ALIAS[r.country]||r.country)))}
const rank=p=>p.s.run?3:p.s.build?2:p.s.susp?1:0;
function dot(x,y,r,c){ctx.fillStyle=c;ctx.beginPath();ctx.arc(x,y,r,0,7);ctx.fill();ctx.strokeStyle=TH.land;ctx.lineWidth=1;ctx.stroke()}
function ring(x,y,r,c,w){ctx.strokeStyle=c;ctx.lineWidth=w;ctx.beginPath();ctx.arc(x,y,r,0,7);ctx.stroke()}
function hollow(x,y,r,c,w){ctx.strokeStyle=c;ctx.lineWidth=w||1;ctx.beginPath();ctx.arc(x,y,Math.max(2,r),0,7);ctx.stroke()}

/* ---------- counter: reported generation since 1965, plus REG's 2026 estimate running live ---------- */
const ctrEl=()=>$('ctrN');
function counterValue(){const start=Date.UTC(CUM.to+1,0,1),secs=(Date.now()-start)/1000;return CUM.twh*1e6+Math.max(0,secs)*(EST_TWH||0)*1e6/(365*86400)}
let lastC=0;
function loop(n){draw(n);if(n-lastC>100&&ctrEl()){lastC=n;ctrEl().textContent=fmt(Math.floor(counterValue()))}requestAnimationFrame(loop)}

/* ---------- hover and click ---------- */
const tip=$('tip');
function hit(e){const b=cv.getBoundingClientRect(),mx=e.clientX-b.left,my=e.clientY-b.top;let best=null,bd=1e9;
 for(const [p,x,y] of PL.vis||[]){const r=radius(Math.max(p.s.rmw+p.s.bmw,p.s.cmw+p.s.smw,300))+5,d=(x-mx)**2+(y-my)**2;if(d<r*r&&d<bd){bd=d;best=p}}return best}
function summary(s){const a=[];if(s.run)a.push(s.run+' running');if(s.build)a.push(s.build+' under construction');if(s.susp)a.push(s.susp+' suspended');if(s.closed)a.push(s.closed+' closed');return a.join(' · ')}
function onMove(e){const p=hit(e);hoverPl=p;cv.style.cursor=p?'pointer':'';if(!p)return hideTip();
 tip.innerHTML=`<b>${esc(p.name)}</b>${esc(p.country)}<br>${summary(p.s)}`;tip.style.left=Math.min(innerWidth-270,e.clientX+14)+'px';tip.style.top=(e.clientY+12)+'px';tip.style.opacity=1}
function hideTip(){tip.style.opacity=0}
function onClick(e){const p=hit(e);if(p)return select({type:'plant',key:p.key,country:p.country});
 const b=cv.getBoundingClientRect(),pt=proj.invert(T.invert([e.clientX-b.left,e.clientY-b.top]));const f=features.find(f=>d3.geoContains(f,pt));if(!f)return;
 const name=[...new Set(R.map(r=>r.country))].find(c=>(ALIAS[c]||c)===f.properties.name);
 if(name)select({type:'country',country:name});else{tip.innerHTML=`<b>${esc(f.properties.name)}</b>No reactors in the database`;tip.style.left=e.clientX+14+'px';tip.style.top=e.clientY+12+'px';tip.style.opacity=1}}

/* ---------- camera ---------- */
function flyTo([[x0,y0],[x1,y1]],maxK){const area={l:30,r:70,t:40,b:W<700?90:110},aw=W-area.l-area.r,ah=H-area.t-area.b;
 const k=Math.min(maxK,.85/Math.max((x1-x0)/aw,(y1-y0)/ah)),cx=(x0+x1)/2,cy=(y0+y1)/2;
 d3.select(cv).transition().duration(RM?0:900).call(zoom.transform,d3.zoomIdentity.translate(area.l+aw/2-k*cx,area.t+ah/2-k*cy).scale(k))}
function flyCountry(c){const pts=PL.filter(p=>p.country===c);if(!pts.length)return;const xs=pts.map(p=>p.x),ys=pts.map(p=>p.y);flyTo([[d3.min(xs)-30,d3.min(ys)-30],[d3.max(xs)+30,d3.max(ys)+30]],24)}
function flyPlant(p){flyTo([[p.x-6,p.y-6],[p.x+6,p.y+6]],T.k>14?T.k:14)}


/* ---------- country facts ---------- */
const possessive=c=>{const n={USA:'the US',UK:'the UK',UAE:'the UAE',Netherlands:'the Netherlands','Czech Republic':'the Czech Republic'}[c]||c;return n.endsWith('s')?n+"'":n+"'s"};
const CS={};
function countrySeries(c){if(CS[c])return CS[c];const rs=c==='_world'?R:R.filter(r=>r.country===c),F=FL[c]||{},o={rs,years:[]};
 for(let yy=1954;yy<=NOW;yy++){const a=F[yy],v={y:yy};FF.forEach((k,i)=>v[k]=a?a[i]:0);if(!a)v.age=null;
  ['run','build','susp','closed'].forEach(k=>v[k+'mw']=(v[k+'_gw']||0)*1000);v.bands=[v.a0,v.a10,v.a20,v.a30,v.a40,v.a50];o.years.push(v)}
 o.builds=rs.filter(r=>r.cs&&r.grid).map(r=>({r,gy:r.gy,yrs:dec(r.grid)-dec(r.cs)})).filter(b=>b.yrs>0);
 return CS[c]=o}
const f1=v=>v==null?'–':v>=100?fmt(Math.round(v)):v.toFixed(1);
const perfY=(c,k,y)=>{const P=PERF[c]&&PERF[c][k];if(!P)return [null,null];for(let yy=Math.min(y,CUM.to);yy>=Math.min(y,CUM.to)-0;yy--)if(P[yy]!=null)return [P[yy],yy];return [null,Math.min(y,CUM.to)]};
function medBuild(o,y){const Y=Math.min(y,CUM.to),b=o.builds.filter(x=>x.gy>Y-10&&x.gy<=Y);return b.length?[d3.median(b,x=>x.yrs),b.length,Y-9,Y]:null}
const MET={
 run:{t:'Reactors running',u:'',v:(o,y)=>o.years[y-1954].run,g:v=>v.run,g2:v=>v.runmw/1000,u2:'GW',t2:'Capacity running'},
 build:{t:'Reactors under construction',u:'',v:(o,y)=>o.years[y-1954].build,g:v=>v.build,g2:v=>v.buildmw/1000,u2:'GW',t2:'Capacity under construction'},
 susp:{t:'Reactors suspended',u:'',v:(o,y)=>o.years[y-1954].susp,g:v=>v.susp,g2:v=>v.suspmw/1000,u2:'GW',t2:'Capacity suspended'},
 closed:{t:'Reactors closed',u:'',v:(o,y)=>o.years[y-1954].closed,g:v=>v.closed,g2:v=>v.closedmw/1000,u2:'GW',t2:'Capacity closed'},
 cf:{t:'Fleet capacity factor',u:'%'},twh:{t:'Annual generation',u:'TWh'},share:{t:'Share of electricity',u:'%'},
 age:{t:'Average age',u:'years'},bt:{t:'Construction time',u:'years'}};
function factsHTML(c,y){const o=countrySeries(c),v=o.years[y-1954];
 const rows=[['run','Running',`background:${C.run}`],['build','Under construction',`border:2px solid ${C.build}`],['susp','Suspended','background:#9DC1A3;border:1px solid #6E9A76'],['closed','Closed','border:1px solid #9A9BA2']]
  .filter(([k])=>k!=='susp'||v.susp||o.years.some(x=>x.susp));
 let h=`<div class="facts"><table class="ftab"><thead><tr><th>${y===NOW?'Today':'End of '+y}</th><th>Reactors</th><th>Net GW</th></tr></thead><tbody>${rows.map(([k,l,sw])=>`<tr class="go" data-m="${k}" tabindex="0"><td class="k"><i style="${sw}"></i>${l}</td><td class="n">${v[k]}</td><td class="n">${v[k+'mw']?gw(v[k+'mw']):0}</td></tr>`).join('')}</tbody></table></div>`;
 const [cf,cfy]=perfY(c,'cf',y),[tw,twy]=perfY(c,'twh',y),[sh,shy]=perfY(c,'share',y),mb=medBuild(o,y);
 const it=[];
 if(cf!=null)it.push(['cf','Fleet capacity factor',`Capacity-weighted, ${cfy}`,f1(cf),'%']);
 if(tw!=null)it.push(['twh','Annual generation',String(twy),f1(tw),'TWh']);
 if(sh!=null)it.push(['share','Share of electricity',String(shy),f1(sh),'%']);
 if(v.age!=null&&v.run)it.push(['age','Average age',`Capacity-weighted, ${v.run} running reactor${v.run===1?'':'s'}`,v.age.toFixed(1),'yrs']);
 const allB=o.builds.filter(x=>x.gy<=Math.min(y,CUM.to)),allMed=allB.length?d3.median(allB,x=>x.yrs):null;
 if(mb)it.push(['bt','Median construction time, last 10 years',`${mb[1]} reactor${mb[1]>1?'s':''} connected ${mb[2]}–${mb[3]}${allMed!=null?` · all-time median ${allMed.toFixed(1)} yrs`:''}`,mb[0].toFixed(1),'yrs']);
 else if(allMed!=null)it.push(['bt','Median construction time, all reactors',`${allB.length} reactor${allB.length===1?'':'s'} connected; none in ${Math.min(y,CUM.to)-9}–${Math.min(y,CUM.to)}`,allMed.toFixed(1),'yrs']);
 h+=`<ul class="flist">${it.map(a=>`<li><button data-m="${a[0]}"><span class="l">${a[1]}<small>${a[2]}</small></span><span class="v">${a[3]}<small>${a[4]}</small></span><span class="ch">›</span></button></li>`).join('')}`;
  h+='</ul>';
 if(c==='_world'&&y===NOW&&NEVER)h+=`<p class="never"><a href="/never-operated">${NEVER} more were started but never operated ›</a></p>`;
 return h}

/* simple time chart: one series, selected-year marker, hover readout */
function tchart(id,ser,{unit='',dec1=false,y0=0,H=150}={}){const W=352,pad={l:30,r:6,t:8,b:20};ser=ser.filter(d=>d[1]!=null);if(!ser.length)return '';
 const x=d3.scaleLinear(d3.extent(ser,d=>d[0]),[pad.l,W-pad.r]),mx=d3.max(ser,d=>d[1]),mn=y0==null?d3.min(ser,d=>d[1]):0,ys=d3.scaleLinear([mn,mx||1],[H-pad.b,pad.t]).nice(4);
 const line=d3.line(d=>x(d[0]),d=>ys(d[1]))(ser),area=y0==null?'':d3.area(d=>x(d[0]),H-pad.b,d=>ys(d[1]))(ser);
 const ticks=ys.ticks(4),xt=[ser[0][0],...d3.ticks(ser[0][0],ser.at(-1)[0],4).filter(t=>t>ser[0][0]+8&&t<ser.at(-1)[0]-8),ser.at(-1)[0]];
 const cur=ser.find(d=>d[0]===Math.min(year,ser.at(-1)[0]));
 CHARTS[id]={ser,x,ys,unit,dec1};
 return `<div class="chart" id="${id}"><div class="rd"></div><svg viewBox="0 0 ${W} ${H}" role="img">${ticks.map(t=>`<line x1="${pad.l}" x2="${W-pad.r}" y1="${ys(t)}" y2="${ys(t)}" stroke="var(--rule2)"/><text x="${pad.l-6}" y="${ys(t)+3}" text-anchor="end">${fmt(t)}</text>`).join('')}
 ${xt.map(t=>`<text x="${x(t)}" y="${H-4}" text-anchor="middle">${t}</text>`).join('')}
 ${area?`<path d="${area}" fill="#C5D7E7" opacity=".5"/>`:''}<path d="${line}" fill="none" stroke="#1E2C5B" stroke-width="2"/>
 ${cur?`<circle cx="${x(cur[0])}" cy="${ys(cur[1])}" r="4.5" fill="#FFBF00" stroke="#1E2C5B"/>`:''}<line class="hx" y1="${pad.t}" y2="${H-pad.b}" stroke="#474853" stroke-dasharray="2 3" visibility="hidden"/><circle class="hc" r="4" fill="#1E2C5B" visibility="hidden"/>
 <rect x="${pad.l}" y="0" width="${W-pad.l-pad.r}" height="${H}" fill="transparent"/></svg></div>`}
let CHARTS={};
function bindCharts(){for(const [id,c] of Object.entries(CHARTS)){const el=document.getElementById(id);if(!el)continue;const svg=el.querySelector('svg'),rd=el.querySelector('.rd');
 const show=d=>{rd.textContent=d?`${d[0]}: ${c.dec1?d[1].toFixed(1):fmt(Math.round(d[1]*10)/10)} ${d[1]===1&&c.unit==='reactors'?'reactor':c.unit}`:'';const hx=svg.querySelector('.hx'),hc=svg.querySelector('.hc');
  if(!d){hx.setAttribute('visibility','hidden');hc.setAttribute('visibility','hidden');return}hx.setAttribute('x1',c.x(d[0]));hx.setAttribute('x2',c.x(d[0]));hx.setAttribute('visibility','visible');hc.setAttribute('cx',c.x(d[0]));hc.setAttribute('cy',c.ys(d[1]));hc.setAttribute('visibility','visible')};
 const cur=c.ser.find(d=>d[0]===Math.min(year,c.ser.at(-1)[0]));rd.textContent=cur?`${cur[0]}: ${c.dec1?cur[1].toFixed(1):fmt(Math.round(cur[1]*10)/10)} ${cur[1]===1&&c.unit==='reactors'?'reactor':c.unit}`:'';
 svg.onpointermove=e=>{const b=svg.getBoundingClientRect(),xx=(e.clientX-b.left)*352/b.width,yv=Math.round(c.x.invert(xx));show(c.ser.find(d=>d[0]===yv)||null)};
 svg.onpointerleave=()=>{show(cur||null);svg.querySelector('.hx').setAttribute('visibility','hidden');svg.querySelector('.hc').setAttribute('visibility','hidden')}}}

let cfActiveOnly=false;
const SHOW_CF_TOGGLE=new URLSearchParams(location.search).has('cf_toggle');
function metricHTML(c,m,y){const o=countrySeries(c),M=MET[m];CHARTS={};let h=`<button class="back" data-back>← ${c==='_world'?'World':esc(Nice(c))} facts</button><div class="mhead">`;
 const since=o.years.findIndex(v=>v.run||v.build||v.susp||v.closed),Y0=1954+Math.max(0,since);
 if(['run','build','susp','closed'].includes(m)){const v=o.years[y-1954];
  h+=`<div class="big">${M.g(v)}</div><span class="cap">${M.t}, ${y===NOW?'today':'end of '+y}</span></div>`;
  h+=tchart('c1',o.years.filter(v=>v.y>=Y0).map(v=>[v.y,M.g(v)]),{unit:'reactors'});
  h+=`<div class="mhead"><div class="big">${gw(M.g2(v)*1000)}<small>GW</small></div><span class="cap">${M.t2} (net)</span></div>`+tchart('c2',o.years.filter(v=>v.y>=Y0).map(v=>[v.y,M.g2(v)]),{unit:'GW',dec1:true});
 }else if(['cf','twh','share'].includes(m)){const mk=(m==='cf'&&cfActiveOnly)?'cf_active':m,P=(PERF[c]||{})[mk]||{},ks=Object.keys(P).map(Number).sort((a,b)=>a-b),[val,vy]=perfY(c,mk,y);
  h+=`<div class="big">${f1(val)}<small>${M.u}</small></div><span class="cap">${M.t}${m==='cf'&&cfActiveOnly?' (generating units only)':''}, ${vy}</span></div>`;
  if(m==='cf'&&SHOW_CF_TOGGLE){h+=`<div class="cf-mode" style="display:flex;gap:6px;margin:8px 0"><button type="button" data-cfm="0" style="font:inherit;font-size:12px;padding:4px 8px;border-radius:4px;border:1px solid var(--rule);cursor:pointer;background:${cfActiveOnly?'transparent':'var(--ink)'};color:${cfActiveOnly?'var(--ink)':'var(--bg)'}">All operating units (PRIS)</button><button type="button" data-cfm="1" style="font:inherit;font-size:12px;padding:4px 8px;border-radius:4px;border:1px solid var(--rule);cursor:pointer;background:${cfActiveOnly?'var(--ink)':'transparent'};color:${cfActiveOnly?'var(--bg)':'var(--ink)'}">Generating units only</button></div>`}
  h+=tchart('c1',ks.map(k=>[k,P[k]]),{unit:M.u,dec1:true});
  if(m==='cf')h+=`<p class="note">Capacity-weighted: total net generation divided by what the running reactors could have produced at their net rating in effect that year (IAEA PRIS Reference Unit Power). Counting starts after commercial operation; full idle years count as 0% (IAEA PRIS convention). Small values above 100% can occur in cold cooling-water conditions. Source: IAEA PRIS (EIA-923 for some US years).</p>`;
  else h+=`<p class="note">${m==='twh'?'Gross generation. ':''}Source: Ember and Energy Institute Statistical Review, via Our World in Data. Reported figures to ${ks.at(-1)}.</p>`;
 }else if(m==='age'){const v=o.years[y-1954];
  h+=`<div class="big">${v.age!=null?v.age.toFixed(1):'–'}<small>years</small></div><span class="cap">Average age of running reactors (capacity-weighted), ${y===NOW?'today':'end of '+y}</span></div>`+tchart('c1',o.years.filter(x=>x.age!=null&&x.run).map(x=>[x.y,x.age]),{unit:'years',dec1:true});
  const bands=[0,10,20,30,40,50],cnt=v.bands,mx=d3.max(cnt)||1;
  h+=`<div class="sec"><span class="cap">Running reactors by age, ${y===NOW?'today':'end of '+y}</span></div><div class="bars">${bands.map((b,i)=>`<div class="br"><span>${i===bands.length-1?'50+':b+'–'+(b+9)}</span><i style="width:${cnt[i]/mx*100}%"></i><b>${cnt[i]}</b></div>`).join('')}</div>`;
  h+=`<p class="note">Age counted from first grid connection. Capacity-weighted: larger reactors count in proportion to their size, the same weighting as the fleet capacity factor.</p>`;
 }else if(m==='bt'){const b=o.builds,mb=medBuild(o,y);
  const allB=b.filter(x=>x.gy<=Math.min(y,CUM.to)),allMed=allB.length?d3.median(allB,x=>x.yrs):null;
  h+=`<div class="hd2">${mb?`<div><div class="big">${mb[0].toFixed(1)}<small>years</small></div><span class="cap">Median, last 10 years<br>${mb[1]} reactor${mb[1]>1?'s':''} connected ${mb[2]}–${mb[3]}</span></div>`:''}${allMed!=null?`<div><div class="big">${allMed.toFixed(1)}<small>years</small></div><span class="cap">Median, all reactors<br>${allB.length} connected to ${Math.min(y,CUM.to)}</span></div>`:''}</div></div>`;
  const W=352,H=170,pad={l:30,r:6,t:8,b:20},x=d3.scaleLinear(d3.extent(b,d=>d.gy).map((v,i)=>v+(i?1:-1)),[pad.l,W-pad.r]),ys=d3.scaleLinear([0,d3.max(b,d=>d.yrs)],[H-pad.b,pad.t]).nice(4);
  const dec=d3.groups(b,d=>Math.floor(d.gy/10)*10).map(([dd,a])=>[dd,d3.median(a,q=>q.yrs)]);
  h+=`<div class="chart"><div class="rd" id="btrd">Each dot is one reactor. Hover for details.</div><svg viewBox="0 0 ${W} ${H}">${ys.ticks(4).map(t=>`<line x1="${pad.l}" x2="${W-pad.r}" y1="${ys(t)}" y2="${ys(t)}" stroke="var(--rule2)"/><text x="${pad.l-6}" y="${ys(t)+3}" text-anchor="end">${t}</text>`).join('')}
  ${x.ticks(5).map(t=>`<text x="${x(t)}" y="${H-4}" text-anchor="middle">${t}</text>`).join('')}
  ${dec.map(([dd,md])=>`<line x1="${x(Math.max(dd,x.domain()[0]))}" x2="${x(Math.min(dd+10,x.domain()[1]))}" y1="${ys(md)}" y2="${ys(md)}" stroke="#1E2C5B" stroke-width="2"/>`).join('')}
  ${b.map(d=>`<circle cx="${x(d.gy+.5)}" cy="${ys(d.yrs)}" r="3.5" fill="#FFBF00" fill-opacity=".85" stroke="#1E2C5B" stroke-width=".6" data-t="${esc(d.r.name)}: ${d.yrs.toFixed(1)} years, connected ${d.gy}"/>`).join('')}</svg></div>
  <p class="note">From construction start to grid connection, including any pauses. The navy lines show the median for each decade of connection.</p>`;
 }
 return h}

/* ---------- panel ---------- */
const STL={run:['Running',C.run],build:['Under construction',C.build],susp:['Suspended',C.susp],closed:['Closed',C.closed]};
const gw=mw=>{const v=mw/1000;return v>=10?Math.round(v):v>=1?v.toFixed(1):v.toFixed(2)};
const stats=a=>`<div class="stats"><div class="r"><b>${a[0]}</b><span class="cap">Running</span></div><div><b>${a[1]}</b><span class="cap">GW running</span></div><div><b>${a[2]}</b><span class="cap">Under construction</span></div><div><b>${a[3]}</b><span class="cap">${a[4]||'Closed'}</span></div></div>`;
const GWC={};function gwSeries(key,rs){if(GWC[key])return GWC[key];const a=[];for(let yy=1954;yy<=NOW;yy++)a.push([yy,d3.sum(rs,r=>st(r,yy)==='run'?(r.mw||0):0)/1000]);return GWC[key]=a}
let lastFleet='';function fleet(rs,y,key,big){const still=key===lastFleet;lastFleet=key;const k=t=>rs.filter(r=>st(r,y)===t),run=k('run'),bu=k('build'),su=k('susp'),cl=k('closed');
 const order=[['run',run],['build',bu],['susp',su],['closed',cl]];let n=0;
 const marks=order.map(([c,a])=>a.map(()=>`<li class="${c}" style="animation-delay:${Math.min(n++*12,900)}ms"></li>`).join('')).join('');
 const lab={run:'running',build:'under construction',susp:'suspended',closed:'closed'},sw={run:'background:#FFBF00',build:'border:2px solid #DF6336',susp:'background:#9DC1A3;border:1px solid #6E9A76',closed:'border:1px solid #9A9BA2'};
 const keys=order.filter(([c,a])=>a.length).map(([c,a])=>`<span><i style="${sw[c]}"></i>${a.length} ${lab[c]}</span>`).join('');
 const ser=gwSeries(key,rs),first=ser.find(d=>d[1]>0);let sp='';
 if(first){const W=352,H=64,xs=d3.scaleLinear([first[0],NOW],[0,W]),mx=d3.max(ser,d=>d[1])||1,ys=d3.scaleLinear([0,mx],[H,4]),pts=ser.filter(d=>d[0]>=first[0]);
  const line=d3.line(d=>xs(d[0]),d=>ys(d[1])).curve(d3.curveStepAfter)(pts),area=d3.area(d=>xs(d[0]),H,d=>ys(d[1])).curve(d3.curveStepAfter)(pts);
  const cur=ser.find(d=>d[0]===y),cx=y>=first[0]?xs(y):null;
  sp=`<div class="spark"><span class="cap">GW running, ${first[0]}–${NOW}</span><svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none" aria-label="Capacity running each year"><path d="${area}" fill="#C5D7E7" opacity=".55"/><path d="${line}" fill="none" stroke="#1E2C5B" stroke-width="1.5" vector-effect="non-scaling-stroke"/>${cx!==null?`<line x1="${cx}" x2="${cx}" y1="0" y2="${H}" stroke="#474853" stroke-width="1" stroke-dasharray="2 3" vector-effect="non-scaling-stroke"/><circle cx="${cx}" cy="${ys(cur[1])}" r="4" fill="#FFBF00" stroke="#1E2C5B" stroke-width="1"/>`:''}</svg><div class="ax"><span>${first[0]}</span><span>Peak ${gw(mx*1000)} GW</span><span>2026</span></div></div>`}
 return `<div class="fleet"><div class="hd"><div><b>${run.length}</b><span class="cap">Reactors running</span></div><div><b>${gw(d3.sum(run,r=>r.mw||0))}<small>GW</small></b><span class="cap">Capacity running</span></div></div>${big?`<div class="spark" id="pgen" data-key="${esc(key)}"></div>`:`<ul class="marks${still?' still':''}" aria-hidden="true">${marks}</ul><div class="keys">${keys}</div>${sp}`}</div>`}
const PGEN={};function plantOutput(name,y){const el=$('pgen');if(!el)return;
 const draw=ser=>{if(!$('pgen'))return;const pts=ser.filter(d=>d[1]!=null);if(!pts.length){$('pgen').remove();return}
  const W=352,H=64,x0=pts[0][0],xs=d3.scaleLinear([x0,NOW],[0,W]),mx=d3.max(pts,d=>d[1])||1,ys=d3.scaleLinear([0,mx],[H,4]);
  const line=d3.line(d=>xs(d[0]),d=>ys(d[1])).curve(d3.curveLinear)(pts),area=d3.area(d=>xs(d[0]),H,d=>ys(d[1])).curve(d3.curveLinear)(pts);
  const cur=pts.find(d=>d[0]===y),cx=cur?xs(y):null,last=pts[pts.length-1];
  $('pgen').innerHTML=`<span class="cap">Output, TWh a year, ${x0}–${last[0]}</span><svg viewBox="0 0 ${W} ${H}" preserveAspectRatio="none" aria-label="Electricity generated each year"><path d="${area}" fill="#C5D7E7" opacity=".55"/><path d="${line}" fill="none" stroke="#1E2C5B" stroke-width="1.5" vector-effect="non-scaling-stroke"/>${cx!==null?`<line x1="${cx}" x2="${cx}" y1="0" y2="${H}" stroke="#474853" stroke-width="1" stroke-dasharray="2 3" vector-effect="non-scaling-stroke"/><circle cx="${cx}" cy="${ys(cur[1])}" r="4" fill="#FFBF00" stroke="#1E2C5B" stroke-width="1"/>`:''}</svg><div class="ax"><span>${x0}</span><span>${cur?y+': '+cur[1].toFixed(1)+' TWh':'Peak '+mx.toFixed(1)+' TWh'}</span><span>${last[0]}</span></div>`};
 if(PGEN[name]){draw(PGEN[name]);return}
 fetch(`${BASE}/api/plants/${encodeURIComponent(name)}`).then(r=>r.json()).then(d=>{PGEN[name]=(d.generation_history||[]).map(g=>[g.year,g.total_gwh/1000]);draw(PGEN[name])}).catch(()=>{const e=$('pgen');if(e)e.remove()})}
function crumb(parts){$('crumb').innerHTML=parts.map((p,i)=>i<parts.length-1?`<button data-i="${i}">${esc(p[0])}</button><span>/</span>`:`<span style="color:var(--ink)">${esc(p[0])}</span>`).join(' ');
 $('crumb').querySelectorAll('button').forEach(b=>b.onclick=()=>parts[+b.dataset.i][1]())}
function select(s,initial){sel=s;render();try{const u=s.type==='country'?'/country/'+encodeURIComponent(s.country):'/';if(location.pathname!==u&&s.type!=='plant')history.replaceState(null,'',u)}catch(e){}if(initial)return;
 if(s.type==='world')d3.select(cv).transition().duration(RM?0:900).call(zoom.transform,d3.zoomIdentity);
 if(s.type==='country')flyCountry(s.country);
 if(s.type==='plant')flyPlant(PL.find(p=>p.key===s.key));
 if(innerWidth<=900)scrollTo({top:0,behavior:RM?'auto':'smooth'})}
const KIND={grid:'connected to the grid',commercial:'entered commercial operation',construction:'construction started',shutdown:'permanently shut down',suspended:'suspended operation'};
const KCOL={grid:C.run,commercial:C.run,construction:C.build,shutdown:C.closed,suspended:C.susp};
function render(){
 const y=year;
 if(sel.type==='world'&&sel.metric){crumb([['World',()=>select({type:'world'})],[MET[sel.metric].t]]);$('title').textContent='The Global Nuclear Database';$('lede').style.display='none';
  $('body').innerHTML=metricHTML('_world',sel.metric,y);bindCharts();$('body').querySelector('[data-back]').onclick=()=>{sel={type:'world'};render()};
  $('body').querySelectorAll('[data-cfm]').forEach(b=>b.onclick=()=>{cfActiveOnly=b.dataset.cfm==='1';render()});
  const rd=$('btrd');if(rd)$('body').querySelectorAll('circle[data-t]').forEach(el=>{el.onpointerenter=()=>{rd.textContent=el.dataset.t};});return}
 if(sel.type==='world'){
  crumb([]);$('title').textContent='The Global Nuclear Database';$('lede').style.display='';
  let h=y===NOW?`<div class="ctr"><span class="cap">Nuclear electricity generated since ${CUM.from}</span><div class="n"><span id="ctrN">${fmt(Math.floor(counterValue()))}</span><small>MWh</small></div><p>Reported to ${CUM.to}, then REG’s ${CUM.to+1} estimate, added live.</p></div>`:'';
  h+=factsHTML('_world',y);
  if(y!==NOW)h+=`<p class="upd" style="margin:12px 0 0"><a href="#" id="now" style="color:var(--y)">Back to today</a></p>`;
  h+=`<div class="sec"><span class="cap">What’s new</span></div><ul class="feed">${EV.slice(0,8).map((e,i)=>`<li><button data-e="${i}"><span class="d">${day(e.date)}</span><i style="background:${KCOL[e.kind]}"></i><span class="t">${esc((e.plant+' '+e.unit).trim())} ${KIND[e.kind]}<small>${esc(e.country)}${e.mw?' · '+fmt(Math.round(e.mw))+' MW':''}</small></span></button></li>`).join('')}</ul>`;
  $('body').innerHTML=h;
  $('body').querySelectorAll('[data-e]').forEach(b=>b.onclick=()=>{const e=EV[+b.dataset.e];if(year!==NOW)setYear(NOW);select({type:'plant',key:e.plant+'|'+e.country,country:e.country})});
  $('body').querySelectorAll('[data-m]').forEach(b=>{const go=()=>{sel={type:'world',metric:b.dataset.m};render();$('body').scrollTop=0};b.onclick=go;b.onkeydown=e=>{if(e.key==='Enter')go()}});
  const nw=$('now');if(nw)nw.onclick=ev=>{ev.preventDefault();stopPlay();setYear(NOW)};
 }else if(sel.type==='country'){
  const c=sel.country;
  if(sel.metric){crumb([['World',()=>select({type:'world'})],[c,()=>select({type:'country',country:c})],[MET[sel.metric].t]]);$('title').textContent=Nice(c);$('lede').style.display='none';
   $('body').innerHTML=metricHTML(c,sel.metric,y);bindCharts();
   $('body').querySelector('[data-back]').onclick=()=>{sel={type:'country',country:c};render()};
   $('body').querySelectorAll('[data-cfm]').forEach(b=>b.onclick=()=>{cfActiveOnly=b.dataset.cfm==='1';render()});
   const rd=$('btrd');if(rd)$('body').querySelectorAll('circle[data-t]').forEach(el=>{el.onpointerenter=()=>{rd.textContent=el.dataset.t};});
   return}
  crumb([['World',()=>select({type:'world'})],[c]]);$('title').textContent=Nice(c);$('lede').style.display='none';
  const evs=EV.filter(e=>e.country===c).slice(0,4);
  $('body').innerHTML=factsHTML(c,y)+`<a class="xbtn" href="/explore#c=${encodeURIComponent(c)}">Explore ${esc(possessive(c))} reactors →</a>`+
   (evs.length&&y===NOW?`<div class="sec"><span class="cap">Latest here</span></div><ul class="feed">${evs.map(e=>`<li><button data-k="${esc(e.plant+'|'+e.country)}"><span class="d">${day(e.date)}</span><i style="background:${KCOL[e.kind]}"></i><span class="t">${esc((e.plant+' '+e.unit).trim())} ${KIND[e.kind]}</span></button></li>`).join('')}</ul>`:'')+
   ``;
  $('body').querySelectorAll('[data-k]').forEach(b=>b.onclick=()=>select({type:'plant',key:b.dataset.k,country:c}));
  $('body').querySelectorAll('[data-m]').forEach(b=>{const go=()=>{sel={type:'country',country:c,metric:b.dataset.m};render();$('body').scrollTop=0};b.onclick=go;b.onkeydown=e=>{if(e.key==='Enter')go()}});
 }else{
  const p=PL.find(p=>p.key===sel.key),s=plantState(p,y);
  crumb([['World',()=>select({type:'world'})],[p.country,()=>select({type:'country',country:p.country})],[p.name]]);$('title').textContent=p.name;$('lede').style.display='none';
  const first=p.units.filter(r=>r.grid).sort((a,b)=>a.grid.localeCompare(b.grid))[0];
  const units=p.units.slice().sort((a,b)=>String(a.unit).localeCompare(String(b.unit),undefined,{numeric:true}));
  $('body').innerHTML=fleet(p.units,y,'p:'+p.key,true)+`<div class="sec"><span class="cap">Reactors</span></div><ul class="list units">${units.map(r=>{const k=st(r,y),l=k?STL[k]:['Not started yet','#6D6E76'];
   const when=r.grid?'Grid '+r.gy:r.cs?'Construction began '+r.cs.slice(0,4):'';const end=r.shut&&r.s==='X'?' · closed '+r.shut.slice(0,4):r.susp?' · suspended '+r.susp.slice(0,4):'';
   const sw=k==='build'?`border:2px solid ${l[1]}`:k==='closed'?`border:1px solid ${l[1]}`:`background:${l[1]}`;
   return `<li><i style="${sw}"></i><a class="rn" href="${BASE}/reactor/${r.id}">${esc(r.name)}<small>${l[0]} · ${esc(r.tech||'')}${r.series?' · '+esc(r.series):''} · ${when}${end}</small></a><span class="v">${r.mw?fmt(r.mw)+' MW':''}</span></li>`}).join('')}</ul><a class="more cap" style="color:var(--y)" href="${BASE}/plant/${encodeURIComponent(p.name)}">Full ${esc(p.name)} page →</a>`;

  plantOutput(p.name,y);
 }
}

/* ---------- year and colour ---------- */
function setYear(y){year=y;$('year').value=y;$('yr').textContent=y;render()}
let playT=null;
const PLAY='<svg viewBox="0 0 12 12" fill="currentColor"><path d="M2.5 1.5v9l7.5-4.5z"/></svg>',PAUSE='<svg viewBox="0 0 12 12" fill="currentColor"><rect x="2" y="1.5" width="3" height="9"/><rect x="7" y="1.5" width="3" height="9"/></svg>';
function togglePlay(){if(playT)return stopPlay();if(year>=NOW)setYear(1954);$('play').innerHTML=PAUSE;$('play').setAttribute('aria-label','Pause');
 playT=setInterval(()=>{if(year>=NOW)return stopPlay();setYear(year+1)},RM?150:420)}
function stopPlay(){clearInterval(playT);playT=null;$('play').innerHTML=PLAY;$('play').setAttribute('aria-label','Play the years from 1954')}
function legend(){let h='';
 if(mode==='status')h+=`<span><i class="sw" style="background:${C.run}"></i>Running</span><span><i class="sw ring"></i>Under construction</span><span><i class="sw" style="background:${C.susp};width:7px;height:7px"></i>Suspended</span><span><i class="sw hol"></i>Closed</span><span>Size shows capacity</span>`;
 else if(mode==='design')h+=DESIGN.map(d=>`<span><i class="sw" style="${d[0]==='OTH'?'border:1px solid '+d[2]:'background:'+d[2]}"></i>${d[1]}</span>`).join('');
 else h+=AGE.map(a=>`<span><i class="sw" style="background:${a[2]}"></i>${a[1]}</span>`).join('')+`<span>Years on the grid</span>`;
 $('legend').innerHTML=h}

/* ---------- search ---------- */
function search(){
 const items=[...[...new Set(R.map(r=>r.country))].map(c=>({t:c,k:'Country',go:()=>select({type:'country',country:c})})),
  ...PL.map(p=>({t:p.name,k:p.country,go:()=>select({type:'plant',key:p.key,country:p.country})})),
  ...R.filter(r=>r.lat!=null).map(r=>({t:r.name,k:'Reactor · '+r.country,go:()=>select({type:'plant',key:r.plant+'|'+r.country,country:r.country})}))];
 const q=$('q'),ul=$('sugg');let cur=[],act=0;
 const show=()=>{const v=q.value.trim().toLowerCase();if(!v){ul.classList.remove('on');return}
  const seen=new Set();cur=items.filter(i=>i.t.toLowerCase().includes(v)).sort((a,b)=>(a.t.toLowerCase().startsWith(v)?0:1)-(b.t.toLowerCase().startsWith(v)?0:1)||(a.k==='Country'?-1:0)).filter(i=>{const id=i.t+i.k;if(seen.has(id))return false;seen.add(id);return true}).slice(0,8);act=0;
  ul.innerHTML=cur.map((i,n)=>`<li role="option" data-n="${n}" class="${n===0?'act':''}">${esc(i.t)}<small>${esc(i.k)}</small></li>`).join('')||'<li>No match</li>';ul.classList.add('on');
  ul.querySelectorAll('[data-n]').forEach(li=>li.onmousedown=e=>{e.preventDefault();pick(+li.dataset.n)})};
 const pick=n=>{const i=cur[n];if(!i)return;q.value='';ul.classList.remove('on');q.blur();i.go()};
 q.oninput=show;q.onblur=()=>setTimeout(()=>ul.classList.remove('on'),100);
 q.onkeydown=e=>{if(e.key==='ArrowDown'||e.key==='ArrowUp'){act=(act+(e.key==='ArrowDown'?1:-1)+cur.length)%cur.length;ul.querySelectorAll('li').forEach((li,n)=>li.classList.toggle('act',n===act));e.preventDefault()}
  else if(e.key==='Enter')pick(act);else if(e.key==='Escape')ul.classList.remove('on')};
}



/* ---------- full plant page ---------- */
function plantPage(name){fetch('/api/plants/'+encodeURIComponent(name)).then(r=>r.json()).then(P=>{
 const y=NOW,F=P.fields,yrs=[];for(let yy=1954;yy<=y;yy++){const a=P.series[yy];if(!a)continue;const v={y:yy};F.forEach((k,i)=>v[k]=a[i]);['run','build','susp','closed'].forEach(k=>v[k+'mw']=(v[k+'_gw']||0)*1000);v.bands=[v.a0,v.a10,v.a20,v.a30,v.a40,v.a50];yrs.push(v)}
 const v=yrs.find(x=>x.y===y)||{run:0,build:0,susp:0,closed:0,runmw:0,buildmw:0,suspmw:0,closedmw:0};
 const U=P.reactors,gen=P.generation_history||[],cfY=P.cf_by_year||{},lastGen=gen.length?gen[gen.length-1]:null;
 const cfYears=Object.keys(cfY).map(Number).sort((a,b)=>a-b),cfLast=cfYears.length?cfYears.at(-1):null;
 const rows=[['run','Running',`background:${C.run}`],['build','Under construction',`border:2px solid ${C.build}`],['susp','Suspended','background:#9DC1A3;border:1px solid #6E9A76'],['closed','Closed','border:1px solid #9A9BA2']].filter(([k])=>v[k]||(k!=='susp'&&k!=='build'));
 const one=(n,w)=>`${n} ${w}${n===1?'':'s'}`;
 let h=`<div class="facts"><table class="ftab"><thead><tr><th>Today</th><th>Units</th><th>Net MW</th></tr></thead><tbody>${rows.map(([k,l,sw])=>`<tr><td class="k"><i style="${sw}"></i>${l}</td><td class="n">${v[k]}</td><td class="n">${v[k+'mw']?fmt(Math.round(v[k+'mw'])):0}</td></tr>`).join('')}</tbody></table></div><ul class="flist">`;
 const li=(id,l,sub,val,u)=>`<li><button data-m="${id}"><span class="l">${l}<small>${sub}</small></span><span class="v">${val}<small>${u}</small></span><span class="ch">›</span></button></li>`;
 if(cfLast)h+=li('cf','Capacity factor',`Capacity-weighted, ${cfLast}`,f1(cfY[cfLast]),'%');
 if(lastGen)h+=li('gen','Annual generation',String(lastGen.year),f1(lastGen.total_gwh/1000),'TWh');
 if(P.plant_stats&&P.plant_stats.total_generation_twh)h+=li('gen','Lifetime generation',`${P.plant_stats.first_year}–${P.plant_stats.last_year}`,f1(P.plant_stats.total_generation_twh),'TWh');
 if(v.age!=null&&v.run)h+=li('age','Average age',`Capacity-weighted, ${one(v.run,'running unit')}`,v.age.toFixed(1),'yrs');
 const uniq=k=>[...new Set(U.map(u=>u[k]).filter(Boolean))];
 const txt=(l,vals)=>vals.length?`<li class="static"><button tabindex="-1"><span class="l">${l}</span><span class="v" style="font-family:var(--ft);font-size:14px;text-align:right">${vals.map(esc).join('<br>')}</span><span></span></button></li>`:'';
 h+=txt('Owner',uniq('owner'))+txt('Operator',uniq('operator'))+txt('Type',uniq('technology'))+'</ul>';
 $('cp-facts').innerHTML=h;
 $('cp-facts').querySelectorAll('[data-m]').forEach(b=>b.onclick=()=>{const el=$('ch-'+b.dataset.m);if(el){el.scrollIntoView({behavior:RM?'auto':'smooth',block:'center'});el.classList.add('hl');setTimeout(()=>el.classList.remove('hl'),1400)}});
 // charts
 CHARTS={};const cards=[],card=(id,title,big,unit,cap,chart)=>cards.push(`<section class="cp-card" id="ch-${id}"><span class="cap">${title}</span><div class="big">${big}<small>${unit}</small></div><span class="sub">${cap}</span>${chart}</section>`);
 const first=yrs.findIndex(x=>x.run||x.build||x.susp||x.closed),ys=yrs.slice(Math.max(0,first));
 card('run','Units running',v.run,'',`Today · ${fmt(Math.round(v.runmw||0))} MW`,tchart('c_run',ys.map(x=>[x.y,x.run]),{unit:'reactors'}));
 card('run_gw','Capacity running',v.runmw>=1000?gw(v.runmw):fmt(Math.round(v.runmw||0)),v.runmw>=1000?'GW':'MW','Today, net',tchart('c_rungw',ys.map(x=>[x.y,x.run_gw]),{unit:'GW',dec1:true}));
 if(gen.length)card('gen','Annual generation',f1(lastGen.total_gwh/1000),'TWh',`${lastGen.year}, net (PRIS)`,tchart('c_gen',gen.map(g=>[g.year,g.total_gwh/1000]),{unit:'TWh',dec1:true}));
 if(cfLast)card('cf','Capacity factor',f1(cfY[cfLast]),'%',`${cfLast}, capacity-weighted`,tchart('c_cf',cfYears.map(k=>[k,cfY[k]]),{unit:'%',dec1:true}));
 if(v.age!=null&&v.run)card('age','Average age',v.age.toFixed(1),'yrs','Today, capacity-weighted',tchart('c_age',ys.filter(x=>x.age!=null&&x.run).map(x=>[x.y,x.age]),{unit:'years',dec1:true}));
 $('cp-charts').innerHTML=cards.join('');bindCharts();
 // latest
 const evs=EV.filter(e=>e.plant===name);
 $('cp-latest').innerHTML=evs.length?`<h2 class="cap">Latest here</h2><ul class="feed">${evs.map(e=>`<li><a href="/reactor/${e.id}"><span class="d">${day(e.date)}</span><i style="background:${KCOL[e.kind]}"></i><span class="t">${esc((e.plant+' '+e.unit).trim())} ${KIND[e.kind]}</span></a></li>`).join('')}</ul>`:'';
 // photo above the map: shown when the plant has one (with credit and licence); empty slots stay hidden
 const ph=$('cp-photo'),PH=P.plant.photo;
 if(ph&&PH&&PH.url){ph.hidden=false;ph.innerHTML=`<img src="${esc(PH.url)}" alt="${esc(name)}"><figcaption class="cap">${esc(PH.credit||'')}${PH.licence?` · ${esc(PH.licence)}`:''}</figcaption>`}
 else if(ph&&window.DRAFT_PHOTO_SLOT){ph.hidden=false;ph.innerHTML=`<div class="ph-empty"><span class="cap">Photo of ${esc(name)}</span><span>NRC, Wikimedia Commons or owner photo, with credit</span></div>`}
 // map: this plant highlighted, its neighbours faint
 plantMap(name,P.plant.country);
 // units table
 const lab={run:'Running',build:'Under construction',susp:'Suspended',closed:'Closed'},sw={run:`background:${C.run}`,build:`border:2px solid ${C.build}`,susp:'background:#9DC1A3;border:1px solid #6E9A76',closed:'border:1px solid #9A9BA2'};
 const RR=Object.fromEntries(R.map(r=>[r.id,r]));
 const by=u=>{const r=RR[u.id];return r?st(r,y):null};
 const yr=(a,b)=>a&&b?(dec(b)-dec(a)).toFixed(1):'–';
 $('cp-table').innerHTML=`<thead><tr>${['Unit','Status','Type','Model','Design series','MW net','MW gross','Construction start','Grid connection','Commercial operation','Closed','Build years','Lifetime capacity factor','Lifetime TWh'].map((c_,i)=>`<th${i>=5?' class="n"':''}><button>${c_}</button></th>`).join('')}</tr></thead><tbody>${U.map(u=>{const s=by(u),L=u.lifetime_stats||{};return `<tr><td><a href="/reactor/${u.id}">${esc((u.plant_name+' '+(u.unit_number||'')).trim())}</a></td><td>${s?`<i class="sw" style="${sw[s]}"></i>${lab[s]}`:'–'}</td><td>${esc(u.technology||'–')}</td><td>${esc(u.model||'–')}</td><td>${u.design_series?`<a href="/explore#ds=${encodeURIComponent(u.design_series)}&c=">${esc(u.design_series)}</a>`:'–'}</td><td class="n">${u.net_capacity_mw?fmt(Math.round(u.net_capacity_mw)):'–'}</td><td class="n">${u.gross_capacity_mw?fmt(Math.round(u.gross_capacity_mw)):'–'}</td><td class="n">${u.construction_start||'–'}</td><td class="n">${u.grid_connection||'–'}</td><td class="n">${u.commercial_operation||'–'}</td><td class="n">${u.permanent_shutdown||'–'}</td><td class="n">${yr(u.construction_start,u.grid_connection)}</td><td class="n">${L.avg_capacity_factor!=null?f1(L.avg_capacity_factor)+'%':'–'}</td><td class="n">${L.total_twh!=null?f1(L.total_twh):'–'}</td></tr>`}).join('')}</tbody>`;
 $('cp-count').textContent=`${U.length} unit${U.length===1?'':'s'}`;
})}
function plantMap(name,c){const el=$('cp-map');if(!el)return;const W=el.clientWidth||640,H=el.clientHeight||440,f=byName.get(ALIAS[c]||c);
 const me=PL.find(p=>p.name===name);if(!me){el.style.display='none';return}
 // Drawn once at a regional scale; zoom and pan move the group, and dots, labels and lines keep their screen size.
 const pr=d3.geoMercator().center([me.lon,me.lat]).scale(2600).translate([W/2,H/2]);const path=d3.geoPath(pr),r=d3.scaleSqrt([0,d3.max(PL,p=>p.mw)||1],[0,16]);
 const dots=PL.map(p=>{const s=plantState(p,NOW),k=s.run?'run':s.build?'build':s.susp?'susp':'closed',[x,y_]=pr([p.lon,p.lat]),isMe=p===me,rad=Math.max(isMe?6:3,r(p.mw));
  const fill=k==='run'?C.run:k==='susp'?C.susp:'none',stroke=isMe?'#fff':k==='build'?C.build:k==='closed'?'#C5D7E7':'#1E2C5B';
  return `<a href="/plant/${encodeURIComponent(p.name)}"><circle cx="${x}" cy="${y_}" r="${rad}" data-r="${rad}" fill="${fill}" stroke="${stroke}" stroke-width="${isMe?2.5:1}" opacity="${isMe?1:.55}" vector-effect="non-scaling-stroke"><title>${esc(p.name)}: ${summary(s)}</title></circle></a>${isMe?`<text x="${x+rad+6}" y="${y_+4}" data-x="${x}" data-r="${rad}" style="fill:var(--mlabel);stroke:var(--mland);stroke-width:3px;paint-order:stroke" font-size="13" font-weight="700">${esc(p.name)}</text>`:''}`}).join('');
 el.style.position='relative';
 el.innerHTML=`<svg viewBox="0 0 ${W} ${H}" role="img" aria-label="Map of ${esc(name)}. Drag to pan; use the buttons or scroll to zoom."><rect width="${W}" height="${H}" style="fill:var(--sea)"/><g class="mz">${features.map(g=>`<path d="${path(g)}" style="fill:var(${g===f?'--msel':'--mland'});stroke:var(--mborder)" stroke-width=".8" vector-effect="non-scaling-stroke"/>`).join('')}<path class="adm1" fill="none" stroke="#F4F4F4" stroke-width=".8" opacity=".45" vector-effect="non-scaling-stroke"/>${features.map(g=>{const [x,y_]=path.centroid(g);return g!==f&&x>0&&x<W&&y_>0&&y_<H?`<text x="${x}" y="${y_}" class="cn" text-anchor="middle" style="fill:var(--mlabel)" opacity=".55" font-size="11">${esc(g.properties.name)}</text>`:''}).join('')}${dots}</g></svg><div class="zoom"><button type="button" class="zi" aria-label="Zoom in">+</button><button type="button" class="zo" aria-label="Zoom out">−</button></div>`;
 const svg=d3.select(el).select('svg'),gz=svg.select('g.mz');
 const zm=d3.zoom().scaleExtent([1/16,8]).on('zoom',e=>{const k=e.transform.k;gz.attr('transform',e.transform);
  gz.selectAll('circle').attr('r',function(){return this.dataset.r/k});
  gz.selectAll('text').attr('font-size',function(){return (this.classList.contains('cn')?11:13)/k}).style('stroke-width',3/k+'px')
   .attr('x',function(){return this.dataset.x?+this.dataset.x+(+this.dataset.r+6)/k:this.getAttribute('x')})});
 svg.call(zm).on('dblclick.zoom',null);
 svg.call(zm.transform,d3.zoomIdentity.translate(W/2,H/2).scale(.5).translate(-W/2,-H/2));
 el.querySelector('.zi').onclick=()=>svg.transition().duration(300).call(zm.scaleBy,2);
 el.querySelector('.zo').onclick=()=>svg.transition().duration(300).call(zm.scaleBy,.5);
 fetch(`/static/admin1/${encodeURIComponent(c)}.json`).then(r=>r.ok?r.json():null).then(g=>{if(g)gz.select('path.adm1').attr('d',path(g))}).catch(()=>{});
}


/* ---------- full reactor page ---------- */
const STATUS_LAB={Operational:['Running',C.run,1],'Under Construction':['Under construction',C.build,0],Suspended:['Suspended',C.susp,1],Shutdown:['Closed','#9A9BA2',0]};
function reactorPage(id){Promise.all([fetch('/api/reactors/'+id).then(r=>r.json())]).then(([A])=>{
 const r=A.reactor,L=A.lifetime_stats||{},G=A.generation_history||[],RD=A.reactor_details||{},DS=A.design_specs||{};
 fetch('/api/lineages/tree?series='+encodeURIComponent(r.design_series||'')).then(x=>x.json()).then(T=>drawTree(T)).catch(()=>{$('tree').innerHTML=''});
 const sl=STATUS_LAB[r.status]||[r.status,'#9A9BA2',1],dot=sl[2]?`background:${sl[1]}`:`border:2px solid ${sl[1]}`;
 const yrs=(a,b)=>a&&b?(dec(b)-dec(a)).toFixed(1):null;
 const rows=[];const add=(l,v,u,link,m)=>{if(v==null||v==='')return;rows.push({l,v,u,link,m})};
 add('Status',`<i class="sw" style="${dot}"></i>${sl[0]}`);
 add('Type',r.technology);add('Model',r.model);
 add('Design series',r.design_series?esc(r.design_series):null,'',r.design_series?`/explore#ds=${encodeURIComponent(r.design_series)}&c=`:null);
 add('Net capacity',r.net_capacity_mw!=null?fmt(Math.round(r.net_capacity_mw)):null,'MW');add('Gross capacity',r.gross_capacity_mw!=null?fmt(Math.round(r.gross_capacity_mw)):null,'MW');add('Licensed thermal capacity',r.thermal_capacity_mw!=null?fmt(Math.round(r.thermal_capacity_mw)):null,'MWt');
 add('Construction start',r.construction_start);add('First criticality',r.first_criticality);add('Grid connection',r.grid_connection);add('Commercial operation',r.commercial_operation);
 add('Suspended since',r.suspended_since);add('Permanent shutdown',r.permanent_shutdown);add('Expected start-up',r.status==='Under Construction'?r.expected_operation:null);
 add('Construction time',yrs(r.construction_start,r.grid_connection),'yrs');
 add('Age',r.status==='Operational'&&r.age_years!=null?r.age_years.toFixed(1):null,'yrs');
 add('Lifetime capacity factor',L.avg_capacity_factor!=null?f1(L.avg_capacity_factor):null,'%',null,'cf');
 add('Lifetime generation',L.total_generation_twh!=null?f1(L.total_generation_twh):null,'TWh',null,'gen');
 add('Owner',r.owner?esc(r.owner):null);add('Operator',r.operator?esc(r.operator):null);add('Reactor supplier',r.supplier?esc(r.supplier):null);
 add('Architect-engineer',RD.architect_engineer?esc(RD.architect_engineer):null);add('Constructor',RD.constructor?esc(RD.constructor):null);add('Turbine supplier',RD.turbine_supplier?esc(RD.turbine_supplier):null);add('Pressure-vessel maker',RD.pressure_vessel_manufacturer?esc(RD.pressure_vessel_manufacturer):null);
 add('Containment',r.containment_type?esc(r.containment_type):null);add('Cooling',RD.cooling_type?esc(RD.cooling_type):null);add('Decommissioning company',r.decommissioning_company?esc(r.decommissioning_company):null);
 $('cp-facts').innerHTML=`<ul class="flist rfacts">${rows.map(o=>`<li class="${o.m||o.link?'':'static'}">${o.link?`<a class="row" href="${o.link}">`:`<button ${o.m?`data-m="${o.m}"`:'tabindex="-1"'}>`}<span class="l">${o.l}</span><span class="v">${o.v}${o.u?`<small>${o.u}</small>`:''}</span><span class="ch">${o.m||o.link?'›':''}</span>${o.link?'</a>':'</button>'}</li>`).join('')}</ul>`;
 $('cp-facts').querySelectorAll('[data-m]').forEach(b=>b.onclick=()=>{const el=$('ch-'+b.dataset.m);if(el){el.scrollIntoView({behavior:RM?'auto':'smooth',block:'center'});el.classList.add('hl');setTimeout(()=>el.classList.remove('hl'),1400)}});
 plantMap(r.plant_name,r.country);
 const evs=EV.filter(e=>e.id===id);
 $('cp-latest').innerHTML=evs.length?`<h2 class="cap">Latest</h2><ul class="feed">${evs.map(e=>`<li><a href="/reactor/${e.id}"><span class="d">${day(e.date)}</span><i style="background:${KCOL[e.kind]}"></i><span class="t">${esc((e.plant+' '+e.unit).trim())} ${KIND[e.kind]}</span></a></li>`).join('')}</ul>`:'';
 // charts
 CHARTS={};const cards=[],card=(cid,title,big,unit,cap,chart)=>cards.push(`<section class="cp-card" id="ch-${cid}"><span class="cap">${title}</span><div class="big">${big}<small>${unit}</small></div><span class="sub">${cap}</span>${chart}</section>`);
 const gs=G.slice().sort((a,b)=>a.year-b.year);
 if(gs.length){const last=gs.at(-1);card('gen','Annual generation',f1(last.electricity_gwh/1000),'TWh',`${last.year}, net (PRIS)`,tchart('c_gen',gs.map(g=>[g.year,g.electricity_gwh/1000]),{unit:'TWh',dec1:true}));
  const cfs=gs.filter(g=>g.capacity_factor!=null);if(cfs.length)card('cf','Capacity factor',f1(cfs.at(-1).capacity_factor),'%',`${cfs.at(-1).year} · lifetime ${L.avg_capacity_factor!=null?f1(L.avg_capacity_factor)+'%':'–'}`,tchart('c_cf',cfs.map(g=>[g.year,g.capacity_factor]),{unit:'%',dec1:true}))}
 const rpa=(A.net_capacity_history||[]).filter(c=>c.net_capacity_mw!=null).sort((a,b)=>a.year-b.year);
 const cc=(A.capacity_changes||[]).filter(c=>c.net_capacity_mw!=null&&c.effective_date).sort((a,b)=>a.effective_date.localeCompare(b.effective_date));
 if(rpa.length>1){const vals=rpa.map(x=>x.net_capacity_mw),mn=Math.min(...vals),mx=Math.max(...vals);
  if(mx>mn){const pts=rpa.map(x=>[x.year,x.net_capacity_mw]);
   card('cap','Net capacity',fmt(Math.round(r.net_capacity_mw!=null?r.net_capacity_mw:rpa.at(-1).net_capacity_mw)),'MW',`${rpa[0].year}–${rpa.at(-1).year} · range ${fmt(Math.round(mn))}–${fmt(Math.round(mx))} MW`,tchart('c_cap',pts,{unit:'MW',y0:null}))}}
 else if(cc.length>1){const pts=[];const y0=+cc[0].effective_date.slice(0,4),y1=r.permanent_shutdown?+r.permanent_shutdown.slice(0,4):NOW;let k=0;for(let yy=y0;yy<=y1;yy++){while(k+1<cc.length&&+cc[k+1].effective_date.slice(0,4)<=yy)k++;pts.push([yy,cc[k].net_capacity_mw])}
  card('cap','Net capacity',fmt(Math.round(cc.at(-1).net_capacity_mw)),'MW',`${cc.length-1} change${cc.length===2?'':'s'} since ${y0}`,tchart('c_cap',pts,{unit:'MW',y0:null}))}
 if(cards.length){$('cp-charts').innerHTML=cards.join('');bindCharts()}else{$('ot-h').style.display='none'}
 // design specifications (one set per design; a range means its units differ)
 const SPEC=[['fuel_type','Fuel'],['enrichment_pct','Enrichment','%'],['average_burnup_mwd_per_t','Average burnup','MWd/t'],['moderator','Moderator'],['coolant','Coolant'],['number_of_coolant_loops','Coolant loops'],['operating_pressure_bar','Operating pressure','bar'],['inlet_temperature_c','Inlet temperature','°C'],['outlet_temperature_c','Outlet temperature','°C'],['core_height_m','Core height','m'],['core_diameter_m','Core diameter','m'],['number_of_fuel_assemblies','Fuel assemblies'],['fuel_assembly_type','Fuel assembly type'],['number_of_control_elements','Control elements'],['thermal_power_mwth','Design thermal power','MWt'],['number_of_steam_generators','Steam generators'],['number_of_turbines','Turbines'],['turbine_speed_rpm','Turbine speed','rpm'],['live_steam_pressure_bar','Live steam pressure','bar'],['low_pressure_sections','Low-pressure sections']];
 const sp=SPEC.filter(([k])=>DS[k]!=null&&DS[k]!=='');
 $('cp-specs').innerHTML=sp.length?`<div class="cp-h cp-th"><h2 class="cap">${esc(r.design_series)} design</h2><span class="cap">Values for the design; a range means its units differ</span></div><div class="specs">${sp.map(([k,l,u])=>`<div><span class="cap">${l}</span><b>${typeof DS[k]==='number'?fmt(DS[k]):esc(DS[k])}${u&&/\d/.test(DS[k])?`<small>${u}</small>`:''}</b></div>`).join('')}</div>`:'';
})}
function drawTree(T){const el=$('tree'),N=T.nodes||[];if(!N.length||!T.lineage){el.innerHTML='';$('tree-h').remove();return}
 if(T.lineage)$('tree-name').textContent=[T.lineage.name,T.lineage.original_designer].filter(Boolean).join(' · ');
 const by=new Map(N.map(n=>[n.design_series,n])),depth=n=>{let d=0,p=n.predecessor,seen=0;while(p&&by.has(p)&&seen++<20){d++;p=by.get(p).predecessor}return d};
 N.forEach(n=>n.d=depth(n));const cols=d3.groups(N,n=>n.d).sort((a,b)=>a[0]-b[0]);
 const avail=Math.max(600,(el.clientWidth||1100)-42),GX=34,BW=Math.max(150,Math.min(200,Math.floor((avail-(cols.length-1)*GX)/cols.length))),BH=58,GY=14,maxRows=d3.max(cols,c=>c[1].length),W=cols.length*(BW+GX)-GX+2,H=maxRows*(BH+GY)-GY+2;
 const pos=new Map();cols.forEach(([d,ns])=>{const off=(H-(ns.length*(BH+GY)-GY))/2;ns.forEach((n,i)=>pos.set(n.design_series,[1+d*(BW+GX),off+i*(BH+GY)]))});
 const anc=new Set();let p=T.current;while(p&&by.has(p)){anc.add(p);p=by.get(p).predecessor}
 const links=N.filter(n=>n.predecessor&&pos.has(n.predecessor)).map(n=>{const [x1,y1]=pos.get(n.predecessor),[x2,y2]=pos.get(n.design_series),a=x1+BW,b=y1+BH/2,c=x2,e=y2+BH/2,m=(a+c)/2,on=anc.has(n.design_series);
  return `<path d="M${a},${b} C${m},${b} ${m},${e} ${c},${e}" fill="none" stroke="${on?'#1E2C5B':'#C9CAD0'}" stroke-width="${on?2:1}"/>`}).join('');
 const nodes=N.map(n=>{const [x,y]=pos.get(n.design_series),cur=n.design_series===T.current,onp=anc.has(n.design_series),u=n.units||0;
  return `<a href="/explore#ds=${encodeURIComponent(n.design_series)}&c=" aria-label="Table of ${esc(n.design_series)} reactors"><g class="tn${cur?' cur':''}"><rect x="${x}" y="${y}" width="${BW}" height="${BH}" fill="${cur?'#FFBF00':'#fff'}" stroke="${onp?'#1E2C5B':'#D9D9DD'}" stroke-width="${onp?1.5:1}"/>
   <text x="${x+12}" y="${y+23}" class="t1">${esc(n.design_series)}</text>${n.generation_label?`<text x="${x+BW-10}" y="${y+22}" class="t2" text-anchor="end">${esc(n.generation_label)}</text>`:''}<text x="${x+12}" y="${y+43}" class="t2">${u?`${u} reactor${u===1?'':'s'}${n.running?` · ${n.running} running`:''}`:'None in database'}</text></g></a>`}).join('');
 el.innerHTML=`<svg viewBox="0 0 ${W} ${H}" width="${W}" height="${H}" role="img" aria-label="Design family tree">${links}${nodes}</svg><p class="note">Click a design to see a table of every reactor of that design.</p>`}

}
