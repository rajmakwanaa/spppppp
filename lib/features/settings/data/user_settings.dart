class UserSettings {
  final bool strictMode;
  final String? pinHash;

  const UserSettings({required this.strictMode, required this.pinHash});

  static UserSettings fromMap(Map<String, dynamic>? map) {
    final m = map ?? const {};
    return UserSettings(
      strictMode: (m['strictMode'] ?? false) as bool,
      pinHash: m['pinHash'] as String?,
    );
  }
}
