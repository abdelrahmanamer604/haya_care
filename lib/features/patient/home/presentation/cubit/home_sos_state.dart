class HomeSosState {
  final int cooldownSeconds;
  const HomeSosState({this.cooldownSeconds = 0});
  bool get isCoolingDown => cooldownSeconds > 0;
}
