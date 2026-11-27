import 'package:haya_care/l10n/app_localizations.dart';
import 'package:intl/intl.dart';

bool isPeerOnline(String? iso) {
  if (iso == null || iso.isEmpty) return false;
  final dt = DateTime.tryParse(iso);
  if (dt == null) return false;
  return DateTime.now().difference(dt).inMinutes < 2;
}

String formatLastSeen(String? iso, S s) {
  if (iso == null || iso.isEmpty) return s.unavailableNowStatus;
  final dt = DateTime.tryParse(iso);
  if (dt == null) return s.unavailableNowStatus;
  if (isPeerOnline(iso)) return s.onlineNow;
  final formatted = DateFormat('h:mm a · d MMM', s.localeName).format(dt);
  return '${s.lastSeenPrefix} $formatted';
}
