class AppConfig {
  // 1. FOR EMULATOR: Use '10.0.2.2'
  // 2. FOR PHYSICAL DEVICE: Use your Computer's Local IP (e.g., '192.168.1.5')
  // 3. RUNNING ON LINUX: Your local IP is usually most stable.
  
  static const String _host = '10.0.2.2'; // <--- CHANGE THIS to your IP if timeout persists
  
  static const int _port = 3000;
  
  static String get baseUrl => 'http://$_host:$_port/api';

  static String get qaEndpoint => '$baseUrl/qa';
}
