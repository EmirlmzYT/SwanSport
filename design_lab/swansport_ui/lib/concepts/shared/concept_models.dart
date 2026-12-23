import 'package:flutter/material.dart';

enum ConceptProduct { app, pro, console }

enum ConceptStyle { classic, glass, athletic }

enum NavVariant { navA, navB, navC }

enum HeaderVariant { headerA, headerB, headerC }

enum SidebarVariant { sidebarA, sidebarB, sidebarC }

enum ToolbarVariant { toolbarA, toolbarB, toolbarC }

enum ConceptDataState { normal, loading, empty }

enum ConceptRole { athlete, parent, coach, manager }

extension ConceptProductLabel on ConceptProduct {
  String get label => switch (this) {
        ConceptProduct.app => 'SwanSport App',
        ConceptProduct.pro => 'SwanSport Pro',
        ConceptProduct.console => 'SwanSport Console',
      };
}

extension ConceptStyleLabel on ConceptStyle {
  String get label => switch (this) {
        ConceptStyle.classic => 'Classic',
        ConceptStyle.glass => 'Glass',
        ConceptStyle.athletic => 'Athletic',
      };

  String get code => switch (this) {
        ConceptStyle.classic => 'A',
        ConceptStyle.glass => 'B',
        ConceptStyle.athletic => 'C',
      };

  String get subtitle => switch (this) {
        ConceptStyle.classic => 'Orijinal Evrim',
        ConceptStyle.glass => 'Liquid Glass',
        ConceptStyle.athletic => 'Performans',
      };
}

extension NavVariantLabel on NavVariant {
  String get label => switch (this) {
        NavVariant.navA => 'NAV-A (Orijinal)',
        NavVariant.navB => 'NAV-B (Yüzen Cam)',
        NavVariant.navC => 'NAV-C (Atletik)',
      };
}

extension HeaderVariantLabel on HeaderVariant {
  String get label => switch (this) {
        HeaderVariant.headerA => 'HEADER-A (Minimal)',
        HeaderVariant.headerB => 'HEADER-B (Yarı Saydam)',
        HeaderVariant.headerC => 'HEADER-C (Atletik)',
      };
}

extension SidebarVariantLabel on SidebarVariant {
  String get label => switch (this) {
        SidebarVariant.sidebarA => 'SIDEBAR-A (Orijinal)',
        SidebarVariant.sidebarB => 'SIDEBAR-B (macOS Cam)',
        SidebarVariant.sidebarC => 'SIDEBAR-C (Kompakt)',
      };
}

extension ToolbarVariantLabel on ToolbarVariant {
  String get label => switch (this) {
        ToolbarVariant.toolbarA => 'TOOLBAR-A (Orijinal)',
        ToolbarVariant.toolbarB => 'TOOLBAR-B (Yüzen Kapsül)',
        ToolbarVariant.toolbarC => 'TOOLBAR-C (Analitik)',
      };
}

extension ConceptRoleLabel on ConceptRole {
  String get label => switch (this) {
        ConceptRole.athlete => 'Sporcu',
        ConceptRole.parent => 'Veli',
        ConceptRole.coach => 'Antrenör',
        ConceptRole.manager => 'Yönetici',
      };

  bool get canViewClubFinance => this == ConceptRole.manager;
}

/// Konsept ekranları arasında paylaşılan bağımsız sunum veri modeli.
/// Hiçbir DemoController veya Supabase bağımlılığı içermez.
class ConceptViewData {
  const ConceptViewData({
    required this.clubName,
    required this.secondaryClubName,
    required this.branch,
    required this.city,
    required this.userName,
    required this.userRoleLabel,
    required this.teamName,
    required this.athleteCount,
    required this.presentCount,
    required this.absentCount,
    required this.attendanceRate,
    required this.monthlyAccrued,
    required this.monthlyCollected,
    required this.monthlyOutstanding,
    required this.nextSessionTitle,
    required this.nextSessionMeta,
    required this.nextSessionTime,
    required this.weeklyStreak,
    required this.weeklySessionsDone,
    required this.weeklySessionsTarget,
    required this.collectionTrend,
    required this.attendanceTrend,
    required this.trendLabels,
    required this.athletes,
    required this.announcements,
    required this.sessions,
    required this.transactions,
    required this.role,
  });

  final String clubName;
  final String secondaryClubName;
  final String branch;
  final String city;
  final String userName;
  final String userRoleLabel;
  final String teamName;
  final int athleteCount;
  final int presentCount;
  final int absentCount;
  final int attendanceRate;
  final double monthlyAccrued;
  final double monthlyCollected;
  final double monthlyOutstanding;
  final String nextSessionTitle;
  final String nextSessionMeta;
  final String nextSessionTime;
  final int weeklyStreak;
  final int weeklySessionsDone;
  final int weeklySessionsTarget;
  final List<double> collectionTrend;
  final List<double> attendanceTrend;
  final List<String> trendLabels;
  final List<ConceptAthleteItem> athletes;
  final List<ConceptAnnouncementItem> announcements;
  final List<ConceptSessionItem> sessions;
  final List<ConceptTransactionItem> transactions;
  final ConceptRole role;

  /// Standart adil karşılaştırma sentetik verisi (20 sporcu, 18 Var / 2 Yok, 15.500 / 4.500 TL).
  factory ConceptViewData.synthetic({
    String clubName = 'Swan Akademi',
    ConceptRole role = ConceptRole.coach,
  }) {
    final isSwan = clubName == 'Swan Akademi';
    final names = isSwan
        ? const [
            'Efe Yılmaz',
            'Zeynep Demir',
            'Kerem Kaya',
            'Defne Şahin',
            'Mert Çelik',
            'Elif Arslan',
            'Arda Öztürk',
            'Nisa Aydın',
          ]
        : const [
            'Doruk Akın',
            'Eylül Sarı',
            'Poyraz Yalçın',
            'Melis Kılıç',
            'Rüzgar Demirtaş',
            'Ceylin Uçar',
            'Alp Erdoğan',
            'Asya Çetin',
          ];

    return ConceptViewData(
      clubName: clubName,
      secondaryClubName: isSwan ? 'Nova Spor' : 'Swan Akademi',
      branch: isSwan ? 'Voleybol & Basketbol' : 'Futbol & Atletizm',
      city: isSwan ? 'İstanbul / Kadıköy' : 'Ankara / Çankaya',
      userName: switch (role) {
        ConceptRole.athlete => names.first,
        ConceptRole.parent => 'Veli ${names.first.split(' ').last}',
        ConceptRole.coach => isSwan ? 'Selim Ak' : 'Hakan Öz',
        ConceptRole.manager => isSwan ? 'Deniz Koral' : 'Pınar Şen',
      },
      userRoleLabel: role.label,
      teamName: isSwan ? 'U16 Yıldızlar' : 'U15 Akademi',
      athleteCount: 20,
      presentCount: 18,
      absentCount: 2,
      attendanceRate: 90,
      monthlyAccrued: 20000,
      monthlyCollected: 15500,
      monthlyOutstanding: 4500,
      nextSessionTitle: isSwan ? 'Teknik & Servis Antrenmanı' : 'Pas & Geçiş Çalışması',
      nextSessionMeta: isSwan ? 'Salon A • Kort 1 • 24 Aralık 2026' : 'Ana Saha • Çim 1 • 24 Aralık 2026',
      nextSessionTime: '18:30',
      weeklyStreak: 6,
      weeklySessionsDone: 4,
      weeklySessionsTarget: 5,
      collectionTrend: const [11200, 13400, 14800, 16200, 14900, 15500],
      attendanceTrend: const [82, 85, 88, 86, 89, 90],
      trendLabels: const ['Tem', 'Ağu', 'Eyl', 'Eki', 'Kas', 'Ara'],
      athletes: [
        for (var i = 0; i < names.length; i++)
          ConceptAthleteItem(
            name: names[i],
            position: isSwan ? const ['Smaçör', 'Pasör', 'Libero', 'Orta'][i % 4] : const ['Orta Saha', 'Forvet', 'Defans', 'Kaleci'][i % 4],
            jersey: i + 3,
            present: i != 6,
            paid: i < 5,
            attendanceRate: i == 6 ? 72 : 88 + (i % 10),
          ),
      ],
      announcements: [
        ConceptAnnouncementItem(
          title: 'Aralık ayı antrenman programı güncellendi',
          body: '$clubName bünyesinde tüm yaş gruplarının salon saatleri ortak takvime işlendi.',
          tag: 'Duyuru',
          time: '2 sa önce',
          likes: 24,
        ),
        ConceptAnnouncementItem(
          title: 'Şehir Ligi hazırlık maçı kadrosu',
          body: 'Cumartesi 14:00 karşılaşması için 14 kişilik maç kadrosu yayınlandı.',
          tag: 'Maç',
          time: 'Dün',
          likes: 41,
        ),
        ConceptAnnouncementItem(
          title: 'Haftanın devamlılık rozeti: %96',
          body: 'U16 Yıldızlar son 4 haftada en yüksek antrenman katılım oranına ulaştı.',
          tag: 'Başarı',
          time: '20 Ara',
          likes: 58,
        ),
      ],
      sessions: [
        ConceptSessionItem(
          title: isSwan ? 'Teknik & Servis' : 'Pas & Geçiş',
          team: isSwan ? 'U16 Yıldızlar' : 'U15 Akademi',
          field: isSwan ? 'Salon A • Kort 1' : 'Ana Saha',
          time: '18:30',
          dateLabel: 'Bugün',
          isMatch: false,
        ),
        ConceptSessionItem(
          title: 'Kondisyon & Çeviklik',
          team: isSwan ? 'U14 Gençler' : 'U13 Gelişim',
          field: isSwan ? 'Salon B' : 'Atletizm Pisti',
          time: '17:00',
          dateLabel: 'Yarın',
          isMatch: false,
        ),
        ConceptSessionItem(
          title: 'Hazırlık Maçı — Şehir Ligi',
          team: isSwan ? 'U16 Yıldızlar' : 'U15 Akademi',
          field: 'Merkez Spor Salonu',
          time: '14:00',
          dateLabel: '26 Ara',
          isMatch: true,
        ),
      ],
      transactions: const [
        ConceptTransactionItem(
          title: 'Aralık Aidat Tahsilatı',
          subtitle: '15 sporcu • Havale / EFT',
          amountLabel: '+15.000 TL',
          isIncome: true,
          status: 'Onaylandı',
        ),
        ConceptTransactionItem(
          title: 'Kısmi Aidat Ödemesi',
          subtitle: 'Dila Güneş • Nakit',
          amountLabel: '+500 TL',
          isIncome: true,
          status: 'Kısmi',
        ),
        ConceptTransactionItem(
          title: 'Salon Bakım & Aydınlatma',
          subtitle: 'Tesis Gideri • Kart',
          amountLabel: '-2.400 TL',
          isIncome: false,
          status: 'Ödendi',
        ),
        ConceptTransactionItem(
          title: 'Ekipman Yenileme',
          subtitle: 'Malzeme • Fatura',
          amountLabel: '-1.850 TL',
          isIncome: false,
          status: 'Ödendi',
        ),
      ],
      role: role,
    );
  }
}

class ConceptAthleteItem {
  const ConceptAthleteItem({
    required this.name,
    required this.position,
    required this.jersey,
    required this.present,
    required this.paid,
    required this.attendanceRate,
  });

  final String name;
  final String position;
  final int jersey;
  final bool present;
  final bool paid;
  final int attendanceRate;
}

class ConceptAnnouncementItem {
  const ConceptAnnouncementItem({
    required this.title,
    required this.body,
    required this.tag,
    required this.time,
    required this.likes,
  });

  final String title;
  final String body;
  final String tag;
  final String time;
  final int likes;
}

class ConceptSessionItem {
  const ConceptSessionItem({
    required this.title,
    required this.team,
    required this.field,
    required this.time,
    required this.dateLabel,
    required this.isMatch,
  });

  final String title;
  final String team;
  final String field;
  final String time;
  final String dateLabel;
  final bool isMatch;
}

class ConceptTransactionItem {
  const ConceptTransactionItem({
    required this.title,
    required this.subtitle,
    required this.amountLabel,
    required this.isIncome,
    required this.status,
  });

  final String title;
  final String subtitle;
  final String amountLabel;
  final bool isIncome;
  final String status;
}

class ConceptNavItem {
  const ConceptNavItem({
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.badge,
  });

  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final int? badge;
}
