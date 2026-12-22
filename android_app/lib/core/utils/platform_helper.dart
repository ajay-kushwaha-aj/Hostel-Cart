import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../config/app_metadata.dart';

class InstalledAppVersion {
  const InstalledAppVersion({
    required this.versionName,
    required this.buildNumber,
  });

  final String versionName;
  final String buildNumber;

  String get displayLabel => '$versionName (Build $buildNumber)';
}

class InstalledAppInfo {
  const InstalledAppInfo({required this.packageName, required this.appName});

  final String packageName;
  final String appName;
}

/// Lightweight native bridge for opening external links (mailto/https/upi),
/// discovering installed quick-commerce apps, and reading app version info.
abstract final class PlatformHelper {
  static const MethodChannel _channel = MethodChannel(
    'com.hostelcart.hostelcart/platform',
  );

  static Future<InstalledAppVersion> getInstalledVersion() async {
    try {
      final result = await _channel.invokeMapMethod<String, dynamic>(
        'getAppVersion',
      );
      final name = result?['versionName']?.toString();
      final build = result?['buildNumber']?.toString();
      if (name != null && name.isNotEmpty) {
        return InstalledAppVersion(
          versionName: name,
          buildNumber: (build != null && build.isNotEmpty)
              ? build
              : AppMetadata.buildNumber.toString(),
        );
      }
    } on PlatformException {
      // Fallback to bundled metadata when native call fails.
    } on MissingPluginException {
      // Fallback in tests or unsupported platforms.
    }

    return InstalledAppVersion(
      versionName: AppMetadata.installedVersion,
      buildNumber: AppMetadata.buildNumber.toString(),
    );
  }

  /// Queries Android PackageManager for which of [packageNames] are installed.
  static Future<List<InstalledAppInfo>> getInstalledApps(
    List<String> packageNames,
  ) async {
    if (packageNames.isEmpty) return const [];
    try {
      final raw = await _channel.invokeListMethod<dynamic>('getInstalledApps', {
        'packages': packageNames,
      });
      if (raw == null) return const [];
      return raw
          .whereType<Map<dynamic, dynamic>>()
          .map(
            (m) => InstalledAppInfo(
              packageName: m['packageName']?.toString() ?? '',
              appName: m['appName']?.toString() ?? '',
            ),
          )
          .where((info) => info.packageName.isNotEmpty)
          .toList();
    } on PlatformException {
      return const [];
    } on MissingPluginException {
      return const [];
    }
  }

  static Future<bool> openApp(String packageName) async {
    try {
      final result = await _channel.invokeMethod<bool>('openApp', {
        'packageName': packageName,
      });
      return result ?? false;
    } on PlatformException {
      return false;
    } on MissingPluginException {
      return false;
    }
  }

  static Future<bool> openExternalUrl(
    BuildContext context, {
    required String url,
    required String fallbackCopyText,
    required String fallbackLabel,
  }) async {
    bool opened = false;
    try {
      final result = await _channel.invokeMethod<bool>('openUrl', {'url': url});
      opened = result ?? false;
    } on PlatformException {
      opened = false;
    } on MissingPluginException {
      opened = false;
    }

    if (!opened && context.mounted) {
      await Clipboard.setData(ClipboardData(text: fallbackCopyText));
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('$fallbackLabel copied: $fallbackCopyText'),
            duration: const Duration(seconds: 3),
          ),
        );
      }
    }
    return opened;
  }

  static Future<bool> openEmail(
    BuildContext context, {
    String email = AppMetadata.contactEmail,
    String subject = 'HostelCart Support / Inquiry',
  }) {
    final mailto = 'mailto:$email?subject=${Uri.encodeComponent(subject)}';
    return openExternalUrl(
      context,
      url: mailto,
      fallbackCopyText: email,
      fallbackLabel: 'Email',
    );
  }

  static Future<bool> openPortfolio(BuildContext context) {
    return openExternalUrl(
      context,
      url: AppMetadata.portfolioUrl,
      fallbackCopyText: AppMetadata.portfolioUrl,
      fallbackLabel: 'Portfolio link',
    );
  }
}
