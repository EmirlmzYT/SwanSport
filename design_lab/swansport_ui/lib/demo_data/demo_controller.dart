import 'package:flutter/material.dart';
import '../design_system/components/swan_data_display.dart';
import 'demo_dataset.dart';

enum PreviewSurface { app, pro, console, gallery, concepts, approved }

enum PreviewVisualState { normal, loading, empty, error }

/// Tüm ürün önizlemeleri arasında paylaşılan bellek içi sentetik durum yöneticisi.
class DemoController extends ChangeNotifier {
  DemoController() {
    _loadClubData(DemoClubId.swanAkademi);
  }

  PreviewSurface surface = PreviewSurface.app;
  DemoClubId activeClubId = DemoClubId.swanAkademi;
  DemoRole activeRole = DemoRole.coach;
  ThemeMode themeMode = ThemeMode.light;
  PreviewVisualState visualState = PreviewVisualState.normal;
  bool isOffline = false;
  bool isSyncing = false;
  bool showPreviewChrome = true;
  double simulatedTextScale = 1.0;

  late List<DemoAthlete> athletes;
  late List<DemoTeam> teams;
  late List<DemoSession> sessions;
  late List<DemoTransaction> transactions;
  late List<DemoAnnouncement> announcements;
  late Map<String, SwanAttendanceMark> attendance;
  int pendingAttendanceChanges = 0;

  // Sosyal akış etkileşimleri
  final Set<String> likedAnnouncementIds = {'a3'};

  // Konsol/App seçimleri
  String selectedChildId = 'SA-01';
  int appNavIndex = 0;
  int proNavIndex = 0;
  int consoleNavIndex = 0;

  DemoClub get activeClub =>
      DemoDataset.clubs.firstWhere((c) => c.id == activeClubId, orElse: () => DemoDataset.clubs.first);

  double get totalAccrued => athletes.fold(0, (sum, a) => sum + a.duesTotal);
  double get totalCollected => athletes.fold(0, (sum, a) => sum + a.duesPaid);
  double get totalOutstanding => athletes.fold(0, (sum, a) => sum + a.outstanding);

  int get presentCount =>
      attendance.values.where((m) => m == SwanAttendanceMark.present).length;
  int get absentCount =>
      attendance.values.where((m) => m == SwanAttendanceMark.absent).length;
  int get excusedCount =>
      attendance.values.where((m) => m == SwanAttendanceMark.excused).length;
  int get lateCount =>
      attendance.values.where((m) => m == SwanAttendanceMark.late).length;

  int get attendanceRatePercent {
    if (athletes.isEmpty) return 0;
    final attended = presentCount + lateCount;
    return ((attended / athletes.length) * 100).round();
  }

  void _loadClubData(DemoClubId id) {
    activeClubId = id;
    teams = DemoDataset.teamsFor(id);
    athletes = DemoDataset.athletesFor(id);
    sessions = DemoDataset.sessionsFor(id);
    transactions = DemoDataset.initialTransactions(id);
    announcements = DemoDataset.announcementsFor(id);
    attendance = DemoDataset.initialAttendance(athletes);
    selectedChildId = athletes.first.id;
    pendingAttendanceChanges = 0;
    isSyncing = false;
  }

  void switchClub(DemoClubId id) {
    if (id == activeClubId) return;
    _loadClubData(id);
    notifyListeners();
  }

  void switchSurface(PreviewSurface next) {
    surface = next;
    notifyListeners();
  }

  void setRole(DemoRole role) {
    activeRole = role;
    notifyListeners();
  }

  void setThemeMode(ThemeMode mode) {
    themeMode = mode;
    notifyListeners();
  }

  void setVisualState(PreviewVisualState state) {
    visualState = state;
    notifyListeners();
  }

  void setOffline(bool offline) {
    isOffline = offline;
    notifyListeners();
  }

  void setShowPreviewChrome(bool show) {
    showPreviewChrome = show;
    notifyListeners();
  }

  void setTextScale(double scale) {
    simulatedTextScale = scale;
    notifyListeners();
  }

  void setAttendance(String athleteId, SwanAttendanceMark mark) {
    if (attendance[athleteId] == mark) return;
    attendance[athleteId] = mark;
    pendingAttendanceChanges++;
    notifyListeners();
  }

  void markAllPresent() {
    var changed = 0;
    for (final athlete in athletes) {
      if (attendance[athlete.id] != SwanAttendanceMark.present) {
        attendance[athlete.id] = SwanAttendanceMark.present;
        changed++;
      }
    }
    pendingAttendanceChanges += changed;
    notifyListeners();
  }

  Future<void> saveAttendanceSimulated() async {
    if (isOffline) {
      notifyListeners();
      return;
    }
    isSyncing = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 350));
    pendingAttendanceChanges = 0;
    isSyncing = false;
    notifyListeners();
  }

  Future<void> syncOfflineSimulated() async {
    isOffline = false;
    isSyncing = true;
    notifyListeners();
    await Future<void>.delayed(const Duration(milliseconds: 400));
    pendingAttendanceChanges = 0;
    isSyncing = false;
    notifyListeners();
  }

  void recordPaymentSimulated(String athleteId, double amount, String method) {
    final idx = athletes.indexWhere((a) => a.id == athleteId);
    if (idx < 0 || amount <= 0) return;
    final athlete = athletes[idx];
    final applied = amount.clamp(0.0, athlete.outstanding);
    if (applied <= 0) return;
    athlete.duesPaid += applied;
    transactions.insert(
      0,
      DemoTransaction(
        id: 'tx-sim-${transactions.length + 1}',
        title: applied >= athlete.outstanding ? 'Aidat Ödemesi (Simülasyon)' : 'Kısmi Ödeme (Simülasyon)',
        athleteName: athlete.name,
        date: DateTime(2026, 12, 24, 18, 45),
        amount: applied,
        isIncome: true,
        method: method,
        statusLabel: athlete.isPaid ? 'Tamamlandı' : 'Kısmi',
      ),
    );
    notifyListeners();
  }

  void toggleLike(String announcementId) {
    if (likedAnnouncementIds.contains(announcementId)) {
      likedAnnouncementIds.remove(announcementId);
    } else {
      likedAnnouncementIds.add(announcementId);
    }
    notifyListeners();
  }

  void setSelectedChild(String athleteId) {
    selectedChildId = athleteId;
    notifyListeners();
  }

  void setAppNav(int index) {
    appNavIndex = index;
    notifyListeners();
  }

  void setProNav(int index) {
    proNavIndex = index;
    notifyListeners();
  }

  void setConsoleNav(int index) {
    consoleNavIndex = index;
    notifyListeners();
  }

  void resetAll() {
    visualState = PreviewVisualState.normal;
    isOffline = false;
    simulatedTextScale = 1.0;
    _loadClubData(activeClubId);
    notifyListeners();
  }
}
