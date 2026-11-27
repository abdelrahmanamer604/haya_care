import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';

abstract class DoctorPatientsRepository {
  List<DoctorPatientModel> getPatients();
  void addPatient(DoctorPatientModel patient);
  void addPrescription(String patientId, DoctorPrescriptionItem item);
  void updateThresholds(String patientId, int bpMax, int sugarMax);
  void addPrivateNote(String patientId, String note);
  void removePatient(String patientId);
}
