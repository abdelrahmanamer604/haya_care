import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/core/local_store/local_auth_store.dart';
import 'package:haya_care/core/services/profile_image_service.dart';
import 'package:haya_care/features/auth/domain/entities/user_entity.dart';
import 'package:haya_care/features/auth/presentation/cubit/auth_state.dart';
import 'package:image_picker/image_picker.dart';

class AuthCubit extends Cubit<AuthState> {
  AuthCubit() : super(const AuthInitial());

  void setLoading() => emit(const AuthLoading());

  void setAuthenticated(UserEntity user) => emit(AuthAuthenticated(user));

  void setError(String message) => emit(AuthError(message));

  void clear() => emit(const AuthInitial());

  Future<UserEntity?> loginLocal({
    required String email,
    required String password,
  }) async {
    emit(const AuthLoading());
    final local = await LocalAuthStore.loginUser(
      email: email,
      password: password,
    );
    if (local == null) {
      emit(const AuthInitial());
      return null;
    }
    final entity = UserEntity(
      id: local.id,
      fullName: local.fullName,
      email: local.email,
      role: local.role == 'doctor'
          ? UserRole.doctor
          : local.role == 'admin'
              ? UserRole.admin
              : UserRole.patient,
      phone: local.phone,
    );
    emit(AuthAuthenticated(entity));
    return entity;
  }

  Future<UserEntity> registerLocal({
    required String fullName,
    required String email,
    required String phone,
    required String password,
    required bool isDoctor,
    String specialty = '',
    String hospital = '',
    String experience = '',
    String licenseNumber = '',
    String avatarPath = '',
    String licenseFilePath = '',
    String qualificationFilePath = '',
    String cvFilePath = '',
  }) async {
    emit(const AuthLoading());
    final local = await LocalAuthStore.registerUser(
      fullName: fullName,
      email: email,
      phone: phone,
      password: password,
      role: isDoctor ? 'doctor' : 'patient',
      specialty: specialty,
      hospital: hospital,
      experience: experience,
      licenseNumber: licenseNumber,
      avatarPath: avatarPath,
      licenseFilePath: licenseFilePath,
      qualificationFilePath: qualificationFilePath,
      cvFilePath: cvFilePath,
    );
    final entity = UserEntity(
      id: local.id,
      fullName: local.fullName,
      email: local.email,
      role: isDoctor ? UserRole.doctor : UserRole.patient,
      phone: local.phone,
    );
    emit(AuthAuthenticated(entity));
    return entity;
  }

  Future<PickImageResult> pickDoctorAvatar(ImageSource source) {
    return ProfileImageService.pickAndSave(source: source, userId: 'reg_doc');
  }

  Future<String?> pickDoctorDocument(String prefix) {
    return ProfileImageService.pickAndSaveDocument(userId: 'reg_doc', prefix: prefix);
  }
}
