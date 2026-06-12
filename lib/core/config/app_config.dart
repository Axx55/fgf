class AppConfig {
  static const String appName = 'مسارات';
  static const String appVersion = '1.0.0';
  static const String supabaseUrl = 'https://clmlrhgryeliuawgpbgk.supabase.co';
  static const String supabaseAnonKey =
      'eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9.eyJpc3MiOiJzdXBhYmFzZSIsInJlZiI6ImNsbWxyaGdyeWVsaXVhd2dwYmdrIiwicm9sZSI6ImFub24iLCJpYXQiOjE3ODEwMjg0NzQsImV4cCI6MjA5NjYwNDQ3NH0.TYcbVTpoPtd8OfZSgke051ae53RDdMcBOEvMMn2_vkw';
  static const Duration requestTimeout = Duration(seconds: 30);
  static const int notificationPollInterval = 30;
  static const bool useMock = false;
}
