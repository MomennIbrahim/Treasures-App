import 'package:firebase_remote_config/firebase_remote_config.dart';
import 'package:flutter/foundation.dart';

/// Reads the minimum supported app version from Firebase Remote Config.
///
/// Firebase Console → Remote Config → parameter `min_app_version`
/// (String, e.g. `1.2.0`). Any installed version older than this is forced
/// to update (Ignore / Later buttons are hidden by `upgrader`).
class AppUpdateConfig {
  AppUpdateConfig._();

  static const String _minVersionKey = 'min_app_version';

  /// Accepts `1`, `1.2`, `1.2.3` only, so a typo in the console can never
  /// crash the app or lock every user out.
  static final RegExp _versionPattern = RegExp(r'^\d+(\.\d+){0,2}$');

  /// Call once in `main()` after `Firebase.initializeApp`.
  /// Never throws and never blocks startup for more than a few seconds.
  static Future<void> init() async {
    try {
      final remoteConfig = FirebaseRemoteConfig.instance;

      await remoteConfig.setConfigSettings(
        RemoteConfigSettings(
          fetchTimeout: const Duration(seconds: 3),
          minimumFetchInterval:
              kDebugMode ? Duration.zero : const Duration(hours: 1),
        ),
      );

      // Empty default = no forced update.
      await remoteConfig.setDefaults(const {_minVersionKey: ''});

      await remoteConfig.fetchAndActivate().timeout(
        const Duration(seconds: 4),
      );
    } catch (e) {
      // Offline / throttled / timeout: continue with defaults or the last
      // activated values.
      debugPrint('AppUpdateConfig.init failed: $e');
    }
  }

  /// `null` means "no forced update".
  static String? get minAppVersion {
    try {
      final value = FirebaseRemoteConfig.instance
          .getString(_minVersionKey)
          .trim();
      return _versionPattern.hasMatch(value) ? value : null;
    } catch (_) {
      return null;
    }
  }
}
