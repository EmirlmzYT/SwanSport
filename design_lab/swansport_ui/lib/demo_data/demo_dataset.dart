import '../design_system/components/swan_data_display.dart';

enum DemoClubId { swanAkademi, novaSpor }

enum DemoRole { athlete, parent, coach, manager, accountant, owner }

extension DemoRoleLabel on DemoRole {
  String get label => switch (this) {
        DemoRole.athlete => 'Sporcu',
        DemoRole.parent => 'Veli',
        DemoRole.coach => 'Antrenör',
        DemoRole.manager => 'Kulüp Yöneticisi',
        DemoRole.accountant => 'Muhasebe',
        DemoRole.owner => 'Kulüp Sahibi',
      };
}

class DemoClub {
  const DemoClub({
    required this.id,
    required this.name,
    required this.branch,
    required this.city,
    required this.facility,
    required this.foundedYear,
    required this.monthlyFee,
  });

  final DemoClubId id;
  final String name;
  final String branch;
  final String city;
  final String facility;
  final int foundedYear;
  final double monthlyFee;

  String get code => id == DemoClubId.swanAkademi ? 'swan' : 'nova';
}

class DemoTeam {
  const DemoTeam({
    required this.id,
    required this.name,
    required this.branch,
    required this.coachName,
    required this.schedule,
    required this.athleteCount,
    required this.attendanceRate,
  });

  final String id;
  final String name;
  final String branch;
  final String coachName;
  final String schedule;
  final int athleteCount;
  final int attendanceRate;
}

class DemoAthlete {
  DemoAthlete({
    required this.id,
    required this.name,
    required this.teamId,
    required this.teamName,
    required this.age,
    required this.parentName,
    required this.parentPhone,
    required this.position,
    required this.duesTotal,
    required this.duesPaid,
    required this.attendanceRate,
    required this.jerseyNumber,
    this.notes = '',
  });

  final String id;
  final String name;
  final String teamId;
  final String teamName;
  final int age;
  final String parentName;
  final String parentPhone;
  final String position;
  final double duesTotal;
  double duesPaid;
  final int attendanceRate;
  final int jerseyNumber;
  final String notes;

  double get outstanding => (duesTotal - duesPaid).clamp(0, double.infinity);
  bool get isPaid => outstanding <= 0.01;
}

class DemoSession {
  const DemoSession({
    required this.id,
    required this.title,
    required this.teamId,
    required this.teamName,
    required this.coachName,
    required this.field,
    required this.date,
    required this.durationMinutes,
    required this.isMatch,
    this.cancelled = false,
  });

  final String id;
  final String title;
  final String teamId;
  final String teamName;
  final String coachName;
  final String field;
  final DateTime date;
  final int durationMinutes;
  final bool isMatch;
  final bool cancelled;
}

class DemoTransaction {
  const DemoTransaction({
    required this.id,
    required this.title,
    required this.athleteName,
    required this.date,
    required this.amount,
    required this.isIncome,
    required this.method,
    required this.statusLabel,
  });

  final String id;
  final String title;
  final String athleteName;
  final DateTime date;
  final double amount;
  final bool isIncome;
  final String method;
  final String statusLabel;
}

class DemoAnnouncement {
  const DemoAnnouncement({
    required this.id,
    required this.title,
    required this.body,
    required this.author,
    required this.date,
    required this.tag,
    required this.likes,
    required this.comments,
  });

  final String id;
  final String title;
  final String body;
  final String author;
  final DateTime date;
  final String tag;
  final int likes;
  final int comments;
}

class DemoMessage {
  const DemoMessage({
    required this.id,
    required this.sender,
    required this.role,
    required this.preview,
    required this.timeLabel,
    required this.unread,
  });

  final String id;
  final String sender;
  final String role;
  final String preview;
  final String timeLabel;
  final bool unread;
}

class DemoDataset {
  const DemoDataset._();

  static final DateTime anchorDate = DateTime(2026, 12, 24, 18, 30);

  static const List<DemoClub> clubs = [
    DemoClub(
      id: DemoClubId.swanAkademi,
      name: 'Swan Akademi',
      branch: 'Voleybol & Basketbol',
      city: 'İstanbul / Kadıköy',
      facility: 'Swan Spor Kompleksi',
      foundedYear: 2018,
      monthlyFee: 1000,
    ),
    DemoClub(
      id: DemoClubId.novaSpor,
      name: 'Nova Spor',
      branch: 'Futbol & Atletizm',
      city: 'Ankara / Çankaya',
      facility: 'Nova Gelişim Sahası',
      foundedYear: 2020,
      monthlyFee: 1000,
    ),
  ];

  static const List<String> _swanNames = [
    'Efe Yılmaz',
    'Zeynep Demir',
    'Kerem Kaya',
    'Defne Şahin',
    'Mert Çelik',
    'Elif Arslan',
    'Arda Öztürk',
    'Nisa Aydın',
    'Caner Doğan',
    'Selen Koç',
    'Batu Aksoy',
    'İrem Yıldız',
    'Emre Karataş',
    'Mira Özdemir',
    'Kaan Polat',
    'Dila Güneş',
    'Tuna Tekin',
    'Azra Erdem',
    'Yusuf Şimşek',
    'Lina Kurt',
  ];

  static const List<String> _novaNames = [
    'Doruk Akın',
    'Eylül Sarı',
    'Poyraz Yalçın',
    'Melis Kılıç',
    'Rüzgar Demirtaş',
    'Ceylin Uçar',
    'Alp Erdoğan',
    'Asya Çetin',
    'Kuzey Taş',
    'Beren Özgür',
    'Ege Bulut',
    'Derin Korkmaz',
    'Miran Avcı',
    'Ada Turan',
    'Yamaç Güler',
    'Nehir Yüksel',
    'Çınar Kaplan',
    'Su Kaya',
    'Toprak Keskin',
    'Ela Işık',
  ];

  static List<DemoTeam> teamsFor(DemoClubId clubId) {
    if (clubId == DemoClubId.swanAkademi) {
      return const [
        DemoTeam(
          id: 't1',
          name: 'U16 Yıldızlar',
          branch: 'Voleybol',
          coachName: 'Antrenör Selim Ak',
          schedule: 'Pzt / Çar / Cum • 18:30',
          athleteCount: 12,
          attendanceRate: 92,
        ),
        DemoTeam(
          id: 't2',
          name: 'U14 Gençler',
          branch: 'Basketbol',
          coachName: 'Antrenör Deniz Kurt',
          schedule: 'Sal / Per • 17:00',
          athleteCount: 8,
          attendanceRate: 88,
        ),
      ];
    }
    return const [
      DemoTeam(
        id: 't3',
        name: 'U15 Akademi',
        branch: 'Futbol',
        coachName: 'Antrenör Hakan Öz',
        schedule: 'Sal / Per / Cmt • 16:30',
        athleteCount: 12,
        attendanceRate: 90,
      ),
      DemoTeam(
        id: 't4',
        name: 'U13 Gelişim',
        branch: 'Atletizm',
        coachName: 'Antrenör Pınar Şen',
        schedule: 'Pzt / Çar • 17:30',
        athleteCount: 8,
        attendanceRate: 89,
      ),
    ];
  }

  /// Toplam tahakkuk: 20 x 1.000 = 20.000 TL
  /// Tahsilat: 15.500 TL, Kalan borç: 4.500 TL
  static List<DemoAthlete> athletesFor(DemoClubId clubId) {
    final names = clubId == DemoClubId.swanAkademi ? _swanNames : _novaNames;
    final teams = teamsFor(clubId);
    final positions = clubId == DemoClubId.swanAkademi
        ? const ['Smaçör', 'Pasör', 'Libero', 'Orta', 'Oyun Kurucu']
        : const ['Orta Saha', 'Forvet', 'Defans', 'Kaleci', 'Sprinter'];

    // 15 sporcu tam (15.000), 1 sporcu kısmi (500) -> 15.500 TL tahsil, 4.500 TL kalan.
    return List<DemoAthlete>.generate(20, (i) {
      final paid = i < 15
          ? 1000.0
          : i == 15
              ? 500.0
              : 0.0;
      final team = i < 12 ? teams[0] : teams[1];
      return DemoAthlete(
        id: '${clubId == DemoClubId.swanAkademi ? "SA" : "NS"}-${(i + 1).toString().padLeft(2, "0")}',
        name: names[i],
        teamId: team.id,
        teamName: team.name,
        age: 13 + (i % 4),
        parentName: 'Veli ${names[i].split(" ").last}',
        parentPhone: '0532 000 0${(10 + i).toString().padLeft(2, "0")}',
        position: positions[i % positions.length],
        duesTotal: 1000,
        duesPaid: paid,
        attendanceRate: i >= 18 ? 72 : 88 + (i % 12),
        jerseyNumber: i + 3,
        notes: i == 15 ? 'Kısmi ödeme alındı (500 TL).' : (i >= 16 ? 'Aralık aidatı bekleniyor.' : 'Düzenli katılım.'),
      );
    });
  }

  /// Ana kabul senaryosu: 18 Var, 2 Yok (%90 katılım).
  static Map<String, SwanAttendanceMark> initialAttendance(List<DemoAthlete> athletes) {
    return {
      for (var i = 0; i < athletes.length; i++)
        athletes[i].id: i >= 18 ? SwanAttendanceMark.absent : SwanAttendanceMark.present,
    };
  }

  static List<DemoSession> sessionsFor(DemoClubId clubId) {
    final teams = teamsFor(clubId);
    return [
      DemoSession(
        id: 's1',
        title: 'Teknik & Servis Antrenmanı',
        teamId: teams[0].id,
        teamName: teams[0].name,
        coachName: teams[0].coachName,
        field: clubId == DemoClubId.swanAkademi ? 'Salon A • Kort 1' : 'Ana Saha • Çim 1',
        date: DateTime(2026, 12, 24, 18, 30),
        durationMinutes: 90,
        isMatch: false,
      ),
      DemoSession(
        id: 's2',
        title: 'Hazırlık Maçı — Şehir Ligi',
        teamId: teams[0].id,
        teamName: teams[0].name,
        coachName: teams[0].coachName,
        field: clubId == DemoClubId.swanAkademi ? 'Merkez Spor Salonu' : 'Nova Stadyum',
        date: DateTime(2026, 12, 26, 14, 00),
        durationMinutes: 105,
        isMatch: true,
      ),
      DemoSession(
        id: 's3',
        title: 'Kondisyon & Koordinasyon',
        teamId: teams[1].id,
        teamName: teams[1].name,
        coachName: teams[1].coachName,
        field: clubId == DemoClubId.swanAkademi ? 'Salon B' : 'Atletizm Pisti',
        date: DateTime(2026, 12, 25, 17, 00),
        durationMinutes: 75,
        isMatch: false,
      ),
      DemoSession(
        id: 's4',
        title: 'Yıl Sonu Gösteri Çalışması',
        teamId: teams[1].id,
        teamName: teams[1].name,
        coachName: teams[1].coachName,
        field: 'Ek Salon',
        date: DateTime(2026, 12, 28, 16, 00),
        durationMinutes: 60,
        isMatch: false,
        cancelled: true,
      ),
    ];
  }

  static List<DemoTransaction> initialTransactions(DemoClubId clubId) {
    final prefix = clubId == DemoClubId.swanAkademi ? 'Swan Akademi' : 'Nova Spor';
    return [
      DemoTransaction(
        id: 'tx1',
        title: 'Aralık Aidat Tahsilatı (Toplu)',
        athleteName: '15 sporcu • $prefix',
        date: DateTime(2026, 12, 20, 11, 20),
        amount: 15000,
        isIncome: true,
        method: 'Havale / EFT',
        statusLabel: 'Onaylandı',
      ),
      DemoTransaction(
        id: 'tx2',
        title: 'Kısmi Aidat Ödemesi',
        athleteName: clubId == DemoClubId.swanAkademi ? 'Dila Güneş' : 'Nehir Yüksel',
        date: DateTime(2026, 12, 22, 15, 45),
        amount: 500,
        isIncome: true,
        method: 'Nakit',
        statusLabel: 'Kısmi',
      ),
      DemoTransaction(
        id: 'tx3',
        title: 'Salon Aydınlatma & Bakım',
        athleteName: 'Tesis Gideri',
        date: DateTime(2026, 12, 18, 09, 15),
        amount: 2400,
        isIncome: false,
        method: 'Kurumsal Kart',
        statusLabel: 'Ödendi',
      ),
      DemoTransaction(
        id: 'tx4',
        title: 'Antrenman Ekipman Alımı',
        athleteName: 'Malzeme Gideri',
        date: DateTime(2026, 12, 14, 14, 10),
        amount: 1850,
        isIncome: false,
        method: 'Fatura',
        statusLabel: 'Ödendi',
      ),
    ];
  }

  static List<DemoAnnouncement> announcementsFor(DemoClubId clubId) {
    final clubName = clubId == DemoClubId.swanAkademi ? 'Swan Akademi' : 'Nova Spor';
    return [
      DemoAnnouncement(
        id: 'a1',
        title: 'Aralık ayı antrenman programı güncellendi',
        body: '$clubName bünyesinde tüm yaş gruplarının yıl sonu salon saatleri ortak takvime işlendi. Sporcuların 15 dakika önce salonda olması rica olunur.',
        author: 'Kulüp Yönetimi',
        date: DateTime(2026, 12, 23, 19, 15),
        tag: 'Duyuru',
        likes: 24,
        comments: 5,
      ),
      DemoAnnouncement(
        id: 'a2',
        title: 'Şehir Ligi hazırlık maçı kadrosu açıklandı',
        body: 'Cumartesi günü 14:00’te oynanacak karşılaşma için 14 kişilik maç kadrosu belirlendi. Ulaşım bilgisi veli panelinde paylaşıldı.',
        author: 'Teknik Ekip',
        date: DateTime(2026, 12, 22, 12, 40),
        tag: 'Maç Sonucu',
        likes: 41,
        comments: 12,
      ),
      DemoAnnouncement(
        id: 'a3',
        title: 'Haftanın gelişim rozeti: %96 katılım',
        body: 'Son 4 haftada tüm antrenmanlara eksiksiz katılan U16 Yıldızlar grubu en yüksek devamlılık oranına ulaştı.',
        author: 'Performans Merkezi',
        date: DateTime(2026, 12, 20, 16, 00),
        tag: 'Başarı',
        likes: 58,
        comments: 9,
      ),
    ];
  }

  static const List<DemoMessage> messages = [
    DemoMessage(
      id: 'm1',
      sender: 'Antrenör Selim Ak',
      role: 'Baş Antrenör',
      preview: 'Yarınki antrenman 18:30’da Salon A’da başlayacak.',
      timeLabel: '18:12',
      unread: true,
    ),
    DemoMessage(
      id: 'm2',
      sender: 'Veli Demir',
      role: 'Veli',
      preview: 'Cumartesi maç servis kalkış noktasını teyit edebilir miyiz?',
      timeLabel: '16:40',
      unread: true,
    ),
    DemoMessage(
      id: 'm3',
      sender: 'Kulüp Muhasebe',
      role: 'Finans',
      preview: 'Aralık ayı kısmi ödeme makbuzunuz simülasyon kaydına eklendi.',
      timeLabel: 'Dün',
      unread: false,
    ),
    DemoMessage(
      id: 'm4',
      sender: 'Federasyon Duyuru',
      role: 'Sistem',
      preview: 'Lisans yenileme hatırlatması: son gün 15 Ocak 2027.',
      timeLabel: '21 Ara',
      unread: false,
    ),
  ];

  static const List<double> monthlyCollectionTrend = [11200, 13400, 14800, 16200, 14900, 15500];
  static const List<String> trendLabels = ['Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'];
  static const List<double> athleteGrowthTrend = [12, 14, 15, 17, 19, 20];
}
