'use strict';
const DS=window.EC360, $=q=>document.querySelector(q), report=$('#report');
const PAGES=[
 ['home','Home','⌂','E-Commerce 360°','Sales, logistics & customer intelligence'],
 ['executive','Executive Overview','▥','Executive Overview','Sales, orders & business performance'],
 ['geography','Geographical Intelligence','◎','Geographical Intelligence','Regional sales & market performance'],
 ['products','Product Intelligence','▦','Product Intelligence','Category performance & product sales analysis'],
 ['logistics','Logistics Intelligence','⇄','Logistics Intelligence','Delivery performance & shipping analysis'],
 ['customers','Customer Intelligence','♧','Customer Intelligence','Customer loyalty, satisfaction & payment behavior']
];
const colors=['#0bbddd','#188fae','#32d6b0','#2d85c6','#647f9e','#b58be2','#e7b155','#608da6'];
let year='all',state='all',page='home',charts=[];
const N=v=>v==null?'—':Number(v).toLocaleString('en-US',{maximumFractionDigits:0});
const D=v=>v==null?'—':Number(v).toLocaleString('en-US',{minimumFractionDigits:2,maximumFractionDigits:2});
const money=v=>v==null?'—':'R$ '+(Math.abs(v)>=1e6?(v/1e6).toFixed(2)+'M':Math.abs(v)>=1e3?(v/1e3).toFixed(1)+'K':Number(v).toFixed(2));
const pct=v=>v==null?'—':Number(v).toFixed(2)+'%';
const esc=v=>String(v??'').replace(/[&<>"']/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','"':'&quot;',"'":'&#39;'}[c]));
const label=s=>String(s).replaceAll('_',' ').replace(/\b\w/g,x=>x.toUpperCase());
const stateName=s=>DS.states[s]||s;
function setup(){
 $('#navigation').innerHTML=PAGES.map(p=>'<a href="#'+p[0]+'" data-page="'+p[0]+'"><span class="nav-icon" aria-hidden="true">'+p[2]+'</span>'+p[1]+'</a>').join('');
 $('#year').innerHTML='<option value="all">All years</option>'+DS.years.map(y=>'<option>'+y+'</option>').join('');
 $('#state').innerHTML='<option value="all">All states</option>'+Object.entries(DS.states).sort((a,b)=>a[1].localeCompare(b[1])).map(([s,n])=>'<option value="'+s+'">'+esc(n)+'</option>').join('');
 $('#year').addEventListener('change',e=>{year=e.target.value;render()});
 $('#state').addEventListener('change',e=>{state=e.target.value;render()});
 $('#reset').addEventListener('click',()=>{year='all';state='all';$('#year').value=year;$('#state').value=state;render()});
 report.addEventListener('click',e=>{const tile=e.target.closest('[data-state]');if(tile){state=tile.dataset.state===state?'all':tile.dataset.state;$('#state').value=state;render()}});
 report.addEventListener('keydown',e=>{if(['Enter',' '].includes(e.key)&&e.target.matches('[data-state]:not(button)')){e.preventDefault();e.target.click()}});
 window.addEventListener('hashchange',navigate);
 let resizeId;window.addEventListener('resize',()=>{clearTimeout(resizeId);resizeId=setTimeout(drawCharts,120)});
 navigate();
}
function navigate(){page=location.hash.slice(1);if(!PAGES.some(p=>p[0]===page))page='home';render();window.scrollTo({top:0,behavior:'instant'})}
function panel(title,sub,content,w=''){return '<article class="panel '+w+'"><h2>'+esc(title)+'</h2>'+(sub?'<p class="muted">'+esc(sub)+'</p>':'')+content+'</article>'}
function kpi(title,value,hint='',cls=''){return '<div class="kpi"><div class="kpi-label">'+esc(title)+'</div><strong class="'+cls+'">'+esc(value)+'</strong>'+(hint?'<div class="hint">'+esc(hint)+'</div>':'')+'<div class="accent"></div></div>'}
function cards(values){return '<div class="cards '+(values.length===4?'four':'')+'">'+values.join('')+'</div>'}
function grid(panels){return '<div class="dashboard-grid">'+panels.join('')+'</div>'}
function empty(){return '<div class="empty">No matching data for this selection.</div>'}
function bars(data,fmt=N,display=x=>x,opts={}){
 data=data.filter(v=>v[1]!=null); if(!data.length)return empty();
 const max=opts.max||Math.max(...data.map(v=>v[1]),0)||1;
 return '<div class="bar-list">'+data.map((v,i)=>{
 let name=display(v[0]), isState=opts.states===true;
 let action=isState?' data-state="'+esc(v[0])+'" role="button" tabindex="0" aria-label="Filter '+esc(name)+'"':'';
 return '<div class="bar-line '+(isState?'selectable':'')+'"'+action+' title="'+esc(name+': '+fmt(v[1]))+'"><div class="bar-label">'+esc(name)+'</div><div class="bar-track"><div class="bar-fill" style="width:'+Math.max(0,Math.min(100,v[1]/max*100))+'%;'+(opts.colors?'background:'+opts.colors[i%opts.colors.length]:'')+'"></div></div><div class="bar-val">'+esc(fmt(v[1]))+'</div></div>';
 }).join('')+'</div>'
}
function donut(a,b,aLabel,bLabel,aColor,bColor){
 const total=a+b;if(!total)return empty();const p=a/total*100;
 return '<div class="donut-wrap"><div class="donut" role="img" aria-label="'+esc(aLabel+' '+p.toFixed(2)+' percent')+'" style="background:conic-gradient('+aColor+' 0 '+p+'%,'+bColor+' '+p+'% 100%)"><div class="donut-text">'+p.toFixed(2)+'%<small>'+esc(aLabel)+'</small></div></div><div class="legend"><span><i class="swatch" style="background:'+aColor+'"></i>'+esc(aLabel)+' '+N(a)+'</span><span><i class="swatch" style="background:'+bColor+'"></i>'+esc(bLabel)+' '+N(b)+'</span></div></div>';
}
function chart(data,kind,format,opts={}){
 if(!data?.some(v=>v[1]!=null))return empty();let id='chart-'+charts.length;
 charts.push({id,data,kind,format,opts});return '<div class="chart-wrap"><canvas class="chart-canvas" id="'+id+'" role="img" aria-label="'+esc(opts.aria||kind+' chart')+'"></canvas><div class="tip" id="'+id+'-tip"></div></div>';
}
function drawCharts(){for(const c of charts){let canvas=$('#'+c.id);if(!canvas)continue;drawCanvas(canvas,c)}}
function drawCanvas(canvas,c){
 const rect=canvas.getBoundingClientRect(),w=Math.max(240,rect.width),h=Math.max(150,rect.height),dpr=Math.min(devicePixelRatio||1,2);
 canvas.width=w*dpr;canvas.height=h*dpr;const x=canvas.getContext('2d');x.scale(dpr,dpr);
 const pad={l:57,r:16,t:15,b:36},pw=w-pad.l-pad.r,ph=h-pad.t-pad.b;
 const font='10px Segoe UI, Arial';x.font=font;x.lineWidth=1;
 let vals=c.data.filter(v=>v[1]!=null),points=[];if(!vals.length)return;
 const maxY=c.opts.max||Math.max(...vals.map(v=>c.kind==='scatter'?v[2]:v[1]),1)*1.12,minY=c.opts.min||0;
 const sy=v=>pad.t+ph-(v-minY)/(maxY-minY||1)*ph;
 x.fillStyle='#9db2c9';x.strokeStyle='#2c4056';x.textAlign='right';x.textBaseline='middle';
 for(let i=0;i<=4;i++){const y=minY+(maxY-minY)*i/4,yp=sy(y);x.beginPath();x.moveTo(pad.l,yp);x.lineTo(w-pad.r,yp);x.stroke();x.fillText(c.format(y),pad.l-7,yp)}
 if(c.kind==='scatter'){
 const maxX=Math.max(...vals.map(v=>v[1]),1)*1.12;const sx=v=>pad.l+v/maxX*pw;
 for(let i=0;i<=4;i++){let v=maxX*i/4,xx=sx(v);x.strokeStyle='#2c4056';x.beginPath();x.moveTo(xx,pad.t);x.lineTo(xx,pad.t+ph);x.stroke();x.fillStyle='#9db2c9';x.textAlign='center';x.fillText(v.toFixed(0),xx,h-21)}
 vals.forEach(v=>{const r=3+12*Math.sqrt(v[3]/Math.max(...vals.map(v=>v[3]),1)),a=sx(v[1]),b=sy(v[2]);x.fillStyle='#0ecaea99';x.beginPath();x.arc(a,b,r,0,2*Math.PI);x.fill();x.strokeStyle='#4ee0ef';x.stroke();points.push({x:a,y:b,r:r+5,label:stateName(v[0])+': '+D(v[1])+' days · '+money(v[2])+' · '+N(v[3])+' orders'})})
 x.fillStyle='#9db2c9';x.textAlign='center';x.fillText('Average delivery days',pad.l+pw/2,h-5);
 }else{
 let sx=i=>pad.l+(vals.length===1?pw/2:i*pw/(vals.length-1));
 if(c.kind==='column')sx=i=>pad.l+(i+.5)*pw/vals.length;
 const tickCount = Math.min(vals.length, Math.max(2, Math.floor(pw / 84) + 1));

const tickIndices = new Set(
  Array.from({length: tickCount}, (_, j) =>
    tickCount === 1 ? 0 : Math.round(j * (vals.length - 1) / (tickCount - 1))
  )
);

x.textAlign = 'center';
x.fillStyle = '#a6b9cf';

vals.forEach((v, i) => {
  if (!tickIndices.has(i)) return;
  const txt = String(v[0]);
  const half = x.measureText(txt).width / 2;
  const pos = Math.max(half + 2, Math.min(w - half - 2, sx(i)));
  x.fillText(txt, pos, h - 16);
});
  if(c.kind==='column'){
 const bw=Math.min(45,Math.max(8,pw/vals.length*.52));vals.forEach((v,i)=>{let a=sx(i),b=sy(v[1]);x.fillStyle=c.opts.colors?.[i% c.opts.colors.length]||'#0bbbd9';x.fillRect(a-bw/2,b,bw,Math.max(0,sy(minY)-b));points.push({x:a,y:b+(sy(minY)-b)/2,r:Math.max(bw,15),label:v[0]+': '+c.format(v[1]),bounds:[a-bw/2,b,bw,sy(minY)-b]})})
 }else{
 x.beginPath();vals.forEach((v,i)=>{i?x.lineTo(sx(i),sy(v[1])):x.moveTo(sx(i),sy(v[1]))});x.strokeStyle='#0ac7eb';x.lineWidth=2.3;x.stroke();
 vals.forEach((v,i)=>{let a=sx(i),b=sy(v[1]);x.fillStyle='#25d4f1';x.beginPath();x.arc(a,b,3,0,2*Math.PI);x.fill();points.push({x:a,y:b,r:14,label:v[0]+': '+c.format(v[1])})});
 }
 }
 const tip=$('#'+c.id+'-tip');
 canvas.onmousemove=e=>{let r=canvas.getBoundingClientRect(),xx=e.clientX-r.left,yy=e.clientY-r.top;let best=points.find(p=>p.bounds&&xx>=p.bounds[0]&&xx<=p.bounds[0]+p.bounds[2]&&yy>=p.bounds[1]&&yy<=p.bounds[1]+p.bounds[3])||points.map(p=>({p,d:Math.hypot(p.x-xx,p.y-yy)})).sort((a,b)=>a.d-b.d)[0]?.p; if(!best||(!best.bounds&&Math.hypot(best.x-xx,best.y-yy)>best.r)){tip.style.display='none';return}tip.textContent=best.label;tip.style.display='block';tip.style.left=Math.max(0,Math.min(xx+10,w-tip.offsetWidth))+'px';tip.style.top=Math.max(0,yy-35)+'px'};
 canvas.onmouseleave=()=>tip.style.display='none';
}
const tilePos={RR:[1,3],AP:[1,5],AM:[2,2],PA:[2,4],MA:[2,6],PI:[3,6],CE:[2,7],RN:[2,8],AC:[3,1],RO:[3,2],MT:[3,4],TO:[3,5],PB:[3,8],PE:[4,8],AL:[5,8],SE:[6,8],BA:[4,6],GO:[4,5],DF:[5,5],MS:[5,3],MG:[5,6],ES:[5,7],SP:[6,5],RJ:[6,6],PR:[7,5],SC:[8,5],RS:[8,4]};
function tileMap(rows){
 let vals=Object.fromEntries(rows),max=Math.max(...Object.values(vals),1);
 return '<div class="tile-map" aria-label="Brazil state tile map">'+Object.entries(tilePos).map(([s,p])=>{
 const v=vals[s]||0,z=Math.sqrt(v/max),r=Math.round(35*(1-z)),g=Math.round(54+130*z),b=Math.round(76+126*z);
 return '<button class="tile '+(s===state?'selected':'')+'" style="grid-row:'+p[0]+';grid-column:'+p[1]+';background:rgb('+r+','+g+','+b+')" data-state="'+s+'" title="'+esc(stateName(s)+' · '+money(v))+'" aria-label="Filter '+esc(stateName(s))+'">'+s+'</button>'
 }).join('')+'</div><div class="map-key"><span>Lower sales</span><span class="gradient"></span><span>Higher sales</span></div>'
}
function categoryTable(rows){
 if(!rows.length)return empty();
 return '<div class="table-wrap"><table class="data-table"><thead><tr><th>Category</th><th>Rank</th><th>Sales</th><th>Items</th><th>Orders</th><th>Sales %</th></tr></thead><tbody>'+rows.map((v,i)=>'<tr><td>'+esc(label(v[0]))+'</td><td>'+(i+1)+'</td><td>R$ '+D(v[1])+'</td><td>'+N(v[2])+'</td><td>'+N(v[3])+'</td><td class="cat-share">'+pct(v[4])+'</td></tr>').join('')+'</tbody></table></div>';
}
function shares(rows){
 if(!rows.length)return empty();let top=rows.slice(0,5).map(r=>[label(r[0]),r[4]||0]);let other=Math.max(0,100-top.reduce((s,r)=>s+r[1],0));if(other>.01)top.push(['Other categories',other]);
 return '<div class="stack" role="img" aria-label="Category shares">'+top.map((r,i)=>'<span title="'+esc(r[0]+': '+pct(r[1]))+'" style="width:'+r[1]+'%;background:'+colors[i]+'"></span>').join('')+'</div><div class="share-list">'+top.map((r,i)=>'<div><span><i class="swatch" style="background:'+colors[i]+'"></i>'+esc(r[0])+'</span><strong>'+pct(r[1])+'</strong></div>').join('')+'</div>';
}
function compare(rows){
 if(rows.every(v=>v[1]==null))return empty();
 return '<div class="compare">'+rows.map((v,i)=>'<div><div class="compare-row"><span>'+esc(v[0])+'</span><strong>'+(v[1]==null?'—':D(v[1])+' / 5')+'</strong></div><div class="compare-track"><div style="width:'+((v[1]||0)*20)+'%;background:'+(i?'#fa4c71':'#20ca91')+'"></div></div></div>').join('')+'</div><p class="muted">Observed association, not evidence of causation.</p>'
}
function render(){
 charts=[];const p=PAGES.find(v=>v[0]===page),d=DS.data[year+'|'+state],k=d.k;
 $('#page-title').textContent=p[3];$('#page-subtitle').textContent=p[4];
 document.querySelectorAll('nav a').forEach(a=>{a.classList.toggle('active',a.dataset.page===page);if(a.dataset.page===page)a.setAttribute('aria-current','page');else a.removeAttribute('aria-current')});
 $('#filters').style.display=page==='home'?'none':'flex';
 $('#scope').textContent=page==='home'?'':(year==='all'?'All years':year)+' · '+(state==='all'?'All customer states':stateName(state))+' · '+N(k.orders)+' orders';
 let html='';
 if(page==='home'){
 const b=DS.data['all|all'];html='<section class="hero"><div><div class="eyebrow">BUSINESS INTELLIGENCE PORTFOLIO</div><h2>Data into business<br>decisions.</h2><p>Explore historical Brazilian e-commerce performance with sales, product demand, regional insights, logistics and customer analytics.</p><a class="primary" href="#executive">Explore dashboard →</a></div><div class="hero-chart"><div class="eyebrow">MERCHANDISE SALES</div><strong>'+money(b.k.sales)+'</strong><p class="muted">Delivered orders · excludes freight</p>'+chart(b.monthly,'line',money,{aria:'Monthly merchandise sales trend'})+'</div></section><div class="home-grid">'+kpi('Total orders',N(b.k.orders),'All order statuses')+kpi('Related datasets','9','Excel · MySQL · Power BI')+kpi('Historical data','2016–2018','Brazil · Olist')+'</div><div class="page-links">'+PAGES.slice(1).map(v=>'<a class="page-link" href="#'+v[0]+'"><span class="arrow">↗</span><strong>'+esc(v[1])+'</strong><small>'+esc(v[4])+'</small></a>').join('')+'</div><div class="home-notes"><strong>About the project</strong><br>Prepared using Excel and MySQL, validated against the original Power BI report. This independent web edition uses precomputed aggregate data and interactive Year and State filters. No individual customer records are included.</div>';
 }else if(page==='executive'){
 html=cards([kpi('Total Sales',money(k.sales),'Delivered merchandise'),kpi('Total Orders',N(k.orders),'All order statuses'),kpi('Total Customers',N(k.customers),'Delivered orders'),kpi('Average Order Value',money(k.aov),'Merchandise per order'),kpi('On-Time Delivery',pct(k.on),'Evaluable deliveries','good')])+grid([panel('Monthly sales trend','Purchase month · merchandise sales',chart(d.monthly,'line',money,{aria:'Monthly sales'}),'wide'),panel('Delivery performance',N(k.evaluated)+' evaluated deliveries',donut(k.onCount,k.lateCount,'On time','Late','#0bbddd','#fa4c71'),'narrow'),panel('Top 5 product categories','By merchandise sales',bars(d.categories.slice(0,5),money,label),'wide'),panel('Sales by Brazilian state','All states in selected year · click to filter · schematic map',tileMap(DS.data[year+'|all'].states),'narrow')]);
 }else if(page==='geography'){
 html=cards([kpi('Total Sales',money(k.sales),'Delivered merchandise'),kpi('Total Customers',N(k.customers),'Unique delivered customers'),kpi('Delivered Orders',N(k.delivered)),kpi('On-Time Delivery',pct(k.on),'Evaluable deliveries','good')])+grid([panel('Brazil — regional sales distribution','All states in selected year · schematic tile map · click to filter',tileMap(DS.data[year+'|all'].states),'wide'),panel('Top 5 states by sales','All states in selected year · click to filter',bars(DS.data[year+'|all'].states.slice(0,5),money,stateName,{states:true}),'narrow'),panel('Top cities by sales','City and customer state · selected filters',bars(d.cities,money),'full')]);
 }else if(page==='products'){
 let lead=d.categories[0];html=cards([kpi('Total Sales',money(k.sales),'Delivered merchandise'),kpi('Total Items Sold',N(k.items),'Delivered item rows'),kpi('Unique Products Sold',N(k.products)),kpi('Average Order Value',money(k.aov))])+grid([panel('Top 10 product categories by sales','Delivered merchandise',bars(d.categories.slice(0,10),money,label),'wide'),panel('Category sales contribution','Share of merchandise sales',shares(d.categories),'narrow'),panel('Product category performance','All categories · ranked by sales',categoryTable(d.categories),'full')])+(lead?'<div class="insight"><strong>Leading category:</strong> '+esc(label(lead[0]))+' generated '+money(lead[1])+' ('+pct(lead[4])+' of selected merchandise sales). Sales are not profit.</div>':'');
 }else if(page==='logistics'){
 html=cards([kpi('Delivered Orders',N(k.delivered)),kpi('On-Time Delivery Rate',pct(k.on),'Evaluable deliveries','good'),kpi('Late Delivery Rate',pct(k.late),'Evaluable deliveries','bad'),kpi('Average Delivery Days',D(k.days),'Valid durations')])+grid([panel('Monthly on-time delivery trend','Purchase month · evaluable deliveries',chart(d.deliveryMonthly,'line',v=>v.toFixed(0)+'%',{min:0,max:100,aria:'Monthly on-time delivery rate'}),'wide'),panel('Delivery performance',N(k.evaluated)+' evaluated deliveries',donut(k.onCount,k.lateCount,'On time','Late','#20ca91','#fa4c71'),'narrow'),panel('Top states by average delivery time','Average valid delivery days',bars(d.deliveryStates.slice(0,10),D,stateName),'wide'),panel('Shipping cost vs. delivery time','Each bubble is a state · size = delivered orders',chart(d.scatter,'scatter',v=>'R$ '+v.toFixed(0),{aria:'Shipping charges by average delivery days'}),'narrow')]);
 }else if(page==='customers'){
 html=cards([kpi('Total Customers',N(k.customers),'Unique delivered customers'),kpi('Repeat Customer Rate',pct(k.repeat),'Observed purchase window','bad'),kpi('Average Customer Rating',D(k.rating),'Review score / 5','warm'),kpi('Customer Satisfaction Rate',pct(k.satisfaction),'Scores 4 and 5','good')])+grid([panel('Customer review score distribution',N(k.reviews)+' review records',chart(d.reviews,'column',N,{colors:['#fa4c71','#f7718c','#99aabf','#1bb9ae','#20ca91'],aria:'Review counts by score'}),'wide'),panel('Customer loyalty','Delivered customers in selected window',donut(k.oneCount,k.repeatCount,'One-time','Repeat','#0b9fc2','#20ca91'),'narrow'),panel('Payment method preference',N(k.paymentCount)+' payment transactions',bars(d.paymentTypes,N,label),'wide'),panel('Customer rating by delivery performance','Average available review score',compare(d.deliveryRating),'narrow')]);
 }
 report.innerHTML=html;drawCharts();
}
setup();
