import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_vi.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'gen/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('vi'),
    Locale('en'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Fleet Companion'**
  String get appTitle;

  /// No description provided for @navDashboard.
  ///
  /// In en, this message translates to:
  /// **'Dashboard'**
  String get navDashboard;

  /// No description provided for @navTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get navTrips;

  /// No description provided for @navAlerts.
  ///
  /// In en, this message translates to:
  /// **'Alerts'**
  String get navAlerts;

  /// No description provided for @navHistory.
  ///
  /// In en, this message translates to:
  /// **'History'**
  String get navHistory;

  /// No description provided for @navSettings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get navSettings;

  /// No description provided for @comingSoon.
  ///
  /// In en, this message translates to:
  /// **'Coming soon'**
  String get comingSoon;

  /// No description provided for @commonRetry.
  ///
  /// In en, this message translates to:
  /// **'Retry'**
  String get commonRetry;

  /// No description provided for @commonCancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get commonCancel;

  /// No description provided for @commonConfirm.
  ///
  /// In en, this message translates to:
  /// **'Confirm'**
  String get commonConfirm;

  /// No description provided for @commonApply.
  ///
  /// In en, this message translates to:
  /// **'Apply'**
  String get commonApply;

  /// No description provided for @commonContinue.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get commonContinue;

  /// No description provided for @commonClose.
  ///
  /// In en, this message translates to:
  /// **'Close'**
  String get commonClose;

  /// No description provided for @commonBack.
  ///
  /// In en, this message translates to:
  /// **'Back'**
  String get commonBack;

  /// No description provided for @commonSave.
  ///
  /// In en, this message translates to:
  /// **'Save'**
  String get commonSave;

  /// No description provided for @splashSlow.
  ///
  /// In en, this message translates to:
  /// **'Taking longer than usual…'**
  String get splashSlow;

  /// No description provided for @splashRetrying.
  ///
  /// In en, this message translates to:
  /// **'Retrying…'**
  String get splashRetrying;

  /// No description provided for @commonLoading.
  ///
  /// In en, this message translates to:
  /// **'Loading…'**
  String get commonLoading;

  /// No description provided for @commonOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get commonOpenSettings;

  /// No description provided for @commonOr.
  ///
  /// In en, this message translates to:
  /// **'or'**
  String get commonOr;

  /// No description provided for @commonToday.
  ///
  /// In en, this message translates to:
  /// **'Today'**
  String get commonToday;

  /// No description provided for @commonYesterday.
  ///
  /// In en, this message translates to:
  /// **'Yesterday'**
  String get commonYesterday;

  /// No description provided for @commonJustNow.
  ///
  /// In en, this message translates to:
  /// **'just now'**
  String get commonJustNow;

  /// No description provided for @commonMinutesAgo.
  ///
  /// In en, this message translates to:
  /// **'{minutes, plural, =1{1 min ago} other{{minutes} min ago}}'**
  String commonMinutesAgo(int minutes);

  /// No description provided for @commonSeeAll.
  ///
  /// In en, this message translates to:
  /// **'See all'**
  String get commonSeeAll;

  /// No description provided for @commonOffline.
  ///
  /// In en, this message translates to:
  /// **'Offline'**
  String get commonOffline;

  /// No description provided for @unitKmh.
  ///
  /// In en, this message translates to:
  /// **'km/h'**
  String get unitKmh;

  /// No description provided for @unitDtc.
  ///
  /// In en, this message translates to:
  /// **'DTC'**
  String get unitDtc;

  /// No description provided for @unitKm.
  ///
  /// In en, this message translates to:
  /// **'km'**
  String get unitKm;

  /// No description provided for @unitRpm.
  ///
  /// In en, this message translates to:
  /// **'rpm'**
  String get unitRpm;

  /// No description provided for @unitPercent.
  ///
  /// In en, this message translates to:
  /// **'%'**
  String get unitPercent;

  /// No description provided for @unitCelsius.
  ///
  /// In en, this message translates to:
  /// **'°C'**
  String get unitCelsius;

  /// No description provided for @unitMinutes.
  ///
  /// In en, this message translates to:
  /// **'min'**
  String get unitMinutes;

  /// No description provided for @speedKmh.
  ///
  /// In en, this message translates to:
  /// **'{speed} km/h'**
  String speedKmh(int speed);

  /// No description provided for @distanceKm.
  ///
  /// In en, this message translates to:
  /// **'{km} km'**
  String distanceKm(double km);

  /// No description provided for @durationMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String durationMinutes(int minutes);

  /// No description provided for @durationHoursMinutes.
  ///
  /// In en, this message translates to:
  /// **'{hours} h {minutes} min'**
  String durationHoursMinutes(int hours, int minutes);

  /// No description provided for @speed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get speed;

  /// No description provided for @distance.
  ///
  /// In en, this message translates to:
  /// **'Distance'**
  String get distance;

  /// No description provided for @errorGeneric.
  ///
  /// In en, this message translates to:
  /// **'Something went wrong. Please try again.'**
  String get errorGeneric;

  /// No description provided for @errorNetwork.
  ///
  /// In en, this message translates to:
  /// **'No internet connection'**
  String get errorNetwork;

  /// No description provided for @errorTimeout.
  ///
  /// In en, this message translates to:
  /// **'The server took too long to respond'**
  String get errorTimeout;

  /// No description provided for @errorServer.
  ///
  /// In en, this message translates to:
  /// **'Server error ({code})'**
  String errorServer(int code);

  /// No description provided for @errorUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Your session has expired. Please sign in again.'**
  String get errorUnauthorized;

  /// No description provided for @errorPermissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Permission denied'**
  String get errorPermissionDenied;

  /// No description provided for @errorLocationServiceOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are off. Turn on GPS to record a trip.'**
  String get errorLocationServiceOff;

  /// No description provided for @errorTripActive.
  ///
  /// In en, this message translates to:
  /// **'A trip is already being recorded'**
  String get errorTripActive;

  /// No description provided for @errorBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off. Turn it on to connect.'**
  String get errorBluetoothOff;

  /// No description provided for @errorDeviceIncompatible.
  ///
  /// In en, this message translates to:
  /// **'This device isn\'t an OBD-II reader'**
  String get errorDeviceIncompatible;

  /// No description provided for @errorVehicleNotResponding.
  ///
  /// In en, this message translates to:
  /// **'The vehicle isn\'t responding. Turn the ignition on and try again.'**
  String get errorVehicleNotResponding;

  /// No description provided for @signIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get signIn;

  /// No description provided for @signInWithBiometrics.
  ///
  /// In en, this message translates to:
  /// **'Sign in with Face ID'**
  String get signInWithBiometrics;

  /// No description provided for @signInWithFingerprint.
  ///
  /// In en, this message translates to:
  /// **'Sign in with fingerprint'**
  String get signInWithFingerprint;

  /// No description provided for @authTagline.
  ///
  /// In en, this message translates to:
  /// **'Track your vehicle and trips in real time'**
  String get authTagline;

  /// No description provided for @authPhoneLabel.
  ///
  /// In en, this message translates to:
  /// **'Phone number'**
  String get authPhoneLabel;

  /// No description provided for @authPasswordLabel.
  ///
  /// In en, this message translates to:
  /// **'Password'**
  String get authPasswordLabel;

  /// No description provided for @authPhoneHint.
  ///
  /// In en, this message translates to:
  /// **'e.g. 0901234567'**
  String get authPhoneHint;

  /// No description provided for @authPasswordHint.
  ///
  /// In en, this message translates to:
  /// **'Enter your password'**
  String get authPasswordHint;

  /// No description provided for @authShowPassword.
  ///
  /// In en, this message translates to:
  /// **'Show password'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In en, this message translates to:
  /// **'Hide password'**
  String get authHidePassword;

  /// No description provided for @authForgotPassword.
  ///
  /// In en, this message translates to:
  /// **'Forgot password?'**
  String get authForgotPassword;

  /// No description provided for @authPhoneInvalid.
  ///
  /// In en, this message translates to:
  /// **'Invalid phone number'**
  String get authPhoneInvalid;

  /// No description provided for @authPasswordEmpty.
  ///
  /// In en, this message translates to:
  /// **'Please enter your password'**
  String get authPasswordEmpty;

  /// No description provided for @authInvalidCredentials.
  ///
  /// In en, this message translates to:
  /// **'Incorrect phone number or password'**
  String get authInvalidCredentials;

  /// No description provided for @authBiometricReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm your identity to sign in'**
  String get authBiometricReason;

  /// No description provided for @authSignOut.
  ///
  /// In en, this message translates to:
  /// **'Sign out'**
  String get authSignOut;

  /// No description provided for @authSignOutConfirm.
  ///
  /// In en, this message translates to:
  /// **'Sign out of this device?'**
  String get authSignOutConfirm;

  /// No description provided for @authSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get authSignIn;

  /// No description provided for @authSignInWith.
  ///
  /// In en, this message translates to:
  /// **'Sign in with {method}'**
  String authSignInWith(String method);

  /// No description provided for @authBiometricFace.
  ///
  /// In en, this message translates to:
  /// **'Face ID'**
  String get authBiometricFace;

  /// No description provided for @authBiometricFingerprint.
  ///
  /// In en, this message translates to:
  /// **'fingerprint'**
  String get authBiometricFingerprint;

  /// No description provided for @authHello.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}'**
  String authHello(String name);

  /// No description provided for @authOtherAccount.
  ///
  /// In en, this message translates to:
  /// **'Sign in with another account'**
  String get authOtherAccount;

  /// No description provided for @authForgotPasswordUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Password reset isn\'t available yet'**
  String get authForgotPasswordUnavailable;

  /// No description provided for @authBiometricUnavailable.
  ///
  /// In en, this message translates to:
  /// **'Biometric sign-in isn\'t available on this device'**
  String get authBiometricUnavailable;

  /// No description provided for @authBiometricNotEnrolled.
  ///
  /// In en, this message translates to:
  /// **'Set up Face ID or fingerprint in your device settings first'**
  String get authBiometricNotEnrolled;

  /// No description provided for @authBiometricLockedOut.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Sign in with your password'**
  String get authBiometricLockedOut;

  /// No description provided for @authBiometricEnableReason.
  ///
  /// In en, this message translates to:
  /// **'Confirm to turn on biometric sign-in'**
  String get authBiometricEnableReason;

  /// No description provided for @authBiometricToggleHint.
  ///
  /// In en, this message translates to:
  /// **'Scan to turn on. Turned off when you sign out'**
  String get authBiometricToggleHint;

  /// No description provided for @authSignOutBody.
  ///
  /// In en, this message translates to:
  /// **'You\'ll need your password next time, and biometric sign-in will be turned off.'**
  String get authSignOutBody;

  /// No description provided for @settingsSecurity.
  ///
  /// In en, this message translates to:
  /// **'Security'**
  String get settingsSecurity;

  /// No description provided for @permissionTitle.
  ///
  /// In en, this message translates to:
  /// **'Allow location access'**
  String get permissionTitle;

  /// No description provided for @permissionDescription.
  ///
  /// In en, this message translates to:
  /// **'So trips keep recording even when the screen is locked or you switch apps.'**
  String get permissionDescription;

  /// No description provided for @permissionStepWhenInUse.
  ///
  /// In en, this message translates to:
  /// **'Step 1 · While using the app'**
  String get permissionStepWhenInUse;

  /// No description provided for @permissionStepAlways.
  ///
  /// In en, this message translates to:
  /// **'Step 2 · Always allow'**
  String get permissionStepAlways;

  /// No description provided for @permissionStepAlwaysHint.
  ///
  /// In en, this message translates to:
  /// **'Needed to record trips in the background'**
  String get permissionStepAlwaysHint;

  /// No description provided for @permissionNotifications.
  ///
  /// In en, this message translates to:
  /// **'Notifications'**
  String get permissionNotifications;

  /// No description provided for @permissionNotificationsHint.
  ///
  /// In en, this message translates to:
  /// **'Trip recording status and vehicle alerts'**
  String get permissionNotificationsHint;

  /// No description provided for @permissionAllowed.
  ///
  /// In en, this message translates to:
  /// **'Allowed'**
  String get permissionAllowed;

  /// No description provided for @permissionDenied.
  ///
  /// In en, this message translates to:
  /// **'Denied – open Settings to enable'**
  String get permissionDenied;

  /// No description provided for @permissionPreciseOff.
  ///
  /// In en, this message translates to:
  /// **'Precise location is off'**
  String get permissionPreciseOff;

  /// No description provided for @vehicleConnectTitle.
  ///
  /// In en, this message translates to:
  /// **'Connect vehicle'**
  String get vehicleConnectTitle;

  /// No description provided for @vehicleSourceSimulator.
  ///
  /// In en, this message translates to:
  /// **'Simulator'**
  String get vehicleSourceSimulator;

  /// No description provided for @vehicleSourceBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth'**
  String get vehicleSourceBluetooth;

  /// No description provided for @vehicleSimulatorDescription.
  ///
  /// In en, this message translates to:
  /// **'Native simulated source · no hardware needed'**
  String get vehicleSimulatorDescription;

  /// No description provided for @vehicleReady.
  ///
  /// In en, this message translates to:
  /// **'Ready'**
  String get vehicleReady;

  /// No description provided for @vehicleScenario.
  ///
  /// In en, this message translates to:
  /// **'Driving scenario'**
  String get vehicleScenario;

  /// No description provided for @vehicleScenarioCity.
  ///
  /// In en, this message translates to:
  /// **'City'**
  String get vehicleScenarioCity;

  /// No description provided for @vehicleScenarioCityHint.
  ///
  /// In en, this message translates to:
  /// **'0–60 km/h · stops at lights'**
  String get vehicleScenarioCityHint;

  /// No description provided for @vehicleScenarioHighway.
  ///
  /// In en, this message translates to:
  /// **'Highway'**
  String get vehicleScenarioHighway;

  /// No description provided for @vehicleScenarioHighwayHint.
  ///
  /// In en, this message translates to:
  /// **'80–110 km/h'**
  String get vehicleScenarioHighwayHint;

  /// No description provided for @vehicleScenarioIncident.
  ///
  /// In en, this message translates to:
  /// **'With incidents'**
  String get vehicleScenarioIncident;

  /// No description provided for @vehicleScenarioIncidentHint.
  ///
  /// In en, this message translates to:
  /// **'Harsh braking + fault code P0301'**
  String get vehicleScenarioIncidentHint;

  /// No description provided for @vehicleNearbyDevices.
  ///
  /// In en, this message translates to:
  /// **'Nearby BLE devices'**
  String get vehicleNearbyDevices;

  /// No description provided for @vehicleBleDescription.
  ///
  /// In en, this message translates to:
  /// **'OBD-II reader (ELM327) over Bluetooth LE'**
  String get vehicleBleDescription;

  /// No description provided for @vehicleBluetoothOffHint.
  ///
  /// In en, this message translates to:
  /// **'Turn on Bluetooth to find OBD readers nearby.'**
  String get vehicleBluetoothOffHint;

  /// No description provided for @vehicleOpenSettings.
  ///
  /// In en, this message translates to:
  /// **'Open Settings'**
  String get vehicleOpenSettings;

  /// No description provided for @vehicleBluetoothUnauthorized.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth permission needed'**
  String get vehicleBluetoothUnauthorized;

  /// No description provided for @vehicleBluetoothUnauthorizedHint.
  ///
  /// In en, this message translates to:
  /// **'Allow Bluetooth to find and connect to the OBD reader.'**
  String get vehicleBluetoothUnauthorizedHint;

  /// No description provided for @vehicleAllowBluetooth.
  ///
  /// In en, this message translates to:
  /// **'Allow'**
  String get vehicleAllowBluetooth;

  /// No description provided for @vehicleBluetoothUnsupported.
  ///
  /// In en, this message translates to:
  /// **'This phone doesn\'t support Bluetooth LE'**
  String get vehicleBluetoothUnsupported;

  /// No description provided for @vehicleNoDevicesHint.
  ///
  /// In en, this message translates to:
  /// **'Plug the OBD reader into the car, turn the ignition on, then scan again.'**
  String get vehicleNoDevicesHint;

  /// No description provided for @vehicleScanning.
  ///
  /// In en, this message translates to:
  /// **'Searching for devices…'**
  String get vehicleScanning;

  /// No description provided for @vehicleDevicesUsed.
  ///
  /// In en, this message translates to:
  /// **'Used before'**
  String get vehicleDevicesUsed;

  /// No description provided for @vehicleDevicesObd.
  ///
  /// In en, this message translates to:
  /// **'OBD readers'**
  String get vehicleDevicesObd;

  /// No description provided for @vehicleDevicesOther.
  ///
  /// In en, this message translates to:
  /// **'Other devices ({count})'**
  String vehicleDevicesOther(int count);

  /// No description provided for @vehicleNotInRange.
  ///
  /// In en, this message translates to:
  /// **'Not in range'**
  String get vehicleNotInRange;

  /// No description provided for @vehicleUnnamedDevice.
  ///
  /// In en, this message translates to:
  /// **'Unnamed device'**
  String get vehicleUnnamedDevice;

  /// No description provided for @vehicleSignal.
  ///
  /// In en, this message translates to:
  /// **'{rssi} dBm'**
  String vehicleSignal(int rssi);

  /// No description provided for @vehicleConnect.
  ///
  /// In en, this message translates to:
  /// **'Connect'**
  String get vehicleConnect;

  /// No description provided for @vehicleConnecting.
  ///
  /// In en, this message translates to:
  /// **'Connecting…'**
  String get vehicleConnecting;

  /// No description provided for @vehicleDisconnect.
  ///
  /// In en, this message translates to:
  /// **'Disconnect'**
  String get vehicleDisconnect;

  /// No description provided for @vehicleConnectedVia.
  ///
  /// In en, this message translates to:
  /// **'Connected · {source}'**
  String vehicleConnectedVia(String source);

  /// No description provided for @vehicleVin.
  ///
  /// In en, this message translates to:
  /// **'VIN {vin}'**
  String vehicleVin(String vin);

  /// No description provided for @vehicleDisconnected.
  ///
  /// In en, this message translates to:
  /// **'Disconnected'**
  String get vehicleDisconnected;

  /// No description provided for @vehicleConnectFailed.
  ///
  /// In en, this message translates to:
  /// **'Connection failed'**
  String get vehicleConnectFailed;

  /// No description provided for @vehicleBluetoothOff.
  ///
  /// In en, this message translates to:
  /// **'Bluetooth is off'**
  String get vehicleBluetoothOff;

  /// No description provided for @vehicleNoDevices.
  ///
  /// In en, this message translates to:
  /// **'No devices found'**
  String get vehicleNoDevices;

  /// No description provided for @vehicleScanAgain.
  ///
  /// In en, this message translates to:
  /// **'Scan again'**
  String get vehicleScanAgain;

  /// No description provided for @vehicleNotConnected.
  ///
  /// In en, this message translates to:
  /// **'Vehicle not connected'**
  String get vehicleNotConnected;

  /// No description provided for @vehicleNotConnectedHint.
  ///
  /// In en, this message translates to:
  /// **'Connect to the simulator or a Bluetooth OBD device to see live data.'**
  String get vehicleNotConnectedHint;

  /// No description provided for @dashboardGreeting.
  ///
  /// In en, this message translates to:
  /// **'Hi, {name}'**
  String dashboardGreeting(String name);

  /// No description provided for @dashboardGpsAccuracy.
  ///
  /// In en, this message translates to:
  /// **'GPS ±{meters} m'**
  String dashboardGpsAccuracy(int meters);

  /// No description provided for @dashboardSpeedLimit.
  ///
  /// In en, this message translates to:
  /// **'Limit {limit}'**
  String dashboardSpeedLimit(int limit);

  /// No description provided for @dashboardRpm.
  ///
  /// In en, this message translates to:
  /// **'Engine RPM'**
  String get dashboardRpm;

  /// No description provided for @dashboardFuel.
  ///
  /// In en, this message translates to:
  /// **'Fuel'**
  String get dashboardFuel;

  /// No description provided for @dashboardCoolant.
  ///
  /// In en, this message translates to:
  /// **'Coolant temp'**
  String get dashboardCoolant;

  /// No description provided for @dashboardFaultCodes.
  ///
  /// In en, this message translates to:
  /// **'Fault codes'**
  String get dashboardFaultCodes;

  /// No description provided for @dashboardNoFaults.
  ///
  /// In en, this message translates to:
  /// **'No faults detected'**
  String get dashboardNoFaults;

  /// No description provided for @dashboardViewActiveTrip.
  ///
  /// In en, this message translates to:
  /// **'View active trip'**
  String get dashboardViewActiveTrip;

  /// No description provided for @dashboardSpeedSemantics.
  ///
  /// In en, this message translates to:
  /// **'Speed {speed} kilometers per hour'**
  String dashboardSpeedSemantics(int speed);

  /// No description provided for @startTrip.
  ///
  /// In en, this message translates to:
  /// **'Start trip'**
  String get startTrip;

  /// No description provided for @endTrip.
  ///
  /// In en, this message translates to:
  /// **'End trip'**
  String get endTrip;

  /// No description provided for @tripRecording.
  ///
  /// In en, this message translates to:
  /// **'RECORDING · {elapsed}'**
  String tripRecording(String elapsed);

  /// No description provided for @tripZone.
  ///
  /// In en, this message translates to:
  /// **'Zone: {name}'**
  String tripZone(String name);

  /// No description provided for @tripAverage.
  ///
  /// In en, this message translates to:
  /// **'Avg'**
  String get tripAverage;

  /// No description provided for @tripMyLocation.
  ///
  /// In en, this message translates to:
  /// **'My location'**
  String get tripMyLocation;

  /// No description provided for @pendingSyncPoints.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{All data synced} =1{1 point pending sync} other{{count} points pending sync}}'**
  String pendingSyncPoints(int count);

  /// No description provided for @tripOfflinePending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{Offline · 1 point pending sync} other{Offline · {count} points pending sync}}'**
  String tripOfflinePending(int count);

  /// No description provided for @tripEndConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'End trip?'**
  String get tripEndConfirmTitle;

  /// No description provided for @tripEndConfirmMessage.
  ///
  /// In en, this message translates to:
  /// **'The trip will be saved and synced when you\'re online.'**
  String get tripEndConfirmMessage;

  /// No description provided for @tripInterruptedTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip interrupted'**
  String get tripInterruptedTitle;

  /// No description provided for @tripInterruptedMessage.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped because location access was lost.'**
  String get tripInterruptedMessage;

  /// No description provided for @tripIdleTitle.
  ///
  /// In en, this message translates to:
  /// **'No active trip'**
  String get tripIdleTitle;

  /// No description provided for @tripIdleHint.
  ///
  /// In en, this message translates to:
  /// **'Start a trip to record your route and driving events.'**
  String get tripIdleHint;

  /// No description provided for @tripNotificationTitle.
  ///
  /// In en, this message translates to:
  /// **'Recording trip'**
  String get tripNotificationTitle;

  /// No description provided for @tripNotificationBody.
  ///
  /// In en, this message translates to:
  /// **'{distance} km so far'**
  String tripNotificationBody(double distance);

  /// No description provided for @alertsMarkAllRead.
  ///
  /// In en, this message translates to:
  /// **'Mark all read'**
  String get alertsMarkAllRead;

  /// No description provided for @alertsFilterUnread.
  ///
  /// In en, this message translates to:
  /// **'Unread'**
  String get alertsFilterUnread;

  /// No description provided for @alertsUnreadEmpty.
  ///
  /// In en, this message translates to:
  /// **'No unread alerts'**
  String get alertsUnreadEmpty;

  /// No description provided for @alertsFilterAll.
  ///
  /// In en, this message translates to:
  /// **'All'**
  String get alertsFilterAll;

  /// No description provided for @alertFaultCode.
  ///
  /// In en, this message translates to:
  /// **'Fault code {code}'**
  String alertFaultCode(String code);

  /// No description provided for @alertLowFuel.
  ///
  /// In en, this message translates to:
  /// **'Low fuel'**
  String get alertLowFuel;

  /// No description provided for @alertLowFuelDetail.
  ///
  /// In en, this message translates to:
  /// **'{percent}% left · ~{km} km'**
  String alertLowFuelDetail(int percent, int km);

  /// No description provided for @alertsEmpty.
  ///
  /// In en, this message translates to:
  /// **'No alerts'**
  String get alertsEmpty;

  /// No description provided for @alertsEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'You\'re driving safely.'**
  String get alertsEmptyHint;

  /// No description provided for @alertsUnreadSemantics.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No unread alerts} =1{1 unread alert} other{{count} unread alerts}}'**
  String alertsUnreadSemantics(int count);

  /// No description provided for @alertDetailTitle.
  ///
  /// In en, this message translates to:
  /// **'Alert details'**
  String get alertDetailTitle;

  /// No description provided for @alertDuringTrip.
  ///
  /// In en, this message translates to:
  /// **'During a trip'**
  String get alertDuringTrip;

  /// No description provided for @alertDtcDescription.
  ///
  /// In en, this message translates to:
  /// **'{code, select, P0301{Cylinder 1 misfire} P0171{System too lean (bank 1)} P0420{Catalyst efficiency below threshold} P0217{Engine overheating} other{Engine fault – check the service manual}}'**
  String alertDtcDescription(String code);

  /// No description provided for @alertStatCode.
  ///
  /// In en, this message translates to:
  /// **'Code'**
  String get alertStatCode;

  /// No description provided for @alertStatSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get alertStatSpeed;

  /// No description provided for @alertStatFirstSeen.
  ///
  /// In en, this message translates to:
  /// **'First seen'**
  String get alertStatFirstSeen;

  /// No description provided for @alertStatFuelLeft.
  ///
  /// In en, this message translates to:
  /// **'Fuel left'**
  String get alertStatFuelLeft;

  /// No description provided for @alertStatRange.
  ///
  /// In en, this message translates to:
  /// **'Est. range'**
  String get alertStatRange;

  /// No description provided for @alertStatThreshold.
  ///
  /// In en, this message translates to:
  /// **'Threshold'**
  String get alertStatThreshold;

  /// No description provided for @alertStatTime.
  ///
  /// In en, this message translates to:
  /// **'Time'**
  String get alertStatTime;

  /// No description provided for @alertLocation.
  ///
  /// In en, this message translates to:
  /// **'Location'**
  String get alertLocation;

  /// No description provided for @alertDescription.
  ///
  /// In en, this message translates to:
  /// **'Description'**
  String get alertDescription;

  /// No description provided for @alertNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location (outside a trip)'**
  String get alertNoLocation;

  /// No description provided for @alertMapNoPoints.
  ///
  /// In en, this message translates to:
  /// **'No route data around this time'**
  String get alertMapNoPoints;

  /// No description provided for @alertMapCaption.
  ///
  /// In en, this message translates to:
  /// **'Route 2 minutes before and after'**
  String get alertMapCaption;

  /// No description provided for @alertEvidenceTitle.
  ///
  /// In en, this message translates to:
  /// **'Incident evidence'**
  String get alertEvidenceTitle;

  /// No description provided for @alertEvidenceCount.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file} other{{count} files}}'**
  String alertEvidenceCount(int count);

  /// No description provided for @alertEvidenceDraft.
  ///
  /// In en, this message translates to:
  /// **'not sent'**
  String get alertEvidenceDraft;

  /// No description provided for @alertEvidenceUploading.
  ///
  /// In en, this message translates to:
  /// **'{count} uploading'**
  String alertEvidenceUploading(int count);

  /// No description provided for @alertRecordIncident.
  ///
  /// In en, this message translates to:
  /// **'Report incident'**
  String get alertRecordIncident;

  /// No description provided for @alertViewTrip.
  ///
  /// In en, this message translates to:
  /// **'View trip'**
  String get alertViewTrip;

  /// No description provided for @alertMarkHandled.
  ///
  /// In en, this message translates to:
  /// **'Mark handled'**
  String get alertMarkHandled;

  /// No description provided for @alertHandledAt.
  ///
  /// In en, this message translates to:
  /// **'Handled · {time}'**
  String alertHandledAt(String time);

  /// No description provided for @alertNotFound.
  ///
  /// In en, this message translates to:
  /// **'This alert no longer exists'**
  String get alertNotFound;

  /// No description provided for @alertBackToList.
  ///
  /// In en, this message translates to:
  /// **'Back to alerts'**
  String get alertBackToList;

  /// No description provided for @alertSwipeRead.
  ///
  /// In en, this message translates to:
  /// **'Mark as read'**
  String get alertSwipeRead;

  /// No description provided for @historyThisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get historyThisWeek;

  /// No description provided for @historyTrips.
  ///
  /// In en, this message translates to:
  /// **'Trips'**
  String get historyTrips;

  /// No description provided for @historyDrivingScore.
  ///
  /// In en, this message translates to:
  /// **'Driving score'**
  String get historyDrivingScore;

  /// No description provided for @historyEmpty.
  ///
  /// In en, this message translates to:
  /// **'No trips yet'**
  String get historyEmpty;

  /// No description provided for @historyEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Your recorded trips will appear here.'**
  String get historyEmptyHint;

  /// No description provided for @historyTripSummary.
  ///
  /// In en, this message translates to:
  /// **'{date} · {distance} km · {duration}'**
  String historyTripSummary(String date, double distance, String duration);

  /// No description provided for @historyTripTitle.
  ///
  /// In en, this message translates to:
  /// **'Trip at {time}'**
  String historyTripTitle(String time);

  /// No description provided for @historyDailyDistance.
  ///
  /// In en, this message translates to:
  /// **'Distance per day (km)'**
  String get historyDailyDistance;

  /// No description provided for @historyDrivingTime.
  ///
  /// In en, this message translates to:
  /// **'Driving time'**
  String get historyDrivingTime;

  /// intl DateFormat pattern for weekday labels under the weekly chart (en: Mon, vi: T2).
  ///
  /// In en, this message translates to:
  /// **'E'**
  String get historyWeekdayFormat;

  /// No description provided for @historyChartSemantics.
  ///
  /// In en, this message translates to:
  /// **'Distance this week: {total} km, {trips} trips'**
  String historyChartSemantics(String total, int trips);

  /// No description provided for @tripDetailNotFound.
  ///
  /// In en, this message translates to:
  /// **'Trip not found'**
  String get tripDetailNotFound;

  /// No description provided for @tripDetailNoPoints.
  ///
  /// In en, this message translates to:
  /// **'No route points were recorded for this trip'**
  String get tripDetailNoPoints;

  /// No description provided for @tripDetailRouteOnServer.
  ///
  /// In en, this message translates to:
  /// **'This route is stored on the server. Connect to the internet to view it.'**
  String get tripDetailRouteOnServer;

  /// No description provided for @tripDetailChartCaption.
  ///
  /// In en, this message translates to:
  /// **'Vertical axis: km/h · horizontal axis: time'**
  String get tripDetailChartCaption;

  /// No description provided for @tripDetailChartZoomHint.
  ///
  /// In en, this message translates to:
  /// **'Pinch to zoom, drag to scroll'**
  String get tripDetailChartZoomHint;

  /// No description provided for @tripDetailChartReset.
  ///
  /// In en, this message translates to:
  /// **'Reset zoom'**
  String get tripDetailChartReset;

  /// No description provided for @tripDetailMaxLine.
  ///
  /// In en, this message translates to:
  /// **'max {speed}'**
  String tripDetailMaxLine(int speed);

  /// No description provided for @tripDetailAvgSpeed.
  ///
  /// In en, this message translates to:
  /// **'Avg {speed} km/h'**
  String tripDetailAvgSpeed(int speed);

  /// No description provided for @tripDetailInterrupted.
  ///
  /// In en, this message translates to:
  /// **'This trip was interrupted before it ended'**
  String get tripDetailInterrupted;

  /// No description provided for @syncStatusPending.
  ///
  /// In en, this message translates to:
  /// **'Pending'**
  String get syncStatusPending;

  /// No description provided for @syncStatusSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get syncStatusSynced;

  /// No description provided for @tripStatusInterrupted.
  ///
  /// In en, this message translates to:
  /// **'Interrupted'**
  String get tripStatusInterrupted;

  /// No description provided for @tripInterruptedReason.
  ///
  /// In en, this message translates to:
  /// **'Interrupted (permission lost)'**
  String get tripInterruptedReason;

  /// No description provided for @tripDetailDuration.
  ///
  /// In en, this message translates to:
  /// **'Duration'**
  String get tripDetailDuration;

  /// No description provided for @tripDetailMaxSpeed.
  ///
  /// In en, this message translates to:
  /// **'Max'**
  String get tripDetailMaxSpeed;

  /// No description provided for @tripDetailEvents.
  ///
  /// In en, this message translates to:
  /// **'Events'**
  String get tripDetailEvents;

  /// No description provided for @tripDetailSpeedOverTime.
  ///
  /// In en, this message translates to:
  /// **'Speed over time'**
  String get tripDetailSpeedOverTime;

  /// No description provided for @tripDetailSynced.
  ///
  /// In en, this message translates to:
  /// **'Synced'**
  String get tripDetailSynced;

  /// No description provided for @tripDetailPendingSync.
  ///
  /// In en, this message translates to:
  /// **'Pending sync'**
  String get tripDetailPendingSync;

  /// No description provided for @tripDetailSimplified.
  ///
  /// In en, this message translates to:
  /// **'{original} points → simplified to {simplified}'**
  String tripDetailSimplified(int original, int simplified);

  /// No description provided for @tripDetailInterruptedBanner.
  ///
  /// In en, this message translates to:
  /// **'This trip was interrupted because location access was lost'**
  String get tripDetailInterruptedBanner;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Appearance'**
  String get appearance;

  /// No description provided for @themeSystem.
  ///
  /// In en, this message translates to:
  /// **'System'**
  String get themeSystem;

  /// No description provided for @themeLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get themeLight;

  /// No description provided for @themeDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get themeDark;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @languageSystem.
  ///
  /// In en, this message translates to:
  /// **'System default'**
  String get languageSystem;

  /// No description provided for @languageVietnamese.
  ///
  /// In en, this message translates to:
  /// **'Vietnamese'**
  String get languageVietnamese;

  /// No description provided for @languageEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get languageEnglish;

  /// No description provided for @languageCurrent.
  ///
  /// In en, this message translates to:
  /// **'Currently: {language}'**
  String languageCurrent(String language);

  /// No description provided for @languageSheetHint.
  ///
  /// In en, this message translates to:
  /// **'Number, date and time formats follow the language'**
  String get languageSheetHint;

  /// No description provided for @settingsDataSync.
  ///
  /// In en, this message translates to:
  /// **'Data sync'**
  String get settingsDataSync;

  /// No description provided for @syncPendingItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{Up to date} =1{1 pending} other{{count} pending}}'**
  String syncPendingItems(int count);

  /// No description provided for @syncNextRetry.
  ///
  /// In en, this message translates to:
  /// **'Next retry in {seconds} s · Last: {time}'**
  String syncNextRetry(int seconds, String time);

  /// No description provided for @syncNow.
  ///
  /// In en, this message translates to:
  /// **'Sync now'**
  String get syncNow;

  /// No description provided for @syncRunning.
  ///
  /// In en, this message translates to:
  /// **'Syncing…'**
  String get syncRunning;

  /// No description provided for @syncFailedItems.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 rejected} other{{count} rejected}}'**
  String syncFailedItems(int count);

  /// No description provided for @syncFailedHint.
  ///
  /// In en, this message translates to:
  /// **'The server rejected some data. Retry once the issue is fixed.'**
  String get syncFailedHint;

  /// No description provided for @syncNextRetryAt.
  ///
  /// In en, this message translates to:
  /// **'Retrying automatically at {time}'**
  String syncNextRetryAt(String time);

  /// No description provided for @syncLastSynced.
  ///
  /// In en, this message translates to:
  /// **'Last synced: {time}'**
  String syncLastSynced(String time);

  /// No description provided for @settingsApp.
  ///
  /// In en, this message translates to:
  /// **'App'**
  String get settingsApp;

  /// No description provided for @settingsVehicleSourceNone.
  ///
  /// In en, this message translates to:
  /// **'Not connected'**
  String get settingsVehicleSourceNone;

  /// No description provided for @settingsVehicleSource.
  ///
  /// In en, this message translates to:
  /// **'Vehicle data source'**
  String get settingsVehicleSource;

  /// No description provided for @settingsTelemetryInterval.
  ///
  /// In en, this message translates to:
  /// **'Telemetry interval'**
  String get settingsTelemetryInterval;

  /// No description provided for @telemetryIntervalMs.
  ///
  /// In en, this message translates to:
  /// **'{ms} ms'**
  String telemetryIntervalMs(int ms);

  /// No description provided for @settingsVersion.
  ///
  /// In en, this message translates to:
  /// **'Version'**
  String get settingsVersion;

  /// No description provided for @permissionStepWhenInUseHint.
  ///
  /// In en, this message translates to:
  /// **'Needed to record the route'**
  String get permissionStepWhenInUseHint;

  /// No description provided for @permissionGpsOff.
  ///
  /// In en, this message translates to:
  /// **'Location services are off'**
  String get permissionGpsOff;

  /// No description provided for @tripActiveTitle.
  ///
  /// In en, this message translates to:
  /// **'A trip is being recorded'**
  String get tripActiveTitle;

  /// Button: continue recording an interrupted trip (same trip id).
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get tripResume;

  /// No description provided for @tripInterruptedChoice.
  ///
  /// In en, this message translates to:
  /// **'You can continue recording this trip, or end it.'**
  String get tripInterruptedChoice;

  /// Short End button next to Continue on an interrupted trip.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get tripEndShort;

  /// No description provided for @tripView.
  ///
  /// In en, this message translates to:
  /// **'View current trip'**
  String get tripView;

  /// No description provided for @tripWaitingGps.
  ///
  /// In en, this message translates to:
  /// **'Waiting for GPS…'**
  String get tripWaitingGps;

  /// No description provided for @tripInterruptedKilled.
  ///
  /// In en, this message translates to:
  /// **'The system closed the app. Allow location all the time so recording can continue.'**
  String get tripInterruptedKilled;

  /// No description provided for @tripInterruptedTerminated.
  ///
  /// In en, this message translates to:
  /// **'The app was closed while recording. Points recorded before that are kept.'**
  String get tripInterruptedTerminated;

  /// No description provided for @tripInterruptedError.
  ///
  /// In en, this message translates to:
  /// **'Could not save the route (storage may be full).'**
  String get tripInterruptedError;

  /// No description provided for @tripInterruptedUnknown.
  ///
  /// In en, this message translates to:
  /// **'Recording stopped unexpectedly.'**
  String get tripInterruptedUnknown;

  /// No description provided for @tripNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Your route is being recorded'**
  String get tripNotificationText;

  /// No description provided for @tripInterruptedNotificationText.
  ///
  /// In en, this message translates to:
  /// **'Route recording has stopped. Open the app to see why.'**
  String get tripInterruptedNotificationText;

  /// No description provided for @tripNotificationStop.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get tripNotificationStop;

  /// Button on the trip recording screen: open the incident report screen.
  ///
  /// In en, this message translates to:
  /// **'Report incident'**
  String get incidentReport;

  /// No description provided for @incidentTitle.
  ///
  /// In en, this message translates to:
  /// **'Report incident'**
  String get incidentTitle;

  /// No description provided for @incidentNoteLabel.
  ///
  /// In en, this message translates to:
  /// **'Note'**
  String get incidentNoteLabel;

  /// No description provided for @incidentNoteHint.
  ///
  /// In en, this message translates to:
  /// **'What happened? (optional)'**
  String get incidentNoteHint;

  /// No description provided for @incidentTakePhoto.
  ///
  /// In en, this message translates to:
  /// **'Take photo'**
  String get incidentTakePhoto;

  /// No description provided for @incidentRecordVideo.
  ///
  /// In en, this message translates to:
  /// **'Record video'**
  String get incidentRecordVideo;

  /// No description provided for @incidentPickFromLibrary.
  ///
  /// In en, this message translates to:
  /// **'Choose from library'**
  String get incidentPickFromLibrary;

  /// No description provided for @incidentFilesTooLarge.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file is larger than {maxMb} MB and was not added} other{{count} files are larger than {maxMb} MB and were not added}}'**
  String incidentFilesTooLarge(int count, int maxMb);

  /// No description provided for @incidentFilesOverLimit.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 file was not added: up to {maxVideos} video and {maxPhotos} photos} other{{count} files were not added: up to {maxVideos} video and {maxPhotos} photos}}'**
  String incidentFilesOverLimit(int count, int maxVideos, int maxPhotos);

  /// No description provided for @incidentLimitHint.
  ///
  /// In en, this message translates to:
  /// **'Up to {maxVideos} video and {maxPhotos} photos'**
  String incidentLimitHint(int maxVideos, int maxPhotos);

  /// No description provided for @incidentAdding.
  ///
  /// In en, this message translates to:
  /// **'Adding…'**
  String get incidentAdding;

  /// No description provided for @incidentDraftHint.
  ///
  /// In en, this message translates to:
  /// **'Files stay on this device until you send the incident'**
  String get incidentDraftHint;

  /// No description provided for @incidentSubmit.
  ///
  /// In en, this message translates to:
  /// **'Send incident'**
  String get incidentSubmit;

  /// No description provided for @incidentSubmitted.
  ///
  /// In en, this message translates to:
  /// **'Incident sent – files are uploading'**
  String get incidentSubmitted;

  /// No description provided for @incidentStatusUploading.
  ///
  /// In en, this message translates to:
  /// **'Sent · uploading {done}/{total}'**
  String incidentStatusUploading(int done, int total);

  /// No description provided for @incidentStatusDone.
  ///
  /// In en, this message translates to:
  /// **'Sent to the server'**
  String get incidentStatusDone;

  /// No description provided for @incidentEvidenceCount.
  ///
  /// In en, this message translates to:
  /// **'Evidence ({count})'**
  String incidentEvidenceCount(int count);

  /// No description provided for @incidentVerifiedCount.
  ///
  /// In en, this message translates to:
  /// **'{verified}/{total} verified'**
  String incidentVerifiedCount(int verified, int total);

  /// No description provided for @incidentEmpty.
  ///
  /// In en, this message translates to:
  /// **'No photos or videos yet'**
  String get incidentEmpty;

  /// No description provided for @incidentNoLocation.
  ///
  /// In en, this message translates to:
  /// **'No location'**
  String get incidentNoLocation;

  /// No description provided for @incidentTypeDtc.
  ///
  /// In en, this message translates to:
  /// **'Engine fault code'**
  String get incidentTypeDtc;

  /// No description provided for @incidentTypeOther.
  ///
  /// In en, this message translates to:
  /// **'Incident'**
  String get incidentTypeOther;

  /// No description provided for @evidenceHashing.
  ///
  /// In en, this message translates to:
  /// **'Preparing'**
  String get evidenceHashing;

  /// No description provided for @evidenceHashingDetail.
  ///
  /// In en, this message translates to:
  /// **'preparing to upload'**
  String get evidenceHashingDetail;

  /// No description provided for @evidenceQueued.
  ///
  /// In en, this message translates to:
  /// **'Queued'**
  String get evidenceQueued;

  /// No description provided for @evidenceQueuedDetail.
  ///
  /// In en, this message translates to:
  /// **'uploads when online'**
  String get evidenceQueuedDetail;

  /// No description provided for @evidenceVerified.
  ///
  /// In en, this message translates to:
  /// **'Verified'**
  String get evidenceVerified;

  /// No description provided for @evidenceDraft.
  ///
  /// In en, this message translates to:
  /// **'Not sent'**
  String get evidenceDraft;

  /// No description provided for @evidenceDraftDetail.
  ///
  /// In en, this message translates to:
  /// **'saved on this device'**
  String get evidenceDraftDetail;

  /// No description provided for @evidenceMismatch.
  ///
  /// In en, this message translates to:
  /// **'Re-upload needed'**
  String get evidenceMismatch;

  /// No description provided for @evidenceMismatchDetail.
  ///
  /// In en, this message translates to:
  /// **'The uploaded file was corrupted – upload it again'**
  String get evidenceMismatchDetail;

  /// No description provided for @evidenceMissing.
  ///
  /// In en, this message translates to:
  /// **'File lost'**
  String get evidenceMissing;

  /// No description provided for @evidenceMissingDetail.
  ///
  /// In en, this message translates to:
  /// **'Deleted from this device before the upload finished'**
  String get evidenceMissingDetail;

  /// No description provided for @evidenceUploaded.
  ///
  /// In en, this message translates to:
  /// **'Uploaded'**
  String get evidenceUploaded;

  /// No description provided for @evidenceRestart.
  ///
  /// In en, this message translates to:
  /// **'Upload again'**
  String get evidenceRestart;

  /// No description provided for @evidenceDelete.
  ///
  /// In en, this message translates to:
  /// **'Delete'**
  String get evidenceDelete;

  /// No description provided for @evidenceDeleteConfirmTitle.
  ///
  /// In en, this message translates to:
  /// **'Delete this file?'**
  String get evidenceDeleteConfirmTitle;

  /// No description provided for @evidenceDeleteConfirmDraft.
  ///
  /// In en, this message translates to:
  /// **'The file is removed from this device.'**
  String get evidenceDeleteConfirmDraft;

  /// No description provided for @evidenceDeleteConfirmSubmitted.
  ///
  /// In en, this message translates to:
  /// **'The file is removed from this incident.'**
  String get evidenceDeleteConfirmSubmitted;

  /// No description provided for @uploadIndicatorDone.
  ///
  /// In en, this message translates to:
  /// **'Evidence uploaded – tap to view'**
  String get uploadIndicatorDone;

  /// No description provided for @uploadSheetTitle.
  ///
  /// In en, this message translates to:
  /// **'Uploading evidence'**
  String get uploadSheetTitle;

  /// No description provided for @uploadSheetDoneTitle.
  ///
  /// In en, this message translates to:
  /// **'Evidence uploaded'**
  String get uploadSheetDoneTitle;

  /// No description provided for @uploadSheetIncidentActive.
  ///
  /// In en, this message translates to:
  /// **'Uploading {count} files · {percent}%'**
  String uploadSheetIncidentActive(int count, int percent);

  /// No description provided for @uploadSheetIncidentDone.
  ///
  /// In en, this message translates to:
  /// **'All files uploaded'**
  String get uploadSheetIncidentDone;

  /// No description provided for @uploadSheetHide.
  ///
  /// In en, this message translates to:
  /// **'Hide'**
  String get uploadSheetHide;

  /// No description provided for @uploadIndicatorActive.
  ///
  /// In en, this message translates to:
  /// **'Uploading {count} evidence files, {percent}%'**
  String uploadIndicatorActive(int count, int percent);

  /// No description provided for @uploadIndicatorErrors.
  ///
  /// In en, this message translates to:
  /// **'{count} evidence files failed'**
  String uploadIndicatorErrors(int count);

  /// No description provided for @alertsFilterIncidents.
  ///
  /// In en, this message translates to:
  /// **'Incidents'**
  String get alertsFilterIncidents;

  /// No description provided for @incidentListEmpty.
  ///
  /// In en, this message translates to:
  /// **'No incidents yet'**
  String get incidentListEmpty;

  /// No description provided for @incidentListEmptyHint.
  ///
  /// In en, this message translates to:
  /// **'Incidents you report while driving or from an alert show up here.'**
  String get incidentListEmptyHint;

  /// No description provided for @incidentListFiles.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =0{No evidence} =1{1 evidence file} other{{count} evidence files}}'**
  String incidentListFiles(int count);

  /// No description provided for @incidentListUploading.
  ///
  /// In en, this message translates to:
  /// **'Uploading'**
  String get incidentListUploading;

  /// No description provided for @incidentListSent.
  ///
  /// In en, this message translates to:
  /// **'Sent'**
  String get incidentListSent;

  /// No description provided for @incidentListErrors.
  ///
  /// In en, this message translates to:
  /// **'{count} failed'**
  String incidentListErrors(int count);

  /// No description provided for @authSignOutPending.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 item hasn\'t been sent yet} other{{count} items haven\'t been sent yet}}. They stay on this device and will be sent after you sign in to this account again.'**
  String authSignOutPending(int count);

  /// No description provided for @pendingAccountsTitle.
  ///
  /// In en, this message translates to:
  /// **'Unsent data from another account'**
  String get pendingAccountsTitle;

  /// No description provided for @pendingAccountsBody.
  ///
  /// In en, this message translates to:
  /// **'This device still has unsent data. Sign in to that account to continue uploading, or cancel to discard it.'**
  String get pendingAccountsBody;

  /// No description provided for @pendingAccountsUnknown.
  ///
  /// In en, this message translates to:
  /// **'Another account'**
  String get pendingAccountsUnknown;

  /// No description provided for @pendingAccountsCounts.
  ///
  /// In en, this message translates to:
  /// **'{trips} trips · {incidents} incidents'**
  String pendingAccountsCounts(int trips, int incidents);

  /// No description provided for @pendingAccountsSignIn.
  ///
  /// In en, this message translates to:
  /// **'Sign in'**
  String get pendingAccountsSignIn;

  /// No description provided for @pendingAccountsDiscard.
  ///
  /// In en, this message translates to:
  /// **'Cancel upload'**
  String get pendingAccountsDiscard;

  /// No description provided for @pendingAccountsDiscardTitle.
  ///
  /// In en, this message translates to:
  /// **'Discard unsent data?'**
  String get pendingAccountsDiscardTitle;

  /// No description provided for @pendingAccountsDiscardBody.
  ///
  /// In en, this message translates to:
  /// **'This data will be deleted from the device and can\'t be recovered. Data already on the server is not affected.'**
  String get pendingAccountsDiscardBody;

  /// No description provided for @pendingAccountsDiscardConfirm.
  ///
  /// In en, this message translates to:
  /// **'Discard'**
  String get pendingAccountsDiscardConfirm;

  /// No description provided for @pendingAccountsDiscarded.
  ///
  /// In en, this message translates to:
  /// **'Unsent data discarded'**
  String get pendingAccountsDiscarded;

  /// No description provided for @uploadSheetIncidentRemoved.
  ///
  /// In en, this message translates to:
  /// **'Files deleted – nothing uploaded'**
  String get uploadSheetIncidentRemoved;

  /// No description provided for @uploadSheetIncidentDoneDeleted.
  ///
  /// In en, this message translates to:
  /// **'Uploaded · {count} deleted while uploading'**
  String uploadSheetIncidentDoneDeleted(int count);
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'vi'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'vi':
      return AppLocalizationsVi();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
