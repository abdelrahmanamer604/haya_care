import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/routing/routes.dart';
import 'package:haya_care/core/services/profile_image_service.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/core/widgets/profile_photo_actions.dart';
import 'package:haya_care/features/auth/presentation/cubit/auth_cubit.dart';
import 'package:haya_care/features/auth/presentation/cubit/auth_state.dart';
import 'package:haya_care/features/auth/presentation/widgets/auth_background_bubbles.dart';
import 'package:haya_care/features/auth/presentation/widgets/auth_brand_header.dart';
import 'package:haya_care/features/auth/presentation/widgets/auth_security_footer.dart';
import 'package:haya_care/features/auth/presentation/widgets/register/register_form_card.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final AuthCubit _authCubit = AuthCubit();
  bool _isDoctor = false;
  String _doctorAvatarPath = '', _licenseFilePath = '', _qualificationFilePath = '', _cvFilePath = '';

  final _nameController = TextEditingController();
  final _emailController = TextEditingController();
  final _phoneController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmPasswordController = TextEditingController();
  final _specialtyController = TextEditingController();
  final _experienceController = TextEditingController();
  final _licenseController = TextEditingController();
  final _hospitalController = TextEditingController();

  @override
  void dispose() {
    _authCubit.close();
    for (final c in [_nameController, _emailController, _phoneController, _passwordController, _confirmPasswordController, _specialtyController, _experienceController, _licenseController, _hospitalController]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _handleRegister() async {
    final s = S.of(context)!;
    if (!(_formKey.currentState?.validate() ?? false)) {
      AppFeedback.showError(context, s.authFillRequiredFields);
      return;
    }
    await _authCubit.registerLocal(
      fullName: _nameController.text,
      email: _emailController.text,
      phone: _phoneController.text,
      password: _passwordController.text,
      isDoctor: _isDoctor,
      specialty: _specialtyController.text,
      hospital: _hospitalController.text,
      experience: _experienceController.text,
      licenseNumber: _licenseController.text,
      avatarPath: _isDoctor ? _doctorAvatarPath : '',
      licenseFilePath: _isDoctor ? _licenseFilePath : '',
      qualificationFilePath: _isDoctor ? _qualificationFilePath : '',
      cvFilePath: _isDoctor ? _cvFilePath : '',
    );
    if (!mounted) return;
    AppFeedback.showSuccess(context, s.authRegisterSuccess);
    Navigator.of(context).pushReplacementNamed(Routes.login);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      behavior: HitTestBehavior.opaque,
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: AuthBackgroundBubbles(
          child: SafeArea(
            child: AdaptiveScaffoldWrapper(
              maxContentWidth: 440,
              child: Center(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(),
                  padding:
                      EdgeInsets.symmetric(horizontal: 20.w, vertical: 16.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const AuthBrandHeader(),
                      SizedBox(height: 20.h),
                      Form(
                        key: _formKey,
                        child: BlocBuilder<AuthCubit, AuthState>(
                          bloc: _authCubit,
                          builder: (_, authState) => RegisterFormCard(
                            isDoctor: _isDoctor,
                            isLoading: authState is AuthLoading,
                          onTypeChanged: (v) => setState(() => _isDoctor = v),
                          onRegisterPressed: _handleRegister,
                          nameController: _nameController,
                          phoneController: _phoneController,
                          emailController: _emailController,
                          passwordController: _passwordController,
                          confirmPasswordController: _confirmPasswordController,
                          specialtyController: _specialtyController,
                          experienceController: _experienceController,
                          licenseController: _licenseController,
                          hospitalController: _hospitalController,
                          doctorAvatarPath: _doctorAvatarPath,
                          licenseFilePath: _licenseFilePath, qualificationFilePath: _qualificationFilePath, cvFilePath: _cvFilePath,
                          onPickLicense: () async { final p = await _authCubit.pickDoctorDocument('license'); if (p != null && mounted) setState(() => _licenseFilePath = p); },
                          onPickQualification: () async { final p = await _authCubit.pickDoctorDocument('qual'); if (p != null && mounted) setState(() => _qualificationFilePath = p); },
                          onPickCv: () async { final p = await _authCubit.pickDoctorDocument('cv'); if (p != null && mounted) setState(() => _cvFilePath = p); },
                          onPickDoctorAvatar: () => openProfilePhotoManager(
                            context: context,
                            avatarPath: _doctorAvatarPath,
                            onPick: (src) async {
                              final res = await _authCubit.pickDoctorAvatar(src);
                              if (res.status == PickImageStatus.success && res.path != null && mounted) {
                                setState(() => _doctorAvatarPath = res.path!);
                              }
                              return res;
                            },
                            onDelete: () async {
                              await ProfileImageService.deleteFile(_doctorAvatarPath);
                              if (mounted) setState(() => _doctorAvatarPath = '');
                            },
                          ),
                        ),
                        ),
                      ),
                      SizedBox(height: 20.h),
                      const AuthSecurityFooter(),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
