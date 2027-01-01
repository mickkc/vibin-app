import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:vibin_app/dtos/track/base_track.dart';

extension HexColor on Color {
  /// String is in the format "aabbcc" or "ffaabbcc" with an optional leading "#".
  static Color fromHex(String hexString) {
    final buffer = StringBuffer();
    if (hexString.length == 6 || hexString.length == 7) buffer.write('ff');
    buffer.write(hexString.replaceFirst('#', ''));
    return Color(int.parse(buffer.toString(), radix: 16));
  }

  /// Prefixes a hash sign if [leadingHashSign] is set to `true` (default is `true`).
  String toHex({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${((a * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}'
      '${((r * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}'
      '${((g * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}'
      '${((b * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}';

  String toHexWithoutAlpha({bool leadingHashSign = true}) => '${leadingHashSign ? '#' : ''}'
      '${((r * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}'
      '${((g * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}'
      '${((b * 255.0).round() & 0xff).toRadixString(16).padLeft(2, '0')}';
}

String formatDurationMs(int milliseconds) {
  final totalSeconds = (milliseconds / 1000).floor();
  return formatDuration(totalSeconds);  
}

String formatDuration(int seconds) {
  final minutes = (seconds / 60).floor();
  final hours = (minutes / 60).floor();
  final remainingSeconds = seconds % 60;
  final remainingMinutes = minutes % 60;
  final time = 
    '${hours > 0 ? "$hours:" : ""}'
    '${remainingMinutes.toString().padLeft(hours > 0 ? 2 : 0, '0')}:'
    '${remainingSeconds.toString().padLeft(2, '0')}';
  return time;
}

String randomString(int length) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final rand = Random();
  return List.generate(length, (index) => chars[rand.nextInt(chars.length)]).join();
}

String getTotalDurationString(Iterable<BaseTrack> tracks) {
  int totalSeconds = 0;
  for (var track in tracks) {
    final duration = track.getDuration();
    if (duration != null) {
      totalSeconds += (duration / 1000).round();
    }
  }

  return getDurationString(totalSeconds);
}

String getDurationString(int totalSeconds) {
  final hours = (totalSeconds / 3600).floor();
  final minutes = ((totalSeconds % 3600) / 60).floor();
  final seconds = totalSeconds % 60;

  if (hours > 0) {
    return "${hours}h ${minutes}m ${seconds}s";
  } else if (minutes > 0) {
    return "${minutes}m ${seconds}s";
  } else {
    return "${seconds}s";
  }
}

void showSnackBar(BuildContext context, String message, { int seconds = 2 }) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: Duration(seconds: seconds),
    ),
  );
}

void showActionSnackBar(BuildContext context, String message, String actionLabel, VoidCallback onAction) {
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: actionLabel,
        onPressed: onAction,
      ),
    ),
  );
}

void showErrorSnackBar(BuildContext context, String message, String actionLabel, VoidCallback onAction) {
  if (!context.mounted) return;
  final theme = Theme.of(context);

  ScaffoldMessenger.of(context).removeCurrentSnackBar();

  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      dismissDirection: DismissDirection.horizontal,
      content: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        spacing: 8,
        children: [
          Icon(Icons.error, color: theme.colorScheme.onError),
          Text(message, style: TextStyle(color: theme.colorScheme.onError)),
        ],
      ),
      duration: const Duration(seconds: 4),
      action: SnackBarAction(
        label: actionLabel,
        onPressed: onAction,
        textColor: theme.colorScheme.onError,
      ),
      backgroundColor: theme.colorScheme.error,
    ),
  );
}




bool isEmbeddedMode() {
  return const bool.fromEnvironment("VIBIN_EMBEDDED_MODE", defaultValue: false);
}


