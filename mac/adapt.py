import os
ROOT=os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
s=open(os.path.join(ROOT,'web/book.html')).read()
def r(a,b):
    global s
    assert s.count(a)==1,(s.count(a),a[:90]); s=s.replace(a,b)
r('<html lang="zh-CN" >','<html lang="zh-CN" spellcheck="false">')
r('玉兰手帐 · 网页版','玉兰手帐')
r("#stage{position:absolute;left:50%;top:47.5%;","#stage{position:absolute;left:50%;top:50.5%;")
r("ok=s=>s>=FIRST&&s<=LAST,now=iso(new Date()),TODAY=now<FIRST?FIRST:now>LAST?LAST:now;","ok=s=>s>=FIRST&&s<=LAST,today=()=>{const n=window.__now||iso(new Date());return n<FIRST?FIRST:n>LAST?LAST:n};let TODAY=today();")
i=s.index("const db={days:{},weeks:{}},");j=s.index("let st={view:'cover'",i)
s=s[:i]+r"""const str=v=>typeof v=='string'?v:'',SAVED=window.__DATA||{},db={days:{},weeks:{},mark:str(SAVED.mark),side:{...SAVED.side},cover:SAVED.cover=='1'?'1':'0',tip:SAVED.tip?1:0},day=s=>db.days[s]??={mood:0,today:'',todo:[...Array(8)].map(()=>({t:'',d:false})),idea:'',fb:'',plan:''},week=s=>db.weeks[s]??={focus:'',joy:''};
for(const[k,v]of Object.entries(SAVED.days||{})){const d=day(k);for(const f of['today','idea','fb','plan'])d[f]=str(v?.[f]);d.mood=[1,2,3].includes(v?.mood)?v.mood:0;(v?.todo||[]).slice(0,8).forEach((t,i)=>{d.todo[i]={t:str(t?.t),d:!!t?.d};if(t?.m)d.todo[i].m=true;if(str(t?.p))d.todo[i].p=t.p})}
for(const[k,v]of Object.entries(SAVED.weeks||{})){week(k).focus=str(v?.focus);week(k).joy=str(v?.joy)}
document.documentElement.dataset.cover=db.cover;
// 自动保存：动笔后不到一秒写进文件；没写成会一直提示并重试
const full=d=>d.mood||d.today||d.idea||d.fb||d.plan||d.todo.some(t=>t.t||t.d),pack=()=>JSON.stringify({v:1,days:Object.fromEntries(Object.entries(db.days).filter(([,d])=>full(d)).sort()),weeks:Object.fromEntries(Object.entries(db.weeks).filter(([,w])=>w.focus||w.joy).sort()),mark:db.mark||'',side:db.side,cover:db.cover,tip:db.tip});
let kept=pack(),sv=0,busy=null,bad=false;const dirty=()=>{if(!sv)sv=setTimeout(flush,700)};
async function flush(){clearTimeout(sv);sv=0;if(busy)await busy;const p=pack();if(p==kept)return true;let good=false;busy=(async()=>{try{good=await webkit.messageHandlers.save.postMessage(p)===true}catch{}})();await busy;busy=null;
 if(good){kept=p;if(bad){bad=false;toast('保存好了')}}else{bad=true;clearTimeout(tt);const t=$('#toast');t.textContent='刚才写的没能保存，请先别关手帐，正在重试';t.hidden=false;if(!sv)sv=setTimeout(flush,3000)}return good}
for(const n of['input','click'])addEventListener(n,()=>setTimeout(dirty));addEventListener('blur',()=>flush());
// 过了零点，或第二天再回来：今天要跟着换
let last=Date.now();for(const n of['input','pointerdown','keydown'])addEventListener(n,()=>last=Date.now(),true);
function tick(){const n=today();if(n==TODAY||opening||T)return;const o=TODAY,rest=Date.now()-last>3e5;if(!rest&&/TEXTAREA|INPUT/.test(document.activeElement?.tagName))return;TODAY=n;if(st.view=='cover'){st.date=n;st.month=n.slice(0,7);render()}else if(rest&&st.view=='day'&&st.date==o)go('day',n);else render()}
setInterval(tick,2e4);addEventListener('focus',tick);
"""+s[j:]
r("tip.textContent='左右拖动纸面，或点两边的页码翻页。网页版不会保存，2026年12月有示例内容';","tip.textContent=db.tip?'':'左右拖动纸面，或点两边的页码翻页';")
r("function step(n){if(st.view=='cover')return;","function step(n){if(st.view=='cover')return;db.tip=1;dirty();")
r("const hv=location.hash.slice(1);if(hv){st.view=hv}render();","render();")
r('aria-pressed="${i==0}"','aria-pressed="${i==db.cover}"')
r("document.documentElement.dataset.cover=b.dataset.cv;","setCover(b.dataset.cv);dirty();")
r("pk.querySelectorAll('button').forEach(x=>x.setAttribute('aria-pressed',x==b))});","});\nfunction setCover(v){db.cover=v;document.documentElement.dataset.cover=v;pk.querySelectorAll('button').forEach(x=>x.setAttribute('aria-pressed',x.dataset.cv==v));try{webkit.messageHandlers.cover.postMessage(v)}catch{}}")
r("setInterval(()=>pk.hidden=st.view!='cover'||opening,120);","setInterval(()=>pk.hidden=st.view!='cover'||opening,120);\nconst ready=()=>requestAnimationFrame(()=>webkit.messageHandlers.ready.postMessage(1));const ci=new Image;ci.onload=ci.onerror=()=>ci.decode().catch(()=>{}).then(()=>setTimeout(()=>webkit.messageHandlers.ready.postMessage(1),60));ci.src=getComputedStyle(document.documentElement).getPropertyValue('--cv').replace(/^\\s*url\\([\"']?|[\"']?\\)\\s*$/g,'');\nif(window.__NOTE)setTimeout(()=>toast(esc(window.__NOTE)),2200);")
s=s.replace("const ready=()=>requestAnimationFrame(()=>webkit.messageHandlers.ready.postMessage(1));","")
r(".cv .b{transform:rotateY(180deg);",".cv:not(.mv) .b{visibility:hidden}.cv .b{transform:rotateY(180deg);")
r("c.style.transition='none';c.style.setProperty('--a',-180);","c.classList.add('mv');c.style.transition='none';c.style.setProperty('--a',-180);")
r("if(calm())return fin();c.style.transition='none';const a0","if(calm())return fin();c.classList.add('mv');c.style.transition='none';const a0")
r("bottom:max(3em,26px);transform:translateX(-50%);display:flex","bottom:max(.3em,3px);padding:3px;transform:translateX(-50%);display:flex")
r("z-index:30;padding:4px;","z-index:30;")
r("min-height:40px;padding:0 14px 0 10px","min-height:max(26px,2.3em);padding:0 14px 0 10px")
r("tip.textContent='点封面翻开';return}","tip.textContent='';return}")
open(os.path.join(ROOT,'build/app.html'),'w').write(s)
