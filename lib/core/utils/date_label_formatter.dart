import 'package:intl/intl.dart';

String formatReadingTimestamp({
  required String id,
  String? timestampIso,
  required String fallback,
  required String localeName,
}) {
  final ms = int.tryParse(id);
  final dt = DateTime.tryParse(timestampIso ?? '') ??
      (ms != null ? DateTime.fromMillisecondsSinceEpoch(ms) : null);
  if (dt == null) return fallback;
  return DateFormat('h:mm a · d MMM', localeName).format(dt);
}
