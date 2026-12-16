// Kiểm tra quy tắc kiến trúc bằng cách đọc import / export trong lib/.
// Quy tắc đầy đủ: rules/2-project/architecture.md.
//
// Thêm module nghiệp vụ mới → khai báo trong [_moduleDeps].
// Thêm ngoại lệ (vd shared/database gom bảng Drift) → thêm vào [_allowed] kèm lý do.
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

const _pkg = 'package:fleet_companion/';

/// Đồ thị phụ thuộc giữa module nghiệp vụ: module → các module nó được dùng.
/// Phải là đồ thị không vòng. Thứ tự dự kiến:
/// auth ← vehicle ← location ← trip ← alert · evidence ← sync
const Map<String, Set<String>> _moduleDeps = {
  'auth': {},
  'vehicle': {},
  'location': {},
  'trip': {'location'},
  'alert': {'vehicle', 'trip'},
  'evidence': {},
  'sync': {'trip', 'evidence'},
};

/// Ngoại lệ đã duyệt: (file nguồn, import đích) – để trống càng lâu càng tốt.
const Set<(String, String)> _allowed = {
  // Một AppDatabase gom bảng Drift của các module (transaction chung, một file DB).
  (
    'shared/database/app_database.dart',
    'package:fleet_companion/modules/trip/data/sources/local/trip_tables.dart',
  ),
  (
    'shared/database/app_database.dart',
    'package:fleet_companion/modules/sync/data/sources/local/sync_tables.dart',
  ),
  (
    'shared/database/app_database.dart',
    'package:fleet_companion/modules/evidence/data/sources/local/evidence_tables.dart',
  ),
  (
    'shared/database/app_database.dart',
    'package:fleet_companion/modules/alert/data/sources/local/alert_tables.dart',
  ),
};

/// Repository impl còn được dùng thẳng `AppDatabase` (chưa chuyển truy vấn sang
/// `sources/local/<x>_local_source.dart`). Tách xong file nào → xoá khỏi đây;
/// rỗng → mọi repository impl đều bị chặn.
const Set<String> _repositoriesStillOnDrift = {
  'modules/trip/data/repositories/trip_sync_repository_impl.dart',
  'modules/evidence/data/repositories/evidence_repository_impl.dart',
  'modules/evidence/data/repositories/evidence_sync_repository_impl.dart',
  'modules/sync/data/repositories/sync_repository_impl.dart',
};

class _Import {
  _Import(this.from, this.target);

  /// Đường dẫn tương đối trong lib/, vd `features/history/trip_detail/x.dart`.
  final String from;

  /// URI gốc trong câu import / export.
  final String target;

  /// Đích trong lib/ nếu là `package:fleet_companion/...`, ngược lại null.
  String? get local =>
      target.startsWith(_pkg) ? target.substring(_pkg.length) : null;

  @override
  String toString() => '$from  →  $target';
}

final _directive = RegExp(
  r'''^\s*(?:import|export)\s+['"]([^'"]+)['"]''',
  multiLine: true,
);

bool _isGenerated(String path) =>
    path.endsWith('.g.dart') ||
    path.endsWith('.freezed.dart') ||
    path.endsWith('.config.dart') ||
    path.contains('/l10n/gen/');

List<_Import> _collect() {
  final root = Directory('lib');
  final result = <_Import>[];
  for (final entity in root.listSync(recursive: true)) {
    if (entity is! File || !entity.path.endsWith('.dart')) continue;
    final rel = entity.path
        .replaceAll(r'\', '/')
        .replaceFirst(RegExp('^lib/'), '');
    if (_isGenerated(rel)) continue;
    for (final m in _directive.allMatches(entity.readAsStringSync())) {
      result.add(_Import(rel, m.group(1)!));
    }
  }
  return result;
}

String? _segment(String path, String prefix, int index) {
  if (!path.startsWith(prefix)) return null;
  final parts = path.substring(prefix.length).split('/');
  return parts.length > index ? parts[index] : null;
}

String? _moduleOf(String path) => _segment(path, 'modules/', 0);
String? _featureOf(String path) => _segment(path, 'features/', 0);

/// Thư mục con của feature không phải là một màn.
const _featureCommonDirs = {'bloc', 'widgets', 'popup', 'models', 'shared'};

/// Màn chứa file: `features/<f>/<màn>/...` (feature nhiều màn). File ở gốc
/// feature hoặc trong [_featureCommonDirs] → null.
String? _screenOf(String path) {
  if (!path.startsWith('features/')) return null;
  final parts = path.substring('features/'.length).split('/');
  if (parts.length < 3 || _featureCommonDirs.contains(parts[1])) return null;
  return parts[1];
}

bool _isFlutterUi(String target) =>
    RegExp(r'^package:flutter/(widgets|material|cupertino)\.dart$')
        .hasMatch(target);
bool _isFlutterAny(String target) =>
    target.startsWith('package:flutter/') ||
    target.startsWith('package:flutter_');
bool _isInfraPackage(String target) =>
    target.startsWith('package:dio/') ||
    target.startsWith('package:drift') ||
    target.startsWith('package:vehicle_link/') ||
    target.startsWith('package:shared_preferences/') ||
    target.startsWith('package:flutter_secure_storage/');

void main() {
  final imports = _collect();

  void expectNone(String rule, bool Function(_Import i) violates) {
    final bad = imports
        .where((i) => violates(i) && !_allowed.contains((i.from, i.target)))
        .toList();
    expect(bad, isEmpty, reason: '$rule\n${bad.join('\n')}');
  }

  test('đã quét được file (test tự kiểm tra)', () {
    expect(imports, isNotEmpty);
  });

  test('core/ là Dart thuần: chỉ import dart:*, meta và core/', () {
    expectNone('core/ vi phạm', (i) {
      if (!i.from.startsWith('core/')) return false;
      final local = i.local;
      if (local != null) return !local.startsWith('core/');
      // Danh sách cho phép (không phải danh sách cấm): package mới vào core/
      // phải được duyệt ở đây.
      return !(i.target.startsWith('dart:') ||
          i.target.startsWith('package:meta/'));
    });
  });

  test('core/ chỉ có các thư mục đã duyệt', () {
    const allowedDirs = {'result', 'validation', 'datetime'};
    final dirs = Directory('lib/core')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.replaceAll(r'\', '/').split('/').last)
        .toSet();
    expect(
      dirs.difference(allowedDirs),
      isEmpty,
      reason: 'Thư mục mới trong core/ → duyệt và thêm vào rules trước',
    );
  });

  test('shared/ không phụ thuộc modules/, features/, app/', () {
    expectNone('shared/ vi phạm', (i) {
      final local = i.local;
      return i.from.startsWith('shared/') &&
          local != null &&
          (local.startsWith('modules/') ||
              local.startsWith('features/') ||
              local.startsWith('app/'));
    });
  });

  test('chỉ app/ và main*.dart được import app/', () {
    expectNone('import app/ từ ngoài', (i) {
      final local = i.local;
      if (local == null || !local.startsWith('app/')) return false;
      return !(i.from.startsWith('app/') ||
          RegExp(r'^main(_\w+)?\.dart$').hasMatch(i.from));
    });
  });

  test('modules/: domain Dart thuần, không UI, không import features/ app/ shared/ (domain)', () {
    expectNone('modules/ vi phạm', (i) {
      final module = _moduleOf(i.from);
      if (module == null) return false;
      final isDomain =
          i.from.startsWith('modules/$module/domain/') ||
          i.from == 'modules/$module/$module.dart';
      if (_isFlutterUi(i.target)) return true; // không UI ở bất kỳ lớp nào
      if (isDomain && (_isFlutterAny(i.target) || _isInfraPackage(i.target))) {
        return true;
      }
      final local = i.local;
      if (local == null) return false;
      if (local.startsWith('features/') || local.startsWith('app/')) {
        return true;
      }
      if (isDomain && local.startsWith('shared/')) return true;
      return false;
    });
  });

  test('module khác chỉ được dùng qua barrel modules/<m>/<m>.dart và theo đồ thị phụ thuộc', () {
    expectNone('phụ thuộc module sai', (i) {
      final from = _moduleOf(i.from);
      final local = i.local;
      final to = local == null ? null : _moduleOf(local);
      if (from == null || to == null || from == to) return false;
      if (local != 'modules/$to/$to.dart') return true; // không qua barrel
      return !(_moduleDeps[from] ?? const {}).contains(
        to,
      ); // cạnh chưa được duyệt
    });
  });

  test('features/: không import data/ hay ruột module, không import feature khác, không import app/', () {
    expectNone('features/ vi phạm', (i) {
      final feature = _featureOf(i.from);
      final local = i.local;
      if (feature == null || local == null) return false;
      if (local.startsWith('app/')) return true;
      final otherFeature = _featureOf(local);
      if (otherFeature != null && otherFeature != feature) return true;
      final module = _moduleOf(local);
      if (module != null && local != 'modules/$module/$module.dart') {
        return true; // chỉ qua barrel
      }
      return false;
    });
  });

  test('features/<f>/<màn>/: không import màn khác; bloc/ shared/ không import màn', () {
    expectNone(
      'màn import màn khác (dùng chung → <f>/shared/ hoặc <f>/bloc/)',
      (i) {
        final local = i.local;
        if (local == null) return false;
        final feature = _featureOf(i.from);
        if (feature == null || _featureOf(local) != feature) return false;
        final target = _screenOf(local);
        return target != null && target != _screenOf(i.from);
      },
    );
  });

  test(
    'data/repositories/: không dùng thẳng Drift (truy vấn ở *_local_source)',
    () {
      expectNone('repository import Drift / AppDatabase', (i) {
        if (!RegExp(r'^modules/\w+/data/repositories/').hasMatch(i.from)) {
          return false;
        }
        if (_repositoriesStillOnDrift.contains(i.from)) return false;
        return i.target.startsWith('package:drift') ||
            i.local == 'shared/database/app_database.dart';
      });
      // Danh sách ngoại lệ không giữ tên file đã xoá / đổi.
      for (final path in _repositoriesStillOnDrift) {
        expect(File('lib/$path').existsSync(), isTrue, reason: path);
      }
    },
  );

  test('modules/<m>/data/: chỉ đọc / ghi bảng Drift của module mình', () {
    // Bảng = class `extends Table` trong modules/<m>/data/sources/local/*_tables.dart;
    // getter trên AppDatabase = tên class viết thường chữ đầu (TripRecords → tripRecords).
    final owner = <String, String>{};
    final tableClass = RegExp(r'class (\w+) extends Table');
    for (final f in Directory('lib/modules').listSync(recursive: true)) {
      final path = f.path.replaceAll(r'\', '/');
      if (f is! File || !path.endsWith('_tables.dart')) continue;
      final module = _moduleOf(path.replaceFirst(RegExp('^lib/'), ''))!;
      for (final m in tableClass.allMatches(f.readAsStringSync())) {
        final name = m.group(1)!;
        owner[name[0].toLowerCase() + name.substring(1)] = module;
      }
    }
    expect(owner, isNotEmpty, reason: 'không tìm thấy bảng Drift nào');

    final access = RegExp(r'\b_?db\.(\w+)');
    final bad = <String>[];
    for (final f in Directory('lib/modules').listSync(recursive: true)) {
      final path = f.path.replaceAll(r'\', '/');
      if (f is! File || !path.contains('/data/') || !path.endsWith('.dart')) {
        continue;
      }
      final rel = path.replaceFirst(RegExp('^lib/'), '');
      if (_isGenerated(rel)) continue;
      final module = _moduleOf(rel);
      for (final m in access.allMatches(f.readAsStringSync())) {
        final tableOwner = owner[m.group(1)];
        if (tableOwner != null && tableOwner != module) {
          bad.add('$rel  →  ${m.group(1)} (bảng của $tableOwner)');
        }
      }
    }
    expect(
      bad,
      isEmpty,
      reason:
          'Cần dữ liệu module khác → gọi qua barrel của module đó\n'
          '${bad.join('\n')}',
    );
  });

  test('mọi module có trong đồ thị phụ thuộc, và đồ thị không có vòng', () {
    final modulesOnDisk = Directory('lib/modules')
        .listSync()
        .whereType<Directory>()
        .map((d) => d.path.replaceAll(r'\', '/').split('/').last)
        .toSet();
    expect(
      _moduleDeps.keys.toSet(),
      containsAll(modulesOnDisk),
      reason: 'Khai báo module mới trong _moduleDeps',
    );

    final visiting = <String>{};
    final done = <String>{};
    void visit(String m, List<String> path) {
      if (done.contains(m)) return;
      expect(
        visiting.contains(m),
        isFalse,
        reason: 'Vòng phụ thuộc: ${[...path, m].join(' → ')}',
      );
      visiting.add(m);
      for (final d in _moduleDeps[m] ?? const <String>{}) {
        visit(d, [...path, m]);
      }
      visiting.remove(m);
      done.add(m);
    }

    for (final m in _moduleDeps.keys) {
      visit(m, []);
    }
  });

  test('toast chỉ đi qua AppToast', () {
    expectNone(
      'chỉ shared/ui/widgets/app_toast.dart được import flutter_styled_toast',
      (i) =>
          i.target.startsWith('package:flutter_styled_toast/') &&
          i.from != 'shared/ui/widgets/app_toast.dart',
    );
    // SnackBar / ScaffoldMessenger: không bắt được qua import (cùng
    // material.dart) → quét nội dung.
    final snack = RegExp(r'\b(SnackBar|ScaffoldMessenger)\b');
    final bad = Directory('lib')
        .listSync(recursive: true)
        .whereType<File>()
        .where((f) => f.path.endsWith('.dart') && !_isGenerated(f.path))
        .where((f) => snack.hasMatch(f.readAsStringSync()))
        .map((f) => f.path)
        .toList();
    expect(bad, isEmpty, reason: 'Dùng AppToast.show thay SnackBar');
  });
}
