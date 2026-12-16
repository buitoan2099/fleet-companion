import 'dart:async';

import 'package:fleet_companion/features/onboarding/bloc/location_permission_cubit.dart';
import 'package:fleet_companion/features/onboarding/widgets/permission_step_tile.dart';
import 'package:fleet_companion/shared/extensions/extensions.dart';
import 'package:fleet_companion/shared/theme/app_dimens.dart';
import 'package:fleet_companion/shared/theme/tone.dart';
import 'package:fleet_companion/shared/ui/base/app_assets.dart';
import 'package:fleet_companion/shared/ui/responsive/window_size.dart';
import 'package:fleet_companion/shared/ui/widgets/status_chip.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:go_router/go_router.dart';

/// Xin quyền vị trí – giải thích trước khi gọi hộp thoại hệ thống.
/// Đóng màn bằng `pop(true)` khi đủ quyền để ghi chuyến.
class LocationPermissionPage extends StatefulWidget {
  const LocationPermissionPage({super.key});

  @override
  State<LocationPermissionPage> createState() => _LocationPermissionPageState();
}

class _LocationPermissionPageState extends State<LocationPermissionPage> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    final cubit = context.read<LocationPermissionCubit>();
    unawaited(cubit.check());
    // Quay lại từ Cài đặt (hoặc hộp thoại hệ thống) → đọc lại quyền.
    _lifecycle = AppLifecycleListener(onResume: () => unawaited(cubit.check()));
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _continue() async {
    final done = await context.read<LocationPermissionCubit>().next();
    if (done && mounted) context.pop(true);
  }

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final cubit = context.read<LocationPermissionCubit>();
    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: Center(
          child: ConstrainedBox(
            // Nội dung dạng đọc: tối đa 480, căn giữa trên màn rộng.
            constraints: const BoxConstraints(maxWidth: ContentWidth.form),
            child:
                BlocBuilder<LocationPermissionCubit, LocationPermissionState>(
                  builder: (context, state) => Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      Expanded(child: _Content(state: state)),
                      // Nút cố định đáy (spec: cách đáy 40), nội dung phía trên cuộn.
                      Padding(
                        padding: const EdgeInsets.fromLTRB(
                          AppSpacing.screenH,
                          AppSpacing.sm,
                          AppSpacing.screenH,
                          AppSpacing.xxxl,
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          spacing: 10,
                          children: [
                            if (state.needsSettings)
                              FilledButton(
                                onPressed: cubit.openSettings,
                                child: Text(lang.commonOpenSettings),
                              )
                            else ...[
                              FilledButton(
                                onPressed: state.permission == null
                                    ? null
                                    : () => unawaited(_continue()),
                                child: Text(lang.commonContinue),
                              ),
                              SizedBox(
                                height: 48,
                                child: OutlinedButton(
                                  onPressed: cubit.openSettings,
                                  child: Text(lang.commonOpenSettings),
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
          ),
        ),
      ),
    );
  }
}

/// Phần cuộn: minh hoạ, tiêu đề, 3 bước, cảnh báo GPS / vị trí gần đúng.
class _Content extends StatelessWidget {
  const _Content({required this.state});

  final LocationPermissionState state;

  @override
  Widget build(BuildContext context) {
    final lang = context.lang;
    final colors = context.appColors;
    final text = context.textTheme;
    final p = state.permission;
    final warnings = [
      if (p != null && !p.serviceEnabled) lang.permissionGpsOff,
      if (p != null && p.canRecord && !p.precise) lang.permissionPreciseOff,
    ];
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpacing.screenH,
        AppSpacing.sm,
        AppSpacing.screenH,
        AppSpacing.lg,
      ),
      children: [
        SvgPicture.asset(
          AppIllustrations.locationPermission,
          height: 220,
          excludeFromSemantics: true,
        ),
        const SizedBox(height: AppSpacing.lg),
        Text(lang.permissionTitle, style: text.headlineSmall),
        const SizedBox(height: AppSpacing.sm),
        Text(
          lang.permissionDescription,
          style: text.bodyMedium?.copyWith(color: colors.textMuted),
        ),
        const SizedBox(height: AppSpacing.lg),
        Column(
          spacing: 10,
          children: [
            PermissionStepTile(
              title: lang.permissionStepWhenInUse,
              hint: lang.permissionStepWhenInUseHint,
              icon: AppIcons.locationPin,
              status: state.whenInUseStep,
            ),
            PermissionStepTile(
              title: lang.permissionStepAlways,
              hint: lang.permissionStepAlwaysHint,
              icon: AppIcons.route,
              status: state.alwaysStep,
            ),
            if (state.notificationStepEnabled)
              PermissionStepTile(
                title: lang.permissionNotifications,
                hint: lang.permissionNotificationsHint,
                icon: AppIcons.bell,
                status: state.notificationStep,
              ),
          ],
        ),
        if (warnings.isNotEmpty) ...[
          const SizedBox(height: AppSpacing.lg),
          Wrap(
            spacing: AppSpacing.sm,
            runSpacing: AppSpacing.sm,
            children: [
              for (final w in warnings)
                StatusChip(
                  label: w,
                  tone: Tone.warning,
                  icon: AppIcons.alertTriangle,
                ),
            ],
          ),
        ],
      ],
    );
  }
}
