import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/theme/app_colors.dart';
import 'package:haya_care/core/utils/extensions.dart';

enum DoctorEmptyAnimationType { noTriage, noPatients, noSearchResults, noRequests, noMessages }

class DoctorEmptyStateAnimation extends StatefulWidget {
  final DoctorEmptyAnimationType type;
  final String title;
  final String subtitle;
  final String? actionLabel;
  final VoidCallback? onActionTap;

  const DoctorEmptyStateAnimation({
    super.key,
    required this.type,
    required this.title,
    required this.subtitle,
    this.actionLabel,
    this.onActionTap,
  });

  @override
  State<DoctorEmptyStateAnimation> createState() => _DoctorEmptyStateAnimationState();
}

class _DoctorEmptyStateAnimationState extends State<DoctorEmptyStateAnimation>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 2000),
  )..repeat(reverse: true);

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final (icon, accent, surface) = switch (widget.type) {
      DoctorEmptyAnimationType.noTriage => (Icons.favorite_outline_rounded, AppColors.successGreen, colors.greenSurface),
      DoctorEmptyAnimationType.noPatients => (Icons.people_outline_rounded, colors.brandNavy, colors.navySurface),
      DoctorEmptyAnimationType.noSearchResults => (Icons.person_search_outlined, AppColors.orangeBadge, colors.orangeSurface),
      DoctorEmptyAnimationType.noRequests => (Icons.person_add_alt_1_outlined, AppColors.primaryBlue, colors.navySurface),
      DoctorEmptyAnimationType.noMessages => (Icons.mark_chat_unread_outlined, AppColors.orangeBadge, colors.orangeSurface),
    };

    return Container(
      width: double.infinity,
      padding: EdgeInsets.symmetric(horizontal: 20.w, vertical: 24.h),
      decoration: BoxDecoration(
        color: colors.cardBackground,
        borderRadius: BorderRadius.circular(18.r),
        border: Border.all(color: colors.borderColor),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // TODO: Replace _buildAnimatedOrb with Lottie.asset(...) when Lottie files are ready.
          AnimatedBuilder(
            animation: _controller,
            builder: (_, _) {
              final t = Curves.easeInOut.transform(_controller.value);
              return Transform.translate(
                offset: Offset(0, -5.h * t),
                child: Stack(
                  alignment: Alignment.center,
                  children: [
                    Container(
                      width: (74 + 10 * t).w,
                      height: (74 + 10 * t).w,
                      decoration: BoxDecoration(color: surface.withValues(alpha: 0.65), shape: BoxShape.circle),
                    ),
                    Container(
                      width: 56.w,
                      height: 56.w,
                      decoration: BoxDecoration(
                        color: surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: accent.withValues(alpha: 0.3), width: 1.5),
                      ),
                      alignment: Alignment.center,
                      child: Icon(icon, color: accent, size: 28.sp),
                    ),
                  ],
                ),
              );
            },
          ),
          SizedBox(height: 14.h),
          Text(widget.title, textAlign: TextAlign.center, style: context.textTheme.titleSmall?.copyWith(color: colors.brandNavy, fontWeight: FontWeight.bold)),
          SizedBox(height: 4.h),
          Text(widget.subtitle, textAlign: TextAlign.center, style: context.textTheme.bodySmall?.copyWith(color: colors.secondaryText, fontSize: 11.5.sp)),
          if (widget.actionLabel != null && widget.onActionTap != null) ...[
            SizedBox(height: 12.h),
            TextButton(
              onPressed: widget.onActionTap,
              child: Text(widget.actionLabel!, style: context.textTheme.labelMedium?.copyWith(color: AppColors.orangeBadge, fontWeight: FontWeight.bold)),
            ),
          ],
        ],
      ),
    );
  }
}
