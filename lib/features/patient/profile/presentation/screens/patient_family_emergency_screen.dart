import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:haya_care/core/utils/app_feedback.dart';
import 'package:haya_care/core/utils/extensions.dart';
import 'package:haya_care/core/utils/responsive.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/family_emergency_cubit.dart';
import 'package:haya_care/features/patient/profile/presentation/cubit/family_emergency_state.dart';
import 'package:haya_care/features/patient/profile/presentation/screens/caregiver_patient_summary_screen.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/add_family_member_sheet.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/edit_blood_type_sheet.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/emergency_consent_and_qr.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/emergency_full_card_dialog.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/emergency_info_and_family.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/emergency_medical_card.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/family_emergency/monitored_people_section.dart';
import 'package:haya_care/features/patient/profile/presentation/widgets/shared/profile_sub_header.dart';
import 'package:haya_care/l10n/app_localizations.dart';

class PatientFamilyEmergencyScreen extends StatefulWidget {
  const PatientFamilyEmergencyScreen({super.key});

  @override
  State<PatientFamilyEmergencyScreen> createState() =>
      _PatientFamilyEmergencyScreenState();
}

class _PatientFamilyEmergencyScreenState
    extends State<PatientFamilyEmergencyScreen> {
  final FamilyEmergencyCubit _cubit = FamilyEmergencyCubit();

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _cubit.initIfNeeded(S.of(context)!);
  }

  @override
  void dispose() {
    _cubit.close();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = S.of(context)!;

    return GestureDetector(
      onTap: () => FocusManager.instance.primaryFocus?.unfocus(),
      child: Scaffold(
        backgroundColor: context.theme.scaffoldBackgroundColor,
        body: SafeArea(
          bottom: false,
          child: AdaptiveScaffoldWrapper(
            maxContentWidth: 440,
            child: BlocBuilder<FamilyEmergencyCubit, FamilyEmergencyState>(
              bloc: _cubit,
              builder: (context, state) => SingleChildScrollView(
                physics: const BouncingScrollPhysics(),
                padding: EdgeInsets.fromLTRB(20.w, 14.h, 20.w, 28.h),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ProfileSubHeader(
                      title: s.familyEmergencyTitle,
                      subtitle: s.familyEmergencyPageSubtitle,
                    ),
                    SizedBox(height: 18.h),
                    EmergencyMedicalCard(
                      patientName: state.patientName,
                      avatarPath: state.avatarPath,
                      bloodType: state.bloodType,
                      conditionsText: state.conditionsText,
                      allergy: state.allergy,
                      medicationsText: state.medicationsText,
                      contactName: state.contactName,
                      phone: state.phone,
                      onViewFullCard: () => showEmergencyFullCardDialog(context, _cubit),
                      onShareTap: () async {
                        await Clipboard.setData(ClipboardData(text: _cubit.shareableSummary(s)));
                        if (context.mounted) AppFeedback.showSuccess(context, s.emergencyCardCopied);
                      },
                      onEditTap: () => showEditBloodTypeSheet(context, _cubit),
                    ),
                    SizedBox(height: 14.h),
                    EmergencyConsentCard(
                      consentEnabled: state.consentEnabled,
                      onChanged: _cubit.setConsent,
                    ),
                    SizedBox(height: 14.h),
                    EmergencyQrBanner(
                      secretToken: state.secretToken,
                      onEnlargeTap: () => showEmergencyFullCardDialog(context, _cubit),
                      onRegenerateTap: () {
                        _cubit.regenerateSecretLink();
                        AppFeedback.showSuccess(context, s.linkRegeneratedSuccess);
                      },
                    ),
                    SizedBox(height: 20.h),
                    EmergencyInfoSection(
                      cubit: _cubit,
                      onSaved: () => AppFeedback.showSuccess(context, s.emergencyUpdatedSuccess),
                    ),
                    SizedBox(height: 20.h),
                    FamilyMembersSection(
                      members: state.members,
                      onAddTap: () => showAddFamilyMemberSheet(context, _cubit),
                      onEndLink: (i) {
                        _cubit.removeFamilyMember(i);
                        AppFeedback.showInfo(context, s.linkEndedSuccess);
                      },
                    ),
                    SizedBox(height: 20.h),
                    MonitoredPeopleSection(
                      people: state.monitoredPeople,
                      onAccept: (i) {
                        _cubit.acceptMonitoredInvite(i);
                        AppFeedback.showSuccess(context, s.inviteAcceptedSuccess);
                      },
                      onDeclineOrEnd: (i) {
                        final wasPending = state.monitoredPeople[i].isPending;
                        _cubit.removeMonitoredPerson(i);
                        AppFeedback.showInfo(context, wasPending ? s.inviteDeclinedInfo : s.linkEndedSuccess);
                      },
                      onViewSummary: (i) async {
                        final ended = await Navigator.of(context).push<bool>(
                          MaterialPageRoute(builder: (_) => CaregiverPatientSummaryScreen(patient: state.monitoredPeople[i])),
                        );
                        if (ended == true && context.mounted) {
                          _cubit.removeMonitoredPerson(i);
                          AppFeedback.showInfo(context, s.linkEndedSuccess);
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
