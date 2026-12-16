import 'dart:convert';

import 'package:fleet_companion/modules/auth/domain/entities/auth_user.dart';
import 'package:fleet_companion/shared/storage/shared_prefs_store.dart';
import 'package:injectable/injectable.dart';

/// Tài khoản từng đăng nhập trên máy (id → SĐT, tên).
///
/// Dữ liệu chưa gửi chỉ lưu id chủ; màn đăng nhập cần SĐT / tên để hỏi
/// "còn dữ liệu của tài khoản X". Không xoá khi đăng xuất – đúng lúc cần đọc.
/// Không phải bí mật (không có token) → SharedPreferences.
@lazySingleton
class KnownAccounts {
  KnownAccounts(this._store);

  final KeyValueStore _store;

  static const _key = 'auth.known_accounts';

  AuthUser? find(String id) {
    final entry = _read()[id];
    if (entry is! Map<String, dynamic>) return null;
    final phone = entry['phone'];
    final name = entry['name'];
    if (phone is! String || name is! String) return null;
    return AuthUser(id: id, phone: phone, name: name);
  }

  Future<void> remember(AuthUser user) async {
    final all = _read();
    final next = {'phone': user.phone, 'name': user.name};
    final current = all[user.id];
    if (current is Map &&
        current['phone'] == next['phone'] &&
        current['name'] == next['name']) {
      return;
    }
    all[user.id] = next;
    await _store.setString(_key, jsonEncode(all));
  }

  Map<String, dynamic> _read() {
    final raw = _store.getString(_key);
    if (raw == null) return {};
    try {
      final decoded = jsonDecode(raw);
      return decoded is Map<String, dynamic> ? decoded : {};
    } on FormatException {
      // Hỏng → coi như chưa biết ai; lần đăng nhập sau ghi lại.
      return {};
    }
  }
}
