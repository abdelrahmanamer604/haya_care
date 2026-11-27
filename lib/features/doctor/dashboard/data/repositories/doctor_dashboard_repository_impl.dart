import 'package:haya_care/features/doctor/dashboard/data/doctor_dashboard_demo_data.dart';
import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/dashboard/domain/repositories/doctor_dashboard_repository.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorDashboardRepositoryImpl implements DoctorDashboardRepository {
  @override
  DoctorDashboardSnapshot loadSnapshot(S s) => getDoctorDashboardDemoSnapshot(s);
}
