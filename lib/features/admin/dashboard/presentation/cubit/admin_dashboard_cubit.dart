import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/admin/dashboard/presentation/cubit/admin_dashboard_state.dart';

class AdminDashboardCubit extends Cubit<AdminDashboardState> {
  AdminDashboardCubit() : super(const AdminDashboardInitial());

  Future<void> loadOverview() async {
    emit(const AdminDashboardLoading());
    // TODO: Connect to AdminDashboardRepository
    emit(const AdminDashboardLoaded());
  }
}
