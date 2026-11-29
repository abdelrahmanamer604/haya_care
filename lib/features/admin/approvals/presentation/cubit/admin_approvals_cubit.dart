import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_admin_store.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/local_store/local_user_model.dart';
import 'package:haya_care/features/admin/approvals/presentation/cubit/admin_approvals_state.dart';
import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';

class AdminApprovalsCubit extends Cubit<AdminApprovalsState> {
  AdminApprovalsCubit() : super(const AdminApprovalsState()) {
    LocalAuthStore.revision.addListener(_onRevision);
  }

  void _onRevision() {
    if (!isClosed) loadDoctors();
  }

  Future<void> loadDoctors() async {
    emit(state.copyWith(isLoading: true));
    final doctors = await LocalAdminStore.getAllDoctors();
    if (isClosed) return;
    emit(state.copyWith(doctors: doctors, isLoading: false));
  }

  Future<void> setDoctorApproval(String doctorId, bool approved) async {
    await LocalAdminStore.setDoctorApproval(doctorId, approved);
  }

  Future<void> rejectDoctor(String doctorId) async {
    await LocalAdminStore.rejectDoctor(doctorId);
  }

  Future<DoctorModel> prepareDoctorChat(LocalUser doctor) {
    return LocalAdminStore.ensureAdminDoctorChat(doctor);
  }

  @override
  Future<void> close() {
    LocalAuthStore.revision.removeListener(_onRevision);
    return super.close();
  }
}
