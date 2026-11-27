import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:haya_care/features/admin/settings/presentation/cubit/admin_settings_state.dart';

class AdminSettingsCubit extends Cubit<AdminSettingsState> {
  AdminSettingsCubit() : super(const AdminSettingsInitial());

  Future<void> loadSettings() async {
    emit(const AdminSettingsLoading());
    // TODO: Connect to AdminSettingsRepository
    emit(const AdminSettingsLoaded());
  }
}
