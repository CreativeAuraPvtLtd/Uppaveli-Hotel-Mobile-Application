import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Model for app version information
class AppVersionInfo {
  final String version;
  final int buildNumber;
  final bool isMandatory;
  final String? updateMessage;
  final String? updateUrl;
  final DateTime? releaseDate;

  AppVersionInfo({
    required this.version,
    required this.buildNumber,
    this.isMandatory = false,
    this.updateMessage,
    this.updateUrl,
    this.releaseDate,
  });

  factory AppVersionInfo.fromMap(Map<String, dynamic> map) {
    return AppVersionInfo(
      version: map['version'] ?? '',
      buildNumber: map['buildNumber'] ?? 0,
      isMandatory: map['isMandatory'] ?? false,
      updateMessage: map['updateMessage'],
      updateUrl: map['updateUrl'],
      releaseDate: map['releaseDate']?.toDate(),
    );
  }
}

/// Service to check for app updates
class VersionCheckService {
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  static const String _versionCollection = 'app_versions';
  static const String _currentVersionDoc = 'current';

  /// Get current app version info
  Future<AppVersionInfo?> getCurrentAppVersion() async {
    try {
      final packageInfo = await PackageInfo.fromPlatform();
      return AppVersionInfo(
        version: packageInfo.version,
        buildNumber: int.tryParse(packageInfo.buildNumber) ?? 0,
      );
    } catch (_) {
      return null;
    }
  }

  /// Get latest version info from Firestore
  Future<AppVersionInfo?> getLatestVersionInfo() async {
    try {
      final doc = await _firestore
          .collection(_versionCollection)
          .doc(_currentVersionDoc)
          .get();

      if (!doc.exists) {
        return null;
      }

      final data = doc.data();
      if (data == null) return null;

      return AppVersionInfo.fromMap(data);
    } catch (_) {
      return null;
    }
  }

  /// Check if update is available
  Future<bool> isUpdateAvailable() async {
    try {
      final currentVersion = await getCurrentAppVersion();
      final latestVersion = await getLatestVersionInfo();

      if (currentVersion == null || latestVersion == null) {
        return false;
      }

      if (latestVersion.buildNumber > currentVersion.buildNumber) {
        return true;
      }

      return _compareVersions(latestVersion.version, currentVersion.version) > 0;
    } catch (_) {
      return false;
    }
  }

  /// Check if update is mandatory
  Future<bool> isUpdateMandatory() async {
    try {
      final latestVersion = await getLatestVersionInfo();
      return latestVersion?.isMandatory ?? false;
    } catch (_) {
      return false;
    }
  }

  /// Get update information
  Future<AppVersionInfo?> getUpdateInfo() async {
    try {
      final currentVersion = await getCurrentAppVersion();
      final latestVersion = await getLatestVersionInfo();

      if (currentVersion == null || latestVersion == null) {
        return null;
      }

      if (latestVersion.buildNumber > currentVersion.buildNumber ||
          _compareVersions(latestVersion.version, currentVersion.version) > 0) {
        return latestVersion;
      }

      return null;
    } catch (_) {
      return null;
    }
  }

  /// Launch app store URL
  Future<void> launchUpdateUrl(String? updateUrl) async {
    String finalUrl = updateUrl ?? '';

    if (finalUrl.isEmpty) {
      if (Platform.isIOS) {
        finalUrl = 'https://apps.apple.com/app/id6759707711';
      } else if (Platform.isAndroid) {
        finalUrl =
            'https://play.google.com/store/apps/details?id=com.uppuveli.app';
      }
    }

    if (finalUrl.isEmpty) return;

    final uri = Uri.parse(finalUrl);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    }
  }

  /// Compare version strings (e.g., "1.0.5" vs "1.0.4")
  int _compareVersions(String version1, String version2) {
    final v1Parts = version1.split('.').map((e) => int.tryParse(e) ?? 0).toList();
    final v2Parts = version2.split('.').map((e) => int.tryParse(e) ?? 0).toList();

    final maxLength = v1Parts.length > v2Parts.length ? v1Parts.length : v2Parts.length;
    while (v1Parts.length < maxLength) v1Parts.add(0);
    while (v2Parts.length < maxLength) v2Parts.add(0);

    for (int i = 0; i < maxLength; i++) {
      if (v1Parts[i] > v2Parts[i]) return 1;
      if (v1Parts[i] < v2Parts[i]) return -1;
    }
    return 0;
  }
}
