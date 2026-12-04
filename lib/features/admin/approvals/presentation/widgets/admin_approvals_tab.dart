import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/constants/app_assets.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/widgets/app_loading_indicator.dart';
import 'package:haya_care/core/widgets/empty_state_widget.dart';
import 'package:haya_care/features/admin/approvals/presentation/cubit/admin_approvals_cubit.dart';
import 'package:haya_care/features/admin/approvals/presentation/cubit/admin_approvals_state.dart';
import 'package:haya_care/features/admin/approvals/presentation/widgets/admin_doctor_approval_card.dart';
import 'package:haya_care/features/admin/approvals/presentation/widgets/admin_doctor_detail_sheet.dart';
import 'package:haya_care/features/patient/doctors/presentation/screens/doctor_chat_screen.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class AdminApprovalsTab extends StatelessWidget {
  final AdminApprovalsCubit cubit;

  const AdminApprovalsTab({super.key, required this.cubit});

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return BlocBuilder<AdminApprovalsCubit, AdminApprovalsState>(
      bloc: cubit,
      builder: (context, state) {
        if (state.isLoading && state.doctors.isEmpty) {
          return const AppLoadingIndicator();
        }
        if (state.doctors.isEmpty) {
          return Center(
            child: EmptyStateWidget(
              icon: Icons.medical_services_outlined,
              lottieAsset: AppAssets.animEmptyRequests,
              title: s.adminNoDoctorsMsg,
              subtitle: s.adminPanelSubtitle,
            ),
          );
        }
        return ListView.separated(
          padding: EdgeInsets.all(16.w),
          itemCount: state.doctors.length,
          separatorBuilder: (_, _) => SizedBox(height: 12.h),
          itemBuilder: (context, index) {
            final doctor = state.doctors[index];
            Future<void> approve() async {
              await cubit.setDoctorApproval(doctor.id, true);
              if (context.mounted) {
                AppFeedback.showSuccess(context, s.adminDoctorApprovedMsg);
              }
            }

            Future<void> revoke() async {
              await cubit.setDoctorApproval(doctor.id, false);
              if (context.mounted) {
                AppFeedback.showInfo(context, s.adminDoctorRevokedMsg);
              }
            }

            Future<void> reject() async {
              await cubit.rejectDoctor(doctor.id);
              if (context.mounted) {
                AppFeedback.showInfo(context, s.adminDoctorRejectedMsg);
              }
            }

            Future<void> openChat() async {
              final docModel = await cubit.prepareDoctorChat(doctor);
              if (!context.mounted) return;
              Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => DoctorChatScreen(doctor: docModel),
                ),
              );
            }

            return AdminDoctorApprovalCard(
              doctor: doctor,
              onTap: () => showAdminDoctorDetailSheet(
                context: context,
                doctor: doctor,
                onApprove: approve,
                onRevoke: revoke,
                onOpenChat: openChat,
              ),
              onApprove: approve,
              onReject: reject,
              onRevoke: revoke,
            );
          },
        );
      },
    );
  }
}
