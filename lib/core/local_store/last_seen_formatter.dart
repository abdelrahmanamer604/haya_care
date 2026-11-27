import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

String formatLastSeen(String? iso, S s) {
  if (iso == null || iso.isEmpty) return s.onlineNow;
  final dt = DateTime.tryParse(iso);
  if (dt == null) return s.onlineNow;
  final diff = DateTime.now().difference(dt);
  if (diff.inMinutes < 2) return s.onlineNow;
  final formatted = DateFormat('h:mm a · d MMM', s.localeName).format(dt);
  return '${s.lastSeenPrefix} $formatted';
}
