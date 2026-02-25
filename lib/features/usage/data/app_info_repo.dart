import 'dart:io';
import 'dart:typed_data';

import 'package:installed_apps/installed_apps.dart';

/// Lightweight app metadata for UI.
///
/// Android-only. On other platforms, [name] is a fallback derived from package.
class AppInfo {
  final String packageName;
  final String name;
  final Uint8List? iconBytes;

  const AppInfo({
    required this.packageName,
    required this.name,
    required this.iconBytes,
  });
}

class AppInfoRepo {
  final Map<String, AppInfo> _cache = {};

  Future<AppInfo> get(String packageName) async {
    final cached = _cache[packageName];
    if (cached != null) return cached;

    // Non-Android fallback.
    if (!Platform.isAndroid) {
      final info = AppInfo(
        packageName: packageName,
        name: _fallbackName(packageName),
        iconBytes: null,
      );
      _cache[packageName] = info;
      return info;
    }

    try {
      // Get all apps and find the one with matching package name
      final apps = await InstalledApps.getInstalledApps(false, true);
      final app = apps.firstWhere(
        (a) => a.packageName == packageName,
        orElse: () => throw Exception('App not found'),
      );

      final icon = app.icon;
      final name = app.name;
      final info = AppInfo(
        packageName: packageName,
        name: name.isNotEmpty ? name : _fallbackName(packageName),
        iconBytes: icon,
      );
      _cache[packageName] = info;
      return info;
    } catch (_) {
      final info = AppInfo(
        packageName: packageName,
        name: _fallbackName(packageName),
        iconBytes: null,
      );
      _cache[packageName] = info;
      return info;
    }
  }

  static String _fallbackName(String pkg) {
    final parts = pkg.split('.');
    if (parts.isEmpty) return pkg;
    // last segment is often readable
    final last = parts.last;
    if (last.isEmpty) return pkg;
    return last[0].toUpperCase() + last.substring(1);
  }
}
