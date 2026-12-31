import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../app/test_center_actions.dart';
import '../../app/widgets/swan_scaffold.dart';
import 'qa_session_store.dart';
import 'qa_account_sheet.dart';

/// Recreates the entire app scope after every authenticated account switch.
class QaSwitchRoot extends StatefulWidget {
  const QaSwitchRoot(
      {required this.storage,
      required this.child,
      required this.onConfigure,
      super.key});
  final QaSessionStorage storage;
  final Widget child;
  final Future<void> Function() onConfigure;
  @override
  State<QaSwitchRoot> createState() => _QaSwitchRootState();
}

class _QaSwitchRootState extends State<QaSwitchRoot> {
  final _device = LocalAuthentication();
  bool _busy = true;
  bool _locked = false;
  int _revision = 0;
  String? _verifiedUser;
  String? _error;
  late final StreamSubscription<AuthState> _authSub;
  SupabaseClient get client => Supabase.instance.client;

  @override
  void initState() {
    super.initState();
    _authSub = client.auth.onAuthStateChange.listen((event) {
      if (!_busy &&
          event.event == AuthChangeEvent.signedIn &&
          event.session?.user.id != _verifiedUser) _checkLogin();
    });
    WidgetsBinding.instance.addPostFrameCallback((_) => _checkLogin());
  }

  Future<bool> _verifyDevice() async {
    try {
      return await _device.authenticate(
          localizedReason: 'Platform yöneticisi QA oturumunu doğrulayın');
    } catch (_) {
      return false;
    }
  }

  Future<bool> _recordCurrent() async {
    final user = client.auth.currentUser;
    if (user == null) return false;
    final row = await client
        .from('profiles')
        .select('full_name,is_platform_admin')
        .eq('id', user.id)
        .single();
    final admin = row['is_platform_admin'] == true;
    final memberships = await client
        .from('club_memberships')
        .select('role,clubs(name),teams(name)')
        .eq('profile_id', user.id)
        .eq('status', 'active');
    final guardians =
        await client.from('guardians').select('id').eq('profile_id', user.id);
    await widget.storage.saveDetails(user.id, {
      'name': row['full_name'],
      'admin': admin,
      'memberships': memberships,
      'guardians': guardians.length
    });
    await widget.storage.markAdmin(user.id, admin);
    return admin;
  }

  Future<void> _checkLogin() async {
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      if (client.auth.currentSession != null) {
        final admin = await _recordCurrent();
        if (admin && !await _verifyDevice())
          throw StateError('Cihaz doğrulaması gerekli.');
      }
      _verifiedUser = client.auth.currentUser?.id;
      if (mounted)
        setState(() {
          _busy = false;
          _locked = false;
          _revision++;
        });
    } catch (_) {
      if (mounted)
        setState(() {
          _busy = false;
          _locked = true;
          _error = 'Oturum doğrulanamadı. Hesabı yeniden seçin.';
        });
    }
  }

  Future<void> _change({String? id, String? email, String? password}) async {
    if (_busy) return;
    final saved = id == null ? null : await widget.storage.sessionFor(id);
    if (id != null && saved == null) return;
    var deviceVerified = false;
    if (id != null && await widget.storage.isAdmin(id)) {
      deviceVerified = await _verifyDevice();
      if (!deviceVerified) return;
    }
    if (!mounted) return;
    setState(() {
      _busy = true;
      _error = null;
    });
    // Dispose the old ProviderScope and its listeners before changing credentials.
    await WidgetsBinding.instance.endOfFrame;
    try {
      final old = client.auth.currentSession;
      if (old != null) await widget.storage.activate(jsonEncode(old.toJson()));
      widget.storage.blockOldWrites(id);
      client.auth.stopAutoRefresh();
      await client.removeAllChannels();
      AuthResponse result;
      if (saved != null) {
        final data = jsonDecode(saved) as Map<String, dynamic>;
        result = await client.auth.setSession(data['refresh_token'] as String);
      } else {
        result = await client.auth
            .signInWithPassword(email: email!, password: password!);
      }
      final session = result.session;
      if (session == null) throw StateError('Oturum yenilenemedi.');
      final admin = await _recordCurrent();
      if (admin && !deviceVerified && !await _verifyDevice()) {
        await client.auth.signOut(scope: SignOutScope.local);
        throw StateError('Cihaz doğrulaması gerekli.');
      }
      await widget.storage.activate(jsonEncode(session.toJson()));
      _verifiedUser = session.user.id;
      client.auth.startAutoRefresh();
      if (mounted)
        setState(() {
          _busy = false;
          _locked = false;
          _revision++;
        });
    } catch (_) {
      client.auth.startAutoRefresh();
      if (mounted)
        setState(() {
          _busy = false;
          _locked = true;
          _revision++;
          _error =
              'Oturum yenilenemedi. E-posta ve şifreyle yeniden giriş yapın.';
        });
    }
  }

  Future<void> _remove(String id) async {
    if (id == client.auth.currentUser?.id) {
      setState(() {
        _busy = true;
      });
      await WidgetsBinding.instance.endOfFrame;
      await client.removeAllChannels();
      await client.auth.signOut(scope: SignOutScope.local);
      await widget.storage.removeUser(id);
      if (mounted)
        setState(() {
          _busy = false;
          _locked = false;
          _revision++;
        });
    } else {
      await widget.storage.removeUser(id);
    }
  }

  Future<void> _clear() async {
    setState(() {
      _busy = true;
    });
    await WidgetsBinding.instance.endOfFrame;
    await client.removeAllChannels();
    await client.auth.signOut(scope: SignOutScope.local);
    for (final id in await widget.storage.users()) {
      await widget.storage.removeUser(id);
    }
    if (mounted)
      setState(() {
        _busy = false;
        _locked = false;
        _revision++;
      });
  }

  void _open(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      builder: (_) => QaAccountSheet(
          storage: widget.storage,
          active: client.auth.currentUser?.id,
          change: _change,
          remove: _remove,
          clear: _clear,
          configure: () async {
            setState(() {
              _busy = true;
            });
            await WidgetsBinding.instance.endOfFrame;
            await widget.onConfigure();
          }),
    );
  }

  @override
  void dispose() {
    _authSub.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (_busy || _locked) {
      return MaterialApp(
          home: SwanScaffold(
              body: SafeArea(
                  child: Center(
                      child: _busy
                          ? const CircularProgressIndicator()
                          : Column(mainAxisSize: MainAxisSize.min, children: [
                              Text(_error ?? 'Oturum kilitli.'),
                              Builder(
                                  builder: (context) => FilledButton(
                                      onPressed: () => _open(context),
                                      child: const Text('Test hesabı seç'))),
                            ])))));
    }
    return TestCenterActions(
        open: _open,
        child: KeyedSubtree(key: ValueKey(_revision), child: widget.child));
  }
}
