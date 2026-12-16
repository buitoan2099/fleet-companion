import 'package:fleet_companion/features/settings/widgets/app_section.dart';
import 'package:fleet_companion/features/settings/widgets/logout_button.dart';
import 'package:fleet_companion/features/settings/widgets/security_section.dart';
import 'package:fleet_companion/features/settings/widgets/sync_card.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/ui/responsive/readable_inset.dart';
import 'package:fleet_companion/shared/ui/responsive/window_size.dart';
import 'package:flutter/material.dart';

/// Màn Cài đặt. Hiện có: Đồng bộ dữ liệu, Ứng dụng (nguồn xe, ngôn ngữ,
/// giao diện) và Bảo mật. Nhóm Bằng chứng / Thông báo thêm khi có
/// tính năng tương ứng. Cần `SettingsCubit` + `SyncStatusCubit` phía trên.
class SettingsPage extends StatelessWidget {
  const SettingsPage({required this.version, super.key});

  /// Đã định dạng sẵn, vd "1.0.0 (dev)" – app/ cấp (PackageInfo + flavor).
  final String version;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(context.lang.navSettings)),
      body: LayoutBuilder(
        builder: (context, box) => ListView(
          // Màn rộng: nội dung đọc tối đa 480, căn giữa.
          padding: EdgeInsets.symmetric(
            horizontal: readableInset(box.maxWidth, ContentWidth.form),
            vertical: AppSpacing.screenH,
          ),
          children: [
            const SyncCard(),
            const SizedBox(height: AppSpacing.lg),
            AppSection(version: version),
            const SizedBox(height: AppSpacing.lg),
            const SecuritySection(),
            // Nút riêng cuối màn, tách khỏi các nhóm cài đặt.
            const SizedBox(height: AppSpacing.xxl),
            const LogoutButton(),
          ],
        ),
      ),
    );
  }
}
