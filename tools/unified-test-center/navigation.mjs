// Conservative shortcuts to registered routes for the account's verified role.
export function shortcuts(profile) {
  if (!profile) return [];
  const active=profile.memberships.filter(m=>m.status==='active');
  const club=active.some(m=>m.role==='club_admin');
  const today=new Date(Date.now()+3*60*60*1000).toISOString().slice(0,10);
  const coach=active.some(m=>m.role==='coach' && profile.credentials.some(c=>
    c.kind==='coach' && c.status==='approved' && c.level===m.level &&
    (!c.expires || c.expires>=today)));
  const links=[['Mesajlar','app','/mesajlar'],['Takvim','app','/calendar']];
  if (profile.admin) links.push(['Onay paneli','console','/onaylar']);
  if (club) links.push(
    ['Kulüp yönetimi','pro','/operasyon/kulup-yonetimi'],
    ['Takımlar','pro','/operasyon/takimlar'],
    ['Sporcular','app','/athletes'],
    ['Aidatlar','pro','/operasyon/aidat-takibi'],
    ['Yoklama','pro','/operasyon/yoklama'],
    ['Bekleyen işlemler','pro','/gorevler']);
  if (coach) links.push(['Takımlar','pro','/operasyon/takimlar'],
    ['Yoklama','pro','/operasyon/yoklama'],['Antrenman','pro','/operasyon/antrenmanlar']);
  if (profile.accountant) links.push(['Muhasebe','pro','/operasyon/muhasebe']);
  return links.map(([label,app,route])=>({label,app,route}));
}

export function scenarioDestination(scenario,id) {
  if (id==='ADMIN-01') return {app:'console',route:'/onaylar'};
  if (id==='ACCOUNTANT-01') return {app:'pro',route:'/operasyon/muhasebe'};
  if (id.startsWith('CLUB-') || id.startsWith('COACH-') || id.startsWith('ACCOUNTANT-')) {
    const routes={'02':'/operasyon/kulup-yonetimi','03':'/operasyon/kulup-yonetimi',
      '04':'/operasyon/veli-sporcu-baglantilari','05':'/operasyon/aidat-takibi',
      '06':'/operasyon/yoklama','07':'/gelen-kutusu','08':'/operasyon/kulup-yonetimi',
      '10':'/panel'};
    if (routes[scenario.id]) return {app:'pro',route:routes[scenario.id]};
  }
  return {app:'app',route:scenario.id==='01'?'/basvurular':scenario.route};
}
