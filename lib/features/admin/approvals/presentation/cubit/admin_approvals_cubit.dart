import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/admin/approvals/presentation/cubit/admin_approvals_state.dart';

class AdminApprovalsCubit extends Cubit<AdminApprovalsState> {
  AdminApprovalsCubit() : super(const AdminApprovalsInitial());

  Future<void> loadPendingDoctors() async {
    emit(const AdminApprovalsLoading());
    // TODO: Connect to AdminApprovalsRepository
    emit(const AdminApprovalsLoaded());
  }
}
