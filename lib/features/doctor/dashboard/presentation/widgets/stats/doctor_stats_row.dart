import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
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
        Expanded(child: _StatCard(icon: Icons.people_outline_rounded, value: '$totalPatients', label: s.doctorStatTotalPatients, iconBg: colors.navySurface, iconColor: colors.brandNavy)),
        SizedBox(width: 10.w),
        Expanded(child: _StatCard(icon: Icons.person_add_alt_1_outlined, value: '$pendingRequests', label: s.doctorStatPendingRequests, iconBg: colors.navySurface, iconColor: colors.brandNavy)),
        SizedBox(width: 10.w),
        Expanded(child: _StatCard(icon: Icons.monitor_heart_outlined, value: '$needsFollowUp', label: s.doctorStatNeedsFollowUp, iconBg: colors.orangeSurface, iconColor: AppColors.orangeBadge)),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  final IconData icon;
  final String value;
  final String label;
  final Color iconBg;
  final Color iconColor;

  const _StatCard({
    required this.icon,
    required this.value,
    required this.label,
    required this.iconBg,
    required this.iconColor,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(16.r),
        border: Border.all(color: colors.borderColor),
        boxShadow: const [BoxShadow(color: AppColors.shadowColor, blurRadius: 10, offset: Offset(0, 4))],
      ),
      child: Column(
        children: [
          Container(
            width: 32.w,
            height: 32.w,
            decoration: BoxDecoration(color: iconBg, borderRadius: BorderRadius.circular(10.r)),
            alignment: Alignment.center,
            child: Icon(icon, color: iconColor, size: 18.sp),
          ),
          SizedBox(height: 6.h),
          Text(value, style: context.textTheme.titleMedium?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 2.h),
          Text(label, maxLines: 1, overflow: TextOverflow.ellipsis, textAlign: TextAlign.center, style: context.textTheme.labelSmall?.copyWith(color: colors.secondaryText, fontSize: 10.sp)),
        ],
      ),
    );
  }
}
