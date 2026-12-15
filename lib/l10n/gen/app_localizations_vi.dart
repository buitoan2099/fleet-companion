// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Vietnamese (`vi`).
class AppLocalizationsVi extends AppLocalizations {
  AppLocalizationsVi([String locale = 'vi']) : super(locale);

  @override
  String get appTitle => 'Fleet Companion';

  @override
  String get navDashboard => 'Bảng ĐK';

  @override
  String get navTrips => 'Chuyến đi';

  @override
  String get navAlerts => 'Cảnh báo';

  @override
  String get navHistory => 'Lịch sử';

  @override
  String get navSettings => 'Cài đặt';

  @override
  String get comingSoon => 'Sắp ra mắt';

  @override
  String get commonRetry => 'Thử lại';

  @override
  String get commonCancel => 'Huỷ';

  @override
  String get commonConfirm => 'Xác nhận';

  @override
  String get commonApply => 'Áp dụng';

  @override
  String get commonContinue => 'Tiếp tục';

  @override
  String get commonClose => 'Đóng';

  @override
  String get commonBack => 'Quay lại';

  @override
  String get commonSave => 'Lưu';

  @override
  String get splashSlow => 'Đang tải lâu hơn bình thường…';

  @override
  String get splashRetrying => 'Đang thử lại…';

  @override
  String get commonLoading => 'Đang tải…';

  @override
  String get commonOpenSettings => 'Mở Cài đặt';

  @override
  String get commonOr => 'hoặc';

  @override
  String get commonToday => 'Hôm nay';

  @override
  String get commonYesterday => 'Hôm qua';

  @override
  String get commonJustNow => 'vừa xong';

  @override
  String commonMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes phút trước',
    );
    return '$_temp0';
  }

  @override
  String get commonSeeAll => 'Xem tất cả';

  @override
  String get commonOffline => 'Ngoại tuyến';

  @override
  String get unitKmh => 'km/h';

  @override
  String get unitDtc => 'DTC';

  @override
  String get unitKm => 'km';

  @override
  String get unitRpm => 'rpm';

  @override
  String get unitPercent => '%';

  @override
  String get unitCelsius => '°C';

  @override
  String get unitMinutes => 'phút';

  @override
  String speedKmh(int speed) {
    return '$speed km/h';
  }

  @override
  String distanceKm(double km) {
    final intl.NumberFormat kmNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String kmString = kmNumberFormat.format(km);

    return '$kmString km';
  }

  @override
  String durationMinutes(int minutes) {
    return '$minutes phút';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours giờ $minutes phút';
  }

  @override
  String get speed => 'Tốc độ';

  @override
  String get distance => 'Quãng đường';

  @override
  String get errorGeneric => 'Đã có lỗi xảy ra. Vui lòng thử lại.';

  @override
  String get errorNetwork => 'Không có kết nối mạng';

  @override
  String get errorTimeout => 'Máy chủ phản hồi quá lâu';

  @override
  String errorServer(int code) {
    return 'Lỗi máy chủ ($code)';
  }

  @override
  String get errorUnauthorized =>
      'Phiên đăng nhập đã hết hạn. Vui lòng đăng nhập lại.';

  @override
  String get errorPermissionDenied => 'Chưa được cấp quyền';

  @override
  String get errorLocationServiceOff =>
      'Dịch vụ vị trí đang tắt. Bật GPS để ghi chuyến đi.';

  @override
  String get errorTripActive => 'Đang có chuyến đi được ghi';

  @override
  String get errorBluetoothOff =>
      'Bluetooth đang tắt. Bật Bluetooth để kết nối.';

  @override
  String get errorDeviceIncompatible => 'Thiết bị này không phải bộ đọc OBD-II';

  @override
  String get errorVehicleNotResponding =>
      'Xe không phản hồi. Bật khoá điện rồi thử lại.';

  @override
  String get signIn => 'Đăng nhập';

  @override
  String get signInWithBiometrics => 'Đăng nhập bằng Face ID';

  @override
  String get signInWithFingerprint => 'Đăng nhập bằng vân tay';

  @override
  String get authTagline => 'Theo dõi xe và hành trình theo thời gian thực';

  @override
  String get authPhoneLabel => 'Số điện thoại';

  @override
  String get authPasswordLabel => 'Mật khẩu';

  @override
  String get authPhoneHint => 'VD: 0901234567';

  @override
  String get authPasswordHint => 'Nhập mật khẩu';

  @override
  String get authShowPassword => 'Hiện mật khẩu';

  @override
  String get authHidePassword => 'Ẩn mật khẩu';

  @override
  String get authForgotPassword => 'Quên mật khẩu?';

  @override
  String get authPhoneInvalid => 'Số điện thoại không hợp lệ';

  @override
  String get authPasswordEmpty => 'Vui lòng nhập mật khẩu';

  @override
  String get authInvalidCredentials => 'Sai số điện thoại hoặc mật khẩu';

  @override
  String get authBiometricReason => 'Xác thực để đăng nhập';

  @override
  String get authSignOut => 'Đăng xuất';

  @override
  String get authSignOutConfirm => 'Đăng xuất khỏi thiết bị này?';

  @override
  String get authSignIn => 'Đăng nhập';

  @override
  String authSignInWith(String method) {
    return 'Đăng nhập bằng $method';
  }

  @override
  String get authBiometricFace => 'Face ID';

  @override
  String get authBiometricFingerprint => 'vân tay';

  @override
  String authHello(String name) {
    return 'Xin chào, $name';
  }

  @override
  String get authOtherAccount => 'Đăng nhập tài khoản khác';

  @override
  String get authForgotPasswordUnavailable => 'Chưa hỗ trợ đặt lại mật khẩu';

  @override
  String get authBiometricUnavailable =>
      'Thiết bị không hỗ trợ đăng nhập bằng sinh trắc học';

  @override
  String get authBiometricNotEnrolled =>
      'Hãy cài đặt Face ID hoặc vân tay trong cài đặt máy trước';

  @override
  String get authBiometricLockedOut =>
      'Thử sai quá nhiều lần. Hãy đăng nhập bằng mật khẩu';

  @override
  String get authBiometricEnableReason =>
      'Xác thực để bật đăng nhập bằng sinh trắc học';

  @override
  String get authBiometricToggleHint => 'Cần quét để bật. Tự tắt khi đăng xuất';

  @override
  String get authSignOutBody =>
      'Lần sau cần nhập mật khẩu và đăng nhập bằng sinh trắc học sẽ bị tắt.';

  @override
  String get settingsSecurity => 'Bảo mật';

  @override
  String get permissionTitle => 'Cho phép truy cập vị trí';

  @override
  String get permissionDescription =>
      'Để ghi lại hành trình kể cả khi bạn khoá màn hình hoặc mở app khác.';

  @override
  String get permissionStepWhenInUse => 'Bước 1 · Khi dùng app';

  @override
  String get permissionStepAlways => 'Bước 2 · Luôn cho phép';

  @override
  String get permissionStepAlwaysHint => 'Cần để ghi hành trình khi chạy nền';

  @override
  String get permissionNotifications => 'Thông báo';

  @override
  String get permissionNotificationsHint =>
      'Trạng thái ghi chuyến, cảnh báo xe';

  @override
  String get permissionAllowed => 'Đã cho phép';

  @override
  String get permissionDenied => 'Bị từ chối – mở Cài đặt để bật';

  @override
  String get permissionPreciseOff => 'Vị trí chính xác đang tắt';

  @override
  String get vehicleConnectTitle => 'Kết nối xe';

  @override
  String get vehicleSourceSimulator => 'Simulator';

  @override
  String get vehicleSourceBluetooth => 'Bluetooth';

  @override
  String get vehicleSimulatorDescription =>
      'Nguồn native giả lập · không cần phần cứng';

  @override
  String get vehicleReady => 'Sẵn sàng';

  @override
  String get vehicleScenario => 'Kịch bản lái';

  @override
  String get vehicleScenarioCity => 'Nội thành';

  @override
  String get vehicleScenarioCityHint => '0–60 km/h · dừng đèn đỏ';

  @override
  String get vehicleScenarioHighway => 'Cao tốc';

  @override
  String get vehicleScenarioHighwayHint => '80–110 km/h';

  @override
  String get vehicleScenarioIncident => 'Có sự cố';

  @override
  String get vehicleScenarioIncidentHint => 'Phanh gấp + mã lỗi P0301';

  @override
  String get vehicleNearbyDevices => 'Thiết bị BLE gần đây';

  @override
  String get vehicleBleDescription => 'Bộ đọc OBD-II (ELM327) qua Bluetooth LE';

  @override
  String get vehicleBluetoothOffHint =>
      'Bật Bluetooth để tìm bộ đọc OBD gần đây.';

  @override
  String get vehicleOpenSettings => 'Mở Cài đặt';

  @override
  String get vehicleBluetoothUnauthorized => 'Cần quyền Bluetooth';

  @override
  String get vehicleBluetoothUnauthorizedHint =>
      'Cho phép Bluetooth để tìm và kết nối bộ đọc OBD.';

  @override
  String get vehicleAllowBluetooth => 'Cho phép';

  @override
  String get vehicleBluetoothUnsupported => 'Máy này không hỗ trợ Bluetooth LE';

  @override
  String get vehicleNoDevicesHint =>
      'Cắm bộ đọc OBD vào xe, bật khoá điện rồi quét lại.';

  @override
  String get vehicleScanning => 'Đang tìm thiết bị…';

  @override
  String get vehicleDevicesUsed => 'Đã dùng';

  @override
  String get vehicleDevicesObd => 'Bộ đọc OBD';

  @override
  String vehicleDevicesOther(int count) {
    return 'Thiết bị khác ($count)';
  }

  @override
  String get vehicleNotInRange => 'Không ở gần';

  @override
  String get vehicleUnnamedDevice => 'Thiết bị không tên';

  @override
  String vehicleSignal(int rssi) {
    return '$rssi dBm';
  }

  @override
  String get vehicleConnect => 'Kết nối';

  @override
  String get vehicleConnecting => 'Đang kết nối…';

  @override
  String get vehicleDisconnect => 'Ngắt kết nối';

  @override
  String vehicleConnectedVia(String source) {
    return 'Đã kết nối · $source';
  }

  @override
  String vehicleVin(String vin) {
    return 'VIN $vin';
  }

  @override
  String get vehicleDisconnected => 'Mất kết nối';

  @override
  String get vehicleConnectFailed => 'Lỗi kết nối';

  @override
  String get vehicleBluetoothOff => 'Bluetooth đang tắt';

  @override
  String get vehicleNoDevices => 'Không tìm thấy thiết bị';

  @override
  String get vehicleScanAgain => 'Quét lại';

  @override
  String get vehicleNotConnected => 'Chưa kết nối xe';

  @override
  String get vehicleNotConnectedHint =>
      'Kết nối với simulator hoặc thiết bị OBD Bluetooth để xem dữ liệu trực tiếp.';

  @override
  String dashboardGreeting(String name) {
    return 'Xin chào, $name';
  }

  @override
  String dashboardGpsAccuracy(int meters) {
    return 'GPS ±$meters m';
  }

  @override
  String dashboardSpeedLimit(int limit) {
    return 'Giới hạn $limit';
  }

  @override
  String get dashboardRpm => 'Vòng tua';

  @override
  String get dashboardFuel => 'Nhiên liệu';

  @override
  String get dashboardCoolant => 'Nhiệt độ máy';

  @override
  String get dashboardFaultCodes => 'Mã lỗi';

  @override
  String get dashboardNoFaults => 'Không phát hiện lỗi';

  @override
  String get dashboardViewActiveTrip => 'Xem chuyến đang ghi';

  @override
  String dashboardSpeedSemantics(int speed) {
    return 'Tốc độ $speed ki-lô-mét một giờ';
  }

  @override
  String get startTrip => 'Bắt đầu chuyến đi';

  @override
  String get endTrip => 'Kết thúc chuyến đi';

  @override
  String tripRecording(String elapsed) {
    return 'ĐANG GHI · $elapsed';
  }

  @override
  String tripZone(String name) {
    return 'Vùng: $name';
  }

  @override
  String get tripAverage => 'TB';

  @override
  String get tripMyLocation => 'Vị trí của tôi';

  @override
  String pendingSyncPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count điểm chờ đồng bộ',
      zero: 'Đã đồng bộ hết',
    );
    return '$_temp0';
  }

  @override
  String tripOfflinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline · $count điểm chờ đồng bộ',
    );
    return '$_temp0';
  }

  @override
  String get tripEndConfirmTitle => 'Kết thúc chuyến đi?';

  @override
  String get tripEndConfirmMessage =>
      'Chuyến đi sẽ được lưu và đồng bộ khi có mạng.';

  @override
  String get tripInterruptedTitle => 'Chuyến đi bị gián đoạn';

  @override
  String get tripInterruptedMessage =>
      'Đã dừng ghi vì mất quyền truy cập vị trí.';

  @override
  String get tripIdleTitle => 'Chưa có chuyến đang ghi';

  @override
  String get tripIdleHint =>
      'Bắt đầu chuyến đi để ghi lộ trình và các sự kiện khi lái.';

  @override
  String get tripNotificationTitle => 'Đang ghi chuyến đi';

  @override
  String tripNotificationBody(double distance) {
    final intl.NumberFormat distanceNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String distanceString = distanceNumberFormat.format(distance);

    return 'Đã đi $distanceString km';
  }

  @override
  String get alertsMarkAllRead => 'Đánh dấu đã đọc';

  @override
  String get alertsFilterUnread => 'Chưa đọc';

  @override
  String get alertsUnreadEmpty => 'Không có cảnh báo chưa đọc';

  @override
  String get alertsFilterAll => 'Tất cả';

  @override
  String alertFaultCode(String code) {
    return 'Mã lỗi $code';
  }

  @override
  String get alertLowFuel => 'Nhiên liệu thấp';

  @override
  String alertLowFuelDetail(int percent, int km) {
    return 'Còn $percent% · ~$km km';
  }

  @override
  String get alertsEmpty => 'Không có cảnh báo nào';

  @override
  String get alertsEmptyHint => 'Bạn đang lái xe an toàn.';

  @override
  String alertsUnreadSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count cảnh báo chưa đọc',
      zero: 'Không có cảnh báo chưa đọc',
    );
    return '$_temp0';
  }

  @override
  String get alertDetailTitle => 'Chi tiết cảnh báo';

  @override
  String get alertDuringTrip => 'Trong chuyến đi';

  @override
  String alertDtcDescription(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'P0301': 'Bỏ máy xi-lanh 1',
      'P0171': 'Hỗn hợp nhiên liệu quá nghèo (dãy 1)',
      'P0420': 'Bộ xúc tác hiệu suất thấp',
      'P0217': 'Động cơ quá nhiệt',
      'other': 'Lỗi động cơ – xem tài liệu sửa chữa',
    });
    return '$_temp0';
  }

  @override
  String get alertStatCode => 'Mã';

  @override
  String get alertStatSpeed => 'Tốc độ';

  @override
  String get alertStatFirstSeen => 'Lần đầu';

  @override
  String get alertStatFuelLeft => 'Còn lại';

  @override
  String get alertStatRange => 'Ước tính';

  @override
  String get alertStatThreshold => 'Ngưỡng';

  @override
  String get alertStatTime => 'Thời điểm';

  @override
  String get alertLocation => 'Vị trí';

  @override
  String get alertDescription => 'Mô tả';

  @override
  String get alertNoLocation => 'Không có vị trí (ngoài chuyến đi)';

  @override
  String get alertMapNoPoints =>
      'Không có dữ liệu lộ trình quanh thời điểm này';

  @override
  String get alertMapCaption => 'Lộ trình 2 phút trước và sau';

  @override
  String get alertEvidenceTitle => 'Bằng chứng sự cố';

  @override
  String alertEvidenceCount(int count) {
    return '$count tệp';
  }

  @override
  String get alertEvidenceDraft => 'chưa gửi';

  @override
  String alertEvidenceUploading(int count) {
    return '$count đang tải';
  }

  @override
  String get alertRecordIncident => 'Ghi nhận sự cố';

  @override
  String get alertViewTrip => 'Xem chuyến đi';

  @override
  String get alertMarkHandled => 'Đã xử lý';

  @override
  String alertHandledAt(String time) {
    return 'Đã xử lý · $time';
  }

  @override
  String get alertNotFound => 'Cảnh báo không còn tồn tại';

  @override
  String get alertBackToList => 'Về danh sách cảnh báo';

  @override
  String get alertSwipeRead => 'Đánh dấu đã đọc';

  @override
  String get historyThisWeek => 'Tuần này';

  @override
  String get historyTrips => 'Chuyến';

  @override
  String get historyDrivingScore => 'Điểm lái';

  @override
  String get historyEmpty => 'Chưa có chuyến đi nào';

  @override
  String get historyEmptyHint => 'Các chuyến đã ghi sẽ hiện ở đây.';

  @override
  String historyTripSummary(String date, double distance, String duration) {
    final intl.NumberFormat distanceNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String distanceString = distanceNumberFormat.format(distance);

    return '$date · $distanceString km · $duration';
  }

  @override
  String historyTripTitle(String time) {
    return 'Chuyến $time';
  }

  @override
  String get historyDailyDistance => 'Quãng đường mỗi ngày (km)';

  @override
  String get historyDrivingTime => 'Thời gian lái';

  @override
  String get historyWeekdayFormat => 'EEEEE';

  @override
  String historyChartSemantics(String total, int trips) {
    return 'Quãng đường tuần này: $total km, $trips chuyến';
  }

  @override
  String get tripDetailNotFound => 'Không tìm thấy chuyến đi';

  @override
  String get tripDetailNoPoints =>
      'Chuyến này không ghi được điểm lộ trình nào';

  @override
  String get tripDetailRouteOnServer =>
      'Lộ trình đã lưu trên server. Kết nối mạng để xem.';

  @override
  String get tripDetailChartCaption => 'Trục dọc: km/h · trục ngang: giờ';

  @override
  String get tripDetailChartZoomHint =>
      'Chụm 2 ngón để phóng to, kéo ngang để xem';

  @override
  String get tripDetailChartReset => 'Đặt lại';

  @override
  String tripDetailMaxLine(int speed) {
    return 'max $speed';
  }

  @override
  String tripDetailAvgSpeed(int speed) {
    return 'TB $speed km/h';
  }

  @override
  String get tripDetailInterrupted => 'Chuyến bị gián đoạn trước khi kết thúc';

  @override
  String get syncStatusPending => 'Chờ';

  @override
  String get syncStatusSynced => 'Đã lưu';

  @override
  String get tripStatusInterrupted => 'Gián đoạn';

  @override
  String get tripInterruptedReason => 'Bị gián đoạn (mất quyền)';

  @override
  String get tripDetailDuration => 'Thời gian';

  @override
  String get tripDetailMaxSpeed => 'Tối đa';

  @override
  String get tripDetailEvents => 'Sự kiện';

  @override
  String get tripDetailSpeedOverTime => 'Tốc độ theo thời gian';

  @override
  String get tripDetailSynced => 'Đã đồng bộ';

  @override
  String get tripDetailPendingSync => 'Chờ đồng bộ';

  @override
  String tripDetailSimplified(int original, int simplified) {
    final intl.NumberFormat originalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String originalString = originalNumberFormat.format(original);
    final intl.NumberFormat simplifiedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String simplifiedString = simplifiedNumberFormat.format(simplified);

    return '$originalString điểm → nén còn $simplifiedString điểm';
  }

  @override
  String get tripDetailInterruptedBanner =>
      'Chuyến bị gián đoạn do mất quyền truy cập vị trí';

  @override
  String get appearance => 'Giao diện';

  @override
  String get themeSystem => 'Hệ thống';

  @override
  String get themeLight => 'Sáng';

  @override
  String get themeDark => 'Tối';

  @override
  String get language => 'Ngôn ngữ';

  @override
  String get languageSystem => 'Theo hệ thống';

  @override
  String get languageVietnamese => 'Tiếng Việt';

  @override
  String get languageEnglish => 'Tiếng Anh';

  @override
  String languageCurrent(String language) {
    return 'Hiện tại: $language';
  }

  @override
  String get languageSheetHint =>
      'Định dạng số, ngày giờ và đơn vị đổi theo ngôn ngữ';

  @override
  String get settingsDataSync => 'Đồng bộ dữ liệu';

  @override
  String syncPendingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count mục chờ',
      zero: 'Đã đồng bộ',
    );
    return '$_temp0';
  }

  @override
  String syncNextRetry(int seconds, String time) {
    return 'Lần thử tiếp theo sau $seconds giây · Lần cuối: $time';
  }

  @override
  String get syncNow => 'Đồng bộ ngay';

  @override
  String get syncRunning => 'Đang đồng bộ…';

  @override
  String syncFailedItems(int count) {
    return '$count mục bị từ chối';
  }

  @override
  String get syncFailedHint =>
      'Server từ chối một số dữ liệu. Thử lại sau khi đã khắc phục.';

  @override
  String syncNextRetryAt(String time) {
    return 'Tự thử lại lúc $time';
  }

  @override
  String syncLastSynced(String time) {
    return 'Lần cuối: $time';
  }

  @override
  String get settingsApp => 'Ứng dụng';

  @override
  String get settingsVehicleSourceNone => 'Chưa kết nối';

  @override
  String get settingsVehicleSource => 'Nguồn dữ liệu xe';

  @override
  String get settingsTelemetryInterval => 'Tần suất telemetry';

  @override
  String telemetryIntervalMs(int ms) {
    return '$ms ms';
  }

  @override
  String get settingsVersion => 'Phiên bản';

  @override
  String get permissionStepWhenInUseHint => 'Cần để ghi lộ trình';

  @override
  String get permissionGpsOff => 'Dịch vụ vị trí đang tắt';

  @override
  String get tripActiveTitle => 'Đang ghi chuyến đi';

  @override
  String get tripResume => 'Ghi tiếp';

  @override
  String get tripInterruptedChoice =>
      'Bạn có thể ghi tiếp để nối vào chuyến này, hoặc kết thúc chuyến.';

  @override
  String get tripEndShort => 'Kết thúc';

  @override
  String get tripView => 'Xem chuyến đang ghi';

  @override
  String get tripWaitingGps => 'Đang chờ tín hiệu GPS…';

  @override
  String get tripInterruptedKilled =>
      'Hệ thống đã đóng app. Bật \"Luôn cho phép\" vị trí để ghi tiếp được.';

  @override
  String get tripInterruptedTerminated =>
      'App bị tắt khi đang ghi. Các điểm ghi trước đó vẫn được giữ.';

  @override
  String get tripInterruptedError =>
      'Không lưu được lộ trình (có thể bộ nhớ đầy).';

  @override
  String get tripInterruptedUnknown => 'Chuyến dừng ghi ngoài ý muốn.';

  @override
  String get tripNotificationText => 'Lộ trình đang được ghi';

  @override
  String get tripInterruptedNotificationText =>
      'Lộ trình đã ngừng ghi. Mở app để xem lý do.';

  @override
  String get tripNotificationStop => 'Dừng';

  @override
  String get incidentReport => 'Báo sự cố';

  @override
  String get incidentTitle => 'Ghi nhận sự cố';

  @override
  String get incidentNoteLabel => 'Ghi chú';

  @override
  String get incidentNoteHint => 'Chuyện gì đã xảy ra? (không bắt buộc)';

  @override
  String get incidentTakePhoto => 'Chụp ảnh';

  @override
  String get incidentRecordVideo => 'Quay video';

  @override
  String get incidentPickFromLibrary => 'Chọn từ thư viện';

  @override
  String incidentFilesTooLarge(int count, int maxMb) {
    return '$count tệp lớn hơn $maxMb MB, không thêm';
  }

  @override
  String incidentFilesOverLimit(int count, int maxVideos, int maxPhotos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count file không được thêm: tối đa $maxVideos video và $maxPhotos ảnh',
    );
    return '$_temp0';
  }

  @override
  String incidentLimitHint(int maxVideos, int maxPhotos) {
    return 'Tối đa $maxVideos video và $maxPhotos ảnh';
  }

  @override
  String get incidentAdding => 'Đang thêm…';

  @override
  String get incidentDraftHint => 'File chỉ lưu trên máy tới khi bấm Gửi sự cố';

  @override
  String get incidentSubmit => 'Gửi sự cố';

  @override
  String get incidentSubmitted => 'Đã gửi sự cố – file đang tải lên';

  @override
  String incidentStatusUploading(int done, int total) {
    return 'Đã gửi · đang tải $done/$total';
  }

  @override
  String get incidentStatusDone => 'Đã gửi lên server';

  @override
  String incidentEvidenceCount(int count) {
    return 'Bằng chứng ($count)';
  }

  @override
  String incidentVerifiedCount(int verified, int total) {
    return '$verified/$total đã xác minh';
  }

  @override
  String get incidentEmpty => 'Chưa có ảnh hoặc video';

  @override
  String get incidentNoLocation => 'Chưa có vị trí';

  @override
  String get incidentTypeDtc => 'Mã lỗi động cơ';

  @override
  String get incidentTypeOther => 'Sự cố';

  @override
  String get evidenceHashing => 'Đang chuẩn bị';

  @override
  String get evidenceHashingDetail => 'đang chuẩn bị tải lên';

  @override
  String get evidenceQueued => 'Chờ tải';

  @override
  String get evidenceQueuedDetail => 'tải khi có mạng';

  @override
  String get evidenceVerified => 'Đã xác minh';

  @override
  String get evidenceDraft => 'Chưa gửi';

  @override
  String get evidenceDraftDetail => 'lưu trên máy';

  @override
  String get evidenceMismatch => 'Cần tải lại';

  @override
  String get evidenceMismatchDetail => 'File tải lên bị lỗi – hãy tải lại';

  @override
  String get evidenceMissing => 'File đã mất';

  @override
  String get evidenceMissingDetail => 'File bị xoá khỏi máy trước khi tải xong';

  @override
  String get evidenceUploaded => 'Đã tải';

  @override
  String get evidenceRestart => 'Tải lại từ đầu';

  @override
  String get evidenceDelete => 'Xoá';

  @override
  String get evidenceDeleteConfirmTitle => 'Xoá file này?';

  @override
  String get evidenceDeleteConfirmDraft => 'File sẽ bị xoá khỏi máy.';

  @override
  String get evidenceDeleteConfirmSubmitted => 'File sẽ bị xoá khỏi sự cố.';

  @override
  String get uploadIndicatorDone => 'Đã tải xong bằng chứng – chạm để xem';

  @override
  String get uploadSheetTitle => 'Bằng chứng đang tải';

  @override
  String get uploadSheetDoneTitle => 'Đã tải xong bằng chứng';

  @override
  String uploadSheetIncidentActive(int count, int percent) {
    return 'Đang tải $count file · $percent%';
  }

  @override
  String get uploadSheetIncidentDone => 'Đã tải xong tất cả file';

  @override
  String get uploadSheetHide => 'Ẩn';

  @override
  String uploadIndicatorActive(int count, int percent) {
    return 'Đang tải $count bằng chứng, $percent%';
  }

  @override
  String uploadIndicatorErrors(int count) {
    return '$count bằng chứng lỗi';
  }

  @override
  String get alertsFilterIncidents => 'Sự cố';

  @override
  String get incidentListEmpty => 'Chưa có sự cố nào';

  @override
  String get incidentListEmptyHint =>
      'Sự cố bạn báo khi đang chạy hoặc từ cảnh báo sẽ hiện ở đây.';

  @override
  String incidentListFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count bằng chứng',
      zero: 'Chưa có bằng chứng',
    );
    return '$_temp0';
  }

  @override
  String get incidentListUploading => 'Đang tải';

  @override
  String get incidentListSent => 'Đã gửi';

  @override
  String incidentListErrors(int count) {
    return '$count lỗi';
  }

  @override
  String authSignOutPending(int count) {
    return 'Còn $count mục chưa gửi. Dữ liệu được giữ trên máy và sẽ gửi khi bạn đăng nhập lại tài khoản này.';
  }

  @override
  String get pendingAccountsTitle => 'Còn dữ liệu chưa gửi của tài khoản khác';

  @override
  String get pendingAccountsBody =>
      'Máy còn dữ liệu chưa gửi. Vui lòng đăng nhập tài khoản đó để tải tiếp, hoặc nhấn Huỷ để huỷ tải lên.';

  @override
  String get pendingAccountsUnknown => 'Tài khoản khác';

  @override
  String pendingAccountsCounts(int trips, int incidents) {
    return '$trips chuyến · $incidents sự cố';
  }

  @override
  String get pendingAccountsSignIn => 'Đăng nhập';

  @override
  String get pendingAccountsDiscard => 'Huỷ tải lên';

  @override
  String get pendingAccountsDiscardTitle => 'Xoá dữ liệu chưa gửi?';

  @override
  String get pendingAccountsDiscardBody =>
      'Dữ liệu này sẽ bị xoá khỏi máy và không khôi phục được. Phần đã lên server không bị ảnh hưởng.';

  @override
  String get pendingAccountsDiscardConfirm => 'Xoá';

  @override
  String get pendingAccountsDiscarded => 'Đã xoá dữ liệu chưa gửi';

  @override
  String get uploadSheetIncidentRemoved => 'Đã xoá file – không tải lên';

  @override
  String uploadSheetIncidentDoneDeleted(int count) {
    return 'Đã tải xong · đã xoá $count file khi đang tải';
  }
}
