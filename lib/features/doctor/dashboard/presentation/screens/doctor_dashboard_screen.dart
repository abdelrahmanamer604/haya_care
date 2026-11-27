import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/cubit/doctor_dashboard_cubit.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/cubit/doctor_dashboard_state.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/header/doctor_dashboard_header.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/requests/doctor_requests_section.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/review_banner/doctor_review_banner.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/stats/doctor_stats_row.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/triage/doctor_triage_section.dart';
import 'package:haya_care/features/doctor/patients/presentation/cubit/doctor_patients_cubit.dart';
import 'package:haya_care/features/doctor/patients/presentation/screens/doctor_patient_detail_screen.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorDashboardScreen extends StatelessWidget {
  final DoctorDashboardCubit cubit;
  final DoctorPatientsCubit patientsCubit;
  final VoidCallback onViewAllPatients;
  final VoidCallback onOpenNotifications;

  const DoctorDashboardScreen({
    super.key,
    required this.cubit,
    required this.patientsCubit,
    required this.onViewAllPatients,
    required this.onOpenNotifications,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    return Scaffold(
      backgroundColor: context.theme.scaffoldBackgroundColor,
      body: AdaptiveScaffoldWrapper(
        maxContentWidth: 440,
        child: BlocBuilder<DoctorDashboardCubit, DoctorDashboardState>(
          bloc: cubit,
          builder: (context, state) => Column(
            children: [
              DoctorDashboardHeader(
                doctorName: state.doctorName,
                doctorInitials: state.doctorInitials,
                avatarPath: state.avatarPath,
                specialty: state.specialty,
                unreadCount: state.unreadNotifications,
                onNotificationsTap: onOpenNotifications,
              ),
              Expanded(
                child: SingleChildScrollView(
                  physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                  padding: EdgeInsets.fromLTRB(20.w, 16.h, 20.w, 108.h),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      DoctorStatsRow(
                        totalPatients: state.totalPatients,
                        pendingRequests: state.pendingRequestsCount,
                        needsFollowUp: state.needsFollowUpCount,
                      ),
                      if (state.isUnderReview) ...[
                        SizedBox(height: 14.h),
                        DoctorReviewBanner(
                          onSimulateApproval: () {
                            cubit.simulateAdminApproval(s);
                            AppFeedback.showSuccess(context, s.doctorAccountApprovedMsg);
                          },
                        ),
                      ],
                      SizedBox(height: 18.h),
                      DoctorTriageSection(
                        patients: state.triagePatients,
                        onViewAllTap: onViewAllPatients,
                        onPatientTap: (p) => Navigator.of(context).push(
                          MaterialPageRoute(builder: (_) => DoctorPatientDetailScreen(cubit: patientsCubit, patientId: p.id)),
                        ),
                      ),
                      SizedBox(height: 18.h),
                      DoctorRequestsSection(
                        requests: state.requests,
                        onAccept: (id) {
                          cubit.acceptRequest(id, s);
                          AppFeedback.showSuccess(context, s.doctorRequestAcceptedMsg);
                        },
                        onReject: (id) {
                          cubit.rejectRequest(id);
                          AppFeedback.showInfo(context, s.doctorRequestRejectedMsg);
                        },
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
