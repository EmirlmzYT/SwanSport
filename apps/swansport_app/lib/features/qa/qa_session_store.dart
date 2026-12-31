import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

const qaVault = FlutterSecureStorage();

/// Keeps each real Auth session in Keychain under its gateway and user ID.
class QaSessionStorage extends LocalStorage {
  QaSessionStorage(String origin)
      : key = 'qa.session.${base64Url.encode(utf8.encode(origin))}';
  final String key;
  String? _allowedUser;
  String get _index => '$key.users';
  String get _active => '$key.active';
  String _entry(String id) => '$key.user.$id';
  String _admin(String id) => '$key.admin.$id';
  String _details(String id) => '$key.details.$id';

  @override
  Future<void> initialize() async {
    final legacy = await qaVault.read(key: key);
    if (legacy != null) {
      await persistSession(legacy);
      await qaVault.delete(key: key);
    }
  }

  String? getUserId(String session) {
    try {
      return (jsonDecode(session)['user'] as Map)['id'] as String?;
    } catch (_) {
      return null;
    }
  }

  void blockOldWrites(String? nextUser) => _allowedUser = nextUser ?? 'pending';
  Future<void> activate(String session) async {
    final id = getUserId(session);
    if (id == null) throw StateError('Session user missing');
    _allowedUser = id;
    await persistSession(session);
  }

  Future<List<String>> users() async {
    final value = await qaVault.read(key: _index);
    return value == null ? [] : List<String>.from(jsonDecode(value) as List);
  }

  Future<String?> sessionFor(String id) => qaVault.read(key: _entry(id));
  Future<bool> isAdmin(String id) async =>
      await qaVault.read(key: _admin(id)) != 'false';
  Future<void> markAdmin(String id, bool value) =>
      qaVault.write(key: _admin(id), value: '$value');
  Future<void> saveDetails(String id, Map<String, dynamic> value) =>
      qaVault.write(key: _details(id), value: jsonEncode(value));
  Future<String?> details(String id) => qaVault.read(key: _details(id));
  Future<String?> activeUser() => qaVault.read(key: _active);

  @override
  Future<bool> hasAccessToken() async => await accessToken() != null;
  @override
  Future<String?> accessToken() async {
    final id = await activeUser();
    return id == null ? null : sessionFor(id);
  }

  @override
  Future<void> persistSession(String value) async {
    final id = getUserId(value);
    if (id == null || (_allowedUser != null && _allowedUser != id)) return;
    await qaVault.write(key: _entry(id), value: value);
    final ids = await users();
    if (!ids.contains(id)) {
      await qaVault.write(key: _index, value: jsonEncode([...ids, id]));
    }
    await qaVault.write(key: _active, value: id);
  }

  Future<void> removeUser(String id) async {
    await qaVault.delete(key: _entry(id));
    await qaVault.delete(key: _admin(id));
    await qaVault.delete(key: _details(id));
    await qaVault.write(
        key: _index, value: jsonEncode((await users())..remove(id)));
    if (await activeUser() == id) await qaVault.delete(key: _active);
  }

  @override
  Future<void> removePersistedSession() async {
    final id = await activeUser();
    if (id != null) await removeUser(id);
  }
}
