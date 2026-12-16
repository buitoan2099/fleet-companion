// GENERATED CODE - DO NOT MODIFY BY HAND
// dart format width=80

// **************************************************************************
// InjectableConfigGenerator
// **************************************************************************

// ignore_for_file: type=lint
// coverage:ignore-file

// ignore_for_file: no_leading_underscores_for_library_prefixes

import 'package:connectivity_plus/connectivity_plus.dart' as _i895;
import 'package:dio/dio.dart' as _i361;
import 'package:fleet_companion/app/config/app_config.dart' as _i333;
import 'package:fleet_companion/app/di/register_module.dart' as _i223;
import 'package:fleet_companion/features/alerts/alert_detail/bloc/alert_detail_cubit.dart'
    as _i292;
import 'package:fleet_companion/features/alerts/alerts/bloc/alerts_cubit.dart'
    as _i302;
import 'package:fleet_companion/features/alerts/badge/bloc/alert_badge_cubit.dart'
    as _i596;
import 'package:fleet_companion/features/connection/bloc/connection_cubit.dart'
    as _i632;
import 'package:fleet_companion/features/dashboard/bloc/dashboard_cubit.dart'
    as _i813;
import 'package:fleet_companion/features/history/history/bloc/history_bloc.dart'
    as _i503;
import 'package:fleet_companion/features/history/trip_detail/bloc/trip_detail_cubit.dart'
    as _i345;
import 'package:fleet_companion/features/incident/incident_report/bloc/incident_report_cubit.dart'
    as _i814;
import 'package:fleet_companion/features/incident/upload_indicator/bloc/upload_indicator_cubit.dart'
    as _i509;
import 'package:fleet_companion/features/login/bloc/login_cubit.dart' as _i976;
import 'package:fleet_companion/features/onboarding/bloc/location_permission_cubit.dart'
    as _i872;
import 'package:fleet_companion/features/settings/bloc/settings_cubit.dart'
    as _i898;
import 'package:fleet_companion/features/settings/bloc/sync_status_cubit.dart'
    as _i1020;
import 'package:fleet_companion/features/splash/bloc/splash_cubit.dart'
    as _i287;
import 'package:fleet_companion/features/trip/bloc/trip_cubit.dart' as _i993;
import 'package:fleet_companion/modules/alert/alert.dart' as _i56;
import 'package:fleet_companion/modules/alert/data/repositories/alert_monitor_impl.dart'
    as _i148;
import 'package:fleet_companion/modules/alert/data/repositories/alert_repository_impl.dart'
    as _i517;
import 'package:fleet_companion/modules/alert/data/sources/local/alert_local_source.dart'
    as _i250;
import 'package:fleet_companion/modules/alert/domain/repositories/alert_monitor.dart'
    as _i258;
import 'package:fleet_companion/modules/alert/domain/repositories/alert_repository.dart'
    as _i272;
import 'package:fleet_companion/modules/auth/auth.dart' as _i101;
import 'package:fleet_companion/modules/auth/data/adapters/auth_current_user.dart'
    as _i613;
import 'package:fleet_companion/modules/auth/data/adapters/auth_token_provider.dart'
    as _i359;
import 'package:fleet_companion/modules/auth/data/adapters/token_refresher.dart'
    as _i370;
import 'package:fleet_companion/modules/auth/data/repositories/auth_repository_impl.dart'
    as _i828;
import 'package:fleet_companion/modules/auth/data/sources/local/biometric_auth.dart'
    as _i92;
import 'package:fleet_companion/modules/auth/data/sources/local/known_accounts.dart'
    as _i436;
import 'package:fleet_companion/modules/auth/data/sources/local/token_storage.dart'
    as _i1042;
import 'package:fleet_companion/modules/auth/data/sources/remote/auth_remote_source.dart'
    as _i917;
import 'package:fleet_companion/modules/auth/data/sources/remote/session_remote_source.dart'
    as _i54;
import 'package:fleet_companion/modules/auth/domain/repositories/auth_repository.dart'
    as _i462;
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_repository_impl.dart'
    as _i674;
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_signals.dart'
    as _i773;
import 'package:fleet_companion/modules/evidence/data/repositories/evidence_sync_repository_impl.dart'
    as _i838;
import 'package:fleet_companion/modules/evidence/data/sources/local/video_thumbnailer.dart'
    as _i278;
import 'package:fleet_companion/modules/evidence/data/sources/remote/uploads_remote_source.dart'
    as _i371;
import 'package:fleet_companion/modules/evidence/domain/repositories/evidence_repository.dart'
    as _i938;
import 'package:fleet_companion/modules/evidence/domain/repositories/evidence_sync_repository.dart'
    as _i677;
import 'package:fleet_companion/modules/evidence/evidence.dart' as _i185;
import 'package:fleet_companion/modules/location/data/repositories/location_repository_impl.dart'
    as _i274;
import 'package:fleet_companion/modules/location/data/repositories/notification_permission_repository_impl.dart'
    as _i416;
import 'package:fleet_companion/modules/location/domain/repositories/location_repository.dart'
    as _i259;
import 'package:fleet_companion/modules/location/domain/repositories/notification_permission_repository.dart'
    as _i424;
import 'package:fleet_companion/modules/location/location.dart' as _i769;
import 'package:fleet_companion/modules/sync/data/repositories/sync_repository_impl.dart'
    as _i979;
import 'package:fleet_companion/modules/sync/domain/repositories/sync_repository.dart'
    as _i784;
import 'package:fleet_companion/modules/sync/sync.dart' as _i683;
import 'package:fleet_companion/modules/trip/data/repositories/trip_history_repository_impl.dart'
    as _i668;
import 'package:fleet_companion/modules/trip/data/repositories/trip_repository_impl.dart'
    as _i164;
import 'package:fleet_companion/modules/trip/data/repositories/trip_sync_repository_impl.dart'
    as _i344;
import 'package:fleet_companion/modules/trip/data/sources/local/trip_local_source.dart'
    as _i657;
import 'package:fleet_companion/modules/trip/data/sources/remote/trip_remote_source.dart'
    as _i51;
import 'package:fleet_companion/modules/trip/domain/repositories/trip_history_repository.dart'
    as _i932;
import 'package:fleet_companion/modules/trip/domain/repositories/trip_repository.dart'
    as _i372;
import 'package:fleet_companion/modules/trip/domain/repositories/trip_sync_repository.dart'
    as _i542;
import 'package:fleet_companion/modules/trip/trip.dart' as _i1031;
import 'package:fleet_companion/modules/vehicle/data/repositories/vehicle_repository_impl.dart'
    as _i980;
import 'package:fleet_companion/modules/vehicle/domain/repositories/vehicle_repository.dart'
    as _i820;
import 'package:fleet_companion/modules/vehicle/vehicle.dart' as _i625;
import 'package:fleet_companion/shared/database/app_database.dart' as _i141;
import 'package:fleet_companion/shared/loading/bloc/loading_cubit.dart' as _i25;
import 'package:fleet_companion/shared/loading/loading_controller.dart'
    as _i786;
import 'package:fleet_companion/shared/media/media_picker.dart' as _i638;
import 'package:fleet_companion/shared/network/contracts/token_provider.dart'
    as _i355;
import 'package:fleet_companion/shared/preferences/bloc/app_cubit.dart'
    as _i610;
import 'package:fleet_companion/shared/session/contracts/current_user.dart'
    as _i565;
import 'package:fleet_companion/shared/storage/app_prefs_store.dart' as _i301;
import 'package:fleet_companion/shared/storage/secure_storage.dart' as _i358;
import 'package:fleet_companion/shared/storage/shared_prefs_store.dart'
    as _i239;
import 'package:flutter_secure_storage/flutter_secure_storage.dart' as _i558;
import 'package:get_it/get_it.dart' as _i174;
import 'package:injectable/injectable.dart' as _i526;
import 'package:local_auth/local_auth.dart' as _i152;
import 'package:package_info_plus/package_info_plus.dart' as _i655;
import 'package:shared_preferences/shared_preferences.dart' as _i460;
import 'package:vehicle_link/vehicle_link.dart' as _i682;

extension GetItInjectableX on _i174.GetIt {
  // initializes the registration of main-scope dependencies inside of GetIt
  Future<_i174.GetIt> init({
    String? environment,
    _i526.EnvironmentFilter? environmentFilter,
  }) async {
    final gh = _i526.GetItHelper(this, environment, environmentFilter);
    final registerModule = _$RegisterModule();
    await gh.factoryAsync<_i460.SharedPreferences>(
      () => registerModule.prefs,
      preResolve: true,
    );
    await gh.factoryAsync<_i655.PackageInfo>(
      () => registerModule.packageInfo,
      preResolve: true,
    );
    gh.lazySingleton<_i558.FlutterSecureStorage>(
      () => registerModule.secureStorage,
    );
    gh.lazySingleton<_i152.LocalAuthentication>(() => registerModule.localAuth);
    gh.lazySingleton<_i682.VehicleLinkClient>(() => registerModule.vehicleLink);
    gh.lazySingleton<_i141.AppDatabase>(() => registerModule.database);
    gh.lazySingleton<_i895.Connectivity>(() => registerModule.connectivity);
    gh.lazySingleton<_i773.EvidenceSignals>(() => _i773.EvidenceSignals());
    gh.lazySingleton<_i278.VideoThumbnailer>(() => _i278.VideoThumbnailer());
    gh.lazySingleton<_i25.LoadingCubit>(() => _i25.LoadingCubit());
    gh.lazySingleton<_i638.MediaPicker>(() => _i638.MediaPicker());
    gh.lazySingleton<_i786.LoadingController>(
      () => _i786.LoadingController(gh<_i25.LoadingCubit>()),
    );
    gh.lazySingleton<_i250.AlertLocalSource>(
      () => _i250.AlertLocalSource(gh<_i141.AppDatabase>()),
    );
    gh.lazySingleton<_i657.TripLocalSource>(
      () => _i657.TripLocalSource(gh<_i141.AppDatabase>()),
    );
    gh.lazySingleton<_i239.KeyValueStore>(
      () => _i239.SharedPrefsStore(gh<_i460.SharedPreferences>()),
    );
    gh.lazySingleton<_i259.LocationRepository>(
      () => _i274.LocationRepositoryImpl(gh<_i682.VehicleLinkClient>()),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.bareDio(gh<_i333.AppConfig>()),
      instanceName: 'bareDio',
    );
    gh.lazySingleton<_i358.SecureStore>(
      () => _i358.FlutterSecureStore(
        gh<_i558.FlutterSecureStorage>(),
        gh<_i239.KeyValueStore>(),
      ),
    );
    gh.lazySingleton<_i917.AuthRemoteSource>(
      () => _i917.AuthRemoteSource(gh<_i361.Dio>(instanceName: 'bareDio')),
    );
    gh.lazySingleton<_i372.TripRepository>(
      () => _i164.TripRepositoryImpl(gh<_i682.VehicleLinkClient>()),
    );
    gh.lazySingleton<_i820.VehicleRepository>(
      () => _i980.VehicleRepositoryImpl(
        gh<_i682.VehicleLinkClient>(),
        gh<_i239.KeyValueStore>(),
      ),
    );
    gh.lazySingleton<_i92.BiometricAuth>(
      () => _i92.BiometricAuth(gh<_i152.LocalAuthentication>()),
    );
    gh.lazySingleton<_i272.AlertRepository>(
      () => _i517.AlertRepositoryImpl(gh<_i250.AlertLocalSource>()),
    );
    gh.lazySingleton<_i424.NotificationPermissionRepository>(
      () => _i416.NotificationPermissionRepositoryImpl(
        gh<_i682.VehicleLinkClient>(),
      ),
    );
    gh.factory<Duration>(
      () => registerModule.alertRepeatAfter(gh<_i333.AppConfig>()),
      instanceName: 'alertRepeatAfter',
    );
    gh.lazySingleton<_i436.KnownAccounts>(
      () => _i436.KnownAccounts(gh<_i239.KeyValueStore>()),
    );
    gh.lazySingleton<_i301.AppPrefsStore>(
      () => _i301.AppPrefsStore(gh<_i239.KeyValueStore>()),
    );
    gh.lazySingleton<_i258.AlertMonitor>(
      () => _i148.AlertMonitorImpl(
        gh<_i625.VehicleRepository>(),
        gh<_i1031.TripRepository>(),
        gh<_i272.AlertRepository>(),
        gh<Duration>(instanceName: 'alertRepeatAfter'),
      ),
    );
    gh.factory<_i596.AlertBadgeCubit>(
      () => _i596.AlertBadgeCubit(
        gh<_i56.AlertRepository>(),
        gh<_i56.AlertMonitor>(),
      ),
    );
    gh.factory<_i993.TripCubit>(
      () => _i993.TripCubit(
        gh<_i1031.TripRepository>(),
        gh<_i769.LocationRepository>(),
        gh<_i769.NotificationPermissionRepository>(),
      ),
    );
    gh.lazySingleton<_i610.AppCubit>(
      () => _i610.AppCubit(gh<_i301.AppPrefsStore>()),
    );
    gh.factory<_i632.ConnectionCubit>(
      () => _i632.ConnectionCubit(gh<_i625.VehicleRepository>()),
    );
    gh.lazySingleton<_i1042.TokenStorage>(
      () => _i1042.TokenStorage(gh<_i358.SecureStore>()),
    );
    gh.factory<_i872.LocationPermissionCubit>(
      () => _i872.LocationPermissionCubit(
        gh<_i769.LocationRepository>(),
        gh<_i769.NotificationPermissionRepository>(),
      ),
    );
    gh.lazySingleton<_i370.TokenRefresher>(
      () => _i370.TokenRefresher(
        gh<_i917.AuthRemoteSource>(),
        gh<_i1042.TokenStorage>(),
      ),
      dispose: (i) => i.dispose(),
    );
    gh.lazySingleton<_i355.TokenProvider>(
      () => _i359.AuthTokenProvider(
        gh<_i1042.TokenStorage>(),
        gh<_i370.TokenRefresher>(),
      ),
    );
    gh.lazySingleton<_i361.Dio>(
      () => registerModule.dio(
        gh<_i333.AppConfig>(),
        gh<_i355.TokenProvider>(),
        gh<_i361.Dio>(instanceName: 'bareDio'),
      ),
    );
    gh.lazySingleton<_i54.SessionRemoteSource>(
      () => _i54.SessionRemoteSource(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i371.UploadsRemoteSource>(
      () => _i371.UploadsRemoteSource(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i51.TripRemoteSource>(
      () => _i51.TripRemoteSource(gh<_i361.Dio>()),
    );
    gh.lazySingleton<_i462.AuthRepository>(
      () => _i828.AuthRepositoryImpl(
        gh<_i917.AuthRemoteSource>(),
        gh<_i1042.TokenStorage>(),
        gh<_i92.BiometricAuth>(),
        gh<_i370.TokenRefresher>(),
        gh<_i54.SessionRemoteSource>(),
        gh<_i436.KnownAccounts>(),
      ),
    );
    gh.lazySingleton<_i565.CurrentUser>(
      () => _i613.AuthCurrentUser(gh<_i462.AuthRepository>()),
    );
    gh.lazySingleton<_i932.TripHistoryRepository>(
      () => _i668.TripHistoryRepositoryImpl(
        gh<_i657.TripLocalSource>(),
        gh<_i51.TripRemoteSource>(),
        gh<_i565.CurrentUser>(),
      ),
    );
    gh.factory<_i813.DashboardCubit>(
      () => _i813.DashboardCubit(
        gh<_i625.VehicleRepository>(),
        gh<_i101.AuthRepository>(),
      ),
    );
    gh.lazySingleton<_i542.TripSyncRepository>(
      () => _i344.TripSyncRepositoryImpl(
        gh<_i141.AppDatabase>(),
        gh<_i372.TripRepository>(),
        gh<_i682.VehicleLinkClient>(),
        gh<_i51.TripRemoteSource>(),
        gh<_i565.CurrentUser>(),
      ),
    );
    gh.factory<_i898.SettingsCubit>(
      () => _i898.SettingsCubit(
        gh<_i101.AuthRepository>(),
        gh<_i625.VehicleRepository>(),
      ),
    );
    gh.factory<_i287.SplashCubit>(
      () => _i287.SplashCubit(gh<_i101.AuthRepository>()),
    );
    gh.lazySingleton<_i677.EvidenceSyncRepository>(
      () => _i838.EvidenceSyncRepositoryImpl(
        gh<_i141.AppDatabase>(),
        gh<_i371.UploadsRemoteSource>(),
        gh<_i773.EvidenceSignals>(),
        gh<_i565.CurrentUser>(),
      ),
    );
    gh.lazySingleton<_i784.SyncRepository>(
      () => _i979.SyncRepositoryImpl(
        gh<_i141.AppDatabase>(),
        gh<_i1031.TripSyncRepository>(),
        gh<_i185.EvidenceSyncRepository>(),
        gh<_i895.Connectivity>(),
      ),
    );
    gh.lazySingleton<_i938.EvidenceRepository>(
      () => _i674.EvidenceRepositoryImpl(
        gh<_i141.AppDatabase>(),
        gh<_i773.EvidenceSignals>(),
        gh<_i371.UploadsRemoteSource>(),
        gh<_i278.VideoThumbnailer>(),
        gh<_i565.CurrentUser>(),
      ),
    );
    gh.factory<_i503.HistoryBloc>(
      () => _i503.HistoryBloc(
        gh<_i1031.TripHistoryRepository>(),
        gh<_i683.SyncRepository>(),
      ),
    );
    gh.factory<_i345.TripDetailCubit>(
      () => _i345.TripDetailCubit(
        gh<_i1031.TripHistoryRepository>(),
        gh<_i683.SyncRepository>(),
      ),
    );
    gh.factory<_i292.AlertDetailCubit>(
      () => _i292.AlertDetailCubit(
        gh<_i56.AlertRepository>(),
        gh<_i1031.TripHistoryRepository>(),
        gh<_i185.EvidenceRepository>(),
      ),
    );
    gh.factory<_i302.AlertsCubit>(
      () => _i302.AlertsCubit(
        gh<_i56.AlertRepository>(),
        gh<_i185.EvidenceRepository>(),
      ),
    );
    gh.factory<_i509.UploadIndicatorCubit>(
      () => _i509.UploadIndicatorCubit(gh<_i185.EvidenceRepository>()),
    );
    gh.factory<_i1020.SyncStatusCubit>(
      () => _i1020.SyncStatusCubit(gh<_i683.SyncRepository>()),
    );
    gh.factory<_i814.IncidentReportCubit>(
      () => _i814.IncidentReportCubit(
        gh<_i185.EvidenceRepository>(),
        gh<_i638.MediaPicker>(),
      ),
    );
    gh.factory<_i976.LoginCubit>(
      () => _i976.LoginCubit(
        gh<_i101.AuthRepository>(),
        gh<_i683.SyncRepository>(),
        gh<_i786.LoadingController>(),
      ),
    );
    return this;
  }
}

class _$RegisterModule extends _i223.RegisterModule {}
