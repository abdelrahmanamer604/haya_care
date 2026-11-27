import 'package:haya_care/features/doctor/patients/data/models/doctor_patient_model.dart';
import 'package:haya_care/features/doctor/patients/domain/repositories/doctor_patients_repository.dart';

class DoctorPatientsRepositoryImpl implements DoctorPatientsRepository {
  final List<DoctorPatientModel> _patients = [];

  @override
  List<DoctorPatientModel> getPatients() => List.unmodifiable(_patients);

  @override
  void addPatient(DoctorPatientModel patient) {
    if (_patients.any((p) => p.id == patient.id)) return;
    _patients.add(patient);
  }

  @override
  void addPrescription(String patientId, DoctorPrescriptionItem item) {
    final idx = _patients.indexWhere((p) => p.id == patientId);
    if (idx == -1) return;
    _patients[idx] = _patients[idx].copyWith(prescriptions: [..._patients[idx].prescriptions, item]);
  }

  @override
  void updateThresholds(String patientId, int bpMax, int sugarMax) {
    final idx = _patients.indexWhere((p) => p.id == patientId);
    if (idx == -1) return;
    _patients[idx] = _patients[idx].copyWith(bpMaxThreshold: bpMax, sugarMaxThreshold: sugarMax);
  }

  @override
  void addPrivateNote(String patientId, String note) {
    final idx = _patients.indexWhere((p) => p.id == patientId);
    if (idx == -1 || note.trim().isEmpty) return;
    _patients[idx] = _patients[idx].copyWith(privateNotes: [..._patients[idx].privateNotes, note.trim()]);
  }

  @override
  void removePatient(String patientId) {
    _patients.removeWhere((p) => p.id == patientId);
  }
}
