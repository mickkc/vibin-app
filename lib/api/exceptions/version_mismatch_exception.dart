class VersionMismatchException implements Exception {
  final String serverVersion;
  final String appVersion;

  VersionMismatchException({
    required this.serverVersion,
    required this.appVersion,
  });

  @override
  String toString() {
    return 'VersionMismatchException: Server version \'$serverVersion\' does not match app version \'$appVersion\'.';
  }

  bool isHigher(String version, String other) {
    final split1 = version.split(".");
    final split2 = other.split(".");

    for (var i = 0; i < 3; i++) {
      final num1 = int.parse(split1[i]);
      final num2 = int.parse(split2[i]);

      if (num1 > num2) return true;
      if (num2 > num1) return false;
    }

    return false;
  }

  bool isServerVersionHigher() {
    return isHigher(serverVersion, appVersion);
  }
}
