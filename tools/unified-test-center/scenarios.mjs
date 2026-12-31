export const scenarios = [
  ['01','Kulüp kuruluşu',['MEMBER-01','ADMIN-01'],'/onay-paneli','Başvuru sahibinde başvuruyu açın, yönetici panelinde inceleme kuyruğunu kontrol edin.'],
  ['02','Antrenör daveti',['CLUB-01','COACH-02'],'/basvurular','Kulüp personel davetini ve antrenör başvuru ekranını kontrol edin.'],
  ['03','Sporcu başvurusu',['ATHLETE-01','CLUB-01'],'/basvurular','Sporcu başvurusu ve kulüp inceleme ekranını açın.'],
  ['04','Veli bağlantısı',['CLUB-01','PARENT-01','ATHLETE-01'],'/veli-bagla','Davet kodu ve veli bağlantısını kontrol edin.'],
  ['05','Aidat işlemleri',['CLUB-01','ACCOUNTANT-01','PARENT-01'],'/aidatlarim','Aidat görünürlüğünü kontrol edin.'],
  ['06','Antrenman ve yoklama',['COACH-02','ATHLETE-01','PARENT-01'],'/devam-durumu','Antrenman ve yoklama görünürlüğünü kontrol edin.'],
  ['07','Mesajlaşma',['CLUB-01','COACH-02'],'/mesajlar','İki bağımsız oturum arasında mesaj ekranını kontrol edin.'],
  ['08','Kulüpler arası izolasyon',['CLUB-01','CLUB-02'],'/kulubum','Her hesabın yalnız yetkili kulübünü gördüğünü kontrol edin.'],
  ['09','Çoklu çocuk',['PARENT-02','ATHLETE-01','ATHLETE-02'],'/veli-izinleri','Velinin iki çocuk bağlantısını kontrol edin.'],
  ['10','Antrenör belgesi',['COACH-02','ADMIN-01'],'/dogrulama','Belge ve yetkili inceleme ekranlarını kontrol edin.'],
].map(([id,name,accounts,route,steps])=>({id,name,accounts,route,steps}));
