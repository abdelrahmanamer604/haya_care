import 'package:haya_care/features/doctor/dashboard/data/models/doctor_dashboard_models.dart';
import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/l10n/app_localizations.dart';

/// Demo incoming requests simulating patients sending follow-up requests to the doctor.
/// Replace this source with the real Patient->Doctor API stream when backend is connected.
List<DoctorPatientRequestModel> getDemoIncomingPatientRequests(S s) => [
      DoctorPatientRequestModel(
        id: 'p_1',
        initials: 'أخ',
        name: s.doctorDemoPatient1,
        requestedAgo: s.doctorDemoPatient1Time,
        hasSharedData: true,
      ),
      DoctorPatientRequestModel(
        id: 'p_3',
        initials: 'سع',
        name: s.doctorDemoPatient4,
        requestedAgo: s.doctorDemoReq1Time,
        hasSharedData: true,
      ),
      DoctorPatientRequestModel(
        id: 'p_4',
        initials: 'عع',
        name: s.doctorDemoPatient5,
        requestedAgo: s.doctorDemoReq2Time,
        hasSharedData: false,
      ),
    ];

DoctorPatientModel buildPatientFromCareRequest(DoctorPatientRequestModel req, S s) {
  if (req.id == 'p_1') {
    return DoctorPatientModel(
      id: req.id,
      initials: req.initials,
      name: req.name,
      summary: '${s.bloodPressure} 148/94',
      statusHint: s.doctorFollowUpToday,
      priority: DoctorPatientPriority.high,
      hasConsented: true,
      thresholdSetBy: s.doctorDemoName,
      readings: [
        DoctorPatientReading(label: s.bloodPressure, value: '148/94', unit: s.bloodPressureUnit, timeAgo: s.doctorDemoPatient1Time, isAbnormal: true),
        DoctorPatientReading(label: s.bloodSugar, value: '118', unit: s.bloodSugarUnit, timeAgo: s.doctorDemoPatient2Time),
      ],
    );
  }
  if (req.id == 'p_3') {
    return DoctorPatientModel(
      id: req.id,
      initials: req.initials,
      name: req.name,
      summary: '${s.bloodPressure} 124/80',
      statusHint: s.doctorFilterStable,
      priority: DoctorPatientPriority.normal,
      hasConsented: true,
      thresholdSetBy: s.doctorDemoName,
      readings: [
        DoctorPatientReading(label: s.bloodPressure, value: '124/80', unit: s.bloodPressureUnit, timeAgo: s.doctorDemoAct3Time),
      ],
    );
  }
  return DoctorPatientModel(
    id: req.id,
    initials: req.initials,
    name: req.name,
    summary: s.doctorNoSharedData,
    statusHint: s.doctorRestrictedAccess,
    priority: DoctorPatientPriority.restricted,
    hasConsented: false,
    thresholdSetBy: s.doctorDemoName,
  );
}
