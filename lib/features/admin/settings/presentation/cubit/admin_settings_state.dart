sealed class AdminSettingsState {
  const AdminSettingsState();
}

class AdminSettingsInitial extends AdminSettingsState {
  const AdminSettingsInitial();
}

class AdminSettingsLoading extends AdminSettingsState {
  const AdminSettingsLoading();
}

class AdminSettingsLoaded extends AdminSettingsState {
  const AdminSettingsLoaded();
}

class AdminSettingsError extends AdminSettingsState {
  final String message;
  const AdminSettingsError(this.message);
}
