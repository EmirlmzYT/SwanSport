import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import 'qa_session_store.dart';

class QaAccountSheet extends StatefulWidget {
  const QaAccountSheet({
    required this.storage,
    required this.active,
    required this.change,
    required this.remove,
    required this.clear,
    required this.configure,
    super.key,
  });

  final QaSessionStorage storage;
  final String? active;
  final Future<void> Function({String? id, String? email, String? password})
      change;
  final Future<void> Function(String) remove;
  final Future<void> Function() clear;
  final Future<void> Function() configure;

  @override
  State<QaAccountSheet> createState() => _QaAccountSheetState();
}

class _Account {
  const _Account(this.id, this.name, this.group, this.description);
  final String id, name, group, description;
}

class _QaAccountSheetState extends State<QaAccountSheet> {
  late Future<List<_Account>> _accounts = _load();

  Map<String, dynamic> _decode(String? value) {
    try {
      return jsonDecode(value ?? '{}') as Map<String, dynamic>;
    } catch (_) {
      return {};
    }
  }

  Future<List<_Account>> _load() async {
    final accounts = <_Account>[];
    for (final id in await widget.storage.users()) {
      final info = _decode(await widget.storage.details(id));
      final user = _decode(await widget.storage.sessionFor(id))['user']
              as Map<String, dynamic>? ??
          {};
      final meta = user['user_metadata'] as Map<String, dynamic>? ?? {};
      final memberships = (info['memberships'] as List? ?? [])
          .whereType<Map<String, dynamic>>();
      final roles =
          memberships.map((m) => m['role']).whereType<String>().toSet();
      final guardians = info['guardians'] as int? ?? 0;
      final group = info['admin'] == true
          ? 'Platform yöneticileri'
          : roles.contains('club_admin')
              ? 'Kulüp yöneticileri'
              : roles.contains('coach')
                  ? 'Antrenörler'
                  : guardians > 0
                      ? 'Veliler'
                      : 'Diğer hesaplar';
      final description = memberships
          .map((m) => [
                m['role'],
                m['clubs']?['name'],
                m['teams']?['name'],
              ].whereType<String>().join(' · '))
          .join(' / ');
      accounts.add(_Account(
          id,
          '${info['name'] ?? meta['full_name'] ?? user['email'] ?? 'Hesap'}',
          group,
          description.isEmpty ? group : description));
    }
    accounts.sort((a, b) => a.group.compareTo(b.group));
    return accounts;
  }

  Future<void> _add() async {
    final email = TextEditingController(), password = TextEditingController();
    final accepted = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Test hesabı ekle'),
        content: Column(mainAxisSize: MainAxisSize.min, children: [
          TextField(
              controller: email,
              keyboardType: TextInputType.emailAddress,
              decoration: const InputDecoration(labelText: 'E-posta')),
          TextField(
              controller: password,
              obscureText: true,
              decoration: const InputDecoration(labelText: 'Şifre')),
        ]),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context, false),
              child: const Text('İptal')),
          FilledButton(
              onPressed: () => Navigator.pop(context, true),
              child: const Text('Giriş')),
        ],
      ),
    );
    final e = email.text.trim(), p = password.text;
    email.dispose();
    password.dispose();
    if (accepted == true && mounted) {
      Navigator.pop(context);
      await widget.change(email: e, password: p);
    }
  }

  Future<void> _test() async {
    var ok = false;
    try {
      await Supabase.instance.client.from('profiles').select('id').limit(1);
      ok = true;
    } catch (_) {}
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(ok ? 'Bağlantı başarılı' : 'Bağlantı doğrulanamadı')));
    }
  }

  @override
  Widget build(BuildContext context) => SafeArea(
        child: FractionallySizedBox(
            heightFactor: .85,
            child: Column(children: [
              const Padding(
                  padding: EdgeInsets.all(18),
                  child: Text('QA Test Merkezi',
                      style: TextStyle(
                          fontSize: 22, fontWeight: FontWeight.w700))),
              Expanded(
                  child: FutureBuilder<List<_Account>>(
                future: _accounts,
                builder: (context, snapshot) {
                  if (snapshot.hasError)
                    return const Center(child: Text('Hesaplar okunamadı.'));
                  if (!snapshot.hasData)
                    return const Center(child: CircularProgressIndicator());
                  final accounts = snapshot.data!;
                  final groups = accounts.map((a) => a.group).toSet();
                  return ListView(children: [
                    for (final group in groups) ...[
                      Padding(
                          padding: const EdgeInsets.fromLTRB(16, 12, 16, 4),
                          child: Text(group,
                              style: Theme.of(context).textTheme.titleSmall)),
                      for (final account
                          in accounts.where((a) => a.group == group))
                        ListTile(
                          leading: CircleAvatar(
                              child: Icon(account.id == widget.active
                                  ? Icons.check
                                  : Icons.person_outline)),
                          title: Text(account.name),
                          subtitle: Text(
                              '${account.description} · ${account.id == widget.active ? 'Aktif oturum' : 'Kayıtlı oturum'}'),
                          onTap: account.id == widget.active
                              ? null
                              : () {
                                  Navigator.pop(context);
                                  widget.change(id: account.id);
                                },
                          trailing: IconButton(
                              icon: const Icon(Icons.delete_outline),
                              onPressed: () async {
                                await widget.remove(account.id);
                                if (mounted)
                                  setState(() => _accounts = _load());
                              }),
                        ),
                    ],
                    ListTile(
                        leading: const Icon(Icons.person_add_alt),
                        title: const Text('Hesap ekle'),
                        onTap: _add),
                    ListTile(
                        leading: const Icon(Icons.network_check),
                        title: const Text('Bağlantıyı test et'),
                        onTap: _test),
                    ListTile(
                        leading: const Icon(Icons.settings),
                        title: const Text('Test sunucusu bağlantısı'),
                        onTap: () {
                          Navigator.pop(context);
                          widget.configure();
                        }),
                    ListTile(
                        leading: const Icon(Icons.logout),
                        title: const Text('Tüm test oturumlarını kapat'),
                        onTap: () {
                          Navigator.pop(context);
                          widget.clear();
                        }),
                  ]);
                },
              )),
            ])),
      );
}
