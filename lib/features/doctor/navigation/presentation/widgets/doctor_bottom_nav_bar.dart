import 'dart:ui';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class DoctorBottomNavBar extends StatelessWidget {
  final int currentIndex;
  final int unreadMessages;
  final ValueChanged<int> onTap;

  const DoctorBottomNavBar({
    super.key,
    required this.currentIndex,
    this.unreadMessages = 0,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;
    final textTheme = context.textTheme;
    final colors = context.appColors;
    final items = [
      (label: s.doctorDashboardNav, icon: Icons.home_outlined, activeIcon: Icons.home_rounded),
      (label: s.doctorPatientsNav, icon: Icons.people_outline_rounded, activeIcon: Icons.people_rounded),
      (label: s.doctorMessagesNav, icon: Icons.mail_outline_rounded, activeIcon: Icons.mail_rounded),
      (label: s.doctorProfileNav, icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded),
    ];

    return SafeArea(
      top: false,
      child: Padding(
        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 10.h),
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(28.r),
            boxShadow: [BoxShadow(color: colors.navBarShadow, blurRadius: 24, offset: const Offset(0, 8))],
          ),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(28.r),
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 18, sigmaY: 18),
              child: Container(
                height: 68.h.clamp(62.0, 74.0),
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 6),
                decoration: BoxDecoration(
                  color: colors.navBarGlassBg,
                  borderRadius: BorderRadius.circular(28.r),
                  border: Border.all(color: colors.navBarGlassBorder, width: 1.2),
                ),
                child: Row(
                  children: List.generate(items.length, (index) {
                    final item = items[index];
                    final isSelected = index == currentIndex;
                    return Expanded(
                      child: GestureDetector(
                        onTap: () {
                          if (!isSelected) {
                            HapticFeedback.selectionClick();
                            onTap(index);
                          }
                        },
                        behavior: HitTestBehavior.opaque,
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 280),
                          curve: Curves.easeOutCubic,
                          padding: EdgeInsets.symmetric(vertical: 4.h),
                          decoration: BoxDecoration(
                            color: isSelected ? colors.orangeSurface : AppColors.transparent,
                            borderRadius: BorderRadius.circular(20.r),
                          ),
                          child: AnimatedScale(
                            scale: isSelected ? 1.03 : 0.97,
                            duration: const Duration(milliseconds: 220),
                            curve: Curves.easeOutBack,
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Column(
                                mainAxisSize: MainAxisSize.min,
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Stack(
                                    clipBehavior: Clip.none,
                                    children: [
                                      Icon(isSelected ? item.activeIcon : item.icon, size: 24.sp, color: isSelected ? AppColors.orangeBadge : colors.secondaryText),
                                      if (index == 2 && unreadMessages > 0)
                                        PositionedDirectional(
                                          top: -4,
                                          end: -6,
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 1),
                                            decoration: const BoxDecoration(color: AppColors.orangeBadge, shape: BoxShape.circle),
                                            child: Text('$unreadMessages', style: textTheme.labelSmall?.copyWith(fontSize: 8.5.sp, fontWeight: FontWeight.bold, color: AppColors.white)),
                                          ),
                                        ),
                                    ],
                                  ),
                                  if (isSelected) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      item.label,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(fontSize: 10.sp, fontWeight: FontWeight.bold, color: AppColors.orangeBadge),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                    );
                  }),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
