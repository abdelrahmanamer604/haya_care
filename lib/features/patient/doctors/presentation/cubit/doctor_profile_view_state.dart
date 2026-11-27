import 'package:haya_care/features/patient/doctors/data/models/doctor_model.dart';

class DoctorProfileViewState {
  final DoctorCareStatus status;
  final bool shareData;
  final double rating;

  const DoctorProfileViewState({
    this.status = DoctorCareStatus.none,
    this.shareData = false,
    this.rating = 0.0,
  });

  DoctorProfileViewState copyWith({
    DoctorCareStatus? status,
    bool? shareData,
    double? rating,
  }) {
    return DoctorProfileViewState(
      status: status ?? this.status,
      shareData: shareData ?? this.shareData,
      rating: rating ?? this.rating,
    );
  }
}
