import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/features/auth/presentation/widgets/register/register_doctor_extra_section.dart';
import 'package:haya_care/features/auth/presentation/widgets/register/register_labeled_field.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class RegisterDoctorFields extends StatelessWidget {
  final TextEditingController nameController;
  final TextEditingController phoneController;
  final TextEditingController emailController;
  final TextEditingController specialtyController;
  final TextEditingController passwordController;
  final TextEditingController confirmPasswordController;
  final TextEditingController experienceController;
  final TextEditingController licenseController;
  final TextEditingController hospitalController;

  const RegisterDoctorFields({
    super.key,
    required this.nameController,
    required this.phoneController,
    required this.emailController,
    required this.specialtyController,
    required this.passwordController,
    required this.confirmPasswordController,
    required this.experienceController,
    required this.licenseController,
    required this.hospitalController,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        RegisterLabeledField(
          label: s.fullName,
          hint: s.fullNameNewHint,
          controller: nameController,
          validator: (v) => (v == null || v.trim().isEmpty) ? s.fieldRequiredError : null,
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: RegisterLabeledField(
                label: s.phoneNumber,
                hint: s.phoneNewHint,
                controller: phoneController,
                keyboardType: TextInputType.phone,
                validator: (v) => (v == null || v.trim().isEmpty) ? s.fieldRequiredError : null,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: RegisterLabeledField(
                label: s.email,
                hint: s.emailNewHint,
                controller: emailController,
                keyboardType: TextInputType.emailAddress,
                validator: (v) => (v == null || !v.contains('@')) ? s.fieldRequiredError : null,
              ),
            ),
          ],
        ),
        SizedBox(height: 12.h),
        Row(
          children: [
            Expanded(
              child: RegisterLabeledField(
                label: s.password,
                hint: s.passwordNewHint,
                controller: passwordController,
                isPassword: true,
                validator: (v) => (v == null || v.length < 6) ? s.fieldRequiredError : null,
              ),
            ),
            SizedBox(width: 10.w),
            Expanded(
              child: RegisterLabeledField(
                label: s.confirmPassword,
                hint: s.confirmPasswordNewHint,
                controller: confirmPasswordController,
                isPassword: true,
                validator: (v) => (v == null || v != passwordController.text) ? s.fieldRequiredError : null,
              ),
            ),
          ],
        ),
        SizedBox(height: 16.h),
        RegisterDoctorExtraSection(
          specialtyController: specialtyController,
          experienceController: experienceController,
          licenseController: licenseController,
          hospitalController: hospitalController,
        ),
      ],
    );
  }
}
