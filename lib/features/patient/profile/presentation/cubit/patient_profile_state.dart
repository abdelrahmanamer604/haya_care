class PatientProfileState {
  final String userName;
  final String userEmail;
  final String userInitials;
  final String avatarPath;
  final bool isEditingPersonalInfo;
  final bool remindersEnabled;
  final bool shareHealthData;
  final bool assistantAccess;
  final bool isAdmin;
  final bool isSuperAdmin;
  final bool isLoading;
  final String? errorMessage;
  final bool initialized;

  const PatientProfileState({
    this.userName = '',
    this.userEmail = '',
    this.userInitials = '',
    this.avatarPath = '',
    this.isEditingPersonalInfo = false,
    this.remindersEnabled = true,
    this.shareHealthData = false,
    this.assistantAccess = false,
    this.isAdmin = false,
    this.isSuperAdmin = false,
    this.isLoading = false,
    this.errorMessage,
    this.initialized = false,
  });

  PatientProfileState copyWith({
    String? userName,
    String? userEmail,
    String? userInitials,
    String? avatarPath,
    bool? isEditingPersonalInfo,
    bool? remindersEnabled,
    bool? shareHealthData,
    bool? assistantAccess,
    bool? isAdmin,
    bool? isSuperAdmin,
    bool? isLoading,
    String? errorMessage,
    bool? initialized,
  }) {
    return PatientProfileState(
      userName: userName ?? this.userName,
      userEmail: userEmail ?? this.userEmail,
      userInitials: userInitials ?? this.userInitials,
      avatarPath: avatarPath ?? this.avatarPath,
      isEditingPersonalInfo: isEditingPersonalInfo ?? this.isEditingPersonalInfo,
      remindersEnabled: remindersEnabled ?? this.remindersEnabled,
      shareHealthData: shareHealthData ?? this.shareHealthData,
      assistantAccess: assistantAccess ?? this.assistantAccess,
      isAdmin: isAdmin ?? this.isAdmin,
      isSuperAdmin: isSuperAdmin ?? this.isSuperAdmin,
      isLoading: isLoading ?? this.isLoading,
      errorMessage: errorMessage,
      initialized: initialized ?? this.initialized,
    );
  }
}
