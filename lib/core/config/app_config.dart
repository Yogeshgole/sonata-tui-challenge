class AppConfig {
  AppConfig._();

  // Android emulator uses 10.0.2.2 to reach the host machine.
  // Override with: --dart-define=API_BASE_URL=http://YOUR_LAN_IP:8000
  static const String apiBaseUrl = String.fromEnvironment(
    'API_BASE_URL',
    defaultValue: 'http://192.168.1.11:8000',
  );
}
