let state;
const el=id=>document.getElementById(id);
function node(tag,text,cls){const n=document.createElement(tag);if(text!==undefined)n.textContent=text;if(cls)n.className=cls;return n}
function button(text,fn,disabled=false){const b=node('button',text);b.disabled=disabled;b.onclick=()=>run(fn);return b}
function message(s){el('message').textContent=s}
async function action(path,data){
 const r=await fetch('/api/'+path,{method:'POST',headers:{'Content-Type':'application/json','X-QA-Token':state.token},body:JSON.stringify(data)});
 const result=await r.json();if(!r.ok)throw Error(result.error);return result;
}
async function run(fn){try{await fn();await refresh()}catch(e){message('İşlem tamamlanamadı · '+e.message)}}
async function refresh(){const r=await fetch('/api/state');state=await r.json();render()}
function render(){
 const stats=el('stats');stats.replaceChildren();
 for(const [label,value] of [['Backend',state.backend],['Hesap',state.accounts.length],['Hazır rol',state.accounts.filter(a=>a.ready).length],
 ['SS003 sporcu',state.integrity.athletes],['Takımlar',state.integrity.teams.length],['Açık oturum',state.sessions.length],
 ['Veri bütünlüğü',state.integrity.matches?'Eşleşiyor':'Değişmiş'],['Mobil','Yerel ağ ayarı gerekli'],['Bekleyen başvuru',state.integrity.applications]]){
 const c=node('article');c.append(node('small',label),node('h3',String(value)));stats.append(c)}
 const cards=el('cards');cards.replaceChildren();const q=el('search').value.toLocaleLowerCase('tr');const f=el('filter').value;
 for(const a of state.accounts){
 if(f==='Eksik'&&a.ready)continue;if(!['Tümü','Eksik'].includes(f)&&a.group!==f)continue;
 if(![a.id,a.name,a.label].join(' ').toLocaleLowerCase('tr').includes(q))continue;
 const c=node('article');c.append(node('span',a.name.slice(0,1).toLocaleUpperCase('tr'),'avatar'),node('strong',a.name));
 c.append(node('p',a.id+' · '+a.label),node('span',a.ready?'Rol hazır':'Önkoşul eksik','tag '+(a.ready?'':'warn')));
 const m=a.profile?.memberships||[];c.append(node('p',m.map(x=>[x.role,x.club,x.team].filter(Boolean).join(' · ')).join(' / ')||'Kulüp üyeliği yok'));
 c.append(node('p','Belgeler · '+(a.profile?.credentials||[]).map(x=>x.kind+': '+x.status).join(', ')+' · Veli bağlantısı '+(a.profile?.guardians||0)));
 for(const app of ['app','pro','console'])c.append(button(app.toUpperCase()+"'ta aç",()=>action('open',{id:a.id,app}),!a.apps.includes(app)));
 const links=node('details');links.append(node('summary','Hızlı erişim'));
 for(const link of a.shortcuts)links.append(button(link.label,()=>action('open',{id:a.id,...link})));
 if(a.shortcuts.length)c.append(links);
 c.append(button('Yeni pencere',()=>action('open',{id:a.id,app:'app'})),
 button(state.sessions.includes(a.id)?'Oturumu kapat':'Oturum kapalı',()=>action('close',{id:a.id}),!state.sessions.includes(a.id)));
 cards.append(c);
 }
 const sc=el('scards');sc.replaceChildren();
 for(const s of state.scenarios){const c=node('article');c.append(node('h3',s.id+' · '+s.name),node('p',s.accounts.join(' · ')),node('p',s.steps));
 c.append(button('Senaryoyu aç',async()=>{const r=await action('scenario',{id:s.id});message('Açılan · '+r.opened.join(', ')+' / Eksik · '+r.skipped.join(', '))}));sc.append(c)}
}
el('search').oninput=render;el('filter').onchange=render;
el('add').onclick=()=>{el('email').value='';el('password').value='';el('accountDialog').showModal()};
el('accountDialog').onclose=()=>{
 const email=el('email').value,password=el('password').value;el('password').value='';
 if(el('accountDialog').returnValue==='add')run(()=>action('add',{email,password}));
};
refresh().catch(e=>message(e.message));
