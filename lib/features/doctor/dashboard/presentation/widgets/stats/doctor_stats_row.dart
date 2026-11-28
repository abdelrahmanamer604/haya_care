import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/features/doctor/dashboard/presentation/widgets/stats/doctor_stat_card.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorStatsRow extends StatelessWidget {
  final int totalPatients;
  final int pendingRequests;
  final int needsFollowUp;

  const DoctorStatsRow({
    super.key,
    required this.totalPatients,
    required this.pendingRequests,
    required this.needsFollowUp,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final colors = context.appColors;
    return Row(
      children: [
        Expanded(child: DoctorStatCard(icon: Icons.people_outline_rounded, value: '$totalPatients', label: s.doctorStatTotalPatients, iconBg: colors.navySurface, iconColor: colors.brandNavy)),
        SizedBox(width: 10.w),
        Expanded(child: DoctorStatCard(icon: Icons.person_add_alt_1_outlined, value: '$pendingRequests', label: s.doctorStatPendingRequests, iconBg: colors.navySurface, iconColor: colors.brandNavy)),
        SizedBox(width: 10.w),
        Expanded(child: DoctorStatCard(icon: Icons.monitor_heart_outlined, value: '$needsFollowUp', label: s.doctorStatNeedsFollowUp, iconBg: colors.orangeSurface, iconColor: AppColors.orangeBadge)),
      ],
    );
  }
}
