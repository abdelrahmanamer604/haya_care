import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/l10n/app_localizations.dart';

abstract class DoctorDashboardRepository {
  DoctorDashboardSnapshot loadSnapshot(S s);
}
