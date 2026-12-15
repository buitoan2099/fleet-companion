// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Fleet Companion';

  @override
  String get navDashboard => 'Dashboard';

  @override
  String get navTrips => 'Trips';

  @override
  String get navAlerts => 'Alerts';

  @override
  String get navHistory => 'History';

  @override
  String get navSettings => 'Settings';

  @override
  String get comingSoon => 'Coming soon';

  @override
  String get commonRetry => 'Retry';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get commonConfirm => 'Confirm';

  @override
  String get commonApply => 'Apply';

  @override
  String get commonContinue => 'Continue';

  @override
  String get commonClose => 'Close';

  @override
  String get commonBack => 'Back';

  @override
  String get commonSave => 'Save';

  @override
  String get splashSlow => 'Taking longer than usual…';

  @override
  String get splashRetrying => 'Retrying…';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get commonOpenSettings => 'Open Settings';

  @override
  String get commonOr => 'or';

  @override
  String get commonToday => 'Today';

  @override
  String get commonYesterday => 'Yesterday';

  @override
  String get commonJustNow => 'just now';

  @override
  String commonMinutesAgo(int minutes) {
    String _temp0 = intl.Intl.pluralLogic(
      minutes,
      locale: localeName,
      other: '$minutes min ago',
      one: '1 min ago',
    );
    return '$_temp0';
  }

  @override
  String get commonSeeAll => 'See all';

  @override
  String get commonOffline => 'Offline';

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
  String get unitMinutes => 'min';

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
    return '$minutes min';
  }

  @override
  String durationHoursMinutes(int hours, int minutes) {
    return '$hours h $minutes min';
  }

  @override
  String get speed => 'Speed';

  @override
  String get distance => 'Distance';

  @override
  String get errorGeneric => 'Something went wrong. Please try again.';

  @override
  String get errorNetwork => 'No internet connection';

  @override
  String get errorTimeout => 'The server took too long to respond';

  @override
  String errorServer(int code) {
    return 'Server error ($code)';
  }

  @override
  String get errorUnauthorized =>
      'Your session has expired. Please sign in again.';

  @override
  String get errorPermissionDenied => 'Permission denied';

  @override
  String get errorLocationServiceOff =>
      'Location services are off. Turn on GPS to record a trip.';

  @override
  String get errorTripActive => 'A trip is already being recorded';

  @override
  String get errorBluetoothOff => 'Bluetooth is off. Turn it on to connect.';

  @override
  String get errorDeviceIncompatible => 'This device isn\'t an OBD-II reader';

  @override
  String get errorVehicleNotResponding =>
      'The vehicle isn\'t responding. Turn the ignition on and try again.';

  @override
  String get signIn => 'Sign in';

  @override
  String get signInWithBiometrics => 'Sign in with Face ID';

  @override
  String get signInWithFingerprint => 'Sign in with fingerprint';

  @override
  String get authTagline => 'Track your vehicle and trips in real time';

  @override
  String get authPhoneLabel => 'Phone number';

  @override
  String get authPasswordLabel => 'Password';

  @override
  String get authPhoneHint => 'e.g. 0901234567';

  @override
  String get authPasswordHint => 'Enter your password';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authForgotPassword => 'Forgot password?';

  @override
  String get authPhoneInvalid => 'Invalid phone number';

  @override
  String get authPasswordEmpty => 'Please enter your password';

  @override
  String get authInvalidCredentials => 'Incorrect phone number or password';

  @override
  String get authBiometricReason => 'Confirm your identity to sign in';

  @override
  String get authSignOut => 'Sign out';

  @override
  String get authSignOutConfirm => 'Sign out of this device?';

  @override
  String get authSignIn => 'Sign in';

  @override
  String authSignInWith(String method) {
    return 'Sign in with $method';
  }

  @override
  String get authBiometricFace => 'Face ID';

  @override
  String get authBiometricFingerprint => 'fingerprint';

  @override
  String authHello(String name) {
    return 'Hello, $name';
  }

  @override
  String get authOtherAccount => 'Sign in with another account';

  @override
  String get authForgotPasswordUnavailable =>
      'Password reset isn\'t available yet';

  @override
  String get authBiometricUnavailable =>
      'Biometric sign-in isn\'t available on this device';

  @override
  String get authBiometricNotEnrolled =>
      'Set up Face ID or fingerprint in your device settings first';

  @override
  String get authBiometricLockedOut =>
      'Too many attempts. Sign in with your password';

  @override
  String get authBiometricEnableReason =>
      'Confirm to turn on biometric sign-in';

  @override
  String get authBiometricToggleHint =>
      'Scan to turn on. Turned off when you sign out';

  @override
  String get authSignOutBody =>
      'You\'ll need your password next time, and biometric sign-in will be turned off.';

  @override
  String get settingsSecurity => 'Security';

  @override
  String get permissionTitle => 'Allow location access';

  @override
  String get permissionDescription =>
      'So trips keep recording even when the screen is locked or you switch apps.';

  @override
  String get permissionStepWhenInUse => 'Step 1 · While using the app';

  @override
  String get permissionStepAlways => 'Step 2 · Always allow';

  @override
  String get permissionStepAlwaysHint =>
      'Needed to record trips in the background';

  @override
  String get permissionNotifications => 'Notifications';

  @override
  String get permissionNotificationsHint =>
      'Trip recording status and vehicle alerts';

  @override
  String get permissionAllowed => 'Allowed';

  @override
  String get permissionDenied => 'Denied – open Settings to enable';

  @override
  String get permissionPreciseOff => 'Precise location is off';

  @override
  String get vehicleConnectTitle => 'Connect vehicle';

  @override
  String get vehicleSourceSimulator => 'Simulator';

  @override
  String get vehicleSourceBluetooth => 'Bluetooth';

  @override
  String get vehicleSimulatorDescription =>
      'Native simulated source · no hardware needed';

  @override
  String get vehicleReady => 'Ready';

  @override
  String get vehicleScenario => 'Driving scenario';

  @override
  String get vehicleScenarioCity => 'City';

  @override
  String get vehicleScenarioCityHint => '0–60 km/h · stops at lights';

  @override
  String get vehicleScenarioHighway => 'Highway';

  @override
  String get vehicleScenarioHighwayHint => '80–110 km/h';

  @override
  String get vehicleScenarioIncident => 'With incidents';

  @override
  String get vehicleScenarioIncidentHint => 'Harsh braking + fault code P0301';

  @override
  String get vehicleNearbyDevices => 'Nearby BLE devices';

  @override
  String get vehicleBleDescription =>
      'OBD-II reader (ELM327) over Bluetooth LE';

  @override
  String get vehicleBluetoothOffHint =>
      'Turn on Bluetooth to find OBD readers nearby.';

  @override
  String get vehicleOpenSettings => 'Open Settings';

  @override
  String get vehicleBluetoothUnauthorized => 'Bluetooth permission needed';

  @override
  String get vehicleBluetoothUnauthorizedHint =>
      'Allow Bluetooth to find and connect to the OBD reader.';

  @override
  String get vehicleAllowBluetooth => 'Allow';

  @override
  String get vehicleBluetoothUnsupported =>
      'This phone doesn\'t support Bluetooth LE';

  @override
  String get vehicleNoDevicesHint =>
      'Plug the OBD reader into the car, turn the ignition on, then scan again.';

  @override
  String get vehicleScanning => 'Searching for devices…';

  @override
  String get vehicleDevicesUsed => 'Used before';

  @override
  String get vehicleDevicesObd => 'OBD readers';

  @override
  String vehicleDevicesOther(int count) {
    return 'Other devices ($count)';
  }

  @override
  String get vehicleNotInRange => 'Not in range';

  @override
  String get vehicleUnnamedDevice => 'Unnamed device';

  @override
  String vehicleSignal(int rssi) {
    return '$rssi dBm';
  }

  @override
  String get vehicleConnect => 'Connect';

  @override
  String get vehicleConnecting => 'Connecting…';

  @override
  String get vehicleDisconnect => 'Disconnect';

  @override
  String vehicleConnectedVia(String source) {
    return 'Connected · $source';
  }

  @override
  String vehicleVin(String vin) {
    return 'VIN $vin';
  }

  @override
  String get vehicleDisconnected => 'Disconnected';

  @override
  String get vehicleConnectFailed => 'Connection failed';

  @override
  String get vehicleBluetoothOff => 'Bluetooth is off';

  @override
  String get vehicleNoDevices => 'No devices found';

  @override
  String get vehicleScanAgain => 'Scan again';

  @override
  String get vehicleNotConnected => 'Vehicle not connected';

  @override
  String get vehicleNotConnectedHint =>
      'Connect to the simulator or a Bluetooth OBD device to see live data.';

  @override
  String dashboardGreeting(String name) {
    return 'Hi, $name';
  }

  @override
  String dashboardGpsAccuracy(int meters) {
    return 'GPS ±$meters m';
  }

  @override
  String dashboardSpeedLimit(int limit) {
    return 'Limit $limit';
  }

  @override
  String get dashboardRpm => 'Engine RPM';

  @override
  String get dashboardFuel => 'Fuel';

  @override
  String get dashboardCoolant => 'Coolant temp';

  @override
  String get dashboardFaultCodes => 'Fault codes';

  @override
  String get dashboardNoFaults => 'No faults detected';

  @override
  String get dashboardViewActiveTrip => 'View active trip';

  @override
  String dashboardSpeedSemantics(int speed) {
    return 'Speed $speed kilometers per hour';
  }

  @override
  String get startTrip => 'Start trip';

  @override
  String get endTrip => 'End trip';

  @override
  String tripRecording(String elapsed) {
    return 'RECORDING · $elapsed';
  }

  @override
  String tripZone(String name) {
    return 'Zone: $name';
  }

  @override
  String get tripAverage => 'Avg';

  @override
  String get tripMyLocation => 'My location';

  @override
  String pendingSyncPoints(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count points pending sync',
      one: '1 point pending sync',
      zero: 'All data synced',
    );
    return '$_temp0';
  }

  @override
  String tripOfflinePending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: 'Offline · $count points pending sync',
      one: 'Offline · 1 point pending sync',
    );
    return '$_temp0';
  }

  @override
  String get tripEndConfirmTitle => 'End trip?';

  @override
  String get tripEndConfirmMessage =>
      'The trip will be saved and synced when you\'re online.';

  @override
  String get tripInterruptedTitle => 'Trip interrupted';

  @override
  String get tripInterruptedMessage =>
      'Recording stopped because location access was lost.';

  @override
  String get tripIdleTitle => 'No active trip';

  @override
  String get tripIdleHint =>
      'Start a trip to record your route and driving events.';

  @override
  String get tripNotificationTitle => 'Recording trip';

  @override
  String tripNotificationBody(double distance) {
    final intl.NumberFormat distanceNumberFormat =
        intl.NumberFormat.decimalPatternDigits(
          locale: localeName,
          decimalDigits: 1,
        );
    final String distanceString = distanceNumberFormat.format(distance);

    return '$distanceString km so far';
  }

  @override
  String get alertsMarkAllRead => 'Mark all read';

  @override
  String get alertsFilterUnread => 'Unread';

  @override
  String get alertsUnreadEmpty => 'No unread alerts';

  @override
  String get alertsFilterAll => 'All';

  @override
  String alertFaultCode(String code) {
    return 'Fault code $code';
  }

  @override
  String get alertLowFuel => 'Low fuel';

  @override
  String alertLowFuelDetail(int percent, int km) {
    return '$percent% left · ~$km km';
  }

  @override
  String get alertsEmpty => 'No alerts';

  @override
  String get alertsEmptyHint => 'You\'re driving safely.';

  @override
  String alertsUnreadSemantics(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count unread alerts',
      one: '1 unread alert',
      zero: 'No unread alerts',
    );
    return '$_temp0';
  }

  @override
  String get alertDetailTitle => 'Alert details';

  @override
  String get alertDuringTrip => 'During a trip';

  @override
  String alertDtcDescription(String code) {
    String _temp0 = intl.Intl.selectLogic(code, {
      'P0301': 'Cylinder 1 misfire',
      'P0171': 'System too lean (bank 1)',
      'P0420': 'Catalyst efficiency below threshold',
      'P0217': 'Engine overheating',
      'other': 'Engine fault – check the service manual',
    });
    return '$_temp0';
  }

  @override
  String get alertStatCode => 'Code';

  @override
  String get alertStatSpeed => 'Speed';

  @override
  String get alertStatFirstSeen => 'First seen';

  @override
  String get alertStatFuelLeft => 'Fuel left';

  @override
  String get alertStatRange => 'Est. range';

  @override
  String get alertStatThreshold => 'Threshold';

  @override
  String get alertStatTime => 'Time';

  @override
  String get alertLocation => 'Location';

  @override
  String get alertDescription => 'Description';

  @override
  String get alertNoLocation => 'No location (outside a trip)';

  @override
  String get alertMapNoPoints => 'No route data around this time';

  @override
  String get alertMapCaption => 'Route 2 minutes before and after';

  @override
  String get alertEvidenceTitle => 'Incident evidence';

  @override
  String alertEvidenceCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files',
      one: '1 file',
    );
    return '$_temp0';
  }

  @override
  String get alertEvidenceDraft => 'not sent';

  @override
  String alertEvidenceUploading(int count) {
    return '$count uploading';
  }

  @override
  String get alertRecordIncident => 'Report incident';

  @override
  String get alertViewTrip => 'View trip';

  @override
  String get alertMarkHandled => 'Mark handled';

  @override
  String alertHandledAt(String time) {
    return 'Handled · $time';
  }

  @override
  String get alertNotFound => 'This alert no longer exists';

  @override
  String get alertBackToList => 'Back to alerts';

  @override
  String get alertSwipeRead => 'Mark as read';

  @override
  String get historyThisWeek => 'This week';

  @override
  String get historyTrips => 'Trips';

  @override
  String get historyDrivingScore => 'Driving score';

  @override
  String get historyEmpty => 'No trips yet';

  @override
  String get historyEmptyHint => 'Your recorded trips will appear here.';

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
    return 'Trip at $time';
  }

  @override
  String get historyDailyDistance => 'Distance per day (km)';

  @override
  String get historyDrivingTime => 'Driving time';

  @override
  String get historyWeekdayFormat => 'E';

  @override
  String historyChartSemantics(String total, int trips) {
    return 'Distance this week: $total km, $trips trips';
  }

  @override
  String get tripDetailNotFound => 'Trip not found';

  @override
  String get tripDetailNoPoints =>
      'No route points were recorded for this trip';

  @override
  String get tripDetailRouteOnServer =>
      'This route is stored on the server. Connect to the internet to view it.';

  @override
  String get tripDetailChartCaption =>
      'Vertical axis: km/h · horizontal axis: time';

  @override
  String get tripDetailChartZoomHint => 'Pinch to zoom, drag to scroll';

  @override
  String get tripDetailChartReset => 'Reset zoom';

  @override
  String tripDetailMaxLine(int speed) {
    return 'max $speed';
  }

  @override
  String tripDetailAvgSpeed(int speed) {
    return 'Avg $speed km/h';
  }

  @override
  String get tripDetailInterrupted =>
      'This trip was interrupted before it ended';

  @override
  String get syncStatusPending => 'Pending';

  @override
  String get syncStatusSynced => 'Synced';

  @override
  String get tripStatusInterrupted => 'Interrupted';

  @override
  String get tripInterruptedReason => 'Interrupted (permission lost)';

  @override
  String get tripDetailDuration => 'Duration';

  @override
  String get tripDetailMaxSpeed => 'Max';

  @override
  String get tripDetailEvents => 'Events';

  @override
  String get tripDetailSpeedOverTime => 'Speed over time';

  @override
  String get tripDetailSynced => 'Synced';

  @override
  String get tripDetailPendingSync => 'Pending sync';

  @override
  String tripDetailSimplified(int original, int simplified) {
    final intl.NumberFormat originalNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String originalString = originalNumberFormat.format(original);
    final intl.NumberFormat simplifiedNumberFormat =
        intl.NumberFormat.decimalPattern(localeName);
    final String simplifiedString = simplifiedNumberFormat.format(simplified);

    return '$originalString points → simplified to $simplifiedString';
  }

  @override
  String get tripDetailInterruptedBanner =>
      'This trip was interrupted because location access was lost';

  @override
  String get appearance => 'Appearance';

  @override
  String get themeSystem => 'System';

  @override
  String get themeLight => 'Light';

  @override
  String get themeDark => 'Dark';

  @override
  String get language => 'Language';

  @override
  String get languageSystem => 'System default';

  @override
  String get languageVietnamese => 'Vietnamese';

  @override
  String get languageEnglish => 'English';

  @override
  String languageCurrent(String language) {
    return 'Currently: $language';
  }

  @override
  String get languageSheetHint =>
      'Number, date and time formats follow the language';

  @override
  String get settingsDataSync => 'Data sync';

  @override
  String syncPendingItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count pending',
      one: '1 pending',
      zero: 'Up to date',
    );
    return '$_temp0';
  }

  @override
  String syncNextRetry(int seconds, String time) {
    return 'Next retry in $seconds s · Last: $time';
  }

  @override
  String get syncNow => 'Sync now';

  @override
  String get syncRunning => 'Syncing…';

  @override
  String syncFailedItems(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count rejected',
      one: '1 rejected',
    );
    return '$_temp0';
  }

  @override
  String get syncFailedHint =>
      'The server rejected some data. Retry once the issue is fixed.';

  @override
  String syncNextRetryAt(String time) {
    return 'Retrying automatically at $time';
  }

  @override
  String syncLastSynced(String time) {
    return 'Last synced: $time';
  }

  @override
  String get settingsApp => 'App';

  @override
  String get settingsVehicleSourceNone => 'Not connected';

  @override
  String get settingsVehicleSource => 'Vehicle data source';

  @override
  String get settingsTelemetryInterval => 'Telemetry interval';

  @override
  String telemetryIntervalMs(int ms) {
    return '$ms ms';
  }

  @override
  String get settingsVersion => 'Version';

  @override
  String get permissionStepWhenInUseHint => 'Needed to record the route';

  @override
  String get permissionGpsOff => 'Location services are off';

  @override
  String get tripActiveTitle => 'A trip is being recorded';

  @override
  String get tripResume => 'Continue';

  @override
  String get tripInterruptedChoice =>
      'You can continue recording this trip, or end it.';

  @override
  String get tripEndShort => 'End';

  @override
  String get tripView => 'View current trip';

  @override
  String get tripWaitingGps => 'Waiting for GPS…';

  @override
  String get tripInterruptedKilled =>
      'The system closed the app. Allow location all the time so recording can continue.';

  @override
  String get tripInterruptedTerminated =>
      'The app was closed while recording. Points recorded before that are kept.';

  @override
  String get tripInterruptedError =>
      'Could not save the route (storage may be full).';

  @override
  String get tripInterruptedUnknown => 'Recording stopped unexpectedly.';

  @override
  String get tripNotificationText => 'Your route is being recorded';

  @override
  String get tripInterruptedNotificationText =>
      'Route recording has stopped. Open the app to see why.';

  @override
  String get tripNotificationStop => 'Stop';

  @override
  String get incidentReport => 'Report incident';

  @override
  String get incidentTitle => 'Report incident';

  @override
  String get incidentNoteLabel => 'Note';

  @override
  String get incidentNoteHint => 'What happened? (optional)';

  @override
  String get incidentTakePhoto => 'Take photo';

  @override
  String get incidentRecordVideo => 'Record video';

  @override
  String get incidentPickFromLibrary => 'Choose from library';

  @override
  String incidentFilesTooLarge(int count, int maxMb) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count files are larger than $maxMb MB and were not added',
      one: '1 file is larger than $maxMb MB and was not added',
    );
    return '$_temp0';
  }

  @override
  String incidentFilesOverLimit(int count, int maxVideos, int maxPhotos) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other:
          '$count files were not added: up to $maxVideos video and $maxPhotos photos',
      one: '1 file was not added: up to $maxVideos video and $maxPhotos photos',
    );
    return '$_temp0';
  }

  @override
  String incidentLimitHint(int maxVideos, int maxPhotos) {
    return 'Up to $maxVideos video and $maxPhotos photos';
  }

  @override
  String get incidentAdding => 'Adding…';

  @override
  String get incidentDraftHint =>
      'Files stay on this device until you send the incident';

  @override
  String get incidentSubmit => 'Send incident';

  @override
  String get incidentSubmitted => 'Incident sent – files are uploading';

  @override
  String incidentStatusUploading(int done, int total) {
    return 'Sent · uploading $done/$total';
  }

  @override
  String get incidentStatusDone => 'Sent to the server';

  @override
  String incidentEvidenceCount(int count) {
    return 'Evidence ($count)';
  }

  @override
  String incidentVerifiedCount(int verified, int total) {
    return '$verified/$total verified';
  }

  @override
  String get incidentEmpty => 'No photos or videos yet';

  @override
  String get incidentNoLocation => 'No location';

  @override
  String get incidentTypeDtc => 'Engine fault code';

  @override
  String get incidentTypeOther => 'Incident';

  @override
  String get evidenceHashing => 'Preparing';

  @override
  String get evidenceHashingDetail => 'preparing to upload';

  @override
  String get evidenceQueued => 'Queued';

  @override
  String get evidenceQueuedDetail => 'uploads when online';

  @override
  String get evidenceVerified => 'Verified';

  @override
  String get evidenceDraft => 'Not sent';

  @override
  String get evidenceDraftDetail => 'saved on this device';

  @override
  String get evidenceMismatch => 'Re-upload needed';

  @override
  String get evidenceMismatchDetail =>
      'The uploaded file was corrupted – upload it again';

  @override
  String get evidenceMissing => 'File lost';

  @override
  String get evidenceMissingDetail =>
      'Deleted from this device before the upload finished';

  @override
  String get evidenceUploaded => 'Uploaded';

  @override
  String get evidenceRestart => 'Upload again';

  @override
  String get evidenceDelete => 'Delete';

  @override
  String get evidenceDeleteConfirmTitle => 'Delete this file?';

  @override
  String get evidenceDeleteConfirmDraft =>
      'The file is removed from this device.';

  @override
  String get evidenceDeleteConfirmSubmitted =>
      'The file is removed from this incident.';

  @override
  String get uploadIndicatorDone => 'Evidence uploaded – tap to view';

  @override
  String get uploadSheetTitle => 'Uploading evidence';

  @override
  String get uploadSheetDoneTitle => 'Evidence uploaded';

  @override
  String uploadSheetIncidentActive(int count, int percent) {
    return 'Uploading $count files · $percent%';
  }

  @override
  String get uploadSheetIncidentDone => 'All files uploaded';

  @override
  String get uploadSheetHide => 'Hide';

  @override
  String uploadIndicatorActive(int count, int percent) {
    return 'Uploading $count evidence files, $percent%';
  }

  @override
  String uploadIndicatorErrors(int count) {
    return '$count evidence files failed';
  }

  @override
  String get alertsFilterIncidents => 'Incidents';

  @override
  String get incidentListEmpty => 'No incidents yet';

  @override
  String get incidentListEmptyHint =>
      'Incidents you report while driving or from an alert show up here.';

  @override
  String incidentListFiles(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count evidence files',
      one: '1 evidence file',
      zero: 'No evidence',
    );
    return '$_temp0';
  }

  @override
  String get incidentListUploading => 'Uploading';

  @override
  String get incidentListSent => 'Sent';

  @override
  String incidentListErrors(int count) {
    return '$count failed';
  }

  @override
  String authSignOutPending(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items haven\'t been sent yet',
      one: '1 item hasn\'t been sent yet',
    );
    return '$_temp0. They stay on this device and will be sent after you sign in to this account again.';
  }

  @override
  String get pendingAccountsTitle => 'Unsent data from another account';

  @override
  String get pendingAccountsBody =>
      'This device still has unsent data. Sign in to that account to continue uploading, or cancel to discard it.';

  @override
  String get pendingAccountsUnknown => 'Another account';

  @override
  String pendingAccountsCounts(int trips, int incidents) {
    return '$trips trips · $incidents incidents';
  }

  @override
  String get pendingAccountsSignIn => 'Sign in';

  @override
  String get pendingAccountsDiscard => 'Cancel upload';

  @override
  String get pendingAccountsDiscardTitle => 'Discard unsent data?';

  @override
  String get pendingAccountsDiscardBody =>
      'This data will be deleted from the device and can\'t be recovered. Data already on the server is not affected.';

  @override
  String get pendingAccountsDiscardConfirm => 'Discard';

  @override
  String get pendingAccountsDiscarded => 'Unsent data discarded';

  @override
  String get uploadSheetIncidentRemoved => 'Files deleted – nothing uploaded';

  @override
  String uploadSheetIncidentDoneDeleted(int count) {
    return 'Uploaded · $count deleted while uploading';
  }
}
