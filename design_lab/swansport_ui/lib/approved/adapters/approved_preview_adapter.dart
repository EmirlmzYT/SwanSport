import 'package:flutter/material.dart';
import '../models/approved_models.dart';

/// Bellek içi sentetik veri adaptörü.
/// Yeniden kullanılabilir sunum bileşenleri bu sınıfa doğrudan bağımlı değildir;
/// yalnızca tiplenmiş [ApprovedViewState] ve callback'leri tüketir.
class ApprovedPreviewAdapter extends ChangeNotifier {
  ApprovedPreviewAdapter() {
    _resetClub('swan');
  }

  static const List<ApprovedClubModel> _clubs = [
    ApprovedClubModel(
      id: 'swan',
      name: 'Swan Akademi',
      branch: 'Voleybol & Basketbol',
      city: 'İstanbul / Kadıköy',
      facility: 'Swan Spor Kompleksi',
      foundedYear: 2018,
    ),
    ApprovedClubModel(
      id: 'nova',
      name: 'Nova Spor',
      branch: 'Futbol & Atletizm',
      city: 'Ankara / Çankaya',
      facility: 'Nova Gelişim Sahası',
      foundedYear: 2020,
    ),
  ];

  static const List<String> _swanNames = [
    'Efe Yılmaz', 'Zeynep Demir', 'Kerem Kaya', 'Defne Şahin', 'Mert Çelik',
    'Elif Arslan', 'Arda Öztürk', 'Nisa Aydın', 'Caner Doğan', 'Selen Koç',
    'Batu Aksoy', 'İrem Yıldız', 'Emre Karataş', 'Mira Özdemir', 'Kaan Polat',
    'Dila Güneş', 'Tuna Tekin', 'Azra Erdem', 'Yusuf Şimşek', 'Lina Kurt',
  ];

  static const List<String> _novaNames = [
    'Doruk Akın', 'Eylül Sarı', 'Poyraz Yalçın', 'Melis Kılıç', 'Rüzgar Demirtaş',
    'Ceylin Uçar', 'Alp Erdoğan', 'Asya Çetin', 'Kuzey Taş', 'Beren Özgür',
    'Ege Bulut', 'Derin Korkmaz', 'Miran Avcı', 'Ada Turan', 'Yamaç Güler',
    'Nehir Yüksel', 'Çınar Kaplan', 'Su Kaya', 'Toprak Keskin', 'Ela Işık',
  ];

  ApprovedProduct product = ApprovedProduct.app;
  ApprovedRole role = ApprovedRole.coach;
  ThemeMode themeMode = ThemeMode.light;
  ApprovedDataState dataState = ApprovedDataState.normal;
  String activeClubId = 'swan';
  String activeTeamId = 't1';
  String selectedChildId = 'SA-01';
  int pendingAttendanceChanges = 0;
  bool isSyncing = false;
  bool showPreviewChrome = true;
  double textScale = 1.0;

  late List<ApprovedTeamModel> _teams;
  late List<ApprovedAthleteModel> _athletes;
  late List<ApprovedSessionModel> _sessions;
  late List<ApprovedPostModel> _posts;
  late List<ApprovedTransactionModel> _transactions;
  late List<ApprovedMessageModel> _messages;
  late List<ApprovedNotificationModel> _notifications;

  ApprovedClubModel get activeClub =>
      _clubs.firstWhere((c) => c.id == activeClubId, orElse: () => _clubs.first);

  ApprovedViewState get state => ApprovedViewState(
        role: role,
        activeClub: activeClub,
        clubs: _clubs,
        teams: List.unmodifiable(_teams),
        athletes: List.unmodifiable(_athletes),
        sessions: List.unmodifiable(_sessions),
        posts: List.unmodifiable(_posts),
        transactions: List.unmodifiable(_transactions),
        messages: List.unmodifiable(_messages),
        notifications: List.unmodifiable(_notifications),
        activeTeamId: activeTeamId,
        selectedChildId: selectedChildId,
        dataState: dataState,
        pendingAttendanceChanges: pendingAttendanceChanges,
        isSyncing: isSyncing,
        collectionTrend: const [11200, 13400, 14800, 16200, 14900, 15500],
        attendanceTrend: const [82, 85, 88, 86, 89, 90],
        trendLabels: const ['Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'],
        userName: switch (role) {
          ApprovedRole.athlete => _athletes.first.name,
          ApprovedRole.parent => 'Veli Yılmaz',
          ApprovedRole.coach => activeClubId == 'swan' ? 'Selim Ak' : 'Hakan Öz',
          ApprovedRole.manager => activeClubId == 'swan' ? 'Deniz Koral' : 'Pınar Şen',
          ApprovedRole.accountant => 'Ayşe Demir',
          ApprovedRole.owner => activeClubId == 'swan' ? 'Murat Swan' : 'Kemal Nova',
        },
      );

  void _resetClub(String clubId) {
    activeClubId = clubId;
    final isSwan = clubId == 'swan';
    final names = isSwan ? _swanNames : _novaNames;
    _teams = isSwan
        ? const [
            ApprovedTeamModel(id: 't1', name: 'U16 Yıldızlar', branch: 'Voleybol', coachName: 'Selim Ak', schedule: 'Pzt / Çar / Cum • 18:30', athleteCount: 12, attendanceRate: 92),
            ApprovedTeamModel(id: 't2', name: 'U14 Gençler', branch: 'Basketbol', coachName: 'Deniz Kurt', schedule: 'Sal / Per • 17:00', athleteCount: 8, attendanceRate: 88),
          ]
        : const [
            ApprovedTeamModel(id: 't3', name: 'U15 Akademi', branch: 'Futbol', coachName: 'Hakan Öz', schedule: 'Sal / Per / Cmt • 16:30', athleteCount: 12, attendanceRate: 90),
            ApprovedTeamModel(id: 't4', name: 'U13 Gelişim', branch: 'Atletizm', coachName: 'Pınar Şen', schedule: 'Pzt / Çar • 17:30', athleteCount: 8, attendanceRate: 89),
          ];
    activeTeamId = _teams.first.id;
    _athletes = List<ApprovedAthleteModel>.generate(20, (i) {
      final paid = i < 15 ? 1000.0 : (i == 15 ? 500.0 : 0.0);
      return ApprovedAthleteModel(
        id: '${isSwan ? "SA" : "NS"}-${(i + 1).toString().padLeft(2, "0")}',
        name: names[i],
        teamName: i < 12 ? _teams[0].name : _teams[1].name,
        position: isSwan
            ? const ['Smaçör', 'Pasör', 'Libero', 'Orta'][i % 4]
            : const ['Orta Saha', 'Forvet', 'Defans', 'Kaleci'][i % 4],
        jersey: i + 3,
        age: 13 + (i % 4),
        parentName: 'Veli ${names[i].split(" ").last}',
        parentPhone: '0532 000 0${(10 + i).toString().padLeft(2, "0")}',
        duesTotal: 1000,
        duesPaid: paid,
        attendanceRate: i >= 18 ? 72 : 88 + (i % 10),
        status: i >= 18 ? ApprovedAttendanceStatus.absent : ApprovedAttendanceStatus.present,
      );
    });
    selectedChildId = _athletes.first.id;
    _sessions = [
      ApprovedSessionModel(id: 's1', title: isSwan ? 'Teknik & Servis Antrenmanı' : 'Pas & Geçiş Çalışması', teamName: _teams[0].name, coachName: _teams[0].coachName, field: isSwan ? 'Salon A • Kort 1' : 'Ana Saha', dateLabel: '24 Aralık 2026', timeLabel: '18:30', isMatch: false),
      ApprovedSessionModel(id: 's2', title: 'Kondisyon & Koordinasyon', teamName: _teams[1].name, coachName: _teams[1].coachName, field: isSwan ? 'Salon B' : 'Atletizm Pisti', dateLabel: '25 Aralık 2026', timeLabel: '17:00', isMatch: false),
      ApprovedSessionModel(id: 's3', title: 'Şehir Ligi Hazırlık Maçı', teamName: _teams[0].name, coachName: _teams[0].coachName, field: 'Merkez Spor Salonu', dateLabel: '26 Aralık 2026', timeLabel: '14:00', isMatch: true),
    ];
    _posts = [
      ApprovedPostModel(id: 'p1', author: activeClub.name, roleLabel: 'Kulüp', title: 'Aralık ayı antrenman programı güncellendi', body: 'Tüm yaş gruplarının yıl sonu salon saatleri ortak takvime işlendi. Lütfen 15 dakika önce salonda olun.', tag: 'Duyuru', timeLabel: '2 sa önce', likes: 24, comments: 5),
      ApprovedPostModel(id: 'p2', author: 'Teknik Ekip', roleLabel: 'Antrenör', title: 'Şehir Ligi hazırlık maçı kadrosu', body: 'Cumartesi 14:00 karşılaşması için 14 kişilik maç kadrosu açıklandı.', tag: 'Maç', timeLabel: 'Dün', likes: 41, comments: 12),
      ApprovedPostModel(id: 'p3', author: 'Performans Merkezi', roleLabel: 'Analiz', title: 'Haftanın devamlılık rozeti: %96', body: 'Son 4 haftada en yüksek devamlılık oranına ulaşan grup tebrik edildi.', tag: 'Başarı', timeLabel: '20 Ara', likes: 58, comments: 9, liked: true),
    ];
    _transactions = [
      ApprovedTransactionModel(id: 'tx1', title: 'Aralık Aidat Tahsilatı (Toplu)', party: '15 sporcu • ${activeClub.name}', dateLabel: '20 Ara 2026', amount: 15000, isIncome: true, method: 'Havale / EFT', statusLabel: 'Tam ödeme'),
      ApprovedTransactionModel(id: 'tx2', title: 'Kısmi Aidat Ödemesi', party: _athletes[15].name, dateLabel: '22 Ara 2026', amount: 500, isIncome: true, method: 'Nakit', statusLabel: 'Kısmi ödeme'),
      const ApprovedTransactionModel(id: 'tx3', title: 'Salon Aydınlatma & Bakım', party: 'Tesis Gideri', dateLabel: '18 Ara 2026', amount: 2400, isIncome: false, method: 'Kurumsal Kart', statusLabel: 'Ödendi'),
      const ApprovedTransactionModel(id: 'tx4', title: 'Antrenman Ekipman Alımı', party: 'Malzeme Gideri', dateLabel: '14 Ara 2026', amount: 1850, isIncome: false, method: 'Fatura', statusLabel: 'Ödendi'),
    ];
    _messages = [
      ApprovedMessageModel(id: 'm1', sender: _teams[0].coachName, roleLabel: 'Baş Antrenör', preview: 'Yarınki antrenman 18:30’da başlayacak.', timeLabel: '18:12', unread: true),
      const ApprovedMessageModel(id: 'm2', sender: 'Veli Demir', roleLabel: 'Veli', preview: 'Maç servis kalkış saatini teyit edebilir miyiz?', timeLabel: '16:40', unread: true),
      const ApprovedMessageModel(id: 'm3', sender: 'Kulüp Muhasebe', roleLabel: 'Finans', preview: 'Kısmi ödeme makbuzunuz kayda işlendi.', timeLabel: 'Dün', unread: false),
    ];
    _notifications = const [
      ApprovedNotificationModel(id: 'n1', title: 'Yoklama hatırlatması', body: 'U16 Yıldızlar 18:30 oturumu için yoklama hazır.', timeLabel: '15 dk önce', unread: true),
      ApprovedNotificationModel(id: 'n2', title: 'Aralık aidat özeti', body: 'Tahsilat %77,5 seviyesine ulaştı (4.500 TL kalan).', timeLabel: '2 sa önce', unread: true),
      ApprovedNotificationModel(id: 'n3', title: 'Program güncellendi', body: 'Cumartesi maç saati 14:00 olarak onaylandı.', timeLabel: 'Dün', unread: false),
    ];
    pendingAttendanceChanges = 0;
    isSyncing = false;
  }

  void setProduct(ApprovedProduct p) { product = p; notifyListeners(); }
  void setRole(ApprovedRole r) { role = r; notifyListeners(); }
  void setThemeMode(ThemeMode m) { themeMode = m; notifyListeners(); }
  void setDataState(ApprovedDataState s) { dataState = s; notifyListeners(); }
  void setTextScale(double s) { textScale = s; notifyListeners(); }
  void setShowChrome(bool show) { showPreviewChrome = show; notifyListeners(); }
  void setActiveTeam(String id) { activeTeamId = id; notifyListeners(); }
  void setSelectedChild(String id) { selectedChildId = id; notifyListeners(); }

  void switchClub(String clubId) {
    if (clubId == activeClubId) return;
    _resetClub(clubId);
    notifyListeners();
  }

  void setAttendance(String athleteId, ApprovedAttendanceStatus next) {
    final idx = _athletes.indexWhere((a) => a.id == athleteId);
    if (idx < 0 || _athletes[idx].status == next) return;
    final a = _athletes[idx];
    _athletes[idx] = ApprovedAthleteModel(
      id: a.id, name: a.name, teamName: a.teamName, position: a.position,
      jersey: a.jersey, age: a.age, parentName: a.parentName, parentPhone: a.parentPhone,
      duesTotal: a.duesTotal, duesPaid: a.duesPaid, attendanceRate: a.attendanceRate,
      status: next,
    );
    pendingAttendanceChanges++;
    notifyListeners();
  }

  void markAllPresent() {
    var changed = 0;
    for (var i = 0; i < _athletes.length; i++) {
      if (_athletes[i].status != ApprovedAttendanceStatus.present) {
        final a = _athletes[i];
        _athletes[i] = ApprovedAthleteModel(
          id: a.id, name: a.name, teamName: a.teamName, position: a.position,
          jersey: a.jersey, age: a.age, parentName: a.parentName, parentPhone: a.parentPhone,
          duesTotal: a.duesTotal, duesPaid: a.duesPaid, attendanceRate: a.attendanceRate,
          status: ApprovedAttendanceStatus.present,
        );
        changed++;
      }
    }
    pendingAttendanceChanges += changed;
    notifyListeners();
  }

  Future<void> saveAttendance() async {
    if (dataState == ApprovedDataState.offline) return;
    isSyncing = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 280));
    pendingAttendanceChanges = 0;
    isSyncing = false;
    notifyListeners();
  }

  /// Düzeltilmiş kısmi ödeme sınıflandırması ile ödeme simülasyonu.
  PaymentOutcome recordPayment(String athleteId, double amount, String method) {
    final idx = _athletes.indexWhere((a) => a.id == athleteId);
    if (idx < 0) return PaymentOutcome.compute(0, 0);
    final a = _athletes[idx];
    final outcome = PaymentOutcome.compute(a.outstanding, amount);
    if (outcome.classification == PaymentClassification.invalid) return outcome;
    _athletes[idx] = ApprovedAthleteModel(
      id: a.id, name: a.name, teamName: a.teamName, position: a.position,
      jersey: a.jersey, age: a.age, parentName: a.parentName, parentPhone: a.parentPhone,
      duesTotal: a.duesTotal, duesPaid: a.duesPaid + outcome.paymentAmount,
      attendanceRate: a.attendanceRate, status: a.status,
    );
    _transactions.insert(
      0,
      ApprovedTransactionModel(
        id: 'tx-sim-${_transactions.length + 1}',
        title: '${outcome.label} (Simülasyon)',
        party: a.name,
        dateLabel: '24 Ara 2026',
        amount: outcome.paymentAmount,
        isIncome: true,
        method: method,
        statusLabel: outcome.label,
      ),
    );
    notifyListeners();
    return outcome;
  }

  void toggleLike(String postId) {
    final idx = _posts.indexWhere((p) => p.id == postId);
    if (idx < 0) return;
    final p = _posts[idx];
    _posts[idx] = ApprovedPostModel(
      id: p.id, author: p.author, roleLabel: p.roleLabel, title: p.title,
      body: p.body, tag: p.tag, timeLabel: p.timeLabel,
      likes: p.liked ? p.likes - 1 : p.likes + 1,
      comments: p.comments, liked: !p.liked,
    );
    notifyListeners();
  }

  void resetAll() {
    dataState = ApprovedDataState.normal;
    textScale = 1.0;
    _resetClub(activeClubId);
    notifyListeners();
  }
}
