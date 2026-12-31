import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:http/http.dart' as http;
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:swansport_core/swansport_core.dart';

import '../../app/bootstrap/bootstrap.dart';
import '../../app/config/app_environment.dart';

const _vault = FlutterSecureStorage();
const _configKey = 'qa.connection.v1';

/// Accept only a local private IPv4 gateway on the QA API port.
Uri? qaGateway(String input) {
  final uri = Uri.tryParse(input.trim());
  if (uri == null ||
      !['http', 'https'].contains(uri.scheme) ||
      uri.userInfo.isNotEmpty ||
      uri.hasQuery ||
      uri.hasFragment ||
      (uri.path.isNotEmpty && uri.path != '/') ||
      uri.port != 59421) return null;
  final parts = uri.host.split('.').map(int.tryParse).toList();
  if (parts.length != 4 || parts.any((n) => n == null || n < 0 || n > 255))
    return null;
  if (parts.join('.') != uri.host) return null;
  final a = parts[0]!, b = parts[1]!;
  if (!(a == 10 || (a == 172 && b >= 16 && b <= 31) || (a == 192 && b == 168)))
    return null;
  return Uri(scheme: uri.scheme, host: uri.host, port: uri.port);
}

/// Reject privileged JWTs before any network request or persistence.
bool isQaClientKey(String key) {
  if (key.startsWith('sb_publishable_') && key.length > 20) return true;
  try {
    final pieces = key.split('.');
    if (pieces.length != 3) return false;
    final payload = jsonDecode(
        utf8.decode(base64Url.decode(base64Url.normalize(pieces[1]))));
    return payload is Map && payload['role'] == 'anon';
  } catch (_) {
    return false;
  }
}

/// Stores sessions in Keychain under the exact gateway origin.
class QaSessionStorage extends LocalStorage {
  QaSessionStorage(String origin)
      : key = 'qa.session.${base64Url.encode(utf8.encode(origin))}';
  final String key;
  @override
  Future<void> initialize() async {}
  @override
  Future<bool> hasAccessToken() => _vault.containsKey(key: key);
  @override
  Future<String?> accessToken() => _vault.read(key: key);
  @override
  Future<void> removePersistedSession() => _vault.delete(key: key);
  @override
  Future<void> persistSession(String value) =>
      _vault.write(key: key, value: value);
}

class QaConnectionApp extends StatelessWidget {
  const QaConnectionApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'SwanSport QA',
        home: const _ConnectionScreen(),
      );
}

class _ConnectionScreen extends StatefulWidget {
  const _ConnectionScreen();
  @override
  State<_ConnectionScreen> createState() => _ConnectionScreenState();
}

class _ConnectionScreenState extends State<_ConnectionScreen> {
  final _url = TextEditingController();
  final _key = TextEditingController();
  bool _busy = false;
  String? _message;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    try {
      final saved = await _vault.read(key: _configKey);
      if (saved == null) return;
      final data = jsonDecode(saved) as Map<String, dynamic>;
      if (!mounted) return;
      _url.text = data['url'] as String;
      _key.text = data['key'] as String;
    } catch (_) {
      if (mounted)
        setState(() => _message = 'Kayıtlı bağlantı okunamadı. Yeniden girin.');
    }
  }

  Future<void> _connect() async {
    final uri = qaGateway(_url.text);
    final key = _key.text.trim();
    if (uri == null || !isQaClientKey(key)) {
      setState(() => _message =
          'Yerel QA adresini ve public/anon anahtarını kontrol edin.');
      return;
    }
    setState(() {
      _busy = true;
      _message = null;
    });
    final client = http.Client();
    try {
      final request =
          http.Request('GET', uri.replace(path: '/auth/v1/settings'))
            ..followRedirects = false
            ..headers['apikey'] = key;
      final response =
          await client.send(request).timeout(const Duration(seconds: 8));
      if (response.statusCode != 200) throw StateError('Gateway unavailable');
      final previous = await _vault.read(key: _configKey);
      if (previous != null) {
        final old = jsonDecode(previous) as Map<String, dynamic>;
        if (old['url'] == uri.toString() && old['key'] != key) {
          await QaSessionStorage(uri.toString()).removePersistedSession();
        }
      }
      await _vault.write(
          key: _configKey,
          value: jsonEncode({'url': uri.toString(), 'key': key}));
      if (!mounted) return;
      await bootstrap(
        const AppEnvironment(
            type: AppEnvironmentType.production,
            label: 'Local QA',
            appName: 'SwanSport QA',
            enableDebugTools: false),
        supabaseConfig: SupabaseConfig(url: uri.toString(), anonKey: key),
        authOptions: FlutterAuthClientOptions(
            localStorage: QaSessionStorage(uri.toString()),
            detectSessionInUri: false),
      );
    } catch (_) {
      if (mounted)
        setState(() => _message =
            'Yerel sunucuya ulaşılamadı. Wi-Fi ve QA ayarlarını kontrol edin.');
    } finally {
      client.close();
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  void dispose() {
    _url.dispose();
    _key.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(title: const Text('SwanSport QA')),
        body: SafeArea(
            child: ListView(padding: const EdgeInsets.all(24), children: [
          const Text('Yerel test sunucusu',
              style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold)),
          const SizedBox(height: 12),
          const Text(
              'Telefon ve bilgisayar aynı güvenilir Wi-Fi ağında olmalı.'),
          TextField(
              controller: _url,
              keyboardType: TextInputType.url,
              autocorrect: false,
              decoration: const InputDecoration(
                  labelText: 'QA API adresi',
                  hintText: 'http://192.168.x.x:59421')),
          TextField(
              controller: _key,
              obscureText: true,
              autocorrect: false,
              decoration:
                  const InputDecoration(labelText: 'Public / anon anahtarı')),
          const SizedBox(height: 20),
          if (_message != null)
            Text(_message!, style: const TextStyle(color: Colors.red)),
          FilledButton(
              onPressed: _busy ? null : _connect,
              child: Text(_busy ? 'Bağlanıyor…' : 'Bağlantıyı test et ve aç')),
          const Text('Bağlantı ve oturum cihazın güvenli deposunda saklanır.'),
        ])),
      );
}
