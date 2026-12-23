import 'package:flutter/material.dart';

enum ApprovedProduct { app, pro, console }

enum ApprovedRole { athlete, parent, coach, manager, accountant, owner }

enum ApprovedDataState { normal, loading, empty, error, offline }

enum ApprovedAttendanceStatus { present, absent, excused, late }

extension ApprovedRoleMeta on ApprovedRole {
  String get label => switch (this) {
        ApprovedRole.athlete => 'Sporcu',
        ApprovedRole.parent => 'Veli',
        ApprovedRole.coach => 'Antrenör',
        ApprovedRole.manager => 'Kulüp Yöneticisi',
        ApprovedRole.accountant => 'Muhasebe',
        ApprovedRole.owner => 'Kulüp Sahibi',
      };

  bool get canViewFinance =>
      this == ApprovedRole.manager ||
      this == ApprovedRole.accountant ||
      this == ApprovedRole.owner;
}

extension ApprovedAttendanceMeta on ApprovedAttendanceStatus {
  String get label => switch (this) {
        ApprovedAttendanceStatus.present => 'Var',
        ApprovedAttendanceStatus.absent => 'Yok',
        ApprovedAttendanceStatus.excused => 'İzinli',
        ApprovedAttendanceStatus.late => 'Geç',
      };

  IconData get icon => switch (this) {
        ApprovedAttendanceStatus.present => Icons.check_circle,
        ApprovedAttendanceStatus.absent => Icons.cancel,
        ApprovedAttendanceStatus.excused => Icons.event_busy,
        ApprovedAttendanceStatus.late => Icons.schedule,
      };
}

/// Ödeme sınıflandırma yardımcısı (düzeltilmiş kısmi ödeme mantığı).
enum PaymentClassification { full, partial, invalid }

class PaymentOutcome {
  const PaymentOutcome({
    required this.debtBefore,
    required this.paymentAmount,
    required this.remainingAfter,
    required this.classification,
  });

  final double debtBefore;
  final double paymentAmount;
  final double remainingAfter;
  final PaymentClassification classification;

  String get label => switch (classification) {
        PaymentClassification.full => 'Tam ödeme',
        PaymentClassification.partial => 'Kısmi ödeme',
        PaymentClassification.invalid => 'Geçersiz tutar',
      };

  /// Örnek: 1.000 TL borç, 500 TL ödeme => Kalan 500 TL, sınıflandırma "Kısmi ödeme".
  static PaymentOutcome compute(double debtBefore, double payment) {
    if (payment <= 0 || debtBefore <= 0) {
      return PaymentOutcome(
        debtBefore: debtBefore,
        paymentAmount: 0,
        remainingAfter: debtBefore.clamp(0, double.infinity),
        classification: PaymentClassification.invalid,
      );
    }
    final applied = payment.clamp(0.0, debtBefore);
    final remaining = (debtBefore - applied).clamp(0.0, double.infinity);
    return PaymentOutcome(
      debtBefore: debtBefore,
      paymentAmount: applied,
      remainingAfter: remaining,
      classification: remaining <= 0.01 ? PaymentClassification.full : PaymentClassification.partial,
    );
  }
}

/// Türkçe para biçimlendirme (15.500,00 TL).
String formatTrLira(double amount, {bool decimals = true}) {
  final neg = amount < 0;
  final parts = amount.abs().toStringAsFixed(2).split('.');
  final intStr = parts[0];
  final buf = StringBuffer();
  for (var i = 0; i < intStr.length; i++) {
    final rem = intStr.length - i;
    buf.write(intStr[i]);
    if (rem > 1 && rem % 3 == 1) buf.write('.');
  }
  return '${neg ? "-" : ""}${buf.toString()}${decimals ? ",${parts[1]}" : ""} TL';
}

/// Sunum ekranlarına aktarılan bağımsız veri modelleri.
class ApprovedClubModel {
  const ApprovedClubModel({
    required this.id,
    required this.name,
    required this.branch,
    required this.city,
    required this.facility,
    required this.foundedYear,
  });

  final String id;
  final String name;
  final String branch;
  final String city;
  final String facility;
  final int foundedYear;
}

class ApprovedTeamModel {
  const ApprovedTeamModel({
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

class ApprovedAthleteModel {
  const ApprovedAthleteModel({
    required this.id,
    required this.name,
    required this.teamName,
    required this.position,
    required this.jersey,
    required this.age,
    required this.parentName,
    required this.parentPhone,
    required this.duesTotal,
    required this.duesPaid,
    required this.attendanceRate,
    required this.status,
  });

  final String id;
  final String name;
  final String teamName;
  final String position;
  final int jersey;
  final int age;
  final String parentName;
  final String parentPhone;
  final double duesTotal;
  final double duesPaid;
  final int attendanceRate;
  final ApprovedAttendanceStatus status;

  double get outstanding => (duesTotal - duesPaid).clamp(0, double.infinity);
  bool get isPaid => outstanding <= 0.01;
  bool get isPartial => duesPaid > 0 && !isPaid;
}

class ApprovedSessionModel {
  const ApprovedSessionModel({
    required this.id,
    required this.title,
    required this.teamName,
    required this.coachName,
    required this.field,
    required this.dateLabel,
    required this.timeLabel,
    required this.isMatch,
    this.cancelled = false,
  });

  final String id;
  final String title;
  final String teamName;
  final String coachName;
  final String field;
  final String dateLabel;
  final String timeLabel;
  final bool isMatch;
  final bool cancelled;
}

class ApprovedPostModel {
  const ApprovedPostModel({
    required this.id,
    required this.author,
    required this.roleLabel,
    required this.title,
    required this.body,
    required this.tag,
    required this.timeLabel,
    required this.likes,
    required this.comments,
    this.liked = false,
  });

  final String id;
  final String author;
  final String roleLabel;
  final String title;
  final String body;
  final String tag;
  final String timeLabel;
  final int likes;
  final int comments;
  final bool liked;
}

class ApprovedTransactionModel {
  const ApprovedTransactionModel({
    required this.id,
    required this.title,
    required this.party,
    required this.dateLabel,
    required this.amount,
    required this.isIncome,
    required this.method,
    required this.statusLabel,
  });

  final String id;
  final String title;
  final String party;
  final String dateLabel;
  final double amount;
  final bool isIncome;
  final String method;
  final String statusLabel;
}

class ApprovedMessageModel {
  const ApprovedMessageModel({
    required this.id,
    required this.sender,
    required this.roleLabel,
    required this.preview,
    required this.timeLabel,
    required this.unread,
  });

  final String id;
  final String sender;
  final String roleLabel;
  final String preview;
  final String timeLabel;
  final bool unread;
}

class ApprovedNotificationModel {
  const ApprovedNotificationModel({
    required this.id,
    required this.title,
    required this.body,
    required this.timeLabel,
    required this.unread,
  });

  final String id;
  final String title;
  final String body;
  final String timeLabel;
  final bool unread;
}

class ApprovedNavDest {
  const ApprovedNavDest({
    required this.id,
    required this.label,
    required this.icon,
    required this.selectedIcon,
    this.group,
    this.badge,
  });

  final String id;
  final String label;
  final IconData icon;
  final IconData selectedIcon;
  final String? group;
  final int? badge;
}

/// Tüm onaylı sunum ekranlarının tükettiği tek tip görünüm modeli.
class ApprovedViewState {
  const ApprovedViewState({
    required this.role,
    required this.activeClub,
    required this.clubs,
    required this.teams,
    required this.athletes,
    required this.sessions,
    required this.posts,
    required this.transactions,
    required this.messages,
    required this.notifications,
    required this.activeTeamId,
    required this.selectedChildId,
    required this.dataState,
    required this.pendingAttendanceChanges,
    required this.isSyncing,
    required this.collectionTrend,
    required this.attendanceTrend,
    required this.trendLabels,
    required this.userName,
  });

  final ApprovedRole role;
  final ApprovedClubModel activeClub;
  final List<ApprovedClubModel> clubs;
  final List<ApprovedTeamModel> teams;
  final List<ApprovedAthleteModel> athletes;
  final List<ApprovedSessionModel> sessions;
  final List<ApprovedPostModel> posts;
  final List<ApprovedTransactionModel> transactions;
  final List<ApprovedMessageModel> messages;
  final List<ApprovedNotificationModel> notifications;
  final String activeTeamId;
  final String selectedChildId;
  final ApprovedDataState dataState;
  final int pendingAttendanceChanges;
  final bool isSyncing;
  final List<double> collectionTrend;
  final List<double> attendanceTrend;
  final List<String> trendLabels;
  final String userName;

  int get presentCount =>
      athletes.where((a) => a.status == ApprovedAttendanceStatus.present).length;
  int get absentCount =>
      athletes.where((a) => a.status == ApprovedAttendanceStatus.absent).length;
  int get excusedCount =>
      athletes.where((a) => a.status == ApprovedAttendanceStatus.excused).length;
  int get lateCount =>
      athletes.where((a) => a.status == ApprovedAttendanceStatus.late).length;
  int get attendanceRate => athletes.isEmpty
      ? 0
      : (((presentCount + lateCount) / athletes.length) * 100).round();

  double get totalAccrued => athletes.fold(0, (s, a) => s + a.duesTotal);
  double get totalCollected => athletes.fold(0, (s, a) => s + a.duesPaid);
  double get totalOutstanding => athletes.fold(0, (s, a) => s + a.outstanding);

  ApprovedAthleteModel get activeChild => athletes.firstWhere(
        (a) => a.id == selectedChildId,
        orElse: () => athletes.first,
      );

  ApprovedTeamModel get activeTeam => teams.firstWhere(
        (t) => t.id == activeTeamId,
        orElse: () => teams.first,
      );
}
